"""Moonfen instruments and the wind fair's cloth, paper and brass."""

from details import feather, kid_pattern, ring, uniform
from ink import (
    GLINT,
    GOLD,
    INK,
    LINE,
    MILK,
    beadrow,
    bow,
    box,
    c,
    e,
    g,
    l,
    leaf,
    p,
    pair,
    radial,
    star,
    stone,
)
from tailoring import Look, cap_band, hood, kid_brim, scarf, shaft


def _moon(x, y, s=1):
    moon = p("M8 -32 C-48 -14 -12 49 27 14 C-5 22 -15 -16 8 -32Z", "gold", INK, 3)
    return g(moon + star(14, -9, 12, fill="bright"), x, y, s, -12)


def lullaby():
    plume = feather(116, 75, 0.66, -36, "silver") + feather(124, 79, 0.62, -20, "trim")
    plume += p("M100 78 Q125 73 154 44 L165 78Z", "gold", INK, 3)
    hat = hood("lining") + pair(plume) + cap_band("trim", _moon(180, 63, 0.9))
    embroidery = pair(
        p(
            "M140 278 Q128 321 113 345 Q147 338 162 313 Q149 347 124 356 L165 344 L178 279Z",
            "trim",
            INK,
            3,
        )
        + l("M149 283 L144 313 L139 320 M157 326 L160 341", MILK, 3)
        + stone(141, 313, 6)
    )
    bib = pair(p("M117 194 Q125 231 181 256 L181 226 L146 202Z", "silver", INK, 3))
    body = uniform(
        "L262 355 Q211 344 180 367 Q155 344 98 355",
        embroidery,
        bib,
        style="trim",
        neck=scarf("velvet"),
        buckle=_moon(180, 263, 0.55),
        shoes="cuff",
        fabric="lining",
    )
    oar = p("M0 -199 Q54 -150 10 -83 L-10 -83 Q-54 -150 0 -199Z", "gold", INK, 5)
    oar += p("M0 -187 Q39 -146 0 -94 Q-39 -146 0 -187Z", "trim", INK, 3)
    oar += _moon(0, -141, 0.68) + box(-13, -92, 26, 18, 4, "silver") + stone(0, -84, 8)
    tool = shaft(-87, 66, "lining", 12, oar)
    # Both lyre arms wrap the soundboard. Each string runs up to its own peg.
    strings = "".join(
        l(f"M{x} 245 V310", GOLD, 2.4) + c(x, 246, 3.2, "gold", INK, 1.5)
        for x in range(60, 112, 10)
    )
    arms = p("M82 309 Q40 306 53 269 Q66 229 26 227 Q45 243 34 269 Q17 321 83 327Z", "gold")
    arms += stone(42, 248, 7) + leaf(42, 249, 0.84, -44, "trim")
    lyre = box(36, 242, 96, 10, 4, "wood") + strings + pair(arms, 84)
    lyre += p("M40 288 Q84 315 128 288 L119 318 Q84 345 49 318Z", "velvet") + _moon(84, 312, 0.6)
    veil = p("M153 157 C85 194 87 302 24 369 Q78 344 58 399 Q139 357 168 296Z", "lining", INK, 5)
    veil += p("M123 173 Q95 309 31 349 Q83 325 76 363 Q114 312 121 262Z", "trim", INK, 3)
    veil += l("M119 202 Q93 304 62 321", GOLD, 4) + beadrow([(86, 310), (79, 320), (69, 329)])
    return Look(
        tool,
        body,
        hat,
        lyre,
        pair(veil),
        {"tool": ("firefly", 300, 128, 29), "token": ("note", 76, 229, 29)},
    )


def _quill(x, y, s, angle):
    wing = p("M0 0 L-19 -8 L-36 -42 L-22 -38 L-47 -67 L-50 -114 Q-18 -95 0 -56Z", "velvet")
    wing += p("M-45 -104 L-7 -47 L-34 -57 L-10 -32 L-4 -12 L-42 -70Z", "gold", INK, 2.6)
    wing += l("M-34 -79 L-13 -43", MILK, 2.5)
    return g(wing, x, y, s, angle)


