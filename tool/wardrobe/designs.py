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

ADULT.extend(
    [
        Design(
            "brocade",
            "tailors_cove",
            1,
            "2755a1 c03889 5cf4bd",
            "Peacock Tailor|Golden Needle|Brocade Frock|Plumed Cap|Silk Spool|Peacock Train",
            "خیاط طاووس|سوزن طلایی|قبای زربفت|کلاه پردار|قرقرهٔ ابریشم|دنبالهٔ طاووس",
            True,
        ),
        Design(
            "copper",
            "cobble_cottage_isle",
            0,
            "46727a c3723a ffcc62",
            "Coppersmith|Kettle Mallet|Copper Apron|Furnace Goggles|Coal Scuttle|Chimney Pack",
            "مسگر|چکش کتری|پیش‌بند مسگری|عینک کوره|سطل زغال|کولهٔ دودکش",
        ),
        Design(
            "skipper",
            "wayfarers_archipelago",
            1,
            "254b83 b53241 43dcd2",
            "Channel Captain|Wave Cutlass|Captain’s Coat|Three-corner Hat|Sea Compass|Twin Sails",
            "ناخدای تنگه|شمشیر موج|کت ناخدا|کلاه سه‌گوش|قطب‌نمای دریایی|بادبان دوقلو",
        ),
        Design(
            "dial",
            "clockwork_quay",
            3,
            "77463a d89335 61e0ee",
            "Hour Keeper|Key of Hours|Clockwork Suit|Brass Top Hat|Pocket Watch|Pendulum Wings",
            "نگهبان زمان|کلید ساعت|لباس چرخ‌دنده‌ای|کلاه سیلندری|ساعت جیبی|بال‌های آونگی",
            True,
        ),
        Design(
            "sage",
            "apothecary_atoll",
            0,
            "447d4a e5bf89 b685db",
            "Wild Herb Doctor|Viper Staff|Sage Smock|Lavender Hood|Herb Satchel|Foxglove Sprigs",
            "پزشک گیاهان|عصای افعی|ردای مریم‌گلی|سرپوش اسطوخودوس|کیف گیاهان|شاخه‌های گل انگشتانه",
        ),
        Design(
            "riveter",
            "artisans_dockyard",
            2,
            "255985 df5b2e 94e3ec",
            "Dock Engineer|Rivet Wrench|Shipyard Harness|Copper Hard Hat|Iron Tool Case|Twin Cranes",
            "مهندس اسکله|آچار پرچ|کمربند کشتی‌سازی|کلاه ایمنی مسی|جعبه‌ابزار آهنی|جرثقیل‌های دوقلو",
        ),
        Design(
            "quill",
            "scholars_spire",
            1,
            "593e98 369fb2 ffdb7e",
            "Royal Scribe|Swan Quill|Academy Gown|Scholar’s Cap|Inkbound Codex|Parchment Cape",
            "کاتب دربار|پر قو|ردای دانشکده|کلاه دانشور|نسخهٔ خطی|شنل کاغذی",
        ),
        Design(
            "balance",
            "merchant_guild_isle",
            2,
            "245498 c3354e ffc360",
            "Lapis Merchant|Guild Scales|Lapis Kaftan|Bazaar Headdress|Guild Seal|Floating Ingots",
            "بازرگان لاجورد|ترازوی صنف|قبای لاجوردی|سربند بازار|مهر صنف|شمش‌های شناور",
        ),
        Design(
            "harp",
            "parley_point",
            1,
            "723084 f06b6b faec75",
            "Song Envoy|Chorus Chimes|Troubadour Vest|Velvet Beret|Rose Lyre|Staff Ribbons",
            "سفیر ترانه|زنگ‌های هم‌آوا|جلیقهٔ نوازنده|کلاه مخملی|چنگ گل سرخ|روبان‌های نغمه",
            True,
        ),
        Design(
            "falcon",
            "summit_of_trials",
            2,
            "395988 e16d30 e8f4ff",
            "Summit Falcon|Climbing Axe|Guide Jacket|Falcon Helm|Rescue Rope|Ridge Glider",
            "شاهین قله|کلنگ کوهستان|کاپشن راهنما|خود شاهین|طناب نجات|بال کوهستان",
            True,
        ),
    ]
)

