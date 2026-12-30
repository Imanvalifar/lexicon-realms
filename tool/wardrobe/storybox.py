"""Soft toys and festival clothes for Animal Kingdom."""

from ink import (
    INK,
    LINE,
    MILK,
    GLINT,
    GOLD,
    COPPER,
    BLUSH,
    p,
    l,
    box,
    e,
    c,
    g,
    pair,
    star,
    face,
    flower,
    heart,
    bow,
)
from tailoring import Look, hood, kid_brim
from details import kid_pattern, droplet, stitch_button, book


def _scallop(x, y, s, a):
    return g(
        p("M0 0 Q-8 -30 -29 -27 Q-12 -72 12 -49 Q39 -21 0 0Z", "bright", LINE, 3)
        + l("M-20 -31 Q-13 -48 -1 -45", MILK, 3),
        x,
        y,
        s,
        a,
    )


def toast():
    wings = pair(
        p(
            "M120 269 Q68 142 23 149 Q41 174 12 210 Q33 220 11 270 Q66 264 104 317 L128 271Z",
            "trim",
            LINE,
            4,
        )
        + p(
            "M114 253 Q47 195 35 163 Q50 210 26 209 Q68 236 81 266 Q38 239 21 260 Q76 264 107 301Z",
            "velvet",
            LINE,
            3,
        )
        + star(46, 228, 12, 5, "gold")
    )
    ear = p("M131 75 Q84 59 91 16 Q112 40 145 36Z", "porcelain", LINE, 3.8) + l(
        "M98 37 L115 34 M104 51 L130 46", COPPER, 3
    )
    hat = pair(ear) + _scallop(181, 52, 0.85, 8) + hood() + kid_brim("velvet")
    hat += pair(
        e(146, 52, 14, 17, "porcelain", LINE, 3)
        + c(149, 54, 8, INK, None)
        + c(145, 51, 3, GLINT, None)
    )
    hat += (
        e(180, 76, 36, 18, "trim", LINE, 3.6)
        + pair(c(166, 73, 3, INK, None))
        + l("M168 82 Q180 93 192 82", LINE, 3)
    )
    jacket = kid_pattern(
        "M100 318 Q124 346 145 337 Q181 364 215 337 Q241 345 260 318",
        p(
            "M144 328 Q127 266 154 242 L207 242 Q229 276 213 331 Q180 344 144 328Z",
            "porcelain",
            LINE,
            3,
        )
        + l("M145 265 Q180 281 214 265 M144 306 Q180 322 215 306", COPPER, 3),
        heart(0, 0, 0.74, "trim"),
    )
    seed = e(0, 0, 39, 47, "bright", LINE, 4) + p(
        "M-40 -6 L-21 6 L-5 -7 L9 6 L27 -10 L41 -3 Q37 50 0 50 Q-37 47 -40 -6Z",
        "porcelain",
        LINE,
        3.6,
    )
    seed += face(0, -19, 1) + stitch_button(-16, 21, 8, "trim") + c(16, 33, 6, "velvet", LINE, 2)
    snack = (
        box(-8, 6, 16, 75, 8, "wood", LINE)
        + box(-32, -34, 64, 64, 19, "porcelain", LINE, 4)
        + box(-30, -33, 61, 17, 10, "gold", LINE, 2)
        + face(0, 0, 1.08)
        + l("M-20 -25 L-12 -22 M4 -27 L17 -25", MILK, 3)
    )
    return Look(
        g(snack, 298, 264, 1, 12),
        jacket,
        hat,
        g(seed, 78, 269, 1, -14),
        wings,
        {"tool": ("steam", 311, 238, 19), "token": ("glint", 58, 249, 8)},
    )


def _pencil():
    return (
        box(-17, -44, 34, 104, 7, "trim", LINE, 4)
        + p("M-17 -42 L0 -77 L17 -42 L8 -39 L0 -44 L-9 -39Z", "porcelain", LINE, 3)
        + p("M-8 -62 L0 -77 L8 -62Z", INK, LINE, 1)
        + l("M-9 -31 V31 M8 -31 V31", MILK, 3)
        + box(-17, 45, 34, 23, 7, "bright", LINE, 3)
        + box(-20, 33, 40, 17, 3, "silver", LINE, 3)
    )


