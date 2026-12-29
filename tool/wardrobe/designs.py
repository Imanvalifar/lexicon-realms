"""Coordinated looks. Names follow the order tool, outfit, hat, treasure, back."""

from dataclasses import dataclass


@dataclass(frozen=True)
class Design:
    key: str
    setting: str
    level: int
    palette: str
    english: str
    persian: str
    wings: bool = False

    @property
    def colors(self):
        return ["#" + color for color in self.palette.split()]

    def labels(self, fa):
        labels = (self.persian if fa else self.english).split("|")
        assert len(labels) == 6, self.key
        return labels


ADULT = [
    Design(
        "hart",
        "wildpaw_isle",
        0,
        "258750 d68135 b5eb53",
        "Keeper of the Glen|Briar Lance|Oakleaf Mail|Stag Antlers|Heartwood Guard|Fern Mantle",
        "نگهبان بیشه|نیزهٔ خار|زره برگ بلوط|شاخ گوزن|سپر چوبی|شنل سرخس",
    ),
    Design(
        "garnet",
        "feast_harbor",
        2,
        "b63453 e98e28 f94366",
        "Banquet Marshal|Garnet Rapier|Feast Doublet|Pomegranate Wreath|Gilded Platter|Silk Banners",
        "سالار ضیافت|شمشیر یاقوت|نیم‌تنهٔ ضیافت|تاج انار|سینی زرین|درفش‌های ابریشمی",
    ),
    Design(
        "orchid",
        "emerald_wilds",
        1,
        "167874 ba4fcb d6fa61",
        "Orchid Alchemist|Bloom Scepter|Vine Wrap|Orchid Turban|Dew Flask|Jewel Beetle Wings",
        "کیمیاگر ارکیده|عصای شکوفه|ردای پیچک|دستار ارکیده|شیشهٔ شبنم|بال‌های سوسک جواهری",
        True,
    ),
    Design(
        "triton",
        "prism_reef",
        3,
        "246fbb 16c2ae ff8974",
        "Reef Sovereign|Tidal Trident|Pearl Scale Coat|Coral Diadem|Opal Shell|Manta Fins",
        "فرمانروای آبسنگ|نیزهٔ سه‌شاخ|زره مروارید|تاج مرجانی|صدف اوپال|باله‌های سفره‌ماهی",
        True,
    ),
    Design(
        "maple",
        "hearthstone_village",
        1,
        "903340 393156 ffaf3c",
        "Lantern Watch|Beacon Glaive|Maple Haori|Festival Fox Mask|Autumn Fan|Crane Feathers",
        "پاسبان فانوس|تیغهٔ فانوس|ردای افرا|نقاب روباه|بادبزن پاییزی|پرهای درنا",
        True,
    ),
]

KID = [
    Design(
        "daisy",
        "wildpaw_isle",
        0,
        "2ca585 f3ae39 fd8274",
        "Daisy Gardener|Sprout Spade|Garden Dungarees|Straw Bonnet|Watering Can|Clover Wings",
        "باغبان مینا|بیلچهٔ جوانه|سرهمی باغبانی|کلاه حصیری|آبپاش|بال‌های شبدر",
        True,
    ),
    Design(
        "sundae",
        "feast_harbor",
        1,
        "e9628a 70c3db ffa834",
        "Sundae Chef|Ribbon Whisk|Icing Apron|Meringue Toque|Cherry Cupcake|Wafer Hearts",
        "آشپز بستنی|همزن روبانی|پیش‌بند خامه‌ای|کلاه مرنگ|کیک گیلاسی|قلب‌های ویفری",
        True,
    ),
    Design(
        "puddle",
        "emerald_wilds",
        0,
        "f8b033 269ace 83d663",
        "Puddle Jumper|Breezy Pinwheel|Rain Slicker|Froggy Hat|Bath Duck|Rainbow Arch",
        "بازی زیر باران|فرفرهٔ بادی|بارانی|کلاه قورباغه‌ای|اردک حمام|کمان رنگین",
    ),
    Design(
        "diver",
        "prism_reef",
        2,
        "328bd7 28c1bc ff8d6d",
        "Bubble Diver|Bubble Wand|Dive Suit|Splash Goggles|Goldfish Bowl|Flying Fins",
        "غواص حباب‌ها|حباب‌ساز|لباس غواصی|عینک شنا|تنگ ماهی|باله‌های پرنده",
        True,
    ),
    Design(
        "nest",
        "hearthstone_village",
        1,
        "d2724c 5389bc ffd156",
        "Little Homesteader|Patchwork Kite|Gingham Pinafore|Chimney Cap|Birdhouse|Quilt Cape",
        "خانه‌دار کوچک|بادبادک چهل‌تکه|پیراهن چهارخانه|کلاه دودکشی|لانهٔ پرنده|شنل لحافی",
    ),
]
