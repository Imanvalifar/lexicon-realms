"""Original dress patterns for the eight human rigs. Coordinates are sewing lines
on the 360 × 460 canvas, with the grip at (264, 276) and soles at y=409.
"""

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
    flower,
    g,
    heart,
    l,
    leaf,
    p,
    pair,
    radial,
    star,
    stone,
)
from tailoring import Look

CREAM = "#fff7db"
SAGE = "#44856a"
LACE = "#fffaf8"
INDIGO = "#382b5c"


def slippers(ballet=False):
    leg = p("M134 280 L177 297 L153 390 L109 391 L115 343Z", "porcelain", INK, 4.5)
    if ballet:
        leg += l("M121 339 L153 375 L111 382 M160 338 L114 368 L152 385", "@accent", 8)
        leg += l("M121 338 L154 373 M160 336 L113 367", MILK, 2)
    else:
        leg += p("M108 361 Q130 368 159 363 L155 378 Q136 383 107 375Z", "trim", INK, 3)
        leg += c(116, 369, 4.5, "gold", LINE, 1.5)
    foot = p(
        "M105 381 Q121 398 152 379 Q159 389 155 405 L87 405 Q85 384 105 381Z", "velvet", INK, 4
    )
    foot += p("M87 399 Q113 404 155 398 L155 409 L87 409Z", "lining", INK, 3)
    foot += l("M94 395 Q98 388 107 389", GLINT, 3)
    foot += bow(119, 385, 0.49, "trim" if not ballet else "porcelain")
    return pair(leg + foot)


def arms(sleeve="porcelain", mitt="porcelain"):
    hand = p("M84 259 Q69 268 76 286 Q84 302 105 295 L114 273 L106 260Z", mitt, INK, 4)
    hand += l("M79 278 L89 281 M82 286 L91 289", LINE, 2)
    hand += p("M108 288 C88 280 93 261 104 266 Q123 275 108 288Z", mitt, INK, 3)
    hand += p("M120 195 Q93 205 80 256 L112 271 Q146 230 141 206Z", sleeve, INK, 4.4)
    hand += p("M80 246 L123 261 L113 275 L75 260Z", "trim", INK, 3.5)
    hand += l("M84 252 L112 263", MILK, 2.7) + c(95, 264, 4.4, "gold", LINE, 1.6)
    return pair(hand)


def bodice(fabric="velvet"):
    return p(
        "M111 199 L148 181 L211 181 L249 199 Q238 226 221 254 Q182 268 139 254Z",
        fabric,
        INK,
        4.4,
    ) + pair(p("M122 209 Q148 224 157 255 L140 252Z", "@welt", None))


def pearl(x, y, r=5):
    return c(x, y, r, "porcelain", LINE, 1.8) + c(x - 0.29 * r, y - 0.32 * r, 0.3 * r, GLINT, None)


def pearls(points, r=5):
    return "".join(pearl(x, y, r) for x, y in points)


def _sash(fill="trim"):
    return p("M133 242 Q180 254 227 242 L231 261 Q181 277 129 261Z", fill, INK, 3.7) + l(
        "M139 250 Q179 260 222 250",
        MILK,
        2.6,
    )


def rose(x, y, r=20, fill="velvet", shade="#9f3453"):
    bloom = p(
        "M-21 -1 Q-27 -15 -12 -17 Q-5 -29 10 -19 Q25 -20 21 -5 "
        "Q31 10 15 16 Q5 29 -10 20 Q-26 20 -21 -1Z",
        fill,
        INK,
        3.6,
    )
    bloom += l(
        "M-20 -6 Q-15 13 8 10 Q22 7 19 -10 M-11 -15 Q-16 1 2 6 M-3 -14 Q16 -19 12 0", shade, 3.6
    )
    bloom += p("M-7 -5 Q2 -14 8 -4 Q9 3 -7 3Z", shade, None)
    bloom += l("M-16 -11 Q-14 -17 -7 -17 M-5 -5 L0 -7", MILK, 3)
    return g(bloom, x, y, r / 22)


