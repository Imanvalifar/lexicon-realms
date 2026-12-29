"""Garden, kitchen and rainy-day dress-up for the five paw slots."""

from ink import (
    INK,
    LINE,
    MILK,
    GLINT,
    GOLD,
    NAVY,
    PINE,
    AQUA,
    BLUSH,
    p,
    l,
    box,
    e,
    c,
    g,
    pair,
    star,
    stone,
    leaf,
    beadrow,
    flower,
    face,
    bow,
    heart,
)
from tailoring import Look, grip, kid_brim, kid_coat, kid_collar


def daisy():
    shovel = p("M-6 9 Q-30 2 -27 -28 Q0 -47 27 -28 Q30 2 6 9Z", "silver", LINE, 3)
    shovel += p("M-18 -23 Q0 -34 18 -23 Q18 -10 0 0 Q-18 -10 -18 -23Z", "velvet", PINE, 2)
    shovel += leaf(0, -10, 0.47, -37, "bright") + leaf(0, -10, 0.42, 39, "trim")
    tool = grip(length=90) + g(shovel, 298, 258, 1.11, 15) + flower(286, 290, 14, 5, "porcelain")
    coat = kid_coat(fill="trim", sleeve="trim")
    coat += p(
        "M119 220 L141 212 L151 252 L209 252 L222 213 L242 220 L254 292 L257 339 Q184 372 102 338 L112 276Z",
        "velvet",
        LINE,
        4,
    )
    coat += pair(
        stone(136, 251, 9) + l("M127 222 L138 242 M130 266 L121 304 M115 324 L129 332", MILK, 3)
    )
    coat += p("M146 278 L214 278 L209 325 Q180 339 151 325Z", "lining", MILK, 2.5)
    coat += flower(180, 301, 23, 7, MILK)
    hat = p("M118 74 Q117 12 176 13 Q240 8 242 73Z", "gold", LINE, 4)
    hat += l("M131 46 Q174 25 224 41 M144 28 L149 40 M194 28 L194 35", "#b66c36", 2)
    hat += p("M120 49 Q176 36 238 46 L241 66 L118 71Z", "velvet", LINE, 3) + kid_brim("gold")
    hat += leaf(222, 66, 0.92, 48) + flower(217, 58, 26, 7, MILK)
    token = g(
        l("M-26 -8 C-22 -66 33 -59 31 -13", INK, 13)
        + l("M-26 -8 C-22 -66 33 -59 31 -13", GOLD, 7)
        + p("M-25 23 L-58 -16 L-50 -23 L-20 -2Z", "velvet", LINE, 3)
        + g(e(0, 0, 7, 16, "trim", LINE, 3), -56, -20, 1, 42)
        + box(-32, -18, 70, 56, 12, "velvet", LINE, 4)
        + box(-37, -22, 79, 10, 4, "trim", LINE, 3)
        + face(2, 13),
        81,
        282,
    )
    back = pair(
        "".join(
            heart(x, y, s, "velvet") if i == 0 else g(heart(0, 0, 1, "velvet"), x, y, s, a)
            for i, (x, y, s, a) in enumerate(
                [(73, 208, 2.5, 0), (51, 248, 2.2, -88), (82, 314, 2.6, -132)]
            )
        )
        + l("M37 246 L92 269 L72 212 M105 272 L71 320", "#a6edab", 5)
        + flower(54, 208, 16, 6, MILK)
    )
    return Look(
        tool, coat, hat, token, back, {"hat": ("bee", 216, 49, 25), "token": ("drops", 22, 264, 18)}
    )


def cherry(x, y, s):
    return g(
        l("M0 1 Q4 -28 19 -27", PINE, 4)
        + leaf(11, -23, 0.61, 87, "velvet")
        + c(0, 3, 15, "#ed4766", LINE, 3)
        + e(-5, -2, 4, 3, MILK, None),
        x,
        y,
        s,
    )