def kestrel():
    cap = p("M85 75 L118 28 Q148 13 257 54 L268 88 L151 91Z", "velvet")
    cap += _quill(129, 77, 0.67, -14) + cap_band("lining", star(180, 72, 24, 8, inner=0.64))
    hat = cap + stone(180, 72, 12) + p("M183 90 Q241 71 275 92 Q240 102 183 90Z", "gold", INK, 3)
    folds = pair(
        p("M122 276 L161 271 L137 329 L106 343Z", "trim", INK, 3)
        + l("M139 277 L119 324", GOLD, 3.5)
    )
    bib = pair(p("M124 212 L175 232 L175 248 L133 233Z", "gold", INK, 2.7))
    bib += pair(l("M134 240 L172 254", GOLD, 3))
    body = uniform(
        "L254 331 L216 318 L180 341 L143 318 L106 331",
        folds,
        bib,
        neck=scarf("porcelain"),
        shoes="plate",
        hand="gold",
        buckle=star(180, 267, 17, 8),
    )
    falcon = p("M0 -183 L52 -127 L17 -131 L0 -83 L-17 -131 L-52 -127Z", "trim", INK, 4)
    falcon += pair(
        p("M-4 -172 L-39 -135 L-22 -139 L-15 -151 L-16 -139 L-4 -127Z", "gold", INK, 2.4), 0
    )
    falcon += p("M-9 -142 L2 -155 L15 -146 L8 -144 L0 -109Z", "porcelain", INK, 2.5) + c(
        1, -146, 2, INK, None
    )
    falcon += p("M10 -112 C48 -99 5 -91 39 -58 Q12 -62 18 -85 Q26 -97 8 -101Z", "trim", INK, 3)
    tool = shaft(-139, 87, "trim", 11, falcon)
    reel = ring(79, 278, 60, "velvet", 16)
    spokes = p("M-7 -13 L-13 -39 Q0 -46 13 -39 L7 -13Z", "gold", INK, 2)
    reel += radial(spokes, 5, 79, 278) + stone(79, 278, 17)
    reel += (
        l("M78 278 L97 295", INK, 10) + l("M78 278 L97 295", MILK, 5) + stone(98, 296, 9, "trim")
    )
    wing = _quill(114, 245, 1.08, -22) + _quill(118, 275, 1.03, -26) + _quill(116, 305, 0.96, -29)
    wing += p("M105 253 Q116 328 55 382 Q80 373 106 351 L105 378 L149 296Z", "trim") + l(
        "M121 287 L100 341 L77 364", GOLD, 4
    )
    return Look(
        tool,
        body,
        hat,
        reel,
        pair(wing),
        {"tool": ("rays", 291, 134, 27), "token": ("glint", 58, 245, 14)},
    )


def _petals(x, y, s=1):
    petal = p("M0 9 Q-20 2 0 -29 Q20 2 0 9Z", "trim", LINE, 3) + l("M0 1 V-16", MILK, 2.5)
    return g(
        pair(g(petal, angle=-67) + g(petal, angle=-36), 0) + petal + c(0, 7, 8, "bright", LINE, 2),
        x,
        y,
        s,
    )


def lotus():
    frog = e(180, 60, 78, 38, "velvet", LINE, 4)
    frog += pair(
        c(138, 36, 23, "velvet", LINE, 4)
        + c(138, 36, 15, MILK, LINE, 2)
        + c(141, 37, 10, INK, None)
        + c(138, 33, 3.5, GLINT, None)
    )
    hat = frog + kid_brim("velvet") + l("M157 62 Q180 83 203 62", LINE, 4)
    hat += pair(e(143, 61, 10, 5, "@accent", None)) + _petals(237, 76, 0.85)
    bib = p(
        "M117 242 Q142 283 160 256 Q180 274 200 256 Q218 283 243 242 L256 324 Q181 368 104 324Z",
        "porcelain",
        LINE,
        3.5,
    )
    body = kid_pattern("M100 321 Q176 382 260 321", bib, _petals(0, 13, 1.45), neck="bright")
    body += pair(leaf(165, 313, 0.78, -81, "velvet")) + bow(180, 242, 0.71, "trim")
    # The neck and frets are behind the round soundboard.
    neck = box(273, 190, 25, 87, 4, "wood", LINE) + box(267, 166, 37, 43, 11, "bright", LINE)
    neck += l("M276 221 H294 M276 233 H294", MILK, 3)
    neck += pair(c(263, 181, 6, "trim", LINE, 2) + c(263, 197, 6, "trim", LINE, 2), 285.5)
    banjo = neck + ring(285, 281, 51, "porcelain") + e(285, 278, 17, 21, "lining", LINE, 3)
    banjo += l("M279 186 V304 M285 186 V304 M291 186 V304", GOLD, 2.7)
    banjo += (
        box(267, 301, 36, 9, 3, "wood", LINE, 2) + _petals(286, 186, 0.7) + _petals(318, 298, 0.81)
    )
    duck = p(
        "M39 278 Q79 255 114 282 Q130 281 128 267 Q143 317 76 319 Q21 319 39 278Z",
        "bright",
        LINE,
        4,
    )
    duck += c(66, 258, 33, "bright", LINE, 4) + p(
        "M53 265 Q13 252 21 269 Q31 282 52 273Z", "#ff963f", LINE, 3
    )
    duck += c(58, 253, 6, INK, None) + c(56, 251, 2.7, GLINT, None) + e(68, 264, 8, 4, "trim", None)
    duck += p("M67 290 Q84 279 106 291 Q80 314 67 290Z", "gold", LINE, 2.5) + _petals(88, 240, 0.62)
    reeds = l("M93 301 L49 173 M79 269 L38 225", "#266755", 8)
    reeds += g(box(-11, -32, 22, 64, 11, "wood", LINE) + l("M-4 -24 V-9", MILK, 3), 48, 166, 1, -18)
    reeds += g(box(-11, -26, 22, 52, 11, "bright", LINE), 37, 209, 1, -27)
    reeds += p("M86 316 Q36 316 18 247 Q52 274 53 289 L52 253 Q91 268 108 319Z", "velvet", LINE, 4)
    back = box(60, 218, 235, 119, 26, "trim", LINE) + pair(reeds + _petals(65, 322, 1.21))
    return Look(
        g(g(banjo, -285, -281), 285, 281, 1, 15),
        body,
        hat,
        duck,
        back,
        {"tool": ("note", 319, 178, 18), "token": ("bubbles", 57, 233, 29)},
    )