def handle(x, y, w=28, drop=35):
    d = f"M{x - w} {y + drop} Q{x - w} {y - 2} {x} {y} Q{x + w} {y - 2} {x + w} {y + drop}"
    return l(d, INK, 10) + l(d, GOLD, 5)


def rosalie():
    skirt = p(
        "M139 248 Q88 275 65 358 Q77 376 115 373 Q126 388 162 380 "
        "Q180 394 202 380 Q237 389 250 371 Q277 377 295 358 Q274 276 221 248Z",
        "porcelain",
        INK,
        5,
    )
    skirt += p("M135 247 Q82 287 71 350 Q179 396 289 350 Q262 279 225 247Z", "velvet", INK, 4)
    skirt += pair(
        p("M157 263 Q127 299 126 365 L146 370 Q135 328 157 263Z", "@welt", None)
        + p("M161 262 Q130 319 161 366 L178 370 Q158 342 161 262Z", "@shine", None)
        + p("M129 249 Q89 270 67 331 Q119 349 175 261Z", "velvet", INK, 4)
        + l("M77 323 Q109 334 157 275 M90 310 Q108 281 126 281", LACE, 4)
        + l("M89 349 Q117 371 168 355", MILK, 3.5)
        + leaf(132, 333, 0.58, -94, "trim")
        + leaf(132, 333, 0.56, 24, "trim")
        + rose(130, 337, 13)
    )
    skirt += rose(180, 354, 11, "porcelain")
    sleeves = pair(
        p("M131 198 C113 176 72 205 86 229 Q96 246 118 235 Q136 230 131 198Z", "velvet", INK, 4)
        + l("M114 200 Q93 211 99 227 M124 205 L116 225", "@shine", 4)
        + l("M88 229 L116 240", CREAM, 5)
    )
    dress = slippers() + arms() + skirt + bodice() + sleeves
    dress += pair(p("M113 195 Q115 231 180 233 L175 204Z", "porcelain", LINE, 3))
    dress += pair(pearls([(140, 210), (152, 218), (164, 224)], 5))
    dress += pearl(180, 230, 9) + _sash()
    dress += g(bow(0, 0, 1.16, "trim"), 180, 257, angle=-5) + rose(180, 255, 15)
    hat = (
        pair(
            l("M91 91 Q122 51 184 64", INK, 14)
            + l("M91 91 Q122 51 184 64", SAGE, 9)
            + leaf(120, 77, 0.99, -49, "trim")
            + leaf(117, 78, 0.98, -105, "trim")
            + leaf(154, 61, 0.86, -26, "trim")
            + rose(124, 76, 20)
            + rose(149, 54, 17, "porcelain")
            + pearl(146, 81, 7)
        )
        + rose(180, 61, 30)
        + pearl(180, 98, 6)
    )
    bunch = p("M248 312 L258 258 L279 264 L267 318Z", "trim", INK, 4)
    bunch += p("M262 267 L251 209 L301 173 L345 208 L276 274Z", "porcelain", INK, 4)
    bunch += p("M256 214 L304 233 L340 202 L278 273Z", "#ffc2ca", INK, 3.5)
    bunch += leaf(293, 188, 1.36, -19, "trim") + leaf(314, 201, 1.28, 48, "trim")
    bunch += leaf(283, 211, 0.95, -90, "trim") + rose(272, 190, 23, "bright")
    bunch += rose(306, 174, 26) + rose(324, 201, 22, "porcelain") + rose(290, 212, 24)
    bunch += bow(280, 253, 0.8, "trim")
    bag = handle(83, 262, 29, 45)
    bag += p("M41 299 Q86 290 126 299 L135 349 Q85 366 32 349Z", "trim", INK, 4.5)
    bag += l(
        "M47 330 L66 351 M64 322 L94 353 M91 322 L117 349 M48 347 L69 327 M77 354 L104 327 M106 354 L123 331",
        "#9acdaf",
        3,
    )
    bag += p("M40 299 Q88 289 128 299 L124 319 Q87 337 43 319Z", "trim", INK, 4)
    bag += l("M47 312 Q83 331 120 312", GOLD, 2.8) + rose(84, 323, 14)
    back = pair(
        p(
            "M182 209 C104 174 109 276 37 305 Q12 329 27 382 L60 347 L96 369 Q66 339 122 305Z",
            "velvet",
            INK,
            5,
        )
        + l("M39 351 Q37 326 77 299", "@shine", 5)
        + p("M180 224 Q13 113 22 205 Q10 303 126 238Z", "velvet", INK, 5)
        + p("M28 251 Q40 209 146 226 Q71 274 28 251Z", "lining", INK, 3)
        + l("M30 209 Q17 168 77 189", "@shine", 5)
    )
    return Look(
        bunch,
        dress,
        hat,
        bag,
        back,
        {"tool": ("petals", 315, 212, 47), "hat": ("glint", 180, 96, 10)},
        steady=True,
    )