def sundae():
    wires = "".join(
        e(0, -10, r, 34, "none", LINE, 6) + e(0, -10, r, 34, "none", MILK, 3) for r in (24, 13, 3)
    )
    tool = grip("velvet", 14, 80) + g(wires, 299, 263, 0.99, 14) + bow(286, 285, 0.91, "trim")
    coat = kid_coat(fill="velvet", sleeve="porcelain")
    coat += p(
        "M147 217 L161 220 L163 254 L199 254 L200 221 L217 215 L222 268 L249 334 Q243 352 223 344 Q211 362 181 350 Q154 363 137 346 Q118 353 111 334 L139 271Z",
        MILK,
        LINE,
        4,
    )
    coat += l("M130 327 Q180 344 230 327", "@thread", 4)
    coat += (
        p("M133 281 L228 281 L226 292 L134 292Z", "trim", LINE, 2)
        + bow(180, 286, 0.8)
        + heart(180, 314, 0.8)
    )
    coat += kid_collar("trim")
    hat = p(
        "M115 64 C77 44 110 18 135 27 Q144 7 168 19 Q185 2 207 19 Q248 7 251 41 Q279 59 236 76Z",
        MILK,
        LINE,
        4,
    )
    hat += l("M135 36 L141 65 M165 33 L171 68 M213 32 L207 66 M239 44 L223 68", "#f2b595", 5)
    hat += (
        box(116, 61, 128, 29, 11, "velvet", LINE, 4)
        + cherry(183, 71, 0.94)
        + beadrow([(131, 74), (145, 74), (219, 74), (231, 74)])
    )
    token = g(
        p("M-37 0 L38 0 L28 40 Q0 49 -28 40Z", "trim", LINE, 4)
        + l("M-27 7 L-20 31 M-10 8 L-7 36 M9 8 L8 36 M26 8 L21 31", MILK, 3.5)
        + p(
            "M-34 6 C-49 2 -45 -19 -32 -20 Q-35 -36 -13 -36 Q6 -59 20 -37 Q39 -34 35 -17 Q53 -7 36 6 Q27 22 13 7 Q4 21 -9 8 Q-18 20 -34 6Z",
            "porcelain",
            LINE,
            4,
        )
        + face(0, -10, 0.93)
        + cherry(6, -42, 0.73),
        79,
        288,
    )
    back = pair(
        g(
            heart(0, 0, 3.1, "gold")
            + l("M-29 -9 L11 27 M-13 -30 L26 10 M-19 20 L25 -24 M-35 6 L-4 -26", "#bb643d", 3)
            + heart(0, 0, 1.86, "velvet")
            + heart(0, 0, 0.89, MILK),
            77,
            225,
            1,
            -47,
        )
        + g(heart(0, 0, 2.78, "trim") + bow(0, 2, 0.75, "velvet"), 81, 312, 1, -145)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("glint", 305, 228, 9), "token": ("steam", 78, 236, 16)}
    )


