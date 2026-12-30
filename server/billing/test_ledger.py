"""Synthetic *normalized* semantics, not assertions about real SibApp status."""
import copy
import tempfile
import unittest
from dataclasses import replace
from unittest.mock import patch
from urllib.parse import parse_qs, urlsplit

from .catalog import Catalog, Product
from .ledger import Ledger, Principal
from .sibapp import APP, PAGE_SIZE, Package, SibApp, Transport, Unverified, require


class Fixtures:
    def __init__(self):
        self.items = {}
        self.details = {}
        self.packages = []
        self.posts = 0
        self.timeout = False

    def request(self, method, uri):
        path = urlsplit(uri).path
        if "/by_phone_number/" in path or path.endswith("/package"):
            rows = list(self.items.values()) if "/by_phone_number/" in path else self.packages
            page = int(parse_qs(urlsplit(uri).query)["page"][0])
            pages = max(1, (len(rows) + PAGE_SIZE - 1) // PAGE_SIZE)
            return {"list": rows[(page-1)*PAGE_SIZE:page*PAGE_SIZE],
                    "meta": {"page": page, "pages": pages, "per_page": PAGE_SIZE,
                             "has_prev": page > 1, "has_next": page < pages,
                             "total": len(rows)}}
        pid = path.split("/")[2]
        if method == "POST":
            assert path == f"/purchase/{pid}/consume"
            self.posts += 1
            self.items[pid]["consumed"] = self.details[pid]["consumed"] = True
            if self.timeout:
                raise TimeoutError()
        return self.details[pid]

    def package(self, row):
        return Package(row["id"], row["amount"], "IRR", "Fixture", row["months"], True)

    def price(self, target):
        return target["price"], "IRR"

    def instant(self, value):
        return value

    def status(self, listed, detail):
        require(listed.get("fixture") == detail.get("fixture"))
        return listed.get("fixture")


class BillingTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = temp.name + "/db"
        self.http = Fixtures()
        self.provider = SibApp(self.http, self.http)
        self.user = Principal("buyer", "device1", "0000000000")
        self.products = [
            Product("pass", "lifetime", "lifetime", "Pass", "دائمی", "IRR", True),
            Product("pack", "coins", "consumable", "Pack", "سکه", "IRR", True, coins=7),
        ]
        for months in range(1, 13):
            self.products.append(Product(f"tier_{months}", f"p{months}", "subscription",
                                         "Test", "آزمایشی", "IRR", True))
        self.http.packages = [{"id": p.package, "amount": 100 + i, "months": max(0, i-1)}
                              for i, p in enumerate(self.products)]
        self.open()

    def open(self, version=1, products=None):
        self.ledger = Ledger(self.path, self.provider,
                             Catalog(version, tuple(products or self.products)), lambda: 10)
        self.addCleanup(self.ledger.db.close)

    def pay(self, index, pid="receipt"):
        offer = self.ledger.offers()[index]
        order = self.ledger.checkout(self.user, offer["sku"], offer["quote"])
        row = {"id": pid, "fixture": "paid", "developer_payload": order["nonce"],
               "target": {"application": {"id": APP}, "package": {"id": offer["package"]},
                          "price": offer["amount"]}}
        if offer["months"]:
            row.update(start=1, end=20)
        else:
            row.update(consumed=False)
        self.http.items[pid] = row
        self.http.details[pid] = copy.deepcopy(row)
        if offer["months"]:
            del self.http.details[pid]["target"]["package"]
        return row

    def grants(self, user=None):
        return self.ledger.reconcile(user or self.user)["grants"]

    def test_dynamic_catalog(self):
        offers = self.ledger.offers()
        self.assertEqual(list(range(1, 13)), [o["months"] for o in offers[2:]])
        self.http.packages[1]["amount"] += 1
        with self.assertRaises(Unverified):
            self.ledger.checkout(self.user, "pack", offers[1]["quote"])
        with self.assertRaises(Unverified):
            self.ledger.checkout(self.user, "invented", offers[0]["quote"])
        for invalid in [dict(currency="XYZ"), dict(sku="coin_pack_500"),
                        dict(coins=-1), dict(coins=0)]:
            with self.assertRaises(Unverified):
                replace(self.products[1], **invalid)
        self.http.packages[-1]["months"] = 13
        with self.assertRaises(Unverified):
            self.ledger.offers()

    def test_snapshot_survives_retirement_and_restore_on_new_device(self):
        self.pay(0)
        self.open(2, self.products[1:])
        self.assertNotIn("pass", {o["sku"] for o in self.ledger.offers()})
        self.assertEqual("pass", self.grants(replace(self.user, wallet="new"))[0]["offer"]["sku"])
        self.assertFalse(self.grants(replace(self.user, subject="other")))
        with self.assertRaises(Unverified):
            self.open(2, self.products)

    def test_subscriptions_overlap_renew_nonrenew_and_revoke(self):
        first = self.pay(2, "one")
        self.pay(13, "two")
        self.assertEqual(len(self.grants()), 2)
        for record in (first, self.http.details["one"]):
            record.update(end=40, fixture="nonrenewing")
        self.assertEqual({20, 40}, {g["end"] for g in self.grants()})
        for record in (first, self.http.details["one"]):
            record["fixture"] = "revoked"
        self.assertEqual(["two"], [g["id"] for g in self.grants()])
        for record in (first, self.http.details["one"]):
            record["fixture"] = "paid"
        with self.assertRaises(Unverified):
            self.grants()

    def test_wrong_package_price_nonce_application_status_id_and_consumed(self):
        self.pay(1)
        valid = self.http.details["receipt"]
        for key, value in [("fixture", None), ("id", "other"), ("developer_payload", "other"),
                           ("price", 500), ("price", True), ("consumed", True),
                           ("package", {"id": "p1"}), ("application", {"id": "wrong"})]:
            detail = self.http.details["receipt"] = copy.deepcopy(valid)
            (detail if key in detail else detail["target"])[key] = value
            with self.assertRaises(Unverified, msg=key):
                self.grants()
        self.assertEqual(0, self.http.posts)

    def test_duplicate_nonce_and_reordered_pagination(self):
        for i in range(PAGE_SIZE):
            self.http.items[str(i)] = {"id": str(i)}
        row = self.pay(1)
        self.assertEqual(1, len(self.grants()))
        self.http.items = dict(reversed(self.http.items.items()))
        self.assertEqual(1, len(self.grants()))
        self.http.items["alias"] = {**row, "id": "alias"}
        with self.assertRaises(Unverified):
            self.grants()

    def test_delivery_is_wallet_bound_and_recovers_lost_consume_response(self):
        self.pay(1)
        other = replace(self.user, wallet="other")
        self.assertFalse(self.grants(other))
        with self.assertRaises(Unverified):
            self.ledger.acknowledge(other, "receipt")
        self.assertEqual(1, len(self.grants()))
        self.assertEqual(0, self.http.posts)
        self.http.timeout = True
        with self.assertRaises(TimeoutError):
            self.ledger.acknowledge(self.user, "receipt")
        self.open()
        self.ledger.acknowledge(self.user, "receipt")
        self.assertEqual(1, self.http.posts)
        self.assertFalse(self.grants())

    def test_http_and_pagination_fail_closed(self):
        with patch("server.billing.sibapp.HTTPSConnection") as conn:
            response = conn.return_value.getresponse.return_value
            response.headers.get_content_type.return_value = "application/json"
            for status, body in [(302, b"{}"), (500, b"{}"), (200, b'{"a":1,"a":2}'),
                                 (200, b"[]"), (200, b"not-json")]:
                response.status = status
                response.read.return_value = body
                with self.assertRaises(Unverified):
                    Transport("fixture").request("GET", "/purchase/r/validate")
        with patch.object(self.http, "request", return_value={"list": [], "meta": {}}):
            with self.assertRaises(Unverified):
                self.grants()
