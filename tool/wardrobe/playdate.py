"""Plush toys, recital costumes and soft accessories for the animal rigs.
The fitted chest starts under the chin. Leave room for the trunk at y=235.
"""

from ink import (
    BLUSH,
    GLINT,
    GOLD,
    INK,
    LINE,
    MILK,
    bow,
    box,
    c,
    e,
    face,
    flower,
    g,
    heart,
    l,
    leaf,
    p,
    pair,
    star,
    stone,
)
from tailoring import Look, kid_coat, kid_collar

CREAM = "#fff6df"
BLUSH_PINK = "#ff9fb7"
SKY = "#75d9ff"
GREEN = "#63b981"
LILAC = "#bd93ef"


def _bib(color="porcelain", sleeve="velvet"):
    return pair(
        p("M120 212 Q82 210 64 257 L103 275 L128 244Z", sleeve, LINE, 4)
        + l("M76 251 L102 263", GLINT, 3.6)
    ) + p("M107 266 L113 211 L247 211 L253 266 Q176 289 107 266Z", color, LINE, 4)


def _strap(x, y, span, drop, edge=LINE):
    d = f"M{x - span} {y + drop} Q{x - span} {y} {x} {y} Q{x + span} {y} {x + span} {y + drop}"
    return l(d, edge, 11) + l(d, MILK, 5)


def _berries(x, y, s=1, smile=True):
    cherries = l("M-23 0 Q-5 -20 -2 -48 Q13 -27 21 0", LINE, 8)
    cherries += l("M-23 0 Q-5 -20 -2 -48 Q13 -27 21 0", GREEN, 4)
    cherries += leaf(1, -43, 0.94, 83, "trim")
    for a, b in [(-20, 6), (20, 12)]:
        cherries += c(a, b, 23, "velvet", LINE, 3.6)
        cherries += e(a - 8, b - 13, 6, 3, CREAM, None)
        if smile:
            cherries += face(a, b + 4, 0.72)
    return g(cherries, x, y, s)


def jubilee():
    skirt = p(
        "M112 257 L248 257 Q287 283 295 334 Q291 354 259 349 Q239 365 211 357 Q180 374 147 357 Q122 365 101 349 Q69 354 65 334 Q78 282 112 257Z",
        "porcelain",
        LINE,
        4,
    )
    skirt += p("M113 252 H247 Q285 282 287 334 Q184 366 73 334 Q84 284 113 252Z", "velvet", LINE, 4)
    skirt += pair(
        p("M135 266 L111 341 L129 345 L151 265Z", "@welt", None)
        + l("M160 272 L148 340", "#ff9c92", 4)
    )
    for x, y in [
        (112, 291),
        (145, 285),
        (180, 290),
        (215, 285),
        (248, 291),
        (94, 320),
        (129, 326),
        (162, 317),
        (199, 317),
        (231, 326),
        (266, 320),
    ]:
        skirt += c(x, y, 7.1, CREAM, None)
    dress = _bib() + skirt + kid_collar("velvet")
    dress += p("M103 246 Q180 265 257 246 L262 267 Q180 286 98 267Z", "trim", LINE, 4)
    dress += bow(180, 262, 1.1, "trim") + heart(180, 260, 0.68, "bright")
    loops = p("M-8 -9 C-76 -65 -82 -28 -69 13 Q-63 40 -7 15Z", "velvet", LINE, 4)
    loops += l("M-59 -27 L-54 23 M-38 -21 L-34 20 M-68 -14 L-27 -7 M-66 8 L-24 9", "#ffbabc", 6)
    loops += l("M-51 -32 L-49 25 M-65 16 L-36 16", CREAM, 2.5)
    hat = g(pair(loops, 0) + box(-15, -21, 30, 43, 11, "velvet", LINE, 4), 181, 56, angle=-8)
    hat += _berries(182, 68, 0.57, False)
    cake = _strap(76, 244, 30, 42) + p("M28 282 L123 280 L122 332 L27 331Z", "bright", LINE, 4)
    cake += l("M30 306 L120 306", CREAM, 13)
    cake += p(
        "M26 277 L55 253 Q105 250 127 276 L126 291 Q115 310 104 289 L66 289 Q50 310 43 289 L27 291Z",
        "porcelain",
        LINE,
        3.4,
    )
    cake += c(75, 260, 13, "velvet", LINE, 3) + face(76, 312, 0.9)
    back = pair(
        p("M162 255 Q90 294 27 356 L64 346 L74 382 Q87 333 162 305Z", "bright", LINE, 4)
        + p("M149 224 C39 142 1 207 38 302 Q88 315 161 257Z", "velvet", LINE, 4.6)
        + l("M33 221 Q67 184 129 242 M45 283 L86 264", "#ffbcc7", 6)
        + c(53, 233, 8, CREAM, None)
        + c(47, 262, 8, CREAM, None)
    )
    return Look(
        _berries(293, 284, 1.17),
        dress,
        hat,
        cake,
        back,
        {"tool": ("hearts", 322, 244, 40), "hat": ("glint", 171, 69, 10)},
    )


