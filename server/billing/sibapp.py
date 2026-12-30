"""Server-only SibApp adapter. No credentials, phone numbers or bodies in errors."""
import json
import re
from dataclasses import dataclass
from http.client import HTTPSConnection
from typing import Protocol
from urllib.parse import quote, urlencode

APP = "599ab7a0-3c81-4502-8976-ac3fcf307184"
MAX_PAGE_COUNT = 1000
PAGE_SIZE = 50
MAX_BYTES = 2_000_000


class Unverified(Exception):
    """Stop settlement. Do not convert an ambiguous response into a refund."""


def require(condition):
    if not condition:
        raise Unverified()


def identifier(value):
    require(isinstance(value, str) and re.fullmatch(r"[a-zA-Z0-9_-]{1,128}", value))
    return value


def number(value):
    require(type(value) is int and 0 <= value <= 2**53 - 1)
    return value


def unique(pairs):
    result = {}
    for key, value in pairs:
        require(key not in result)
        result[key] = value
    return result


@dataclass(frozen=True)
class Package:
    package: str
    amount: int
    currency: str
    price_label: str
    months: int  # zero for purchase, 1..12 for subscriptions
    available: bool


class Contract(Protocol):
    """Implement only after official fixtures establish these semantics."""

    def package(self, row: dict) -> Package: ...
    def price(self, target: dict) -> tuple[int, str]: ...
    def instant(self, value) -> int: ...  # epoch seconds UTC
    def status(self, listed: dict, detail: dict) -> str: ...
    # paid, nonrenewing (access through end), revoked, or raise Unverified


class Transport:
    def __init__(self, secret: str):
        require(bool(secret))
        self._secret = secret

    def request(self, method, path):
        # No redirects or automatic POST retries. Never include a phone path
        # in telemetry, HTTP access logs or exception chains.
        conn = HTTPSConnection("api.sibapp.net", timeout=8)
        try:
            conn.request(method, "/api/v1" + path, headers={
                "Content-Type": "application/json", "Secret-Key": self._secret,
            })
            response = conn.getresponse()
            require(response.status == 200 and
                    response.headers.get_content_type() == "application/json")
            raw = response.read(MAX_BYTES + 1)
            require(len(raw) <= MAX_BYTES)
            body = json.loads(raw, object_pairs_hook=unique)
            require(isinstance(body, dict))
            return body
        except Exception:
            raise Unverified() from None
        finally:
            conn.close()


class SibApp:
    def __init__(self, transport: Transport, contract: Contract):
        self.http = transport
        self.contract = contract

    def _all(self, path):
        seen = set()
        total = None
        for page in range(1, MAX_PAGE_COUNT + 1):
            query = urlencode({"page": page, "per_page": PAGE_SIZE})
            data = self.http.request("GET", f"{path}?{query}")
            rows, meta = data.get("list"), data.get("meta")
            require(isinstance(rows, list) and isinstance(meta, dict))
            count, pages = number(meta.get("total")), number(meta.get("pages"))
            require(total is None or total == count)
            total = count
            require(number(meta.get("page")) == page and
                    number(meta.get("per_page")) == PAGE_SIZE and
                    pages == max(1, (count + PAGE_SIZE - 1) // PAGE_SIZE) and
                    meta.get("has_next") is (page < pages) and
                    meta.get("has_prev") is (page > 1) and
                    len(rows) == min(PAGE_SIZE, count - len(seen)))
            for row in rows:
                require(isinstance(row, dict))
                key = identifier(row.get("id"))
                require(key not in seen)
                seen.add(key)
                yield row
            if page == pages:
                require(len(seen) == total)
                return
        raise Unverified()

    def packages(self):
        result = {}
        for row in self._all(f"/application/{APP}/package"):
            package = self.contract.package(row)
            require(package.package == row["id"] and number(package.amount) > 0
                    and package.currency in ("IRR", "IRT")
                    and isinstance(package.price_label, str)
                    and 0 < len(package.price_label.strip()) <= 80
                    and number(package.months) <= 12
                    and type(package.available) is bool)
            result[package.package] = package
        return result

    def purchases(self, verified_phone):
        require(re.fullmatch(r"\+?[0-9]{8,15}", verified_phone))
        return list(self._all("/purchase/by_phone_number/" + quote(verified_phone, safe="")))

    def verify(self, listed, offer, nonce):
        pid = identifier(listed.get("id"))
        subscription = offer["kind"] == "subscription"
        endpoint = "subscription" if subscription else "validate"
        detail = self.http.request("GET", f"/purchase/{pid}/{endpoint}")
        for row in (listed, detail):
            self._match(row, pid, offer, nonce,
                        optional_package=subscription and row is detail)
        state = self.contract.status(listed, detail)
        require(state in ("paid", "revoked") or (subscription and state == "nonrenewing"))
        if subscription:
            start, end = [number(self.contract.instant(detail.get(k))) for k in ("start", "end")]
            require(0 < start < end and start == self.contract.instant(listed.get("start"))
                    and end == self.contract.instant(listed.get("end")))
            return state, start, end, False
        consumed = detail.get("consumed")
        require(type(consumed) is bool and listed.get("consumed") is consumed)
        return state, None, None, consumed

    def _match(self, row, pid, offer, nonce, optional_package=False):
        require(isinstance(row, dict) and row.get("id") == pid
                and row.get("developer_payload") == nonce)
        target = row.get("target")
        require(isinstance(target, dict) and isinstance(target.get("application"), dict)
                and target["application"].get("id") == APP and "price" in target)
        if not optional_package or "package" in target:
            require(isinstance(target.get("package"), dict) and
                    target["package"].get("id") == offer["package"])
        amount, currency = self.contract.price(target)
        require(number(amount) == offer["amount"] and currency == offer["currency"])

    def consume(self, pid, offer, nonce):
        result = self.http.request("POST", f"/purchase/{identifier(pid)}/consume")
        self._match(result, pid, offer, nonce)
        require(result.get("consumed") is True)