KID.extend(
    [
        Design(
            "cotton",
            "tailors_cove",
            1,
            "c6609b 8d79ce ffcf4f",
            "Woolly Stitcher|Yarn Ball|Patch Pocket Vest|Thimble Cap|Button Cushion|Button Butterfly",
            "بافندهٔ کوچولو|کلاف کاموا|جلیقهٔ وصله‌دوزی|کلاه انگشتانه|بالش دکمه‌ای|پروانهٔ دکمه‌ای",
            True,
        ),
        Design(
            "teapot",
            "cobble_cottage_isle",
            0,
            "428ec1 e19eb7 ffd66f",
            "Tea Party|Sugar Spoon|Porcelain Dress|Kettle Hat|Rose Teacup|Biscuit Wreath",
            "مهمانی چای|قاشق شکر|پیراهن چینی|کلاه قوری|فنجان گل سرخ|حلقهٔ بیسکویت",
        ),
        Design(
            "post",
            "wayfarers_archipelago",
            2,
            "448aca ea6451 ffd469",
            "Sky Post|Letter Plane|Postie Jacket|Pilot Cap|Love Letter|Parcel Wings",
            "پست هوایی|هواپیمای نامه|کت پستچی|کلاه خلبانی|نامهٔ محبت|بال‌های بستهٔ پستی",
            True,
        ),
        Design(
            "sandcastle",
            "clockwork_quay",
            0,
            "359ebc e89946 e95945",
            "Beach Builder|Crabby Friend|Seashell Romper|Sand Fort Hat|Star Bucket|Foamy Waves",
            "قلعه‌ساز ساحل|خرچنگ دوست‌داشتنی|سرهمی صدفی|کلاه قلعهٔ شنی|سطل ستاره‌ای|موج‌های کف‌آلود",
        ),
        Design(
            "lime",
            "apothecary_atoll",
            1,
            "31ab76 fbc347 ff7868",
            "Mint Lemonade|Lime Ice Pop|Citrus Shirt|Lemon Slice Hat|Mint Cooler|Spearmint Leaves",
            "شربت نعناع|بستنی یخی لیمو|پیراهن مرکبات|کلاه لیمویی|نوشیدنی نعناع|برگ‌های نعناع",
            True,
        ),
        Design(
            "tug",
            "artisans_dockyard",
            1,
            "dc5141 277ba8 ffe597",
            "Toy Shipwright|Little Tugboat|Deck Bib|Boat Cap|Repair Kit|Anchor Flags",
            "قایق‌ساز کوچولو|یدک‌کش کوچک|پیش‌بند عرشه|کلاه قایقی|کیف تعمیر|پرچم‌های لنگر",
        ),
        Design(
            "fable",
            "scholars_spire",
            2,
            "7259be 43b9ab f8a544",
            "Fable Friend|Dragon Puppet|Storytime Robe|Paper Crown|Tiny Tales|Book Wings",
            "یار قصه|عروسک اژدها|ردای قصه‌خوانی|تاج کاغذی|قصه‌های کوچک|بال‌های کتابی",
            True,
        ),
        Design(
            "piggy",
            "merchant_guild_isle",
            1,
            "df7494 66b99a ffcd43",
            "Penny Saver|Lucky Coin|Pocket Jacket|Piglet Cap|Piggy Bank|Purse Bows",
            "پس‌انداز کوچولو|سکهٔ شانس|کت جیب‌دار|کلاه خوکچه|قلک خوکی|پاپیون‌های کیف پول",
        ),
        Design(
            "chime",
            "parley_point",
            2,
            "de475e 486fc1 ffce56",
            "Parade Leader|Party Horn|Band Uniform|Marching Hat|Tambourine|Musical Streamers",
            "رهبر رژه|شیپور جشن|لباس گروه موسیقی|کلاه رژه|دایره‌زنگی|روبان‌های موسیقی",
        ),
        Design(
            "peak",
            "summit_of_trials",
            2,
            "f38442 2c9fc5 bdfaef",
            "Little Skier|Snow Poles|Ski Parka|Pompom Goggles|Warm Mug|Crossed Skis",
            "اسکی‌باز کوچک|باتوم اسکی|کاپشن اسکی|عینک منگوله‌دار|لیوان گرم|چوب‌های اسکی",
        ),
    ]
)

