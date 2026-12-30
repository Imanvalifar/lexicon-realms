"""The courtyard, tiled garden, airship dock, berry mill, moonlit hollow and winter railway."""

from ink import (
    INK,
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
    beadrow,
    face,
    leaf,
    flower,
    bow,
)
from tailoring import Look, hood, scarf, kid_brim, cap_band, shaft
from details import kid_pattern, stitch_button, ring, uniform, buttons


def _blossoms(x, y, s, a):
    sprig = l("M0 0 Q19 32 3 85 M1 19 L-25 21 M3 20 L35 19", COPPER, 3)
    sprig += leaf(4, 10, 1, -55, "#48864a") + leaf(4, 11, 1, 56, "#87b756")
    for u, v, r in [
        (-15, 25, 14),
        (12, 21, 15),
        (28, 36, 13),
        (-3, 42, 17),
        (14, 55, 15),
        (1, 70, 12),
        (6, 85, 8),
    ]:
        sprig += flower(u, v, r, 5, "trim" if v % 2 else "bright")
    return g(sprig, x, y, s, a)


def wisteria():
    crown = pair(
        p("M180 68 L88 27 L121 73 L109 80 L165 88Z", "gold", INK, 3.6)
        + leaf(151, 67, 1.18, -30, "silver")
    )
    crown += cap_band("velvet", flower(180, 62, 33, 7, "trim")) + pair(_blossoms(100, 55, 0.51, 12))
    staff = pair(p("M-9 -88 Q-67 -165 -6 -186 Q-42 -147 -1 -121Z", "gold", INK, 4), 0)
    staff += (
        flower(0, -160, 33, 7, "bright")
        + leaf(0, -99, 1.25, -34, "velvet")
        + leaf(0, -100, 1.3, 39, "trim")
    )
    staff += _blossoms(27, -159, 0.8, 7)
    rod = shaft(-105, 65, "wood", 13, staff, "velvet")
    coat = uniform(
        "L263 346 L209 328 L180 366 L151 328 L97 346",
        pair(p("M143 279 L169 289 L119 333Z", "porcelain", INK, 3) + _blossoms(138, 277, 0.53, 23)),
        pair(l("M121 220 Q172 264 173 230 M118 225 Q156 264 170 241", GOLD, 3)),
        neck=scarf("porcelain"),
        style="leaf",
        shoes="cuff",
        buckle=flower(180, 265, 20, 6, "trim"),
    )
    guard = p(
        "M28 260 Q27 230 84 217 Q136 230 138 258 Q129 309 84 352 Q29 302 28 260Z", "silver", INK, 4.6
    )
    guard += p(
        "M40 259 Q39 239 84 227 Q127 240 127 259 Q122 297 84 338 Q43 297 40 259Z", "velvet", INK, 3
    )
    guard += _blossoms(80, 241, 0.99, -5)
    cape = pair(
        p(
            "M131 181 Q36 184 16 338 L48 321 L32 368 Q73 354 85 332 L98 373 L136 290Z",
            "velvet",
            INK,
            5,
        )
        + l("M112 200 Q49 247 38 315 M65 324 L99 220 M97 336 L112 297", GOLD, 3.5)
        + _blossoms(62, 180, 0.84, 18)
        + _blossoms(52, 295, 0.59, 13)
    )
    return Look(
        rod, coat, crown, guard, cape, {"tool": ("bee", 302, 120, 22), "token": ("moth", 86, 272, 33)}
    )


def _tile(x, y, s):
    motif = star(0, 0, 42, 8, "gold", 0.78, INK, 3)
    motif += star(0, 0, 35, 8, "bright", 0.73, INK, 2)
    motif += radial(p("M0 -30 L6 -12 L0 0 L-6 -12Z", "velvet", INK, 1.7), 8)
    return g(motif + stone(0, 0, 11, "trim"), x, y, s)