def cinnamon():
    plaid = p("M128 267 L232 267 L257 334 Q181 362 103 334Z", "trim", INK, 4)
    plaid += pair(
        l("M132 280 L123 338 M160 285 L157 345", "#732c41", 11)
        + l("M138 288 L128 338 M166 288 L163 345", GOLD, 2.5)
    )
    plaid += l("M119 307 Q180 326 241 307", INDIGO, 8) + l("M113 321 Q180 340 247 321", MILK, 3)
    knit = p(
        "M117 194 Q91 190 78 246 Q73 268 113 269 L117 287 Q184 310 243 287 L247 269 Q288 267 282 246 Q268 190 243 194Z",
        "velvet",
        INK,
        4.5,
    )
    knit += pair(l("M115 233 Q109 247 113 269 M86 239 L106 248 M88 232 L109 241", "@welt", 3))
    knit += p("M115 270 Q180 288 245 270 L245 290 Q180 309 115 290Z", "velvet", INK, 3)
    knit += "".join(
        l(f"M{x} {282 - abs(x - 180) // 7} v10", "@welt", 2.7) for x in range(124, 240, 10)
    )
    for x in (141, 180, 219):
        knit += g(
            l("M-9 0 C-9 14 9 14 9 26 S-9 38 -9 52 M9 0 C9 14 -9 14 -9 26 S9 38 9 52", "@shine", 6),
            x,
            221,
        )
    knit += p("M112 185 L248 185 L252 214 Q180 249 108 214Z", "porcelain", INK, 4)
    knit += l("M120 207 Q180 233 240 207", "#b38362", 3)
    dress = slippers() + arms("velvet", "trim") + plaid + knit + heart(180, 229, 0.7)
    hat = p("M103 82 C25 34 146 6 209 19 Q279 29 256 81Z", "trim", INK, 4.7)
    hat += l("M95 55 Q118 32 178 34 M113 65 Q121 53 146 48", "#f88f7c", 5)
    hat += p("M98 71 Q164 51 257 64 L260 85 Q164 75 99 93Z", "trim", INK, 4)
    hat += "".join(
        l(f"M{x} {69 + abs(189 - x) // 10} v10", "#ffaf90", 3.2) for x in range(107, 253, 11)
    )
    hat += g(
        radial(e(0, -14, 10, 12, "porcelain", LINE, 2), 7) + c(0, 0, 18, "porcelain", None), 215, 32
    )
    hat += heart(121, 77, 0.84, "gold")
    mug = e(277, 272, 18, 19, "none", INK, 15) + e(277, 272, 18, 19, "none", "@accent", 7)
    mug += box(282, 220, 63, 66, 19, "trim", INK, 4) + heart(314, 254, 1, "porcelain")
    mug += l("M329 232 L342 191", INK, 11) + l("M329 232 L342 191", "#e29959", 6)
    mug += e(313, 219, 32, 10, "shadow", INK, 4)
    mug += p(
        "M287 220 Q290 207 303 206 Q298 193 312 190 Q311 201 324 202 Q342 205 336 219Z",
        "porcelain",
        LINE,
        3,
    )
    bag = handle(78, 268, 31, 43)
    bag += p("M30 301 Q79 292 123 301 C143 368 17 379 30 301Z", "leather", INK, 4)
    croissant = p(
        "M35 338 Q9 298 50 298 Q60 271 98 288 Q121 284 128 312 Q141 320 119 342 Q104 307 75 318 Q47 311 35 338Z",
        "bright",
        INK,
        4,
    )
    bag += (
        croissant
        + l(
            "M49 298 Q43 306 53 318 M65 287 L69 315 M98 288 L92 315 M113 297 L109 321", "#b86637", 3
        )
        + stone(79, 330, 9)
    )
    scarf = p("M169 191 Q90 216 42 161 L25 212 Q88 260 192 218Z", "trim", INK, 4)
    scarf += l("M55 178 L38 217 M68 187 L52 226", CREAM, 5)
    scarf += p(
        "M148 183 Q300 191 301 289 Q306 329 338 347 L304 374 Q248 352 251 273Z", "trim", INK, 4
    )
    scarf += l("M277 338 L310 313 M291 351 L320 329", MILK, 6)
    scarf += "".join(l(f"M{302 + i * 8} {373 - i * 6} l10 14", "@accent", 5) for i in range(5))
    return Look(
        mug,
        dress,
        hat,
        bag,
        scarf,
        {"tool": ("steam", 311, 199, 38), "token": ("glint", 79, 328, 12)},
        steady=True,
    )