ADULT.extend(
    [
        Design(
            "leonine",
            "crown_of_honor",
            3,
            "9c2447 ecb95e 63fff0",
            "Lion Regent|Sunlit Scepter|Coronation Robe|Regent’s Crown|Lion Rampart|Ermine Train",
            "فرمانروای شیران|عصای آفتاب|ردای تاج‌گذاری|تاج فرمانروا|سپر شیر|شنل قاقم",
        ),
        Design(
            "cipher",
            "isle_of_riddles",
            1,
            "246765 dbb160 d7fa76",
            "Warden of Keys|Labyrinth Key|Gatekeeper’s Coat|Gatehouse Helm|Puzzle Lock|Hidden Stair",
            "کلیددار هزارتو|کلید هزارتو|قبای دروازه‌بان|خود قلعه|قفل معمایی|پلکان پنهان",
        ),
        Design(
            "umbra",
            "astral_observatory",
            3,
            "423394 5bd0dc ffc451",
            "Eclipse Seer|Solstice Staff|Midnight Vestments|Moon Tiara|Pocket Orrery|Planetary Rings",
            "پیشگوی کسوف|عصای انقلاب تابستانی|ردای نیمه‌شب|نیم‌تاج ماه|افلاک‌نمای جیبی|حلقه‌های سیاره‌ای",
        ),
        Design(
            "narwhal",
            "frostbound_fjord",
            2,
            "305587 55c4c0 9ffff3",
            "Aurora Voyager|Glacier Pick|Fjord Parka|Tusked Hood|Narwhal Shield|Northern Lights",
            "مسافر شفق|کلنگ یخچال|پالتوی آبدره|کلاه عاج‌دار|سپر تک‌شاخ دریایی|شفق قطبی",
        ),
        Design(
            "khepri",
            "hourglass_sands",
            2,
            "12738d f7ac39 e55347",
            "Dune Sentinel|Sun Crook|Turquoise Scales|Sun Disk|Scarab Guard|Falcon Pinions",
            "نگهبان تپه‌های شنی|عصای خورشید|زره فیروزه‌ای|قرص خورشید|سپر سوسک زرین|شاهپرهای شاهین",
            True,
        ),
    ]
)

KID.extend(
    [
        Design(
            "ribbon",
            "crown_of_honor",
            2,
            "c34968 723bb1 ffce58",
            "Little Champion|Winner’s Cup|Rosette Jacket|Victory Wreath|First Medal|Prize Ribbons",
            "قهرمان کوچک|جام پیروزی|کت گل‌نشان|تاج پیروزی|مدال اول|روبان‌های جایزه",
        ),
        Design(
            "tinker",
            "isle_of_riddles",
            0,
            "3994bf fa6f5b ffe15c",
            "Puzzle Pal|Magic Cube|Jigsaw Jumper|Puzzle Cap|Shape Sorter|Tangram Wings",
            "دوست معماها|مکعب جادویی|بلوز پازلی|کلاه پازلی|جعبهٔ شکل‌ها|بال‌های تنگرام",
            True,
        ),
        Design(
            "slumber",
            "astral_observatory",
            1,
            "7861c7 71cddf ffcb54",
            "Moonbeam Nap|Star Plush|Striped Pajamas|Nightcap|Little Moon|Bedtime Blanket",
            "چرت مهتابی|عروسک ستاره|لباس خواب راه‌راه|کلاه خواب|ماه کوچولو|پتوی شب",
        ),
        Design(
            "waddle",
            "frostbound_fjord",
            2,
            "3a578a ff9d48 68dfe6",
            "Penguin Club|Snow Globe|Penguin Suit|Chick Hood|Fish Pillow|Ice Fans",
            "باشگاه پنگوئن‌ها|گوی برفی|لباس پنگوئن|کلاه جوجه پنگوئن|بالش ماهی|بادبزن‌های یخی",
            True,
        ),
        Design(
            "taffy",
            "hourglass_sands",
            1,
            "de7840 68c6ba f55581",
            "Caramel Swirl|Candy Pop|Toffee Apron|Pudding Hat|Wrapped Sweet|Wafer Bows",
            "پیچک کاراملی|آبنبات چوبی|پیش‌بند تافی|کلاه پودینگ|شکلات کاغذی|پاپیون‌های ویفری",
        ),
    ]
)