def azure():
    hat = p("M96 85 Q71 38 126 30 L185 12 Q249 22 266 58 L254 84Z", "velvet")
    hat += p("M105 77 Q199 62 239 26 Q254 29 265 56 L165 85Z", "porcelain", INK, 3)
    hat += l("M105 66 Q171 54 222 27 M114 49 L183 24", AQUA, 3)
    hat += cap_band("trim", _tile(180, 65, 0.9))
    body = uniform(
        "L253 359 L191 346 L180 317 L169 346 L107 359",
        pair(
            p("M124 272 L151 276 L134 352 L107 359Z", "trim", INK, 3)
            + _tile(141, 312, 0.46)
            + l("M165 275 L151 344", GOLD, 4)
        ),
        pair(p("M122 195 L160 209 L170 242 L141 241Z", "porcelain", INK, 2) + _tile(148, 226, 0.42)),
        style="velvet",
        neck=scarf("trim"),
        buckle=_tile(180, 262, 0.51),
        hand="gold",
        shoes="gold",
    )
    rose = (
        radial(e(0, -21, 16, 24, "trim", INK, 3), 6)
        + radial(e(0, -11, 11, 16, "bright", INK, 2), 5)
        + stone(0, 0, 11)
    )
    staff = (
        g(rose, 0, -141, 0.92)
        + p("M-8 -86 L-38 -136 L0 -108 L38 -136 L8 -86Z", "gold", INK, 4)
        + _tile(0, -105, 0.42)
    )
    tool = shaft(-95, 65, "gold", 15, staff, "velvet")
    pitcher = p("M109 261 C149 232 153 295 104 299 L106 285 Q139 279 126 264 L108 273Z", "gold")
    pitcher += p("M70 277 Q37 275 33 242 L12 234 Q21 288 62 305Z", "gold", INK, 4)
    pitcher += p("M55 323 Q31 280 69 263 L68 238 H100 L99 262 Q143 279 110 323Z", "bright")
    pitcher += (
        box(54, 316, 63, 13, 5, "gold")
        + box(58, 231, 53, 15, 6, "gold")
        + _tile(85, 289, 0.63)
        + stone(84, 224, 10)
    )
    back = pair(
        p("M126 190 L12 152 L41 215 L22 304 L46 284 L60 343 L81 295 L116 356Z", "trim", INK, 4)
        + p("M32 175 L94 207 L65 311 L41 262 L51 209Z", "velvet", INK, 3)
        + _tile(59, 214, 0.78)
        + _tile(67, 268, 0.45)
        + beadrow([(59, 345), (59, 354), (59, 363)], 4)
    )
    return Look(
        tool,
        body,
        hat,
        pitcher,
        back,
        {"tool": ("rays", 300, 140, 35), "token": ("glint", 85, 289, 12)},
    )


def zephyr():
    hat = hood("leather") + p("M101 48 L259 48 V75 H101Z", "trim")
    lens = ring(134, 60, 33, "bright", 10) + l("M122 50 L134 43 M123 65 L144 48", MILK, 4)
    hat += pair(lens) + box(161, 51, 38, 21, 6, "gold") + pair(c(119, 85, 6, "silver"))
    body = uniform(
        "L243 303 L185 323 L180 304 L171 323 L117 303",
        pair(box(133, 278, 31, 24, 4, "leather", INK, 3) + l("M136 286 H160", GOLD, 3)),
        buttons() + pair(l("M138 208 L150 256", COPPER, 7)),
        style="epaulet",
        neck=scarf("trim"),
        buckle=stone(180, 262, 15),
        shoes="cuff",
        fabric="leather",
    )
    telescope = (
        box(-12, -87, 24, 148, 6, "wood")
        + box(-17, -144, 34, 79, 5, "velvet")
        + box(-21, -176, 42, 57, 6, "gold")
    )
    telescope += box(-26, -181, 52, 15, 7, "leather") + e(0, -179, 22, 7, "bright", INK, 3)
    telescope += (
        l("M-12 -157 V-130 M-9 -112 V-92", GLINT, 4)
        + box(-16, -58, 32, 13, 4, "gold")
        + box(-14, 45, 28, 18, 6, "gold")
    )
    tool = g(telescope, 265, 273, 1, 17)
    token = p(
        "M22 242 L65 230 L100 243 L141 230 L135 312 L98 331 L62 316 L26 331Z", "porcelain", INK, 4.2
    )
    token += p("M65 230 L100 243 L98 331 L62 316Z", "gold", INK, 2.4)
    token += l("M38 293 Q77 216 123 278 M34 307 Q68 246 112 302", COPPER, 2.5)
    token += star(80, 276, 37, 8, "trim", 0.27, INK, 2.5) + stone(80, 276, 12)
    wings = pair(
        p("M98 261 Q7 219 17 143 L143 177Z", "porcelain", INK, 5)
        + p("M18 143 L136 180 L112 206 L29 180Z", "trim", INK, 3.2)
        + l("M27 158 L116 239 M73 174 L50 211", COPPER, 4)
        + p("M39 213 L113 222 L96 337 L33 318Z", "velvet", INK, 4)
        + box(37, 307, 55, 16, 4, "gold")
        + box(49, 325, 35, 32, 6, "leather")
        + ring(77, 208, 47, "shadow", 12)
    )
    wings += radial(e(0, -17, 9, 17, "gold", INK, 3), 3, 283, 208) + stone(283, 208, 9)
    return Look(
        tool,
        body,
        hat,
        token,
        wings,
        {"back": ("propeller", 77, 208, 32), "tool": ("glint", 317, 101, 12)},
    )