def shell(x, y, scale, fill):
    return g(
        p(
            "M-13 32 Q-66 2 -46 -17 Q-46 -38 -22 -35 Q-1 -57 20 -35 Q43 -40 46 -17 Q68 0 13 32Z",
            fill,
            INK,
            4,
        )
        + pair(l("M-21 -32 L-6 22 M-43 -14 L-9 25", MILK, 4), 0)
        + l("M0 -39 V16", GLINT, 4)
        + pearl(0, 29, 12),
        x,
        y,
        scale,
    )


def lagoon():
    silk = p(
        "M136 253 L224 253 Q250 277 223 320 Q245 350 294 373 Q266 401 224 386 Q182 401 137 386 Q103 401 66 373 Q124 344 137 320 Q107 278 136 253Z",
        "trim",
        INK,
        5,
    )
    silk += pair(
        p("M178 308 L141 314 Q116 361 89 372 Q148 382 178 308Z", "velvet", INK, 3)
        + p("M180 307 Q137 353 136 382 Q186 366 180 307Z", "bright", LINE, 2)
        + l("M108 367 Q137 351 145 328", GLINT, 3)
    )
    silk += p(
        "M139 248 L221 248 Q250 284 224 318 Q195 318 180 354 Q161 317 136 318 Q109 281 139 248Z",
        "velvet",
        INK,
        4,
    )
    for i in range(3):
        silk += g(
            l("M-47 0 Q-35 22 -23 0 Q-12 22 0 0 Q12 22 23 0 Q35 22 47 0", "#abfff0", 3.4),
            180,
            271 + 16 * i,
        )
    silk += pair(pearl(146, 292, 4) + pearl(169, 309, 4))
    wrap = pair(p("M180 215 L128 185 Q86 179 83 226 Q127 205 180 246Z", "bright", INK, 4))
    dress = (
        slippers()
        + arms("trim")
        + silk
        + bodice()
        + wrap
        + _sash("porcelain")
        + shell(180, 246, 0.45, "bright")
    )
    head = pair(
        l("M96 66 Q144 104 180 65", INK, 6)
        + pearls([(103, 71), (116, 78), (130, 82), (145, 82), (159, 79), (172, 73)], 6)
    )
    head += pearl(180, 67, 10) + pearl(180, 86, 6)
    head += g(shell(0, 0, 0.72, "bright"), 231, 54, angle=25) + star(
        263, 74, 19, 5, "gold", 0.5, tilt=22
    )
    mirror = box(248, 202, 14, 113, 6, "gold", INK, 4) + stone(255, 303, 10)
    mirror += e(255, 171, 41, 54, "gold", INK, 4) + e(255, 171, 32, 45, "silver", LINE, 3)
    mirror += l("M231 174 L261 134 M241 191 L275 144", GLINT, 5) + shell(255, 220, 0.4, "bright")
    mirror = g(g(mirror, -255, -276), 264, 276, angle=23)
    clutch = handle(81, 258, 36, 41) + shell(79, 306, 1.14, "bright")
    stole = pair(
        p(
            "M175 191 Q64 172 59 279 Q63 332 18 348 Q47 359 86 325 Q51 368 28 371 Q108 388 131 304Z",
            "velvet",
            INK,
            4,
        )
        + l("M43 347 Q90 319 78 270 Q85 222 116 215 M58 370 Q93 364 104 322", "#befffb", 4)
        + pearls([(60, 327), (74, 310), (77, 291)], 6)
    )
    return Look(
        mirror,
        dress,
        head,
        clutch,
        stole,
        {"tool": ("glint", 317, 168, 17), "token": ("bubbles", 48, 269, 31)},
        steady=True,
    )