ADULT.extend(
    [
        Design(
            "caldera",
            "wyrmfire_forge",
            3,
            "5f2c64 e84a39 fdc34b",
            "Phoenix Sentinel|Magma Glaive|Tempered Mail|Firebird Crest|Crucible Shield|Ember Pinions",
            "نگهبان ققنوس|نیزهٔ گدازه|زره آبدیده|تاج پرندهٔ آتشین|سپر بوتهٔ ذوب|شاه‌پرهای اخگر",
            True,
        ),
        Design(
            "folio",
            "celestial_archive",
            2,
            "196667 a53b4e f29f40",
            "Keeper of Ink|Cloud Brush|Script Robe|Paper Crane Cap|Jade Inkwell|Scroll Case",
            "نگهبان مرکب|قلم‌موی ابر|ردای خوشنویس|کلاه درنای کاغذی|دوات یشمی|جای طومار",
        ),
        Design(
            "volt",
            "stormglass_reach",
            3,
            "25345c 337dae 64eff3",
            "Storm Surveyor|Arc Rod|Squall Plate|Vane Helm|Pressure Gauge|Storm Kites",
            "دیده‌بان توفان|عصای آذرخش|زره تندباد|کلاه‌خود بادنما|فشارسنج|بادبادک‌های توفان",
            True,
        ),
        Design(
            "encore",
            "lantern_opera",
            2,
            "6c2353 e35b43 ffc15b",
            "First Conductor|Ivory Baton|Overture Coat|Gilded Comb|Festival Fan|Curtain Tails",
            "رهبر ارکستر|چوب رهبری عاجی|کت پیش‌درآمد|شانهٔ زرین|بادبزن جشن|دنباله‌های مخملی",
        ),
        Design(
            "wisteria",
            "terrace",
            1,
            "524386 b35eba ffaecf",
            "Wisteria Warden|Blossom Crook|Petal Robe|Garden Coronet|Wisteria Guard|Cascading Vines",
            "نگهبان پیچ گلیسین|عصای شکوفه|ردای گلبرگ|نیم‌تاج باغ|سپر گلیسین|شاخه‌های آویزان",
        ),
        Design(
            "azure",
            "saffron",
            2,
            "13578d e65d49 38e1da",
            "Mosaic Artisan|Rose Scepter|Tiled Kaftan|Turquoise Turban|Rosewater Ewer|Mosaic Pennants",
            "استاد کاشی‌کار|عصای گل سرخ|قبای کاشی‌نقش|دستار فیروزه‌ای|گلاب‌پاش|درفش‌های کاشی‌نقش",
        ),
        Design(
            "zephyr",
            "skydock",
            3,
            "25568b d8553a 64ebef",
            "Cloud Navigator|Brass Spyglass|Flight Jacket|Aviator Goggles|Wind Chart|Twin Propellers",
            "ناوبر ابرها|دوربین برنجی|کت پرواز|عینک خلبانی|نقشهٔ بادها|ملخ‌های دوقلو",
            True,
        ),
    ]
)
KID.extend(
    [
        Design(
            "toast",
            "wyrmfire_forge",
            1,
            "3aada8 fc8354 fbd563",
            "Little Hatchling|Toasty Marshmallow|Dragon Romper|Tiny Horn Hood|Hatching Egg|Dragonlet Wings",
            "اژدهای کوچولو|مارشمالوی برشته|سرهمی اژدها|کلاه شاخ‌کوچولو|تخم اژدها|بال‌های بچه‌اژدها",
            True,
        ),
        Design(
            "bookmark",
            "celestial_archive",
            0,
            "3879ac ffad43 e96480",
            "Library Helper|Happy Pencil|Notebook Vest|Pencil Cap|Owl Diary|School Satchel",
            "کتابدار کوچک|مداد خندان|جلیقهٔ دفترچه‌ای|کلاه مدادی|دفتر جغد|کیف مدرسه",
        ),
        Design(
            "shower",
            "stormglass_reach",
            1,
            "3194c5 ff8462 6be0ed",
            "Duck Parade|Heart Umbrella|Duck Poncho|Duckling Hat|Flower Boot|Cloud Mobile",
            "رژهٔ اردک‌ها|چتر قلبی|شنل باران اردکی|کلاه جوجه‌اردک|چکمهٔ گل‌دار|آویز ابر",
        ),
        Design(
            "marquee",
            "lantern_opera",
            2,
            "7446b5 f26c56 46d7c6",
            "Puppet Parade|Fox Hand Puppet|Harlequin Suit|Jingle Cap|Music Box|Pocket Theater",
            "جشن عروسک‌ها|عروسک دستی روباه|لباس لوزی‌دوزی|کلاه زنگوله‌دار|جعبهٔ موسیقی|نمایشخانهٔ جیبی",
        ),
        Design(
            "shortbread",
            "buttonberry",
            0,
            "db4662 79be66 ffb147",
            "Berry Baker|Smiling Tart|Berry Apron|Strawberry Bonnet|Harvest Basket|Orchard Wings",
            "شیرینی‌پز توتی|تارت خندان|پیش‌بند توتی|کلاه توت‌فرنگی|سبد میوه|بال‌های باغ",
            True,
        ),
        Design(
            "glowcap",
            "firefly",
            1,
            "af497c 397ba1 ffe77c",
            "Twilight Scout|Firefly Lantern|Woodland Tunic|Mushroom Cap|Little Toadstool|Glow Wings",
            "پیشاهنگ غروب|فانوس کرم شب‌تاب|پیراهن جنگلی|کلاه قارچی|قارچ کوچولو|بال‌های درخشان",
            True,
        ),
        Design(
            "whistle",
            "snowbell",
            2,
            "215786 e44943 7bdee3",
            "Snowbell Express|Toy Locomotive|Railway Jacket|Conductor Cap|Station Watch|Rolling Luggage",
            "قطار برفی|لوکوموتیو اسباب‌بازی|کت راه‌آهن|کلاه رئیس قطار|ساعت ایستگاه|چمدان چرخ‌دار",
        ),
    ]
)

