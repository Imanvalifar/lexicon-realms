"""Friendly curios from the celebration, puzzle, night sky, snow and candy islands."""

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
    radial,
    star,
    leaf,
    beadrow,
    face,
    bow,
    heart,
)
from tailoring import Look, hood, kid_brim
from details import kid_pattern


def _rosette(x, y, r):
    return g(
        pair(p("M-14 4 L-26 49 L-9 43 L-1 56 L3 16Z", "velvet", LINE, 3), 0)
        + radial(e(0, -23, 13, 14, "trim", LINE, 2.5), 9)
        + c(0, 0, 26, "gold", LINE, 3)
        + star(0, 0, 18, 5, "bright", 0.51, LINE, 2),
        x,
        y,
        r / 37,
    )


def ribbon():
    cup = pair(p("M-20 -24 C-67 -54 -55 1 -16 3 V-7 Q-37 -9 -39 -23 L-23 -12Z", "gold", LINE, 3.5), 0)
    cup += box(-7, 1, 14, 40, 4, "gold", LINE) + box(-26, 32, 52, 13, 4, "trim", LINE, 3)
    cup += (
        p("M-32 -41 H32 C32 37 -32 37 -32 -41Z", "gold", LINE, 4)
        + box(-35, -44, 70, 11, 4, "gold", LINE, 3)
        + star(0, -13, 14, 5, "velvet", 0.54, LINE)
    )
    cup += l("M-23 -25 L-19 -13", MILK, 4)
    tool = g(cup, 288, 258, 1, 8)
    trophy = _rosette(79, 274, 45)
    hat = pair(
        p("M172 88 Q119 98 85 38 Q113 67 171 70Z", "#38936d", LINE, 4)
        + leaf(121, 72, 1.08, -53, "gold")
        + leaf(146, 82, 1.06, -30, "gold")
        + leaf(168, 87, 1.02, -12, "gold")
        + leaf(134, 78, 0.91, -92, "trim")
        + leaf(159, 85, 0.84, -98, "trim")
    )
    hat += star(180, 74, 27, 5, "bright", 0.56, LINE, 3)
    jacket = kid_pattern(
        "M100 318 L130 343 L177 331 L228 345 L260 319",
        pair(
            p("M119 232 L180 281 L180 318 L115 249Z", "trim", LINE, 3)
            + l("M113 294 L146 306 L140 317 L111 307Z", GOLD, 4)
        )
        + l("M180 298 V331", LINE, 3),
        _rosette(0, -3, 24),
        neck="porcelain",
    )
    ribbons = pair(
        p(
            "M117 208 C60 139 16 147 20 206 Q20 261 103 246 L103 214 Q31 206 52 184Z",
            "bright",
            LINE,
            4,
        )
        + p("M109 199 Q61 300 15 338 L48 336 L54 367 Q97 341 135 231Z", "trim", LINE, 4)
        + p("M102 218 Q97 313 62 364 L84 356 L96 374 Q127 344 139 241Z", "bright", LINE, 3.5)
        + l("M83 278 L46 324 M88 348 Q104 319 104 296", MILK, 4)
    )
    return Look(
        tool,
        jacket,
        hat,
        trophy,
        ribbons,
        {"tool": ("glint", 262, 220, 13), "token": ("rays", 79, 274, 38)},
    )


def _jigsaw(x, y, s=1, fill="trim"):
    puzzle = p(
        "M-27 -26 H-10 C-27 -57 24 -57 10 -26 H26 V-8 C1 -24 1 32 26 13 V27 H8 C20 1 -18 1 -9 27 H-27 V10 C-58 24 -58 -24 -27 -10Z",
        fill,
        LINE,
        3.8,
    )
    return g(puzzle + l("M-19 -17 H-9", MILK, 3), x, y, s)