def bookmark():
    cap = p("M102 86 L105 54 Q112 37 136 37 H219 Q251 35 258 58 L257 85Z", "velvet", LINE, 4)
    cap += p("M159 42 Q128 23 107 48 Q79 68 94 78 Q113 78 123 64 L153 69Z", "trim", LINE, 3.5)
    cap += kid_brim("velvet") + g(_pencil(), 221, 52, 0.71, 71) + bow(146, 69, 0.81, "bright")
    bib = pair(
        p("M116 244 L171 269 L161 321 L113 309Z", "porcelain", LINE, 3)
        + l("M124 272 L150 281 M122 282 L149 291 M121 292 L146 301", COPPER, 2.4)
    )
    jacket = kid_pattern(
        "M100 321 L142 339 L180 329 L218 339 L260 321",
        bib,
        p("M-10 -47 H10 L15 23 L0 38 L-16 23Z", "trim", LINE, 3) + star(0, 4, 12, 5, "gold"),
        neck="porcelain",
    )
    glasses = pair(
        c(-18, -5, 17, "gold", LINE, 3)
        + c(-18, -5, 11, "porcelain", LINE, 2)
        + c(-16, -5, 5, INK, None),
        0,
    ) + p("M-6 11 L0 20 L6 11Z", "trim", LINE, 2)
    token = book(81, 269, 0.91, glasses)
    bag = box(34, 179, 292, 142, 46, "leather", LINE, 5) + pair(
        box(17, 233, 95, 107, 16, "velvet", LINE, 4)
        + box(15, 226, 92, 49, 18, "trim", LINE, 3)
        + stitch_button(48, 274, 13, "bright")
        + l("M29 289 V315 H82", MILK, 3)
    )
    bag += g(_pencil(), 51, 200, 0.68, -27) + g(_pencil(), 308, 210, 0.77, 27)
    tool = g(_pencil() + face(0, -12, 0.69), 289, 278, 0.96, 16)
    return Look(
        tool,
        jacket,
        cap,
        token,
        bag,
        {"token": ("glint", 64, 279, 8), "tool": ("orbit", 307, 211, 16)},
    )


def _duck(x, y, s):
    duck = e(0, 9, 44, 29, "gold", LINE, 3.8) + p(
        "M-27 7 Q-48 3 -49 -15 Q-66 8 -38 23Z", "gold", LINE, 3
    )
    duck += (
        c(14, -21, 27, "gold", LINE, 3)
        + c(22, -25, 5, INK, None)
        + c(21, -27, 2, GLINT, None)
        + e(14, -14, 7, 4, BLUSH, None)
    )
    duck += (
        p("M35 -21 Q53 -21 51 -15 Q42 -9 33 -12Z", "trim", LINE, 2)
        + p("M-29 1 Q9 -5 17 19 Q-8 37 -29 1Z", "porcelain", LINE, 3)
        + l("M-10 10 L1 16", GOLD, 3)
    )
    return g(duck, x, y, s)


def shower():
    hat = (
        p("M105 74 Q101 27 174 21 Q249 17 257 74Z", "gold", LINE, 4)
        + kid_brim("gold")
        + _duck(182, 49, 0.84)
    )
    hat += pair(droplet(116, 72, 11, "bright"))
    jacket = kid_pattern(
        "M100 310 Q101 336 147 329 Q180 354 213 329 Q259 336 260 310",
        pair(
            p("M111 281 L148 276 L147 318 L112 310 Z", "gold", LINE, 2.8)
            + droplet(129, 298, 10, "bright")
        ),
        _duck(0, 4, 0.51),
        neck="gold",
    )
    token = p("M43 222 L106 235 L88 289 Q135 290 124 322 L32 314Z", "gold", LINE, 4) + p(
        "M34 308 L127 313 Q132 330 114 331 L31 322Z", "trim", LINE, 3
    )
    token += (
        box(36, 223, 77, 20, 8, "trim", LINE, 3)
        + face(70, 266, 1)
        + flower(101, 302, 15, 5, "bright")
    )
    canopy = p(
        "M-61 -11 Q-52 -61 0 -62 Q49 -60 61 -11 Q45 -29 30 -8 Q12 -25 0 -8 Q-13 -24 -30 -8 Q-46 -28 -61 -11Z",
        "gold",
        LINE,
        4,
    )
    canopy += p("M-30 -8 Q-31 -55 0 -62 Q30 -54 30 -8 Q12 -25 0 -8 Q-13 -24 -30 -8Z", "trim", LINE, 3)
    canopy += c(0, -63, 6, "bright", LINE, 2) + heart(0, -35, 0.67, "porcelain")
    tool = g(
        l("M0 -32 V53 Q0 73 -17 64 Q-24 61 -23 54", LINE, 12)
        + l("M0 -32 V53 Q0 73 -17 64 Q-24 61 -23 54", GOLD, 6)
        + canopy,
        292,
        290,
        0.88,
        5,
    )
    cloud = pair(
        c(56, 203, 30, "porcelain", LINE, 3)
        + e(56, 224, 50, 26, "porcelain", LINE, 3)
        + face(51, 213, 0.88)
        + l("M22 243 V312 M47 244 V343 M65 245 V316", LINE, 2)
        + droplet(25, 317, 15, "bright")
        + droplet(49, 343, 16, "trim")
        + droplet(74, 320, 15, "gold")
    )
    return Look(
        tool,
        jacket,
        hat,
        token,
        cloud,
        {"tool": ("drops", 334, 282, 26), "hat": ("bubbles", 213, 53, 29)},
    )