def biscuit():
    jumper = kid_coat("M99 321 Q103 349 180 353 Q258 349 261 321", "velvet", "velvet")
    jumper += p("M100 310 Q180 338 260 310 L263 336 Q185 371 97 336Z", "trim", LINE, 4)
    jumper += "".join(
        l(f"M{x} {329 - abs(180 - x) // 5} v14", CREAM, 3) for x in range(110, 258, 13)
    )
    jumper += pair(
        p("M108 224 Q105 258 178 275 L181 245 L139 224Z", "porcelain", LINE, 3)
        + box(108, 277, 42, 39, 10, "bright", LINE, 3)
        + l("M114 286 L143 286", CREAM, 4)
        + heart(129, 301, 0.48, "porcelain")
        + p("M66 239 L106 255 L97 279 L58 261Z", "trim", LINE, 3.6)
    )
    jumper += (
        l("M180 251 V326", "@welt", 6)
        + c(180, 282, 7, "gold", LINE, 2.5)
        + c(180, 308, 7, "gold", LINE, 2.5)
    )
    hat = p("M103 87 Q107 18 181 24 Q250 23 258 87 Q185 67 103 87Z", "velvet", LINE, 4)
    hat += pair(
        p("M131 36 C72 9 45 64 83 104 C93 111 112 106 107 86 Q96 53 131 58Z", "velvet", LINE, 4)
        + l("M110 43 Q78 31 91 90", BLUSH_PINK, 10)
    )
    hat += p("M104 72 Q177 51 256 72 L251 94 Q180 77 109 94Z", "porcelain", LINE, 4)
    hat += face(180, 58, 1.15) + bow(225, 73, 0.66, "bright")
    toy = pair(e(-25, 29, 16, 13, "porcelain", LINE, 3.5), 0)
    toy += e(0, 17, 28, 24, "velvet", LINE, 3)
    toy += pair(
        e(-17, -44, 13, 30, "porcelain", LINE, 3.5) + e(-17, -45, 6, 20, BLUSH_PINK, None), 0
    )
    toy += e(0, -15, 39, 34, "porcelain", LINE, 4) + face(0, -12, 1.25) + bow(0, 16, 0.73, "trim")
    toy = g(toy, 292, 302, 1.03, 10)
    cookie = c(73, 278, 47, "bright", LINE, 4) + c(73, 278, 39, "none", MILK, 3)
    for x, y in [(43, 269), (69, 250), (94, 258), (100, 296), (63, 307), (45, 290)]:
        cookie += c(x, y, 5, LINE, None)
    cookie += face(73, 277, 1.08)
    wrap = pair(
        p(
            "M178 216 Q87 184 52 280 Q35 322 18 332 Q27 383 96 370 Q139 329 178 216Z",
            "velvet",
            LINE,
            4,
        )
        + l("M31 345 Q67 369 110 332 M45 331 Q70 347 83 327", "#f4d9ff", 5)
        + heart(61, 352, 0.77, "bright")
    )
    return Look(
        toy,
        jumper,
        hat,
        cookie,
        wrap,
        {"tool": ("hearts", 330, 272, 30), "token": ("glint", 51, 248, 10)},
    )