def tinker():
    cube = p("M-43 -25 L0 -46 L43 -25 L43 22 L0 45 L-43 22Z", "velvet", INK, 4)
    cube += p("M-43 -25 L0 -46 L43 -25 L0 -2Z", "bright", INK, 3) + p(
        "M0 -2 L43 -25 V22 L0 45Z", "trim", INK, 3
    )
    cube += (
        p("M-22 -14 L0 -2 V22 L-22 10Z", "porcelain", INK, 2)
        + p("M21 -13 L43 -25 V0 L21 11Z", "#80d66f", INK, 2)
        + p("M-22 -35 L0 -46 L21 -35 L0 -24Z", "trim", INK, 2)
    )
    cube += l("M-43 -1 L0 22 L43 0 M-22 34 V-14 L21 -35 M-22 -35 L21 -13 V34", INK, 3.3)
    toy = g(cube, 287, 269, 1.08, 11)
    pocket = g(
        box(-48, -37, 96, 76, 15, "wood", LINE, 4)
        + box(-49, -44, 98, 71, 14, "bright", LINE, 4)
        + c(-22, -20, 13, "trim", LINE, 3)
        + p("M2 0 L18 -32 L35 0Z", "velvet", LINE, 3)
        + box(-22, 3, 20, 18, 3, "#78cb80", LINE, 3)
        + star(20, 13, 10, 5, "porcelain"),
        77,
        278,
        0.99,
        -12,
    )
    cap = (
        hood()
        + p("M104 72 Q103 34 165 27 L151 69Z", "trim", LINE, 3)
        + kid_brim("bright")
        + _jigsaw(183, 66, 0.79)
    )
    outfit = kid_pattern(
        "M100 323 Q179 370 260 323",
        l("M106 313 Q181 354 254 313 M118 259 H142 M217 259 H243", MILK, 4),
        _jigsaw(-15, 1, 0.87, "bright") + _jigsaw(15, 1, 0.76),
        neck="porcelain",
    )
    wings = pair(
        p("M98 220 L16 154 L21 234Z", "trim", LINE, 4)
        + p("M27 248 L78 226 L111 286 L56 327Z", "bright", LINE, 4)
        + p("M99 275 L33 341 L125 357Z", "velvet", LINE, 4)
        + p("M20 270 L13 342 L59 310Z", "#80d678", LINE, 4)
        + p("M111 158 L100 211 L58 177Z", "bright", LINE, 3.6)
    )
    return Look(
        toy,
        outfit,
        cap,
        pocket,
        wings,
        {"tool": ("orbit", 287, 269, 52), "hat": ("glint", 178, 55, 9)},
    )


def _cushion(x, y, s):
    starlet = p(
        "M-12 -27 Q1 -62 14 -27 L18 -18 L35 -15 Q58 -10 40 7 L27 17 L31 32 Q35 52 12 40 L0 33 L-18 42 Q-35 49 -31 27 L-28 15 L-41 4 Q-59 -12 -31 -16 L-17 -18Z",
        "bright",
        LINE,
        4,
    )
    return g(starlet + face(0, 3, 1.18) + l("M-10 -24 L-4 -32", GLINT, 4), x, y, s)