def puddle():
    # The live rig rotates the blades on this illustrated disc.
    tool = grip("trim", 11, 95) + c(296, 249, 36, MILK, LINE, 3)
    tool += g(
        "".join(
            g(
                p("M0 0 Q-34 5 -26 -24 L-6 -24Z", color, LINE, 2.3)
                + p("M0 0 L-7 -23 L-18 -17Z", MILK, None, alpha=0.5),
                angle=90 * i,
            )
            for i, color in enumerate(("@accent", BLUSH, GOLD, "@bead"))
        ),
        296,
        249,
    ) + stone(296, 249, 10)
    coat = kid_coat("M95 339 Q180 364 265 339", sleeve="velvet")
    coat += pair(
        p("M114 283 L151 277 L157 313 L116 318Z", "trim", LINE, 3) + l("M119 292 L147 287", MILK, 3)
    )
    coat += box(169, 220, 22, 125, 6, "trim", LINE, 3) + beadrow(
        [(180, y) for y in (248, 275, 302, 329)], 5, MILK
    )
    coat += l("M106 332 Q180 350 254 332", MILK, 4) + kid_collar()
    hat = p("M108 79 Q108 27 176 26 Q249 23 253 81Z", "bright", LINE, 4)
    hat += pair(
        c(135, 36, 21, "bright", PINE, 3)
        + c(136, 37, 13, MILK, LINE, 2)
        + c(140, 37, 7, INK, None)
        + c(137, 34, 3, GLINT, None)
    )
    hat += kid_brim("bright") + face(180, 68, 0.71)
    duck = p("M-39 -1 Q-10 18 6 3 Q24 -5 38 -22 Q53 21 13 36 Q-27 43 -39 15Z", "gold", LINE, 4)
    duck += c(-13, -15, 28, "velvet", LINE, 4) + c(-21, -19, 5, INK, None) + c(-23, -21, 2, GLINT, None)
    duck += e(-40, -8, 13, 6, BLUSH, LINE, 3) + e(-10, -9, 7, 4, BLUSH, None)
    duck += p("M-5 10 Q8 -4 33 1 Q14 33 -3 22Z", "porcelain", LINE, 2.7)
    token = g(duck, 79, 281, 1.1)
    back = "".join(
        l("M40 279 C34 103 322 103 320 279", color, w)
        for w, color in [(49, LINE), (43, BLUSH), (31, GOLD), (19, "#72d971"), (8, "#64c3fb")]
    )
    back += pair(
        p("M23 267 Q5 247 22 232 Q15 208 46 212 Q73 181 98 235 Q135 282 23 267Z", MILK, LINE, 3)
        + star(46, 321, 22, 5, "trim", 0.56)
        + star(66, 352, 10, 4, "gold")
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("wheel", 296, 249, 35), "back": ("drops", 38, 266, 26)}
    )


def diver():
    tool = grip("velvet", 18, 76) + c(302, 251, 34, "none", LINE, 16) + c(302, 251, 34, "none", GOLD, 9)
    tool += l("M276 250 Q275 238 293 225", GLINT, 3) + star(288, 285, 15, 5, "bright", 0.66)
    coat = kid_coat("M103 312 Q114 345 180 348 Q249 345 257 312", fill="lining")
    coat += pair(
        p("M121 228 Q174 262 150 338 L124 329 Q107 295 121 228Z", "velvet", LINE, 3)
        + l("M126 257 L123 288 L137 309", AQUA, 4)
    )
    coat += l("M180 232 L180 340", GOLD, 5) + box(111, 293, 138, 27, 8, "trim", LINE, 4)
    coat += pair(box(130, 292, 16, 30, 3, "bright", LINE, 3)) + stone(180, 307, 18)
    coat += kid_collar("bright")
    hat = pair(
        box(83, 59, 43, 25, 8, "bright", LINE, 4)
        + e(143, 64, 40, 30, "trim", LINE, 4)
        + e(143, 64, 31, 22, "silver", NAVY, 2)
        + l("M123 65 L135 50 M139 68 L149 55", GLINT, 5)
    )
    hat += p("M237 56 L255 42 L254 15 L271 15 L271 49 L246 74Z", "velvet", LINE, 4)
    hat += box(249, 11, 26, 13, 5, "bright", LINE, 3) + box(170, 56, 20, 13, 5, "bright", LINE, 3)
    token = g(
        c(0, 0, 46, "silver", LINE, 4)
        + p("M-40 -3 Q-15 -20 2 -9 Q13 -4 40 -12 C51 48 -35 61 -40 -3Z", "trim", PINE, 2)
        + box(-33, -43, 66, 11, 4, "silver", LINE, 3)
        + e(0, 43, 27, 5, "velvet", LINE, 3)
        + l("M-37 -2 Q-38 12 -30 19", MILK, 4)
        + p("M8 6 L26 -5 L24 20Z", "bright", LINE, 2.4)
        + e(-2, 8, 18, 13, "gold", LINE, 3)
        + c(-9, 7, 3, INK, None)
        + leaf(13, 33, 0.45, 28),
        79,
        278,
    )
    back = pair(
        p(
            "M131 212 C74 209 65 149 19 158 Q40 172 22 193 Q45 217 25 234 Q65 274 136 245Z",
            "trim",
            LINE,
            4,
        )
        + l("M33 171 Q64 209 115 223 M34 200 Q59 236 105 233 M40 229 L87 245", MILK, 4)
        + p("M141 307 Q62 277 28 349 Q58 336 69 359 Q85 329 103 362Z", "velvet", LINE, 4)
        + l("M58 333 L106 316 L78 340", AQUA, 4)
        + stone(50, 185, 9)
    )
    return Look(
        tool,
        coat,
        hat,
        token,
        back,
        {"tool": ("bubbles", 302, 252, 34), "token": ("bubbles", 75, 280, 14)},
    )


