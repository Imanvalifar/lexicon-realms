"""Private, versioned configuration. Never load product mappings from a client."""
import hashlib
import json
from dataclasses import asdict, dataclass

from .sibapp import identifier, number, require

LEGACY = {
    "premium_lifetime": ("lifetime", 0, 0),
    "gem_pack_50": ("consumable", 0, 50),
    "coin_pack_500": ("consumable", 500, 0),
}


@dataclass(frozen=True)
class Product:
    sku: str
    package: str
    kind: str
    title_en: str
    title_fa: str
    currency: str
    enabled: bool = False
    coins: int = 0
    gems: int = 0

    def __post_init__(self):
        identifier(self.sku)
        identifier(self.package)
        require(type(self.enabled) is bool and self.currency in ("IRR", "IRT"))
        for title in (self.title_en, self.title_fa):
            require(isinstance(title, str) and 0 < len(title.strip()) <= 100
                    and title.replace("\u200c", "").isprintable())
        require(self.kind in ("consumable", "lifetime", "subscription"))
        require((number(self.coins) + number(self.gems) > 0) == (self.kind == "consumable"))
        if self.sku in LEGACY:
            require(LEGACY[self.sku] == (self.kind, self.coins, self.gems))


@dataclass(frozen=True)
class Catalog:
    version: int
    products: tuple[Product, ...]

    def __post_init__(self):
        require(number(self.version) > 0)
        require(len({p.sku for p in self.products}) == len(self.products))
        require(len({p.package for p in self.products}) == len(self.products))

    def offers(self, packages):
        offers = []
        for product in self.products:
            package = packages.get(product.package)
            if not product.enabled or not package or not package.available:
                continue
            require(product.currency == package.currency and
                    (product.kind == "subscription") == (package.months > 0))
            offer = {**asdict(product), "amount": package.amount,
                     "price": package.price_label, "months": package.months,
                     "version": self.version}
            del offer["enabled"]
            offer["quote"] = hashlib.sha256(
                json.dumps(offer, sort_keys=True).encode()).hexdigest()
            offers.append(offer)
        return offers