def _puppet():
    ears = pair(
        p("M-28 -14 L-42 -44 Q-17 -45 -8 -21Z", "trim", LINE, 3)
        + p("M-30 -28 L-34 -38 L-20 -30Z", "porcelain", None),
        0,
    )
    head = ears + p("M-42 2 Q-38 -31 0 -30 Q39 -33 42 2 L34 21 Q-1 45 -34 21Z", "trim", LINE, 3.7)
    head += (
        pair(p("M-37 -2 Q-15 -5 0 13 L0 28 Q-35 29 -37 -2Z", "porcelain", None), 0)
        + face(0, 3, 1.18)
        + p("M-6 3 H6 L0 10Z", INK, LINE, 2)
    )
    return head


def marquee():
    hat = pair(
        p("M181 67 Q139 5 100 48 Q133 -9 177 27 L191 42Z", "trim", LINE, 3.5)
        + c(102, 48, 9, "gold", LINE, 3)
    )
    hat += (
        p("M155 69 Q134 9 194 8 Q164 26 203 67Z", "velvet", LINE, 3)
        + c(195, 12, 10, "gold", LINE, 3)
        + kid_brim("bright")
        + star(180, 68, 28, 5, "gold", 0.52, LINE, 3)
        + face(180, 68, 0.57)
    )
    bib = "".join(
        p(f"M{x} 245 l15 23 -15 23 -15 -23Z", "trim" if i % 2 == 0 else "bright", LINE, 2.5)
        for i, x in enumerate([125, 152, 180, 208, 235])
    )
    jacket = kid_pattern(
        "M100 320 Q128 356 154 330 Q180 353 206 330 Q232 357 260 320",
        bib + pair(star(136, 311, 11)),
        bow(0, 11, 0.87, "gold"),
        neck="porcelain",
    )
    puppet = (
        p("M-25 19 L-43 82 Q0 96 43 82 L25 19Z", "velvet", LINE, 3.6)
        + pair(e(-32, 46, 14, 17, "porcelain", LINE, 3), 0)
        + _puppet()
        + bow(0, 34, 0.58, "bright")
    )
    tool = g(puppet, 296, 264, 0.94, 9)
    token = (
        box(37, 233, 85, 72, 11, "gold", LINE, 4)
        + box(42, 242, 75, 53, 7, "velvet", LINE, 2)
        + star(80, 267, 23, 5, "bright", 0.54, LINE, 2)
        + face(80, 265, 0.63)
        + box(31, 249, 15, 38, 5, "wood", LINE, 3)
        + box(115, 249, 15, 38, 5, "trim", LINE, 3)
    )
    wings = pair(
        p("M123 152 L29 163 Q30 227 62 260 Q18 288 17 358 L98 340Z", "trim", LINE, 4)
        + l("M59 165 Q55 211 76 258 L35 336 M78 162 Q62 220 84 253 L61 339", MILK, 3)
        + box(15, 157, 105, 18, 8, "gold", LINE, 3)
        + star(24, 165, 18, 5, "bright", 0.54, LINE, 2)
        + bow(68, 258, 0.9, "gold")
        + pair(c(63, 317, 6, "gold", LINE, 1), 53)
    )
    return Look(
        tool,
        jacket,
        hat,
        token,
        wings,
        {"token": ("note", 83, 233, 30), "hat": ("rays", 180, 65, 25)},
    )
