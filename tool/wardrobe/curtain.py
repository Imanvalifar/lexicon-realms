"""Metalwork, origami, meteorology and stagecraft for the last four expeditions."""

from ink import (
    INK,
    MILK,
    GLINT,
    GOLD,
    COPPER,
    NAVY,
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
    bow,
)
from tailoring import Look, cap_band, hood, scarf, shaft
from details import ring, uniform, feather


def _pinion(x, y, s, a, fill):
    blade = p(
        "M-5 0 Q-54 -50 -17 -103 L-15 -78 Q-8 -122 11 -139 Q35 -95 16 -68 L36 -91 Q36 -21 -5 0Z",
        fill,
        INK,
        4,
    )
    blade += p("M-1 -7 L-15 -66 L-1 -50 L9 -108 L10 -43 L22 -54Z", "gold", INK, 2)
    return g(blade, x, y, s, a)


def caldera():
    brand = p("M-29 0 Q-19 0 -21 -28 L-7 -12 L2 -40 L13 -14 L30 -23 L26 3 L0 32Z", "gold", INK, 3)
    brand += p("M-17 -2 L-7 1 L0 -21 L9 1 L16 -5 L14 6 L0 19Z", "trim", INK, 2.2) + stone(0, 3, 6)
    crest = pair(_pinion(158, 78, 0.73, -48, "trim") + _pinion(155, 86, 0.59, -75, "bright"))
    crest += cap_band("shadow", g(brand, 180, 66, 1.04))
    body = uniform(
        "L267 310 L204 346 L180 326 L156 346 L93 310",
        pair(
            p("M110 284 L169 302 L151 327 L105 309 Z", "trim", INK, 3)
            + l("M119 279 L166 299 M108 296 L155 317", GOLD, 4)
            + stone(129, 298, 7)
        ),
        pair(p("M122 214 L181 244 V259 L119 229Z", "gold", INK, 3)),
        style="shadow",
        shoes="plate",
        hand="gold",
        neck=scarf("trim"),
        buckle=g(brand, 180, 263, 0.56),
    )
    # The curved bronze spine holds a glass vein of magma.
    pole = p(
        "M-9 -43 Q-36 -100 1 -207 Q24 -149 44 -146 L30 -113 L17 -129 L20 -98 L33 -104 Q13 -73 11 -44Z",
        "gold",
        INK,
        4,
    )
    pole += p("M-7 -66 Q-19 -120 0 -178 L12 -144 L3 -127 L10 -102Z", "trim", INK, 2.7)
    pole += l("M-1 -91 L3 -112 L-3 -119 L1 -150", MILK, 3)
    pole += pair(p("M-6 -37 L-40 -67 L-14 -58 L-4 -66Z", "gold"), 0) + stone(0, -53, 11)
    tool = shaft(-55, 58, "shadow", 11, pole, "trim", 15)
    guard = p("M21 235 L58 247 L84 214 L112 244 L146 234 L126 305 L85 354 L41 305Z", "gold", INK, 5)
    guard += p("M34 251 L68 260 L84 234 L101 260 L133 250 L115 300 L85 339 L51 300Z", "lining")
    guard += g(brand, 84, 282, 1.3)
    wings = pair(
        _pinion(109, 229, 1.1, -32, "trim")
        + _pinion(108, 233, 0.92, -57, "velvet")
        + _pinion(93, 220, 0.94, -147, "bright")
        + _pinion(119, 220, 1.16, -162, "trim")
        + stone(82, 223, 24)
    )
    return Look(
        tool,
        body,
        crest,
        guard,
        wings,
        {"token": ("flame", 84, 280, 14), "hat": ("glint", 180, 69, 10)},
    )


def _crane():
    return (
        p(
            "M-4 8 L-39 -25 L-5 -11 L4 -34 L12 1 L26 -19 L40 -10 L29 -10 L16 12 L-7 22 L-35 11Z",
            "porcelain",
            INK,
            3,
        )
        + p("M-5 -11 L11 3 L-7 22 L-4 8Z", "gold", INK, 2)
        + l("M-5 -11 L-4 8 L13 4", COPPER, 2)
    )


