"""Friendly felt toys and everyday adventures in the Animal Kingdom."""

from ink import (
    LINE,
    MILK,
    GLINT,
    GOLD,
    COPPER,
    AQUA,
    p,
    l,
    box,
    e,
    c,
    g,
    pair,
    radial,
    star,
    stone,
    leaf,
    beadrow,
    flower,
    face,
    bow,
    heart,
)
from tailoring import Look, hood, kid_brim
from details import ring, stitch_button, feather, book, buttons, kid_pattern, handle


def cotton():
    yarn = c(0, 0, 42, "trim", LINE, 3.5) + l(
        "M-34 -17 Q-4 -8 23 27 M-30 -24 Q4 -9 26 20 M-27 -29 L-8 -38 M-16 -24 L5 -38 M-9 -20 L18 -35 M5 -13 L27 -29 M-24 -8 L-36 8 M-16 -3 L-30 23 M-11 3 L-24 31 M-3 10 L-13 36 M5 18 L0 38",
        MILK,
        3,
    )
    tool = g(yarn + l("M25 24 Q61 54 11 48 Q-19 47 -11 74", "@accent", 6), 290, 270)
    patch = (
        box(-34, -22, 68, 60, 7, "trim", MILK, 3)
        + l("M-33 -9 H32 M-18 -20 L-14 -13 M20 26 L25 18", MILK, 3)
        + stitch_button(0, 8, 18)
    )
    coat = kid_pattern(
        "M96 340 Q129 360 180 349 Q226 358 264 340",
        pair(l("M120 257 L110 328 L148 345", MILK, 4)),
        patch,
    )
    hat = p("M120 82 L131 20 Q177 -1 226 20 L241 82Z", "silver", LINE, 4)
    hat += "".join(c(x, y, 4, "@welt", MILK, 1) for x in range(149, 219, 21) for y in (29, 48))
    hat += box(109, 65, 142, 24, 10, "velvet", LINE, 4) + bow(208, 71, 0.86, "bright")
    token = g(
        e(0, 6, 47, 36, "velvet", LINE, 4)
        + l("M-44 4 Q0 37 44 4", MILK, 4)
        + stitch_button(-18, -16, 18)
        + stitch_button(14, -12, 20, "trim")
        + face(0, 24, 0.68),
        77,
        280,
    )
    back = pair(
        p("M132 251 C21 66 -39 240 76 262 C-43 358 110 383 135 306Z", "trim", LINE, 4)
        + g(e(0, 0, 17, 35, "bright", LINE, 3), 59, 202, 1, -48)
        + stitch_button(56, 203, 13, "velvet")
        + stitch_button(71, 313, 26, "velvet")
    )
    return Look(
        tool, coat, hat, token, back, {"back": ("glint", 60, 197, 10), "hat": ("moth", 217, 57, 25)}
    )


def teapot():
    tool = (
        handle(288, 275, 16)
        + g(
            e(0, 0, 27, 35, "silver", LINE, 4)
            + e(1, 1, 20, 27, "porcelain", LINE, 2)
            + p("M-12 -4 L0 -13 L12 -5 V8 L0 16 L-12 7Z", MILK, LINE, 2),
            299,
            247,
            1,
            17,
        )
        + heart(288, 286, 0.79)
    )
    scallop = (
        "M87 326 Q91 350 118 342 Q130 366 153 349 Q180 369 207 349 Q230 366 242 342 Q269 350 273 326"
    )
    coat = kid_pattern(
        scallop,
        pair(leaf(174, 297, 1.19, -64) + flower(126, 317, 14, 5))
        + l("M110 326 Q180 351 250 326", "@thread", 4),
        flower(0, -1, 25, 6),
        "porcelain",
        "velvet",
        "velvet",
    )
    hat = l("M224 48 Q292 5 242 79", "@thread", 12) + p(
        "M225 69 Q224 29 176 29 Q121 35 119 56 L80 31 L86 47 Q100 73 128 79 L226 83Z",
        "porcelain",
        LINE,
        4,
    )
    hat += (
        e(178, 34, 44, 10, "trim", LINE, 3)
        + stone(179, 20, 10)
        + kid_brim("velvet")
        + flower(184, 66, 15, 5)
    )
    token = g(
        e(0, 30, 58, 12, "velvet", LINE, 3)
        + c(-36, -1, 19, "none", LINE, 12)
        + c(-36, -1, 19, "none", MILK, 6)
        + p("M-40 -26 L43 -26 Q34 38 2 32 Q-38 32 -40 -26Z", "porcelain", LINE, 4)
        + e(1, -25, 41, 10, "wood", MILK, 4)
        + flower(6, 5, 17, 5),
        78,
        283,
    )
    biscuit = c(0, 0, 31, "gold", LINE, 3) + radial(c(0, -21, 3, COPPER, None), 8) + heart(0, 0, 0.88)
    back = pair(
        l("M110 173 Q-53 277 114 360", LINE, 18)
        + l("M110 173 Q-53 277 114 360", GOLD, 10)
        + g(biscuit, 60, 193)
        + g(biscuit, 49, 334, 0.85, 23)
        + g(biscuit, 93, 364, 0.66, -12)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("steam", 78, 259, 24), "tool": ("glint", 304, 237, 8)}
    )