ADULT.extend(
    [
        Design(
            "relic",
            "amber_basin",
            3,
            "107477 c95d32 ffa526",
            "Amber Curator|Fern Lens|Field Coat|Horned Sun Hat|Ammonite Guard|Survey Pack",
            "موزه‌دار کهربا|ذره‌بین سرخس|کت کاوش|کلاه آفتابی شاخ‌دار|سپر آمونیت|کولهٔ کاوش",
        ),
        Design(
            "sencha",
            "jade_highlands",
            3,
            "146454 ef7b73 b0e970",
            "Tea Envoy|Spring Blossom Staff|Jade Robe|Bamboo Hat|Jasmine Teapot|Camellia Parasol",
            "سفیر چای|عصای شکوفهٔ بهار|ردای یشمی|کلاه بامبو|قوری یاس|چتر کاملیا",
        ),
    ]
)
KID.extend(
    [
        Design(
            "hatch",
            "amber_basin",
            2,
            "16b5a1 ec6987 ffe069",
            "Dino Daycare|Dinosaur Puppet|Striped Romper|Baby Bronto Hat|Speckled Egg|Plush Spines",
            "پرستار دایناسورها|عروسک دایناسور|سرهمی راه‌راه|کلاه بچه‌دایناسور|تخم خال‌دار|تیغه‌های مخملی",
        ),
        Design(
            "macaron",
            "jade_highlands",
            2,
            "9566c0 f68093 78ded0",
            "Picnic Host|Macaron Stack|Icing Apron|Sugar Bonnet|Smiling Teacup|Picnic Treats",
            "میزبان پیک‌نیک|برج ماکارون|پیش‌بند خامه‌ای|کلاه شکری|فنجان خندان|خوراکی‌های پیک‌نیک",
        ),
    ]
)