def slumber():
    toy = _cushion(286, 268, 1.02)
    moon = p(
        "M100 223 C21 198 9 332 93 329 Q131 326 135 290 Q96 308 83 278 Q71 250 100 223Z",
        "bright",
        LINE,
        4,
    )
    moon += (
        l("M40 259 Q45 240 61 236 M45 275 Q51 283 57 275 M60 289 Q66 294 72 289", LINE, 3.5)
        + e(57, 289, 6, 4, BLUSH, None)
        + star(110, 259, 22, 4, "porcelain", 0.4, LINE, 3)
    )
    cap = p("M94 77 Q127 -6 204 21 Q241 32 274 61 Q217 46 234 79Z", "velvet", LINE, 4) + p(
        "M159 23 Q207 9 251 45 Q220 31 194 57Z", "trim", LINE, 2.5
    )
    cap += (
        star(143, 49, 14, 5, "bright", 0.52)
        + c(267, 59, 19, "porcelain", LINE, 3.6)
        + kid_brim("trim")
    )
    pajama = kid_pattern(
        "M100 318 Q180 358 260 318",
        p(
            "M111 246 Q180 266 249 246 L255 262 Q177 282 107 262Z M103 287 Q179 308 257 287 L258 302 Q176 322 102 302Z",
            "trim",
            LINE,
            2,
        )
        + l("M180 242 V333", LINE, 2.8)
        + beadrow([(180, 264), (180, 286), (180, 307)], 4)
        + p("M201 273 H238 V297 L218 306 L201 297Z", "lining", LINE, 3),
        star(38, 0, 13, 5, "bright", 0.53),
        neck="porcelain",
    )
    blanket = pair(
        p("M165 187 Q43 140 22 217 L12 348 Q49 317 109 351 L155 335Z", "velvet", LINE, 4)
        + l("M47 202 L32 317 Q67 308 99 331", "@accent", 9)
        + star(53, 219, 20, 4, "bright")
        + star(79, 322, 13, 5, "porcelain")
    )
    return Look(
        toy,
        pajama,
        cap,
        moon,
        blanket,
        {"token": ("constellation", 93, 252, 26), "tool": ("glint", 277, 242, 8)},
    )


def waddle():
    globe = c(288, 248, 47, "trim", LINE, 4) + c(288, 248, 41, "bright", LINE, 2.5)
    globe += p("M252 264 Q278 246 303 261 L324 262 Q306 297 270 283Z", "porcelain", LINE, 2)
    globe += (
        c(286, 253, 17, "porcelain", LINE, 2)
        + c(286, 231, 12, "porcelain", LINE, 2)
        + box(272, 238, 29, 7, 3, "trim", LINE, 2)
    )
    globe += (
        c(283, 228, 2, INK, None)
        + p("M291 228 L306 231 L291 234Z", "trim", LINE, 1.5)
        + c(286, 254, 2, INK, None)
        + l("M276 249 L267 241 M296 249 L302 240", LINE, 3)
    )
    globe += (
        l("M254 238 Q255 228 267 221", GLINT, 5)
        + box(257, 282, 62, 22, 6, "velvet", LINE, 3)
        + box(253, 299, 70, 11, 4, "trim", LINE)
    )
    fish = p("M105 265 L130 248 Q138 272 126 277 Q141 284 129 303 L105 284Z", "velvet", LINE, 4)
    fish += e(72, 275, 44, 32, "trim", LINE, 4) + p(
        "M68 263 L85 235 L98 250 L88 264Z", "velvet", LINE, 3
    )
    fish += (
        c(49, 271, 5, INK, None)
        + c(47, 269, 2, GLINT, None)
        + l("M42 285 Q45 289 51 284 M71 249 Q89 274 70 301", MILK, 4)
        + p("M71 274 Q101 268 92 287 Q81 294 71 274Z", "bright", LINE, 2)
    )
    hooding = hood("lining") + pair(
        p("M180 54 Q132 22 114 79 L180 87Z", "porcelain", LINE, 3)
        + c(148, 64, 7, INK, None)
        + c(146, 62, 3, GLINT, None)
        + e(136, 77, 8, 4, BLUSH, None)
    )
    hooding += p("M161 75 Q181 60 199 75 L180 91Z", "trim", LINE, 3)
    suit = kid_pattern(
        "M100 322 Q180 362 260 322",
        e(180, 284, 58, 55, "porcelain", LINE, 3)
        + pair(p("M108 230 Q114 280 139 290 Q114 300 89 268Z", "lining", LINE, 3)),
        c(0, -2, 6, "gold", LINE, 2) + c(0, 20, 6, "gold", LINE, 2),
        base="velvet",
        sleeve="lining",
        neck=None,
    )
    suit += p(
        "M109 218 Q178 258 251 218 L252 245 L228 250 L247 303 L221 311 L198 258 L109 243Z",
        "trim",
        LINE,
        4,
    ) + l("M120 235 Q179 262 237 237 M223 300 L239 294", MILK, 3)
    fans = pair(
        "".join(
            g(
                p("M-13 3 L-28 -57 L0 -106 L24 -60 L15 7Z", "bright", LINE, 4)
                + p("M0 -94 L-12 -47 L8 -5Z", GLINT, None)
                + l("M0 -93 L13 -59 L8 -14", MILK, 3),
                96,
                256,
                0.875,
                angle,
            )
            for angle in [-126, -100, -72, -43]
        )
    )
    return Look(
        globe,
        suit,
        hooding,
        fish,
        fans,
        {"tool": ("snow", 288, 248, 32), "token": ("bubbles", 42, 247, 26)},
    )