def post():
    plane = p("M-48 -16 L51 -42 L10 37 L-7 14 L-27 31 L-24 2Z", "porcelain", LINE, 4)
    plane += p("M-24 1 L44 -36 L-7 14 L-24 27Z", "trim", LINE, 2) + l("M-7 13 L25 3", "@thread", 3)
    tool = g(plane, 285, 266, 1.1, 7) + bow(279, 298, 0.53)
    coat = kid_pattern(
        "M100 328 Q180 370 260 328",
        buttons(3, 31) + l("M123 234 L225 331", LINE, 20) + l("M123 234 L225 331", GOLD, 10),
        g(
            box(-34, -20, 68, 41, 6, "trim", LINE, 3)
            + l("M-30 -10 L0 4 L30 -10", MILK, 3)
            + stone(0, 7, 7),
            13,
            15,
            1,
            -7,
        ),
    )
    hat = hood("leather") + pair(
        g(
            e(0, 0, 29, 21, "gold", LINE, 4)
            + e(0, 0, 21, 15, "silver", LINE, 2)
            + l("M-13 3 L0 -10", MILK, 3),
            145,
            61,
            1,
            7,
        )
    )
    hat += pair(leaf(125, 65, 1.4, -54, "porcelain")) + box(166, 59, 26, 8, 4, "trim", LINE, 2)
    token = g(
        box(-49, -35, 98, 70, 7, "porcelain", LINE, 4)
        + l("M-47 30 L-4 -9 L48 29", "@thread", 3)
        + p("M-48 -32 L-3 8 L47 -32Z", MILK, LINE, 3)
        + heart(1, 4, 1.2),
        81,
        278,
        1,
        -9,
    )
    back = pair(
        p("M141 227 L17 172 L27 240 L96 264 L49 330 L118 319Z", "velvet", LINE, 4)
        + p("M30 195 L66 212 L79 247 L42 230Z", "trim", MILK, 3)
        + g(
            box(-31, -22, 62, 45, 6, "wood", LINE, 3)
            + l("M0 -22 V22 M-30 -1 H30", MILK, 4)
            + heart(0, 0, 0.64),
            78,
            325,
            1,
            -12,
        )
    )
    return Look(
        tool,
        coat,
        hat,
        token,
        back,
        {"tool": ("firefly", 298, 241, 15), "token": ("glint", 77, 273, 10)},
    )


def sandcastle():
    crab = pair(
        p("M-21 1 Q-60 4 -49 -27 L-37 -17 L-32 -36 Q-13 -17 -26 -3Z", "bright", LINE, 3)
        + l("M-18 16 L-41 9 M-16 21 L-34 24 M-13 23 L-25 33", LINE, 4),
        0,
    )
    crab += e(0, 5, 31, 23, "bright", LINE, 3) + face()
    tool = g(crab, 285, 275)
    shell = radial(e(0, -10, 11, 18, "trim", LINE, 2), 6) + star(0, 0, 21, 5, "bright", 0.54)
    coat = kid_pattern(
        "M103 327 Q134 356 182 339 Q221 356 257 327",
        l("M108 260 Q178 283 252 260 M119 318 Q181 336 241 318", MILK, 6),
        shell,
    )
    hat = p(
        "M115 79 V29 H132 V40 H151 V16 H166 V30 H193 V16 H208 V40 H228 V29 H246 V79Z", "gold", LINE, 4
    )
    hat += (
        p("M161 72 V58 Q180 37 199 58 V72Z", "leather", LINE, 3)
        + kid_brim("trim")
        + star(181, 74, 18, 5, "bright", 0.59)
    )
    token = g(
        l("M-35 -11 Q0 -81 35 -11", LINE, 12)
        + l("M-35 -11 Q0 -81 35 -11", MILK, 5)
        + p("M-40 -18 L40 -18 L30 39 H-30Z", "trim", LINE, 4)
        + box(-44, -24, 88, 14, 5, "velvet")
        + star(0, 11, 21, 5, "bright", 0.55),
        82,
        286,
        1.13,
    )
    back = pair(
        p("M141 317 Q9 339 20 201 Q44 231 54 180 Q103 200 82 235 Q52 216 62 248Z", "velvet", LINE, 4)
        + p("M124 319 Q62 357 29 295 Q27 257 54 272 Q68 282 47 289 Q63 317 124 319Z", AQUA, LINE, 3)
        + c(39, 186, 10, MILK, LINE, 2)
        + c(67, 159, 7, AQUA, LINE, 2)
        + star(82, 336, 24, 5, "trim", 0.6)
    )
    return Look(
        tool, coat, hat, token, back, {"back": ("bubbles", 320, 225, 27), "hat": ("glint", 170, 71, 8)}
    )