def nest():
    kite = p("M0 -56 L40 -9 L0 51 L-40 -9Z", "trim", LINE, 4)
    kite += p("M0 -51 L0 -9 L-35 -9Z M0 -9 L35 -9 L0 45Z", "velvet", None)
    kite += l("M0 -54 L0 49 M-40 -9 L40 -9", MILK, 3) + heart(0, -8, 0.85, "bright")
    kite += l("M0 50 Q24 65 4 83 L13 93", LINE, 3) + bow(13, 65, 0.44) + bow(6, 83, 0.34, "bright")
    tool = g(kite, 297, 267, 0.94, 13)
    coat = kid_coat("M92 339 Q180 370 268 339", sleeve="trim")
    coat += l(
        "M108 278 L252 278 M107 300 L255 300 M100 322 L262 322 M131 263 L122 341 M157 264 L152 349 M180 270 L180 346 M203 265 L208 345 M233 265 L237 336",
        MILK,
        10,
        0.45,
    )
    coat += p(
        "M119 216 L151 219 L157 246 L204 246 L210 217 L241 216 L232 271 L125 271Z", "trim", LINE, 3
    )
    coat += (
        box(110, 259, 140, 18, 4, "trim", LINE, 3) + bow(180, 267, 1, "bright") + kid_collar("porcelain")
    )
    hat = box(202, 19, 28, 46, 4, "velvet", LINE, 4) + box(198, 16, 36, 11, 4, "trim", LINE, 3)
    hat += p("M94 78 L180 14 L265 78 L254 92 L180 70 L107 93Z", "velvet", LINE, 4)
    hat += (
        l("M118 72 L180 27 L241 72 M144 64 L180 41 L214 64", MILK, 3)
        + kid_brim("trim")
        + heart(180, 67, 1.14, "bright")
    )
    token = g(
        box(-33, -24, 66, 72, 6, "wood", LINE, 4)
        + l("M-23 33 L-23 -7 M24 -8 L24 35", GOLD, 3)
        + p("M-46 -18 L1 -52 L46 -18 L39 -6 L0 -34 L-39 -5Z", "trim", LINE, 4)
        + c(0, 5, 18, NAVY, MILK, 3)
        + box(-17, 27, 34, 8, 4, "bright", LINE, 2)
        + e(2, 11, 12, 11, "bright", LINE, 2)
        + c(-1, 7, 2, INK, None)
        + p("M-4 11 L-16 12 L-7 17Z", BLUSH, LINE, 1.8),
        79,
        276,
    )
    back = pair(
        p("M119 191 Q40 188 39 260 L21 341 Q67 385 162 351Z", "trim", LINE, 4)
        + p("M45 240 L67 203 L103 234 L48 282Z M32 337 L63 304 L99 346 L68 360Z", "velvet", LINE, 3)
        + l("M59 220 L105 275 M44 277 L34 330 L65 349", MILK, 3)
        + flower(60, 329, 13, 5, "bright")
    )
    return Look(
        tool, coat, hat, token, back, {"hat": ("steam", 215, 22, 14), "token": ("note", 67, 276, 17)}
    )