def taffy():
    stripe = p("M0 0 Q-4 -33 -32 -34 Q-19 -49 5 -47 Q26 -24 0 0Z", "bright", LINE, 1.8)
    pop = g(
        box(-7, 0, 14, 92, 6, "porcelain", LINE, 3)
        + c(0, 0, 49, "porcelain", LINE, 4)
        + radial(stripe, 4)
        + c(0, 0, 6, "bright", None)
        + l("M-35 -12 Q-30 -32 -12 -33", GLINT, 5)
        + bow(0, 54, 0.78),
        296,
        225,
        1,
        8,
    )
    candy = g(
        pair(
            p("M-22 -9 L-48 -29 Q-60 0 -49 27 L-24 11Z", "bright", LINE, 3)
            + l("M-31 2 L-47 -9 M-30 8 L-49 15", MILK, 2.8),
            0,
        )
        + box(-34, -30, 68, 60, 18, "trim", LINE, 3.5)
        + face(0, 4, 1.16)
        + l("M-23 -16 L-10 -20", GLINT, 4),
        77,
        277,
        0.98,
        -24,
    )
    pudding = p("M109 78 L128 30 Q140 18 214 24 Q227 26 232 40 L251 82Z", "gold", LINE, 4)
    pudding += p(
        "M121 46 Q118 19 193 23 Q235 24 232 48 Q222 62 202 46 Q192 83 167 50 Q151 34 141 50 Q133 62 121 46Z",
        "wood",
        LINE,
        3.2,
    )
    pudding += (
        l("M142 33 L164 30", MILK, 3.4)
        + kid_brim("trim")
        + c(192, 24, 16, "bright", LINE, 3)
        + c(186, 19, 5, GLINT, None)
        + leaf(205, 24, 0.73, 60, "trim")
    )
    apron = kid_pattern(
        "M100 321 Q179 367 260 321",
        p(
            "M125 222 H149 V249 H211 V222 H235 V287 L249 326 Q181 357 111 326 L125 288Z",
            "porcelain",
            LINE,
            3.6,
        )
        + box(132, 279, 96, 40, 16, "velvet", LINE, 2.8)
        + l("M146 311 L164 312 M203 311 L219 310", MILK, 2.8),
        heart(0, 9, 1.34, "bright"),
    )
    back = pair(
        g(
            box(-29, -101, 58, 202, 7, "gold", LINE, 4)
            + box(-22, -96, 44, 193, 5, "porcelain", LINE, 2)
            + "".join(l(f"M-19 {v} l38 33 M19 {v} l-38 33", COPPER, 2.6) for v in range(-92, 54, 25)),
            87,
            245,
            1.14,
            -33,
        )
        + bow(46, 321, 1.05, "bright")
    )
    return Look(
        pop,
        apron,
        pudding,
        candy,
        back,
        {"tool": ("glint", 268, 198, 12), "token": ("moth", 60, 218, 24)},
    )