def slice_of_lime(x, y, r):
    return g(
        c(0, 0, 35, "velvet", LINE, 3)
        + c(0, 0, 28, "trim", MILK, 3)
        + radial(l("M0 0 L0 -26", MILK, 2.4), 8)
        + c(0, 0, 4, MILK, None),
        x,
        y,
        r / 35,
    )


def lime():
    tool = handle(287, 276) + g(
        box(-31, -43, 62, 85, 23, "velvet", LINE, 4)
        + box(-31, 4, 62, 17, 7, "trim", MILK, 2)
        + face(0, -15)
        + l("M-22 -17 Q-22 -29 -12 -32", GLINT, 4),
        294,
        258,
        1,
        12,
    )
    coat = kid_pattern(
        "M100 336 Q180 369 260 336",
        pair(slice_of_lime(132, 299, 17) + slice_of_lime(153, 330, 10)) + l("M180 222 V348", MILK, 4),
        beadrow([(0, -23), (0, -1), (0, 22)], 5, MILK),
        "velvet",
        "bright",
        "trim",
    )
    hat = slice_of_lime(176, 56, 49) + kid_brim("trim") + leaf(209, 62, 1.4, 59)
    token = g(
        box(-32, -28, 64, 78, 14, "trim", LINE, 3)
        + e(0, -27, 31, 8, "velvet", LINE, 2)
        + l("M10 -20 L-6 -55 L-34 -55", LINE, 10)
        + l("M10 -22 L-6 -55 L-34 -55", MILK, 5)
        + face(0, 14)
        + slice_of_lime(27, -23, 19)
        + leaf(17, -24, 0.8, -15),
        78,
        280,
    )
    back = pair(
        leaf(120, 247, 3, -34)
        + leaf(124, 259, 3.27, -56)
        + leaf(109, 330, 2.31, -81)
        + leaf(117, 310, 2.41, -129, "trim")
        + slice_of_lime(59, 224, 18)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("bubbles", 71, 291, 16), "back": ("bee", 55, 199, 30)}
    )


def anchor(x, y, r):
    return g(
        c(0, -23, 9, "none", LINE, 5)
        + l(
            "M0 -15 V30 M-14 -8 H14 M-24 6 Q0 51 24 6 M-27 18 L-24 6 L-14 14 M27 18 L24 6 L14 14",
            MILK,
            5,
        ),
        x,
        y,
        r / 30,
    )


def tug():
    tool = g(
        box(-6, -57, 25, 44, 6, "trim", LINE, 3)
        + box(-32, -36, 48, 37, 4, MILK, LINE, 3)
        + box(-35, -40, 55, 9, 4, "velvet", LINE, 2)
        + box(-24, -29, 28, 18, 3, "silver", LINE, 2)
        + p("M-49 -8 H51 L33 29 H-25Z", "velvet", LINE, 4)
        + l("M-34 8 L36 8", GOLD, 5)
        + ring(0, 8, 14, "trim", 6),
        282,
        280,
        1.04,
        8,
    )
    coat = kid_pattern(
        "M102 325 Q159 369 257 325",
        pair(p("M111 221 H141 L155 278 L124 265Z", "velvet", LINE, 3) + stitch_button(136, 248)),
        anchor(0, 2, 27),
        "trim",
        "velvet",
        "porcelain",
    )
    hat = p("M97 37 L182 59 L266 37 L240 89 L122 89Z", MILK, LINE, 4) + p(
        "M120 65 L180 15 L242 65Z", "porcelain", LINE, 3
    )
    hat += box(108, 63, 145, 26, 7, "trim", LINE, 3) + anchor(182, 64, 19)
    token = g(
        box(-22, -46, 44, 31, 7, "trim", LINE, 4)
        + box(-43, -25, 86, 64, 10, "velvet", LINE, 4)
        + box(-45, -23, 90, 22, 5, "gold", LINE, 3)
        + stone(0, 2, 11)
        + l("M-33 23 L31 23", MILK, 4),
        79,
        283,
        1.12,
        -10,
    )
    back = pair(
        p("M122 212 L20 147 L36 199 L17 228 L114 249Z", "trim", LINE, 4)
        + anchor(56, 202, 27)
        + p("M129 229 L42 338 L84 320 L106 357 L134 303Z", "velvet", LINE, 4)
        + l("M70 319 L94 289 L111 326", MILK, 4)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("steam", 300, 224, 22), "token": ("glint", 82, 286, 9)}
    )