def folio():
    hat = p("M99 81 Q121 51 135 27 L153 19 Q182 33 208 17 L224 27 L258 81Z", "velvet")
    hat += p("M136 29 Q176 44 222 27 L236 48 Q178 64 123 48Z", "gold", INK, 3)
    hat += feather(221, 69, 0.62, 27) + cap_band("trim", g(_crane(), 180, 71, 0.9))
    body = uniform(
        "L258 336 L203 349 L180 321 L157 349 L102 336",
        pair(
            p("M128 271 L173 282 L151 343 L111 331Z", "porcelain", INK, 3)
            + l("M134 288 L153 292 M130 297 L152 302 M123 313 L143 318", COPPER, 3)
            + p("M158 274 L172 281 L154 335 L151 320 L141 324Z", "bright", INK, 2)
        ),
        l("M117 197 L223 254", GOLD, 12)
        + l("M238 194 L147 261", MILK, 14)
        + l("M237 194 L146 260", COPPER, 3),
        neck=scarf("velvet"),
        style="rolled",
        shoes="cuff",
        buckle=g(_crane(), 180, 261, 0.54),
    )
    brush = p("M-21 -126 Q-50 -153 7 -207 Q0 -178 22 -162 Q34 -147 20 -126Z", "porcelain", INK, 4)
    brush += p("M-19 -160 Q-9 -195 7 -207 Q2 -185 14 -171 L8 -161 L0 -167 L-9 -155Z", NAVY, INK, 2)
    brush += l("M-14 -133 L-7 -147 M3 -132 L4 -154 M13 -133 L14 -146", COPPER, 2.8)
    brush += (
        box(-23, -134, 46, 19, 4, "gold")
        + p("M-18 -115 H18 L10 -77 H-10Z", "trim")
        + stone(0, -101, 10)
    )
    tool = shaft(-89, 66, "wood", 14, brush, "velvet", 16)
    pot = p("M50 246 H112 L134 276 V316 Q80 339 29 316 V278Z", "gold", INK, 5)
    pot += p("M56 250 H105 L124 282 V309 Q83 326 39 309 V282Z", "lining", INK, 3)
    pot += (
        box(54, 220, 53, 22, 5, "wood") + box(46, 238, 70, 14, 4, "gold") + g(_crane(), 81, 289, 0.93)
    )
    back = pair(
        p("M115 160 Q40 244 7 332 L33 330 L43 369 L116 282Z", "trim", INK, 4)
        + p("M55 174 L108 176 L92 306 L43 323Z", "porcelain")
        + box(38, 153, 82, 27, 11, "wood")
        + box(48, 151, 19, 31, 8, "gold")
        + l("M67 192 L61 246 M83 193 L78 226", COPPER, 4)
        + g(_crane(), 62, 320, 1, -14)
    )
    return Look(
        tool, body, hat, pot, back, {"tool": ("glint", 289, 178, 10), "token": ("orbit", 81, 289, 34)}
    )


def _bolt(x, y, s=1):
    return g(
        p("M-2 -28 H18 L4 -4 H15 L-14 29 L-6 4 H-19Z", "gold", INK, 3)
        + l("M2 -22 H9 L-4 0", GLINT, 3),
        x,
        y,
        s,
    )