ADULT.extend(
    [
        Design(
            "lullaby",
            "moonfen_crossing",
            3,
            "303b87 138a92 76fbd0",
            "Moon Ferrykeeper|Crescent Oar|Ripple Robes|Heron Diadem|River Lyre|Mist Veil",
            "قایقران ماه|پاروی هلالی|ردای موج|تاج حواصیل|چنگ رودخانه|تور مه",
        ),
        Design(
            "kestrel",
            "kitewind_bluffs",
            3,
            "be3033 1f5683 ffbc39",
            "Kite Marshal|Falcon Standard|Harvest Jacket|Wind Rider Cap|Brass Reel|Scarlet Pinions",
            "سالار بادبادک‌ها|درفش شاهین|کت برداشت|کلاه بادسوار|قرقرهٔ برنجی|بال‌های سرخ",
            True,
        ),
    ]
)
KID.extend(
    [
        Design(
            "lotus",
            "moonfen_crossing",
            2,
            "2eaf81 ef76aa ffdc46",
            "Pond Player|Lily Banjo|Lotus Smock|Frog Cap|Rubber Duckling|Cattail Pack",
            "نوازندهٔ برکه|بانجوی نیلوفر|پیراهن نیلوفر|کلاه قورباغه|جوجه‌اردک پلاستیکی|کولهٔ نی‌زار",
        ),
        Design(
            "whirl",
            "kitewind_bluffs",
            2,
            "6b66bd e74452 64dbf2",
            "Cloud Scout|Whirligig|Aviator Suit|Goggle Beanie|Toy Biplane|Cloud Wings",
            "پیشاهنگ ابرها|فرفره|لباس خلبانی|کلاه عینک‌دار|هواپیمای اسباب‌بازی|بال‌های ابری",
            True,
        ),
    ]
)