def fable():
    puppet = pair(p("M-21 -9 Q-48 -42 -39 -48 L-14 -34Z", "bright", LINE, 3), 0)
    puppet += (
        box(-28, -10, 56, 52, 14, "trim", LINE, 4) + e(0, -14, 39, 31, "trim", LINE, 4) + face(0, -19)
    )
    puppet += e(0, 1, 23, 11, MILK, LINE, 2) + pair(c(-9, -1, 3, LINE, None), 0) + star(0, 26, 14, 5)
    tool = g(puppet, 289, 270, 1.06, 9)
    coat = kid_pattern(
        "M94 332 Q162 362 180 335 Q204 362 266 332",
        pair(
            p("M125 217 L172 239 L143 327 L101 329Z", "trim", LINE, 3)
            + star(137, 291, 15, 5, "bright", 0.56)
        ),
        heart(0, -18, 1.15),
        "velvet",
        "trim",
        "porcelain",
    )
    hat = p("M96 29 L149 53 L180 10 L211 53 L264 29 L244 86 L117 86Z", "bright", LINE, 4)
    hat += (
        l("M108 44 L149 67 L180 26 L210 68 L250 44", MILK, 3)
        + box(106, 69, 148, 20, 4, "velvet", LINE, 3)
        + star(180, 68, 22, 5, "trim", 0.55)
    )
    token = book(79, 278, 0.92, star(0, 2, 23, 5, "bright", 0.55) + face(0, 4, 0.58))
    back = pair(
        p("M179 317 Q91 280 24 347 V177 Q80 155 184 226Z", "velvet", LINE, 4)
        + p("M164 277 L35 314 L36 160 Q84 157 163 219Z", "porcelain", LINE, 3)
        + p("M149 252 L56 284 L57 145 Q115 164 139 230Z", MILK, LINE, 3)
        + l("M47 195 V267 M68 179 V266 M46 327 L87 313", "@accent", 3)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("note", 308, 260, 17), "back": ("firefly", 53, 197, 26)}
    )


def coin(x, y, r):
    return g(ring(0, 0, 30, "bright", 10) + star(0, 0, 20, 5, "gold", 0.51), x, y, r / 30)


def pig(x, y, s):
    return g(
        pair(p("M-31 2 Q-46 -34 -28 -35 L-9 -27Z", "velvet", LINE, 3), 0)
        + e(0, 0, 40, 32, "velvet", LINE, 3)
        + face(0, -4, 1.25)
        + e(0, 9, 17, 12, "porcelain", LINE, 2)
        + pair(e(-6, 9, 3, 5, LINE, None), 0),
        x,
        y,
        s,
    )


def piggy():
    tool = handle() + coin(290, 264, 43) + bow(280, 303, 0.58)
    coat = kid_pattern(
        "M97 327 Q121 351 154 348 L181 333 L204 348 Q238 351 263 327",
        pair(
            box(119, 276, 45, 46, 7, "trim", LINE, 3)
            + l("M125 285 L157 285", MILK, 3)
            + coin(141, 285, 13)
        ),
        beadrow([(0, -19), (0, 4), (0, 26)], 6),
        "velvet",
        "bright",
        "porcelain",
    )
    hat = kid_brim("trim") + pig(179, 57, 1.23)
    token = g(
        pair(box(-28, 17, 14, 23, 5, "velvet", LINE, 3), 0)
        + pig(0, 0, 1.12)
        + coin(0, -42, 14)
        + l("M-15 -30 L15 -30", LINE, 4),
        77,
        283,
        1.09,
        -6,
    )
    back = pair(
        g(bow(0, 0, 2.05, "trim"), 87, 206, 1, -14)
        + p("M87 246 L33 359 L67 337 L88 365 L122 253Z", "trim", LINE, 4)
        + coin(73, 314, 22)
        + coin(55, 197, 18)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("glint", 302, 248, 12), "token": ("glint", 76, 230, 9)}
    )