def marigold():
    skirt = p(
        "M129 251 L231 251 Q271 287 279 341 Q246 363 208 354 Q180 366 144 355 Q106 362 81 341 Q92 281 129 251Z",
        "velvet",
        INK,
        4.5,
    )
    skirt += pair(
        p("M146 263 Q116 301 110 350 L132 354Z M166 264 L155 355 L169 358Z", "#e58728", None)
    )
    skirt += l("M87 333 Q182 361 273 333", CREAM, 6)
    for x, y in [(108, 314), (139, 320), (180, 326), (221, 320), (252, 314)]:
        skirt += l(f"M{x} {y} l3 18", SAGE, 3) + flower(x, y, 12, 4, "bright")
    top = bodice("porcelain") + pair(
        e(108, 218, 24, 24, "porcelain", INK, 4)
        + p("M124 193 L137 194 L152 246 L134 251Z", "velvet", INK, 3)
        + c(143, 233, 5, "gold", LINE, 2)
    )
    top += l("M149 201 Q180 226 211 201", SAGE, 3)
    top += flower(180, 219, 10, 4, "bright") + pair(leaf(171, 220, 0.45, -60, "trim"))
    dress = slippers() + arms() + skirt + top + _sash() + bow(155, 257, 0.82)
    hat = p("M85 75 C87 -3 252 -18 268 64Z", "bright", INK, 4)
    hat += p("M97 54 Q145 27 254 47 L257 69 L97 75Z", "trim", INK, 4)
    hat += p(
        "M48 93 Q74 49 175 54 Q285 45 310 88 Q274 109 195 84 Q126 81 77 103Z", "velvet", INK, 4.5
    )
    hat += l("M65 88 Q123 37 294 82 M128 36 Q157 23 191 28", CREAM, 4)
    hat += g(bow(0, 0, 1.16), 107, 63, angle=-25) + flower(107, 63, 16, 5, "bright")
    sunshade = l("M253 300 L315 104", INK, 13) + l("M253 300 L315 104", GOLD, 6)
    sunshade += p(
        "M236 153 Q255 104 313 102 Q355 120 350 185 Q339 192 336 178 Q324 188 316 177 Q305 185 295 171 Q283 183 275 169 Q263 175 256 161 Q243 168 236 153Z",
        "porcelain",
        INK,
        4,
    )
    sunshade += p("M275 168 Q270 126 313 102 Q327 144 316 176 Q298 161 275 168Z", "velvet", INK, 3)
    sunshade += l("M247 142 L345 169", "@accent", 4) + flower(314, 103, 12, 6, "bright")
    satchel = handle(79, 262, 32, 39) + p(
        "M27 334 Q33 279 106 294 L133 312 Q121 362 50 350Z", "velvet", INK, 4
    )
    satchel += (
        l("M41 327 Q53 298 81 303", CREAM, 5)
        + leaf(42, 313, 0.94, -26, "trim")
        + flower(88, 319, 13, 5, "porcelain")
    )
    sash = pair(
        p(
            "M170 230 Q78 271 17 231 Q29 290 99 285 Q38 290 21 363 L52 341 L68 364 Q76 320 147 304Z",
            "trim",
            INK,
            4,
        )
        + l("M38 256 Q65 277 104 270 M47 331 Q66 301 109 299", CREAM, 4)
    )
    sunshade = g(sunshade, 3, 40, 0.98, sy=0.85)
    return Look(
        sunshade,
        dress,
        hat,
        satchel,
        sash,
        {"hat": ("bee", 79, 43, 21), "tool": ("glint", 311, 128, 11)},
        steady=True,
    )