# A second wardrobe for selected settings. Keep the original island looks in
# their existing order and put the new options alongside them in the first rows.
GARDEN = [
    Design(
        "rosalie",
        "apothecary_atoll",
        0,
        "ed7c95 568b71 ffd097",
        "Rose Garden|Wrapped Roses|Rosebud Ball Gown|Garden Rose Crown|Quilted Handbag|Blush Satin Bow",
        "باغ گل سرخ|دسته‌گل رز|پیراهن مجلسی غنچه|تاج گل سرخ|کیف دستی لوزی‌دوزی|پاپیون ساتن گلبهی",
    ),
    Design(
        "cinnamon",
        "cobble_cottage_isle",
        1,
        "64ac99 a74445 ffc16d",
        "Cinnamon Café|Hot Chocolate|Cable Knit & Plaid|Pom-pom Beret|Croissant Bag|Fireside Scarf",
        "کافه دارچین|شکلات داغ|بافت گیس‌باف و دامن چهارخانه|کلاه برهٔ منگوله‌دار|کیف کروسان|شال‌گردن زمستانی",
    ),
    Design(
        "lagoon",
        "prism_reef",
        2,
        "3db9ca 5063b8 f6abc7",
        "Sea Glass Waltz|Tidepool Mirror|Mermaid Gown|Pearl Hair Chain|Scallop Clutch|Seafoam Stole",
        "والس دریا|آینهٔ آبگیر|پیراهن پری دریایی|ریسهٔ مروارید مو|کیف صدفی|شال موج دریا",
    ),
    Design(
        "marigold",
        "wildpaw_isle",
        0,
        "ffbb38 338889 f66b46",
        "Summer Stroll|Lace Parasol|Poppy Sundress|Ribbon Sun Hat|Lemon Satchel|Meadow Sash",
        "گردش تابستانی|آفتاب‌گیر توری|سارافون شقایق|کلاه آفتابی روبان‌دار|کیف لیمویی|شال دشت",
    ),
    Design(
        "nocturne",
        "lantern_opera",
        3,
        "62356e ce9de4 ffe3a8",
        "Midnight Ballet|Feather Fan|Twilight Tutu|Prima Tiara|Velvet Music Box|Black Swan Wings",
        "بالهٔ نیمه‌شب|بادبزن پر|دامن بالهٔ شفق|نیم‌تاج بالرین|جعبه‌موسیقی مخملی|بال‌های قوی سیاه",
        True,
    ),
    Design(
        "lunaria",
        "emerald_wilds",
        1,
        "84c460 8764d8 8fffe7",
        "Bellflower Fairy|Lily Lantern|Woodland Petals|Bellflower Garland|Acorn Purse|Luna Moth Wings",
        "پری گل استکانی|فانوس سوسن|پیراهن گلبرگ جنگلی|تاج گل استکانی|کیف بلوطی|بال‌های پروانهٔ ماه",
        True,
    ),
]
PLAYDATE = [
    Design(
        "jubilee",
        "buttonberry",
        0,
        "eb3c62 4da580 ffa7b3",
        "Cherry Twirl|Cherry Twins|Polka Dot Dress|Gingham Bow|Cake Slice Bag|Party Ribbon",
        "چرخش گیلاسی|گیلاس‌های دوقلو|پیراهن خال‌خالی|پاپیون چهارخانه|کیف برش کیک|روبان جشن",
    ),
    Design(
        "biscuit",
        "hearthstone_village",
        0,
        "ac8ce3 f3aa51 ffa9cb",
        "Bunny Cuddles|Bunny Plush|Lavender Cardigan|Floppy Ear Hat|Cookie Pocket|Snuggle Wrap",
        "بغل خرگوشی|عروسک خرگوش|ژاکت یاسی|کلاه گوش‌دراز|جیب بیسکویتی|شال نرم",
    ),
    Design(
        "minnow",
        "prism_reef",
        1,
        "35c5ba 9967d4 ff9c8d",
        "Coral Carousel|Seahorse Plush|Lagoon Scales|Starfish Band|Little Conch|Ribbon Fins",
        "چرخ‌وفلک مرجانی|عروسک اسب دریایی|پیراهن پولکی|تل ستارهٔ دریایی|صدف کوچولو|باله‌های روبانی",
        True,
    ),
    Design(
        "violet",
        "firefly",
        2,
        "9661d9 55ad70 ffe271",
        "Violet Pixie|Bumble Buddy|Violet Skirt|Daisy Boppers|Ladybug Bag|Dragonfly Wings",
        "پری بنفشه|زنبور پشمالو|دامن بنفشه|تل فنری گل مینا|کیف کفشدوزکی|بال‌های سنجاقک",
        True,
    ),
    Design(
        "jellybean",
        "kitewind_bluffs",
        1,
        "ff7565 317da9 fffe80",
        "Rainbow Roller|Dance Ribbon|Skating Dress|Heart Visor|Roller Skate Bag|Rainbow Streamers",
        "اسکیت رنگین‌کمانی|روبان رقص|پیراهن اسکیت|نقاب آفتابی قلبی|کیف اسکیتی|روبان‌های رنگین‌کمانی",
    ),
    Design(
        "cygnet",
        "lantern_opera",
        2,
        "82bef0 f481a6 ffe590",
        "Little Swan|Swan Plush|Snowdrop Tutu|Swan Bow|Satin Slippers|Downy Wings",
        "قوی کوچولو|عروسک قو|دامن بالهٔ گل برفی|پاپیون قو|کفش بالهٔ ساتن|بال‌های کرکی",
        True,
    ),
]