def chime():
    tool = g(
        p("M-43 -10 Q-6 -6 30 -38 L30 23 Q7 1 -42 4Z", "gold", LINE, 4)
        + e(30, -8, 12, 33, "trim", LINE, 3)
        + l("M5 1 C5 50 -46 20 -19 1", LINE, 13)
        + l("M5 1 C5 50 -46 20 -19 1", GOLD, 7)
        + box(-48, -14, 12, 22, 4, "trim", LINE, 3)
        + star(-6, -10, 13, 4, "bright"),
        288,
        267,
        1.1,
        -23,
    )
    coat = kid_pattern(
        "M103 327 Q183 353 257 327",
        "".join(
            l(f"M133 {y} Q180 {y + 22} 227 {y}", GOLD, 5) + pair(c(137, y, 6, "bright", LINE, 2))
            for y in (253, 278, 303)
        ),
        star(0, 20, 17, 5, "bright", 0.6),
        "velvet",
        "trim",
        "trim",
    )
    hat = (
        box(126, 21, 107, 62, 8, "velvet", LINE, 4)
        + box(123, 23, 114, 13, 5, "bright", LINE, 2)
        + kid_brim("trim")
    )
    hat += g(feather(0, 0, 0.54, 53), 198, 56) + star(181, 62, 23, 5, "bright", 0.62)
    token = g(
        ring(0, 0, 42, "velvet")
        + radial(e(0, -41, 11, 7, "silver", LINE, 2), 8)
        + c(0, 0, 27, MILK, LINE, 2)
        + face(0, 0, 0.98),
        79,
        273,
        1.1,
    )
    back = pair(
        p(
            "M121 236 Q15 148 20 184 C79 302 6 305 53 360 L70 329 L101 338 Q94 282 145 272Z",
            "trim",
            LINE,
            4,
        )
        + l("M32 191 Q77 267 56 323", GOLD, 6)
        + star(55, 209, 23, 5, "bright", 0.57)
        + star(53, 316, 17, 5, "bright", 0.57)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("note", 321, 242, 21), "back": ("note", 49, 204, 23)}
    )


def peak():
    pole = (
        l("M0 -56 V60", LINE, 6)
        + box(-8, -61, 16, 29, 6, "trim", LINE, 3)
        + e(0, 41, 13, 6, "bright", LINE, 2)
    )
    tool = g(pole, 288, 279, 1, -17) + g(pole, 291, 278, 1, 18) + bow(287, 270, 0.73, "velvet")
    coat = kid_pattern(
        "M95 325 Q169 371 265 325",
        l("M109 270 Q180 291 251 270 M103 294 Q177 326 257 294 M112 322 Q176 345 248 322", "@welt", 3)
        + l("M180 242 V345", MILK, 6),
        star(0, -13, 16, 6, "bright", 0.58),
        "velvet",
        "trim",
        "trim",
    )
    hat = hood() + c(180, 20, 14, MILK, LINE, 3) + box(92, 56, 176, 25, 10, "trim", LINE, 3)
    hat += p("M116 47 Q177 35 244 47 Q250 109 180 79 Q109 109 116 47Z", "silver", LINE, 4)
    hat += l("M135 73 L153 51 M202 79 L223 53", GLINT, 5)
    token = g(
        c(30, 5, 23, "none", LINE, 16)
        + c(30, 5, 23, "none", MILK, 8)
        + box(-40, -30, 72, 72, 15, "trim", LINE, 4)
        + e(-5, -30, 35, 10, "leather", MILK, 4)
        + star(-4, 7, 21, 6, "bright", 0.58),
        75,
        281,
        1.04,
    )
    ski = (
        box(-16, -142, 32, 284, 16, "velvet", LINE, 4)
        + box(-15, -110, 30, 19, 4, "trim", LINE, 2)
        + l("M0 -88 V97", MILK, 5)
        + star(0, 109, 14, 6, "bright", 0.54)
    )
    back = pair(g(ski, 180, 241, 1.28, -43))
    return Look(
        tool, coat, hat, token, back, {"token": ("steam", 71, 254, 22), "hat": ("glint", 220, 58, 10)}
    )