def _cloud(x, y, s, angle=0):
    puff = p(
        "M-39 15 C-65 11 -58 -22 -34 -17 Q-7 -58 16 -22 Q47 -35 43 -8 C65 -1 49 26 32 20 Q8 35 -14 19 Q-30 30 -39 15Z",
        "porcelain",
        LINE,
        3,
    )
    return g(puff + l("M-25 -12 Q-15 -28 0 -23", GLINT, 4), x, y, s, angle)


def whirl():
    cap = (
        hood("trim")
        + kid_brim("lining")
        + pair(l("M142 38 L125 80", MILK, 7))
        + box(106, 53, 148, 14, 5, "gold", LINE)
    )
    lens = e(146, 58, 32, 27, "gold", LINE, 4) + e(146, 59, 25, 20, "bright", LINE, 3)
    lens += l("M128 63 L147 44 M140 69 L158 51", GLINT, 5)
    hat = cap + pair(lens) + bow(246, 84, 0.73, "trim")
    bib = l("M180 246 V347", LINE, 8) + l("M180 246 V347", GOLD, 4)
    bib += pair(
        box(113, 282, 55, 42, 8, "trim", LINE)
        + p("M113 282 L168 282 L151 299 H127Z", "bright", LINE, 3)
        + c(141, 292, 5, "gold", LINE, 2)
    )
    body = kid_pattern(
        "M100 321 Q111 349 180 346 Q252 349 260 321", bib, star(0, -26, 13, 5), neck="porcelain"
    )
    body += bow(180, 244, 0.85, "trim")
    # Folded cloth pinwheel with a pompom at the shared pin.
    cloth = p("M0 0 Q-22 -9 -13 -48 Q11 -46 20 -38Z", "trim", LINE, 3)
    cloth += p("M-13 -48 Q10 -23 0 0 L20 -38Z", "bright", LINE, 2.5)
    toy = g(
        box(-7, -4, 14, 84, 6, "wood", LINE)
        + bow(0, 57, 0.79, "bright")
        + radial(cloth, 4)
        + stone(0, 0, 11),
        300,
        262,
        1,
        14,
    )
    plane = box(107, 244, 16, 45, 8, "trim", LINE) + e(90, 274, 28, 15, "gold", LINE)
    plane += pair(box(57, 253, 6, 41, 2, "wood", LINE, 2), 76)
    plane += p("M27 272 Q46 248 78 258 L130 272 L126 287 L52 296 Q23 290 27 272Z", "trim", LINE)
    plane += box(36, 239, 79, 14, 7, "bright", LINE) + box(40, 290, 66, 14, 7, "bright", LINE)
    plane += c(58, 307, 11, "lining", LINE) + c(58, 307, 5, "gold", LINE, 2) + star(80, 275, 12, 5)
    plane += c(34, 275, 14, "gold", LINE) + stone(34, 275, 6)
    trail = pair(
        p("M130 220 Q48 191 58 356 L38 335 L25 361 Q13 130 123 166Z", "bright", LINE)
        + p("M130 209 Q52 159 35 328 Q17 131 122 175Z", "trim", LINE, 2.3)
    )
    back = trail + pair(_cloud(79, 185, 1.08, -17) + star(53, 226, 13, 5))
    return Look(
        toy,
        body,
        hat,
        plane,
        back,
        {"tool": ("glint", 326, 239, 11), "token": ("propeller", 34, 275, 26)},
    )