def nocturne():
    plume = p("M0 0 Q-34 -40 1 -91 Q27 -74 17 -43 L8 -31 L19 -35 Q13 -6 0 0Z", "trim", INK, 3.5)
    plume += l("M0 -6 Q9 -54 1 -77", MILK, 3)
    fan = l("M255 303 L288 212", INK, 16) + l("M255 303 L288 212", GOLD, 8)
    fan += "".join(g(plume, 286, 221, 0.99, a) for a in (-23, 0, 20, 42))
    fan += p("M258 183 Q299 167 328 207 L287 242Z", "lining", INK, 4)
    fan += l("M267 186 L325 204 M275 191 L287 230 L311 200", GOLD, 3) + stone(287, 233, 12)
    skirt = p(
        "M120 258 L240 258 Q279 282 298 317 Q271 343 213 334 Q184 352 154 336 Q87 347 62 317Z",
        "trim",
        INK,
        4.5,
    )
    skirt += pair(
        p(
            "M130 253 Q91 267 62 302 Q117 323 146 285 L111 318 Q164 332 180 292 L180 250Z",
            "velvet",
            INK,
            4,
        )
        + l("M83 299 Q112 303 135 278 M130 313 Q152 308 168 279", GOLD, 3)
    )
    skirt += p("M137 256 L180 320 L223 256Z", "lining", INK, 4) + star(180, 287, 14)
    chest = pair(
        p("M120 200 Q59 160 77 212 L101 206 L82 226 Q127 244 139 213Z", "lining", INK, 4)
        + p("M117 200 Q138 192 180 232 L180 253 Q135 239 117 200Z", "trim", INK, 3.5)
        + l("M132 206 L164 235", GOLD, 3)
    )
    dress = slippers(True) + arms("lining", "trim") + skirt + bodice("lining") + chest
    dress += _sash("gold") + stone(180, 254, 14, "trim")
    crown = (
        pair(
            g(plume, 127, 86, 0.81, -41)
            + p("M97 66 L143 69 L133 39 L168 66 L180 25 L180 87 L111 96Z", "gold", INK, 4)
            + beadrow([(121, 84), (133, 82), (146, 80)], 4, GLINT)
        )
        + stone(180, 69, 21, "velvet")
        + star(180, 27, 17)
        + pearl(180, 99, 6)
    )
    music = box(29, 256, 95, 76, 14, "velvet", INK, 4)
    music += e(76, 258, 50, 20, "gold", INK, 4) + e(76, 258, 41, 14, "lining", INK, 2)
    music += pair(l("M35 279 Q46 302 76 286", GOLD, 3), 76) + stone(76, 296, 13, "trim")
    music += p(
        "M51 244 Q69 224 82 242 C103 237 81 192 102 204 Q111 217 96 216 Q108 275 54 258Z",
        "porcelain",
        INK,
        3.7,
    )
    music += l("M64 246 L78 251", LINE, 2.5) + c(98, 210, 2, INK, None)
    wings = pair(
        p(
            "M148 229 Q40 200 29 94 Q-3 167 33 211 L15 201 Q18 261 73 270 L47 287 Q108 300 148 229Z",
            "lining",
            INK,
            5,
        )
        + p(
            "M126 231 Q56 204 28 136 Q28 215 87 233 Q49 228 31 208 Q70 268 126 231Z",
            "trim",
            INK,
            3.5,
        )
        + l("M33 174 Q65 227 100 228", MILK, 3)
        + star(45, 190, 10)
    )
    return Look(
        fan,
        dress,
        crown,
        music,
        wings,
        {"token": ("note", 52, 216, 35), "hat": ("glint", 175, 67, 13)},
        steady=True,
    )