# Tailored looks keep the regular five slots and existing price bands.
FORMAL = [
    Design(
        "consul",
        "merchant_guild_isle",
        0,
        "314871 b32b47 ffd378",
        "The Diplomat|Fountain Pen|Pinstripe Three-Piece|Silk-Band Fedora|Leather Briefcase|Burgundy Scarf",
        "دیپلمات|خودنویس|کت‌وشلوار و جلیقهٔ راه‌راه|کلاه فدورا با نوار ابریشمی|کیف اداری چرمی|شال زرشکی",
    ),
    Design(
        "overture",
        "parley_point",
        2,
        "f6e3b9 20233c e0414d",
        "Opening Night|Vintage Microphone|Ivory Tuxedo|Satin Top Hat|Opera Glasses|Concert Tails",
        "شب افتتاحیه|میکروفون کلاسیک|تاکسیدوی عاجی|کلاه سیلندر ساتن|دوربین تئاتر|دنبالهٔ کت کنسرت",
    ),
    Design(
        "atelier",
        "artisans_dockyard",
        1,
        "147473 94dbce f0b864",
        "The Architect|Rolled Plans|Jade Pantsuit|Deco Hair Comb|Frame Bag|Pleated Chiffon",
        "معمار|نقشه‌های لوله‌شده|کت‌وشلوار یشمی|شانهٔ موی هندسی|کیف قاب‌دار|شال حریر پلیسه",
    ),
    Design(
        "dean",
        "scholars_spire",
        3,
        "803249 242941 ffc459",
        "The Chancellor|Scroll of Honour|Doctoral Robe|Velvet Bonnet|Leatherbound Thesis|Faculty Hood",
        "رئیس دانشگاه|طومار افتخار|ردای دکتری|کلاه مخملی|رساله با جلد چرمی|شنل دانشگاهی",
    ),
    Design(
        "gazette",
        "clockwork_quay",
        1,
        "d18b56 493245 fff3ce",
        "The Editor|Reading Lens|Tweed Skirt Suit|Pillbox Hat|Press Camera|Checked Wrap",
        "سردبیر|ذره‌بین مطالعه|کت‌ودامن فاستونی|کلاه بی‌لبه|دوربین خبری|شال چهارخانه",
    ),
]

SMART = [
    Design(
        "prefect",
        "scholars_spire",
        0,
        "286054 e45038 ffe070",
        "Class Captain|Big Pencil|School Blazer|School Cap|Apple Satchel|Book Pack",
        "نمایندهٔ کلاس|مداد بزرگ|کت مدرسه|کلاه مدرسه|کیف سیبی|کولهٔ کتاب",
    ),
    Design(
        "grad",
        "crown_of_honor",
        1,
        "5451a6 f6b13d 64deea",
        "Star Graduate|First Diploma|Little Graduation Gown|Tassel Cap|Owl Plush|Star Stole",
        "ستارهٔ جشن پایان سال|اولین مدرک|ردای جشن پایان سال|کلاه منگوله‌دار|عروسک جغد|شال ستاره‌دار",
    ),
    Design(
        "choir",
        "parley_point",
        2,
        "be3857 264778 ffdb75",
        "Concert Club|Choir Bell|Pleated Choir Dress|Treble Headband|Songbook|Recital Ribbons",
        "گروه کنسرت|زنگ گروه کُر|پیراهن پلیسهٔ گروه کُر|تل کلید سُل|دفتر ترانه|روبان‌های اجرا",
    ),
]


def showcase(originals, soft, smart):
    """Keep the current first two choices, then alternate all three styles."""
    for i, look in enumerate(originals):
        yield look
        if i < len(soft):
            yield soft[i]
        if i < len(smart):
            yield smart[i]