def minnow():
    skirt = p(
        "M131 231 L229 231 L272 319 Q273 349 234 345 Q212 372 179 352 Q146 371 123 344 Q76 348 88 317Z",
        "trim",
        LINE,
        4,
    )
    skirt += pair(
        p("M104 263 Q68 274 66 327 Q124 329 142 275Z", "bright", LINE, 4)
        + l("M83 314 L111 282", CREAM, 4)
    )
    for n in range(3):
        skirt += g(
            p(
                "M-67 0 Q-48 39 -27 9 Q0 45 27 9 Q52 39 67 0 L60 -21 H-60Z",
                ["trim", "velvet", "velvet"][n],
                LINE,
                3.2,
            )
            + l("M-54 8 L-44 11 M-8 13 L2 16 M41 10 L51 7", "#baffea", 4),
            180,
            318 - 25 * n,
            1.15 - 0.08 * n,
        )
    dress = skirt + _bib("velvet", "bright") + star(180, 264, 24, 5, "gold", 0.62, LINE, 3)
    hat = p("M97 71 Q174 40 260 71 L253 94 Q182 67 104 94Z", "velvet", LINE, 4)
    hat += "".join(
        c(x, 68 + abs(176 - x) // 7, 6, "porcelain", LINE, 2) for x in range(116, 251, 17)
    )
    hat += star(200, 57, 46, 5, "bright", 0.56, LINE, 4, 10) + face(200, 58, 1.08)
    pony = p(
        "M289 243 C316 276 264 287 283 319 Q310 337 315 315 Q298 323 297 308 C303 290 331 293 327 253Z",
        "bright",
        LINE,
        4,
    )
    pony += p(
        "M311 266 Q346 255 337 287 Q325 308 309 286Z M296 228 L289 206 L311 216 L332 205 L330 235Z",
        "trim",
        LINE,
        3.4,
    )
    pony += p(
        "M325 246 C325 208 265 211 266 247 C234 243 241 274 267 266 Q333 291 325 246Z",
        "bright",
        LINE,
        4,
    )
    pony += (
        c(285, 241, 7, INK, None) + c(283, 239, 2.7, GLINT, None) + e(299, 254, 7, 4.3, BLUSH, None)
    )
    pony += l("M285 272 L296 277 M280 283 L292 287 M278 295 L289 296", CREAM, 3)
    conch = p("M31 295 Q10 243 72 232 Q104 229 119 259 L135 319 Q89 341 31 295Z", "trim", LINE, 4)
    conch += l("M107 263 C104 227 14 248 48 289 C77 319 115 264 76 262 Q48 265 68 285", CREAM, 7)
    conch += star(110, 311, 18, 5, "bright", 0.59)
    fins = pair(
        p(
            "M146 281 C112 210 -2 169 24 258 Q54 309 93 284 C38 276 8 330 36 380 Q59 343 115 343Z",
            "velvet",
            LINE,
            4,
        )
        + l("M38 229 L84 265 M39 345 Q46 314 87 307", "#cbfffc", 6)
        + c(44, 261, 9, "bright", LINE, 2)
    )
    pony = g(pony, 6, 34, 0.97)
    return Look(
        pony,
        dress,
        hat,
        conch,
        fins,
        {"tool": ("bubbles", 248, 274, 28), "token": ("glint", 112, 308, 12)},
    )


def violet():
    skirt = p("M110 244 H250 Q306 301 282 344 Q180 368 78 344 Q54 301 110 244Z", "trim", LINE, 4.5)
    petal = p("M0 0 Q-43 27 -32 84 Q4 77 6 32Z", "velvet", LINE, 3.5) + l(
        "M-22 66 Q-20 44 -9 34", "#e7c3ff", 4
    )
    skirt += pair(g(petal, 134, 251, 1.12, 18) + g(petal, 163, 250, 1.22, 2))
    skirt += p("M180 254 C126 287 152 336 180 361 C208 336 234 287 180 254Z", "velvet", LINE, 4)
    skirt += l("M180 284 V342", "#dfcaff", 4)
    dress = skirt + _bib("trim", "velvet") + pair(leaf(156, 253, 1.46, -99, "trim"))
    dress += flower(180, 266, 24, 6, "porcelain")
    hat = pair(
        l("M124 74 L135 61 L122 52 L134 43 L119 35", LINE, 6)
        + flower(115, 34, 26, 7, "porcelain")
        + c(115, 34, 10, "gold", LINE, 2)
    )
    hat += p("M96 75 Q180 50 264 75 L257 94 Q180 72 103 94Z", "velvet", LINE, 4)
    hat += bow(180, 72, 0.94, "trim") + flower(180, 72, 15, 6, "porcelain")
    bee = pair(e(-21, -22, 24, 25, "silver", LINE, 3.6), 0)
    bee += p("M-41 0 H41 L0 53Z", "shadow", LINE, 3) + e(0, 10, 47, 37, "bright", LINE, 4)
    bee += l("M-34 28 Q0 48 34 28 M-40 16 Q0 35 40 16", LINE, 6)
    bee += c(0, -4, 27, "bright", LINE, 3.4) + face(0, 0, 1.2)
    bee += pair(l("M-11 -28 L-18 -43", LINE, 4) + c(-18, -43, 5, LINE, None), 0)
    bee = g(bee, 291, 296, 1.11, -14)
    bag = _strap(73, 237, 28, 39) + e(73, 291, 48, 46, "#eb4154", LINE, 4)
    bag += l("M73 286 V334", INK, 4) + e(73, 264, 30, 25, "shadow", LINE, 3.6)
    bag += pair(
        c(60, 259, 4, CREAM, None) + c(49, 284, 7, INK, None) + c(56, 313, 8, INK, None), 73
    )
    bag += l("M67 270 Q73 276 79 270", CREAM, 2.5)
    wings = pair(
        p("M172 268 C77 169 4 136 15 209 Q22 252 172 268Z", "silver", LINE, 4)
        + p("M169 266 Q4 240 17 324 C25 369 120 333 169 266Z", "velvet", LINE, 4)
        + l("M31 190 Q76 194 141 251 L41 231 M31 322 L124 284 L86 314", "#8663be", 4)
        + c(38, 211, 11, "bright", LINE, 2)
        + c(56, 304, 8, CREAM, None)
    )
    return Look(
        bee,
        dress,
        hat,
        bag,
        wings,
        {"hat": ("moth", 181, 41, 23), "token": ("petals", 51, 297, 49)},
    )


def jellybean():
    pleats = p("M113 257 H247 L292 325 Q180 371 68 325Z", "trim", LINE, 4)
    pleats += pair(l("M136 276 L107 335 M162 278 L155 345", "#204e7e", 10))
    pleats += l("M86 316 Q180 354 274 316", MILK, 6) + l("M84 323 Q180 361 276 323", GOLD, 4)
    jacket = _bib("velvet", "trim") + pair(
        l("M79 238 L104 249 M74 247 L98 258", GOLD, 4)
        + p("M103 243 L160 265 L160 281 L93 274Z", "velvet", LINE, 3.5)
        + c(144, 264, 4, CREAM, None)
    )
    dress = pleats + jacket + star(180, 264, 22, 5, "bright", 0.63, LINE, 3)
    hat = p("M102 58 Q173 34 257 58 L254 81 L103 83Z", "trim", LINE, 4)
    hat += p(
        "M99 72 Q179 50 261 72 Q293 104 232 98 Q198 84 139 94 Q69 107 99 72Z", "velvet", LINE, 4
    )
    hat += l("M111 78 Q182 61 251 80", GOLD, 4)
    hat += heart(206, 60, 1.35, "bright") + star(122, 65, 12, 5)
    wand = g(
        box(-7, -22, 14, 76, 6, "trim", LINE, 3) + heart(0, -31, 1.25, "velvet"), 284, 268, angle=14
    )
    wand += l("M295 231 C305 164 376 218 321 257 Q295 279 338 321", LINE, 19)
    wand += l("M295 231 C305 164 376 218 321 257 Q295 279 338 321", "#ff6271", 13)
    wand += l("M295 231 C305 164 376 218 321 257 Q295 279 338 321", GOLD, 5)
    skate = _strap(89, 223, 21, 25)
    skate += p("M57 240 H117 L122 305 Q108 321 23 314 Q12 287 56 282Z", "velvet", LINE, 4.2)
    skate += box(50, 234, 73, 20, 7, "trim", LINE, 3.2)
    skate += l("M59 265 L78 269 M57 277 L75 281 M50 288 L68 292", CREAM, 4)
    skate += box(22, 309, 103, 12, 5, "trim", LINE, 3)
    skate += (
        star(99, 279, 14, 5, "bright") + stone(46, 328, 14, "trim") + stone(101, 328, 14, "trim")
    )
    wand = g(wand, 30, 57, 0.89)
    ribbons = pair(
        l("M159 209 Q36 179 60 265 Q99 319 37 341", LINE, 40)
        + "".join(
            l(f"M159 {206 + i} Q36 {176 + i} 60 {262 + i} Q99 {316 + i} 37 {338 + i}", color, 8)
            for i, color in zip(range(-12, 14, 6), ["#ff6376", GOLD, GREEN, SKY, LILAC])
        )
        + star(48, 213, 18, 5, "bright", 0.58)
    )
    return Look(
        wand,
        dress,
        hat,
        skate,
        ribbons,
        {"token": ("wheel", 46, 328, 12), "tool": ("hearts", 326, 264, 30)},
    )


def cygnet():
    net = p(
        "M122 259 L238 259 L297 321 Q290 344 255 342 Q233 360 212 354 Q180 377 148 354 Q123 360 105 342 Q70 344 63 321Z",
        "porcelain",
        LINE,
        4,
    )
    net += p(
        "M120 249 H240 L282 315 Q265 339 235 329 Q222 340 201 336 Q180 354 159 336 Q138 340 125 329 Q95 339 78 315Z",
        "velvet",
        LINE,
        3.8,
    )
    net += pair(
        l("M129 277 L108 311 M150 282 L137 324 M171 285 L166 330", GLINT, 4.5)
        + star(144, 300, 12, fill="porcelain", stroke=LINE)
    )
    dress = net + _bib("velvet", "porcelain") + kid_collar("porcelain")
    dress += l("M109 252 Q180 277 251 252", LINE, 18) + l(
        "M109 252 Q180 277 251 252", BLUSH_PINK, 12
    )
    dress += bow(180, 263, 1.19) + heart(180, 263, 0.72, "porcelain") + c(180, 265, 3, GLINT, None)
    plume = p("M0 0 Q-42 6 -53 -49 L-36 -40 L-42 -57 Q-2 -47 0 0Z", "porcelain", LINE, 3)
    plume += l("M-3 -2 Q-19 -18 -30 -35", SKY, 3)
    hat = pair(g(plume, 162, 78, 1.1) + g(plume, 159, 83, 0.73, -18)) + bow(180, 73, 1.16)
    hat += p("M159 63 L153 33 L172 47 L180 22 L190 48 L208 33 L201 63Z", "gold", LINE, 3)
    hat += heart(180, 72, 0.76, "velvet")
    swan = p(
        "M343 261 Q345 323 289 326 Q236 322 264 269 C277 248 245 244 266 222 C295 202 313 241 290 271 Q311 296 343 261Z",
        "porcelain",
        LINE,
        4.2,
    )
    swan += p("M259 231 L240 243 L262 249Z", "gold", LINE, 3)
    swan += (
        c(275, 235, 6, INK, None) + c(273, 233, 2.5, GLINT, None) + e(276, 248, 8, 4, BLUSH, None)
    )
    swan += g(plume, 284, 305, 0.84, 104) + bow(278, 267, 0.72)
    shoes = l("M57 270 Q61 225 100 256 L78 280", LINE, 11) + l(
        "M57 270 Q61 225 100 256 L78 280", BLUSH_PINK, 6
    )
    slipper = box(-18, -39, 36, 78, 15, "trim", LINE, 4) + e(0, -12, 11, 20, CREAM, LINE, 3)
    slipper += bow(0, 5, 0.63, "porcelain")
    shoes += g(slipper, 56, 294, 1, 23) + g(slipper, 97, 292, 1, -21) + bow(81, 251, 0.88)
    wings = pair(
        p(
            "M144 246 Q69 235 28 164 Q1 193 26 228 Q1 230 38 274 Q17 285 86 302 Q146 306 144 246Z",
            "porcelain",
            LINE,
            4,
        )
        + l("M30 201 Q46 244 92 251 M32 238 Q51 269 91 273", "#86b9ef", 5)
        + heart(52, 246, 0.85)
    )
    swan = g(swan, 6, 33, 0.98)
    return Look(
        swan,
        dress,
        hat,
        shoes,
        wings,
        {"tool": ("note", 250, 269, 21), "hat": ("glint", 180, 39, 14)},
    )
