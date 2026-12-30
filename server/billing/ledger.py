"""Private service methods. HTTP authentication and OTP delivery belong to the host."""
import json
import secrets
import sqlite3
import time
from dataclasses import asdict, dataclass, field

from .catalog import Catalog
from .sibapp import SibApp, identifier, require


@dataclass(frozen=True)
class Principal:
    # Construct exclusively from the verified, consented backend session.
    subject: str
    wallet: str
    phone: str = field(repr=False)

    def __post_init__(self):
        identifier(self.subject)
        identifier(self.wallet)


class Ledger:
    """One SQLite connection per worker. Provider I/O is outside write locks."""

    def __init__(self, path, provider: SibApp, catalog: Catalog, clock=time.time):
        self.provider, self.catalog, self.clock = provider, catalog, clock
        self.db = sqlite3.connect(path)
        self.db.row_factory = sqlite3.Row
        self.db.executescript("""
            PRAGMA synchronous=FULL;
            CREATE TABLE IF NOT EXISTS catalogs(
                version INTEGER PRIMARY KEY, config TEXT NOT NULL);
            CREATE TABLE IF NOT EXISTS accounts(
                subject TEXT PRIMARY KEY, revision INTEGER NOT NULL);
            CREATE TABLE IF NOT EXISTS orders(
                nonce TEXT PRIMARY KEY, subject TEXT NOT NULL, wallet TEXT NOT NULL,
                offer TEXT NOT NULL, pid TEXT UNIQUE, state TEXT, start INTEGER,
                end INTEGER, acknowledged INTEGER DEFAULT 0, consumed INTEGER DEFAULT 0,
                lease_until INTEGER DEFAULT 0);
            CREATE INDEX IF NOT EXISTS owned ON orders(subject);
        """)
        with self.db:
            config = json.dumps(asdict(catalog), sort_keys=True)
            self.db.execute("INSERT OR IGNORE INTO catalogs VALUES (?,?)",
                            (catalog.version, config))
            self._current(config)

    def _current(self, config=None):
        row = self.db.execute("SELECT * FROM catalogs ORDER BY version DESC LIMIT 1").fetchone()
        require(row["version"] == self.catalog.version)
        if config is not None:
            require(config == row["config"])

    def offers(self):
        self._current()
        return self.catalog.offers(self.provider.packages())

    def checkout(self, user: Principal, sku, quote):
        # Re-fetch pricing, stock and term; never accept an amount from the app.
        offer = next((o for o in self.offers() if o["sku"] == sku), None)
        require(offer and offer["quote"] == quote)
        nonce = secrets.token_urlsafe(32)
        with self.db:
            self.db.execute("BEGIN IMMEDIATE")
            self._current()
            self.db.execute("INSERT OR IGNORE INTO accounts VALUES (?,0)", (user.subject,))
            if offer["kind"] != "consumable":
                for row in self._orders(user.subject):
                    other = json.loads(row["offer"])
                    if row["state"] in ("paid", "nonrenewing"):
                        require(other["kind"] != "lifetime")
                        require(other["sku"] != sku or row["end"] <= self.clock())
            self.db.execute("INSERT INTO orders(nonce,subject,wallet,offer) VALUES (?,?,?,?)",
                            (nonce, user.subject, user.wallet, json.dumps(offer)))
        return {"subject": user.subject, "package": offer["package"], "nonce": nonce,
                "sku": sku, "quote": quote}

    def _orders(self, subject):
        return list(self.db.execute("SELECT * FROM orders WHERE subject=?", (subject,)))

    def reconcile(self, user: Principal):
        # A callback only wakes reconciliation. All IDs come from this user's
        # complete verified phone history, including on cold start and restore.
        with self.db:
            self.db.execute("INSERT OR IGNORE INTO accounts VALUES (?,0)", (user.subject,))
            revision = self.db.execute("SELECT revision FROM accounts WHERE subject=?",
                                       (user.subject,)).fetchone()[0]
            orders = {o["nonce"]: o for o in self._orders(user.subject)}
        verified = {}
        for row in self.provider.purchases(user.phone):
            nonce = row.get("developer_payload")
            if not isinstance(nonce, str) or nonce not in orders:
                continue
            order = orders[nonce]
            pid = identifier(row.get("id"))
            require(nonce not in verified and order["pid"] in (None, pid))
            offer = json.loads(order["offer"])
            status, start, end, consumed = self.provider.verify(row, offer, nonce)
            require(not consumed or order["acknowledged"])
            require(not order["consumed"] or consumed)
            require(order["state"] != "revoked" or status == "revoked")
            if end and order["end"] and status != "revoked":
                require(end >= order["end"])
            verified[nonce] = (pid, status, start, end, consumed)
        # Disappearance is not evidence of refund or of successful payment.
        require(all(o["nonce"] in verified or not o["pid"] or o["consumed"]
                    or o["state"] == "revoked" for o in orders.values()))
        with self.db:
            changed = self.db.execute("""
                UPDATE accounts SET revision=revision+1 WHERE subject=? AND revision=?
            """, (user.subject, revision))
            require(changed.rowcount == 1)
            for nonce, fields in verified.items():
                self.db.execute("""
                    UPDATE orders SET pid=?,state=?,start=?,end=?,consumed=? WHERE nonce=?
                """, (*fields, nonce))
            snapshot = self._snapshot(user, revision + 1)
        return snapshot

    def _snapshot(self, user, revision):
        grants, settled = [], []
        for order in self._orders(user.subject):
            if not order["pid"]:
                continue
            offer = json.loads(order["offer"])
            if user.wallet == order["wallet"]:
                settled.append(order["nonce"])
            if order["state"] == "revoked":
                continue
            if offer["kind"] == "consumable":
                # Never reissue a spent pack on another device or save.
                if user.wallet != order["wallet"] or order["consumed"]:
                    continue
            grants.append({"offer": offer, "id": order["pid"],
                           "nonce": order["nonce"], "state": order["state"],
                           "start": order["start"], "end": order["end"]})
        return {"subject": user.subject, "revision": revision, "asOf": int(self.clock()),
                "settled": settled, "grants": grants}

    def acknowledge(self, user: Principal, pid):
        # Durable outbox. A retry rechecks ownership AND consumed state before
        # a new POST, including after a lost provider response.
        snapshot = self.reconcile(user)
        with self.db:
            self.db.execute("BEGIN IMMEDIATE")
            row = self.db.execute("""
                SELECT * FROM orders WHERE subject=? AND wallet=? AND pid=?
            """, (user.subject, user.wallet, identifier(pid))).fetchone()
            require(row and row["state"] == "paid")
            offer = json.loads(row["offer"])
            require(offer["kind"] == "consumable")
            if row["consumed"]:
                return
            require(row["lease_until"] <= self.clock())
            self._advance(user, snapshot["revision"])
            self.db.execute("UPDATE orders SET acknowledged=1,lease_until=? WHERE pid=?",
                            (int(self.clock()) + 60, pid))
        self.provider.consume(pid, offer, row["nonce"])
        with self.db:
            self.db.execute("UPDATE accounts SET revision=revision+1 WHERE subject=?",
                            (user.subject,))
            self.db.execute("UPDATE orders SET consumed=1 WHERE pid=?", (pid,))

    def _advance(self, user, revision):
        result = self.db.execute("""
            UPDATE accounts SET revision=revision+1 WHERE subject=? AND revision=?
        """, (user.subject, revision))
        require(result.rowcount == 1)