def lunaria():
    petal = p("M0 0 C-34 10 -44 67 -3 107 Q46 68 17 10Z", "trim", INK, 3.7)
    petal += l("M-5 15 Q-13 57 -2 93 M-8 68 L10 49", "#e4d5ff", 3)
    petals = pair(g(petal, 142, 259, 0.97, 32) + g(petal, 157, 255, 1, 11)) + g(
        petal, 180, 253, 1.12
    )
    petals += pair(leaf(145, 251, 1.8, -137) + leaf(164, 253, 1.9, -158))
    dress = (
        slippers()
        + arms()
        + petals
        + bodice()
        + pair(
            leaf(124, 194, 1.46, -130)
            + leaf(124, 194, 1.26, -159, "trim")
            + l("M140 215 L173 247 M156 213 L179 228", MILK, 3)
        )
        + _sash("lining")
        + flower(180, 257, 17, 5, "trim")
    )
    bell = p(
        "M0 0 Q-20 -2 -18 26 L-27 39 Q-10 32 0 45 Q13 33 27 39 L20 25 Q21 -1 0 0Z", "trim", INK, 3.5
    )
    bell += l("M-4 7 Q-11 19 -8 29", "#e4d5ff", 3)
    hat = pair(
        l("M113 71 Q134 34 182 78", INK, 12)
        + l("M113 71 Q134 34 182 78", "@thread", 7)
        + leaf(132, 63, 1.21, -42)
        + leaf(135, 64, 1.11, 19)
        + g(bell, 120, 57, 1, 20)
        + g(bell, 148, 61, 0.8, 9)
    ) + flower(180, 67, 23, 5, "porcelain")
    light = l("M254 303 Q266 252 302 180 Q326 147 322 193", INK, 14)
    light += l("M254 303 Q266 252 302 180 Q326 147 322 193", GOLD, 7)
    light += leaf(297, 193, 1.1, -19) + e(321, 234, 24, 31, "bright", INK, 4)
    light += g(bell, 321, 184, 1.13) + star(321, 239, 14, fill="porcelain")
    bag = handle(81, 261, 27, 41)
    bag += p("M42 303 Q34 346 81 364 Q130 350 119 301Z", "wood", INK, 4)
    bag += e(80, 302, 47, 22, "leather", INK, 4) + l(
        "M42 296 L65 314 L86 293 L102 314 L117 299", GOLD, 3
    )
    bag += leaf(94, 294, 1.03, 60) + heart(80, 329, 0.88, "bright")
    wings = pair(
        p(
            "M159 231 Q103 110 22 117 Q15 213 76 239 C-5 273 78 328 22 369 Q88 354 109 286 L159 267Z",
            "velvet",
            INK,
            5,
        )
        + p("M132 228 Q97 152 36 137 Q33 224 132 228Z M122 251 Q62 233 70 304Z", "bright", INK, 3)
        + l("M35 138 L132 228 L74 197 M117 257 L70 282", SAGE, 3)
        + stone(61, 182, 19, "trim")
        + stone(83, 266, 11, "trim")
    )
    return Look(
        light,
        dress,
        hat,
        bag,
        wings,
        {"tool": ("firefly", 318, 246, 20), "hat": ("moth", 171, 41, 27)},
        steady=True,
    )