def volt():
    tip = pair(p("M-6 -97 Q-68 -160 -22 -186 L-26 -145 L-11 -147 L-16 -126 L-1 -117Z", "silver"), 0)
    tip += (
        box(-15, -127, 30, 30, 5, "gold")
        + c(0, -158, 24, "bright", INK, 4)
        + e(-7, -166, 9, 6, GLINT, None)
        + _bolt(3, -156, 0.69)
    )
    tool = shaft(-110, 68, "silver", 15, tip, "lining", 14)
    hat = hood("trim") + pair(
        p("M122 72 L78 54 L108 51 L91 29 L120 42 L117 13 L150 63Z", "silver", INK, 4)
        + stone(118, 55, 7)
    )
    hat += cap_band("velvet", ring(180, 70, 28, "lining", 8) + _bolt(180, 68, 0.74))
    body = uniform(
        "L247 328 L210 311 L180 350 L147 311 L113 328",
        pair(
            p("M127 285 L161 306 L142 303 L121 313Z", "trim", INK, 2.6)
            + l("M132 270 L161 290", AQUA, 4)
        )
        + _bolt(180, 310, 0.96),
        pair(p("M124 212 L163 228 L151 230 L181 254 L120 236Z", "silver", INK, 2.6)),
        style="silver",
        neck=scarf("lining"),
        shoes="plate",
        hand="silver",
        buckle=stone(180, 264, 16),
    )
    token = ring(83, 280, 59, "lining", 16) + c(83, 280, 40, "bright", INK, 3)
    token += g(radial(p("M-3 -38 H3 L0 -24Z", NAVY, None), 8), 83, 280) + c(
        83, 280, 19, "porcelain", INK, 2
    )
    token += pair(box(69, 213, 13, 15, 4, "gold"), 83)
    wings = pair(
        p("M98 194 L38 106 L13 210 L52 286 L22 329 L67 354 L133 266Z", "velvet", INK, 5)
        + p("M38 106 L13 210 L77 196Z", "bright", INK, 3)
        + p("M17 214 L78 202 L52 282Z", "trim", INK, 3)
        + l("M36 114 L66 301 L43 332", GOLD, 4)
        + stone(34, 335, 14)
        + _bolt(53, 194, 0.78)
    )
    return Look(
        tool,
        body,
        hat,
        token,
        wings,
        {"tool": ("current", 305, 123, 32), "token": ("needle", 83, 280, 32)},
    )


def _fan():
    petal = (
        p("M0 0 L-15 -61 Q0 -78 15 -61Z", "trim", INK, 3)
        + l("M0 -4 L0 -58", GOLD, 3)
        + star(0, -51, 6, 4, "gold", 0.45, INK, 1.4)
    )
    return "".join(g(petal, 0, 0, 1, angle) for angle in range(-78, 79, 26)) + c(
        0, 0, 12, "gold", INK, 3
    )


def encore():
    hat = pair(
        p("M123 72 C89 68 69 38 70 17 Q86 35 112 40 L102 17 Q127 33 143 70 Z", "gold", INK, 3.8)
    )
    hat += p("M110 76 Q135 28 180 16 Q231 30 250 76Z", "velvet") + cap_band(
        "trim", g(_fan(), 180, 76, 0.64)
    )
    body = uniform(
        "L265 315 Q209 366 180 323 Q146 364 95 315",
        pair(
            p("M131 274 Q164 302 176 322 Q146 342 108 315Z", "trim", INK, 3)
            + l("M120 311 L141 304 L146 319 L160 315", GOLD, 4)
            + star(137, 318, 9, 4, "porcelain")
        ),
        p("M142 190 L180 248 L219 190Z", "porcelain", INK, 3)
        + pair(l("M122 219 Q147 212 157 241", GOLD, 4)),
        style="puff",
        neck=bow(180, 203, 1.05) + stone(180, 205, 10),
        buckle=g(_fan(), 180, 273, 0.4),
        shoes="cuff",
    )
    baton = p("M-10 -12 Q-6 -136 -2 -207 H2 Q5 -155 10 -12Z", "porcelain", INK, 3.6)
    baton += (
        box(-12, -19, 24, 69, 8, "gold")
        + stone(0, 48, 11)
        + box(-22, -41, 44, 22, 8, "trim")
        + star(0, -190, 23, 4, "gold", 0.35, INK, 3)
    )
    tool = g(baton, 264, 276, 1, 17)
    token = (
        g(_fan(), 82, 307, 0.98, -12)
        + l("M84 313 V339", COPPER, 4)
        + g(p("M0 -12 L7 11 L0 20 L-7 11Z", "gold", INK, 3), 84, 339)
    )
    back = pair(
        p("M138 180 C22 101 6 247 42 292 Q45 339 10 356 Q84 374 129 321Z", "velvet", INK, 5)
        + p("M75 184 Q24 207 52 281 Q93 290 105 268 Q59 238 75 184Z", "trim", INK, 3)
        + l("M40 231 Q39 259 62 286 L32 345 M54 226 L76 281 L57 345", GOLD, 3)
        + bow(70, 279, 0.73)
        + star(41, 339, 12)
    )
    return Look(
        tool, body, hat, token, back, {"tool": ("note", 319, 96, 29), "hat": ("glint", 183, 69, 10)}
    )