def _berry(x, y, s, a=0):
    fruit = p("M0 -26 Q51 -48 32 -2 Q23 24 0 36 Q-26 25 -33 -6 Q-44 -43 0 -26Z", "velvet", LINE, 3.8)
    fruit += p(
        "M-2 -31 L-20 -44 L-18 -32 L-34 -32 L-17 -18 L0 -23 L18 -18 L30 -34 L17 -30 L20 -41Z",
        "trim",
        LINE,
        3,
    )
    fruit += beadrow([(-18, -10), (0, -10), (18, -10), (-11, 4), (10, 4), (0, 17)], 2.3, MILK)
    return g(fruit, x, y, s, a)


def shortbread():
    hat = hood("velvet") + kid_brim("porcelain") + _berry(177, 56, 1.0, 9)
    hat += pair(leaf(145, 69, 1, -67, "trim") + flower(137, 59, 13, 5, "porcelain"))
    jacket = kid_pattern(
        "M100 314 Q107 334 133 326 Q148 355 179 339 Q211 355 228 326 Q258 336 260 314",
        p("M142 239 H220 L232 325 Q177 342 128 325Z", "porcelain", LINE, 3)
        + pair(l("M149 247 L134 218 M141 316 L161 319", LINE, 3)),
        _berry(0, 0, 0.82),
        neck="trim",
    )
    basket = l("M42 273 Q31 198 80 229 Q119 210 118 272", LINE, 11) + l(
        "M42 273 Q31 198 80 229 Q119 210 118 272", GOLD, 5
    )
    basket += _berry(56, 260, 0.72, -22) + _berry(106, 253, 0.64, 19) + _berry(81, 248, 0.67)
    basket += p("M26 266 H137 L123 317 Q80 339 39 317Z", "wood", LINE, 4) + box(
        23, 261, 117, 13, 6, "gold", LINE, 3
    )
    basket += l(
        "M37 285 H128 M39 298 H123 M49 311 H114 M54 276 L60 320 M77 276 V319 M107 276 L98 318",
        GOLD,
        3,
    ) + flower(83, 295, 21, 5, "porcelain")
    pie = (
        c(0, 0, 43, "gold", LINE, 4)
        + radial(c(0, -37, 7, "porcelain", LINE, 2), 14)
        + c(0, 0, 34, "velvet", LINE, 3)
        + l(
            "M-19 -22 L17 23 M-27 -7 L-4 23 M-2 -28 L26 8 M3 -24 L-26 9 M25 -10 L-3 22 M22 4 L9 21",
            GOLD,
            6,
        )
        + face(0, 3, 1.1)
    )
    wings = pair(
        p(
            "M139 218 C83 115 -4 173 22 233 Q29 254 51 250 C-12 293 33 349 88 307 Q121 277 139 218Z",
            "trim",
            LINE,
            4,
        )
        + l("M38 193 Q60 174 116 238 L34 220 M46 311 L119 243", MILK, 4)
        + _berry(51, 217, 0.64, -22)
        + flower(49, 293, 20, 5, "porcelain")
    )
    return Look(
        g(pie, 294, 274, 1.07, 8),
        jacket,
        hat,
        basket,
        wings,
        {"tool": ("steam", 291, 236, 22), "hat": ("bee", 192, 42, 21)},
    )


def _toadstool(x, y, s):
    stem = p("M-12 -6 Q-32 42 0 37 Q32 41 13 -6Z", "porcelain", LINE, 3.3) + face(0, 17, 0.72)
    cap = p(
        "M-43 -6 Q-35 -43 0 -40 Q37 -42 44 -6 C47 15 28 5 0 3 Q-48 11 -43 -6Z", "velvet", LINE, 3.5
    )
    cap += pair(c(-22, -11, 7, "porcelain", None), 0) + c(2, -26, 10, "porcelain", None)
    return g(stem + cap, x, y, s)


def glowcap():
    hat = p(
        "M85 69 Q103 14 177 13 Q257 13 276 73 Q274 95 245 79 Q170 59 105 83 Q80 88 85 69Z",
        "velvet",
        LINE,
        4,
    )
    hat += pair(
        e(122, 54, 12, 13, "porcelain", None)
        + c(144, 34, 8, "porcelain", None)
        + c(159, 57, 7, "porcelain", None)
    ) + c(195, 36, 15, "porcelain", None)
    hat += p("M100 81 Q175 50 260 80 L252 96 Q180 77 111 98Z", "porcelain", LINE, 3.5) + flower(
        231, 71, 21, 6, "bright"
    )
    jacket = kid_pattern(
        "M100 323 L124 337 L141 325 L180 349 L218 325 L238 337 L260 323",
        pair(
            leaf(145, 311, 0.96, -28, "trim")
            + c(122, 261, 7, "porcelain", None)
            + c(135, 272, 4, "porcelain", None)
        ),
        _toadstool(0, 4, 0.74),
        base="trim",
        neck="bright",
    )
    lantern = (
        l("M-24 -21 Q0 -73 24 -21", LINE, 4)
        + box(-34, -26, 68, 77, 17, "bright", LINE, 3.5)
        + box(-33, -37, 66, 16, 6, "gold", LINE, 3)
    )
    lantern += pair(l("M-25 -12 V35", MILK, 3), 0) + box(-31, 43, 62, 13, 6, "gold", LINE, 3)
    pack = pair(
        e(60, 223, 47, 55, "bright", LINE, 4)
        + e(54, 296, 38, 47, "trim", LINE, 4)
        + l("M24 193 L98 263 L28 291 M25 229 L90 258 L35 325", MILK, 4)
        + c(32, 208, 8, "gold", LINE, 2)
        + star(55, 316, 14, 5, "gold", 0.5, LINE)
    )
    return Look(
        g(lantern, 288, 276, 1, 8),
        jacket,
        hat,
        _toadstool(74, 276, 1.19),
        pack,
        {"tool": ("firefly", 286, 286, 13), "hat": ("glint", 232, 70, 10)},
    )


def _engine():
    cab = (
        box(-45, -26, 42, 56, 4, "velvet", LINE, 3)
        + box(-48, -37, 48, 12, 4, "gold", LINE, 3)
        + box(-37, -18, 23, 25, 5, "bright", LINE, 2)
    )
    engine = (
        box(15, -29, 16, 25, 3, "trim", LINE, 3)
        + box(9, -29, 28, 9, 3, "gold", LINE, 3)
        + box(-4, -10, 46, 36, 4, "trim", LINE, 3)
        + box(32, -13, 12, 43, 5, "gold", LINE, 3)
    )
    base = box(-50, 17, 103, 15, 4, "velvet", LINE, 3) + pair(
        c(-30, 30, 14, "shadow", LINE, 3) + c(-30, 30, 6, "silver", LINE, 2), 0
    )
    return cab + engine + base + l("M-30 30 L30 30", GOLD, 4)


def whistle():
    hat = (
        p("M102 71 Q85 27 113 22 Q186 9 248 26 Q272 32 257 79Z", "velvet", LINE, 4)
        + pair(l("M135 22 L145 68 M147 21 L157 64", MILK, 3))
        + kid_brim("trim")
    )
    hat += g(_engine(), 183, 57, 0.65)
    jacket = kid_pattern(
        "M100 328 L149 342 L180 319 L211 342 L260 328",
        pair(
            box(119, 266, 29, 43, 4, "trim", LINE, 3)
            + l("M120 293 H148 M161 244 V319", GOLD, 4)
            + c(128, 278, 4, "gold", LINE, 1.5)
        ),
        bow(0, -48, 0.82, "trim") + stitch_button(0, 1, 10, "gold") + stitch_button(0, 23, 8, "gold"),
        neck="porcelain",
    )
    time = (
        ring(78, 279, 47, "porcelain", 12)
        + c(78, 279, 3, "gold", LINE, 2)
        + box(64, 218, 28, 16, 6, "gold", LINE, 3)
    )
    time += radial(p("M0 -34 V-29", LINE, LINE, 2.6), 12, 78, 279)
    bag = pair(
        p("M114 220 L57 164 L47 168 L64 210 L23 222 L16 308 Q42 340 114 310Z", "leather", LINE, 4)
        + box(8, 224, 78, 85, 11, "trim", LINE, 4)
        + box(13, 261, 65, 17, 4, "gold", LINE, 3)
        + star(44, 268, 19, 5, "bright", 0.54, LINE, 3)
        + c(25, 324, 12, "shadow", LINE)
        + c(25, 324, 5, "silver", LINE)
    )
    return Look(
        g(_engine(), 289, 271, 1.04, 8),
        jacket,
        hat,
        time,
        bag,
        {"tool": ("steam", 322, 245, 32), "token": ("clock", 78, 279, 31)},
    )
