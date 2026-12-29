"""The Citadel coast, from the glen to the lantern bridge."""

from ink import (
    INK,
    LINE,
    MILK,
    GOLD,
    GLINT,
    COPPER,
    PINE,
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
)
from tailoring import Look, belt, cap_band, hood, scarf, shaft, suit


def antlers(x, y, s):
    beam = p(
        "M-7 2 Q-21 -21 -44 -21 L-61 -39 L-59 -60 L-49 -45 L-43 -40 L-37 -66 L-31 -53 L-32 -31 L-22 -24 L-21 -43 L-10 -34 L-8 -17 L2 -3Z",
        "gold",
        INK,
        4,
    )
    beam += l("M-50 -38 L-37 -28 L-18 -19 L-10 -6", MILK, 3)
    return g(pair(beam, 0), x, y, s)


def hart():
    head = p("M0 -220 L21 -149 L0 -103 L-21 -149Z", "silver", INK, 4)
    head += p("M0 -208 L0 -115 L15 -149Z", "velvet", None)
    head += pair(
        p("M0 -103 Q-32 -127 -36 -168 Q-14 -151 0 -103Z", "velvet", INK, 3)
        + l("M-28 -153 L-9 -119", GOLD, 2.8),
        0,
    )
    head += box(-11, -106, 22, 13, 3, "gold", INK, 3) + stone(0, -121, 14)
    head += g(leaf(0, 0, 1.16, 219, "trim"), 5, -94)
    tool = shaft(-132, 73, angle=13, head=head)
    skirt = pair(
        p("M132 254 L184 271 L165 321 L120 349 L123 324 L103 326Z", "lining", INK, 4)
        + p("M137 272 L163 280 L120 314Z", "trim", INK, 3)
    )
    skirt += pair(leaf(157, 272, 1.85, 212, "velvet")) + leaf(180, 270, 2.45, 180, "velvet")
    chest = pair(
        l("M141 219 L152 230 L164 223 L180 234 M139 232 L152 243 L164 236 L180 247", "@shine", 3)
    )
    chest += p("M138 199 L148 191 L226 243 L217 255Z", "leather", INK, 3)
    chest += beadrow([(154, 205), (164, 213), (175, 221), (186, 229), (196, 237), (206, 244)])
    shoulder = pair(leaf(132, 205, 1.82, 243) + leaf(136, 203, 1.45, 256, "trim") + stone(126, 204, 8))
    coat = suit(skirt, chest, shoulder, scarf("velvet"), belt())
    hat = antlers(180, 88, 1.12) + pair(leaf(141, 78, 1.43, -70)) + cap_band("leather")
    hat += leaf(181, 71, 0.99) + stone(180, 77, 13)
    token = g(
        p(
            "M0 -63 Q-28 -43 -61 -44 L-50 22 Q-25 66 0 77 Q33 60 52 19 L60 -45 Q31 -45 0 -63Z",
            "gold",
            INK,
            5,
        )
        + p(
            "M0 -50 Q-18 -37 -49 -34 L-39 19 Q-21 51 0 62 Q24 44 40 16 L48 -34 Q20 -36 0 -50Z",
            "leather",
            INK,
            3,
        )
        + l("M-27 -33 L-24 29 M-13 -39 L-14 46 M1 -45 L1 53 M15 -39 L14 42 M30 -32 L27 28", COPPER, 4)
        + antlers(0, 3, 0.66)
        + p(
            "M-17 -4 L-28 -8 L-20 7 L-11 7 L-6 32 L8 32 L13 6 L23 4 L28 -9 L15 -4 L1 -9Z",
            "porcelain",
            INK,
            3,
        )
        + pair(c(-7, 5, 2.4, INK, None), 0)
        + e(0, 27, 6, 4, INK, None)
        + pair(beadrow([(-53, -39), (-46, 6), (-31, 42)]), 0)
        + stone(0, 46, 6),
        87,
        277,
        0.96,
    )
    back = pair(
        p(
            "M145 194 Q79 177 58 250 L23 322 L48 311 L24 365 L91 346 L63 383 L156 343 L178 202Z",
            "lining",
            INK,
            5,
        )
        + p("M126 193 Q38 213 14 164 L27 224 L45 218 L40 248 L74 236Z", "trim", INK, 4)
        + leaf(106, 214, 2.9, -60)
        + leaf(84, 227, 2.32, -16, "bright")
        + leaf(101, 255, 2.4, -100, "velvet")
        + leaf(131, 320, 2.8, 235, "velvet")
        + l("M42 355 Q72 325 95 290 M84 368 L114 340", GOLD, 4)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("firefly", 297, 156, 20), "hat": ("glint", 180, 75, 9)}
    )


def pomme(x, y, s):
    return g(
        p("M-8 -22 L-14 -38 L-3 -32 L1 -43 L7 -31 L18 -37 L11 -20Z", "gold", INK, 3)
        + p("M0 -21 C-38 -35 -39 26 0 27 C40 28 39 -35 0 -21Z", "bright", INK, 4)
        + l("M-20 -8 Q-15 -19 -8 -15", GLINT, 4)
        + pair(c(-9, 5, 4, "trim", MILK, 2), 0)
        + c(0, 14, 3, MILK, None),
        x,
        y,
        s,
    )


def garnet():
    blade = p("M0 -207 L13 -153 L7 -47 L-6 -47 L-13 -154Z", "silver", INK, 4)
    blade += p("M0 -199 L8 -146 L0 -48Z", "trim", None)
    blade += l("M0 -166 L0 -72", GOLD, 2.6) + star(0, -139, 11, 4, "bright")
    blade += p(
        "M-15 -47 C-54 -76 -54 -23 -12 -16 L-16 -27 Q-43 -49 -24 -44 L8 -28 L37 -44 L40 -58 L8 -44Z",
        "gold",
        INK,
        4,
    )
    blade += l("M19 -46 C70 -36 44 19 6 28", INK, 10) + l("M19 -46 C70 -36 44 19 6 28", GOLD, 5)
    blade += pomme(0, -51, 0.55)
    tool = shaft(-47, 45, angle=13, head=blade, material="gold")
    hem = pair(
        p("M133 259 L184 266 L160 340 L109 325Z", "trim", INK, 4)
        + p("M134 284 L146 286 L131 319 L121 316Z", "gold", None)
    )
    hem += p("M146 262 L214 262 L209 339 L180 367 L151 339Z", "velvet", INK, 4)
    hem += pomme(180, 315, 0.82) + l("M154 334 L180 356 L206 334", GOLD, 4)
    lapel = pair(
        p("M125 199 L141 184 L177 255 L147 240Z", "porcelain", INK, 3)
        + beadrow([(160, 225), (166, 239), (171, 249)])
    )
    lapel += l("M179 211 L180 255", "@welt", 3)
    shoulder = pair(
        e(110, 215, 27, 23, "velvet", INK, 4)
        + l("M108 197 Q92 216 102 234 M121 200 Q106 220 120 235", GOLD, 5)
        + p("M82 214 Q92 182 139 188 L126 208 L104 207Z", "gold", INK, 4)
    )
    coat = suit(
        hem,
        lapel,
        shoulder,
        scarf("porcelain") + stone(180, 218, 10),
        belt(star(180, 265, 18, 8, "gold", 0.72) + stone(180, 265, 9)),
        "cuff",
        "gold",
    )
    hat = pair(
        "".join(leaf(167 - i * 15, 83 - i * 2, 1.1 + i * 0.18, -29 - i * 11, "gold") for i in range(5))
    )
    hat += cap_band("velvet", pomme(180, 72, 0.9))
    hat += pair(pomme(128, 71, 0.46) + beadrow([(101, 71), (113, 66), (145, 69), (153, 67)]))
    token = g(
        c(0, 0, 65, "gold", INK, 5)
        + c(0, 0, 54, "velvet", INK, 3)
        + c(0, 0, 44, "porcelain", INK, 3)
        + radial(e(0, -56, 3.3, 5, "bright", INK, 1), 16)
        + radial(leaf(0, -24, 0.51, 35, "gold"), 8)
        + pomme(0, 4, 1.01),
        86,
        278,
        0.96,
    )
    back = pair(
        p("M140 184 L135 300 L35 345 L52 290 L21 301 L57 143Z", "velvet", INK, 5)
        + p("M57 160 L138 190 L117 211 L47 187Z", "trim", INK, 3)
        + l("M55 195 L32 288 L61 277 L47 331 L105 299", GOLD, 4)
        + p("M60 162 L51 121 L74 132 L82 109 L93 141 L110 127 L108 174Z", "gold", INK, 4)
        + g(pomme(0, 0, 0.78), 61, 226, 1, 16)
        + stone(53, 162, 10)
        + g(box(-4, -80, 8, 211, 4, "gold", INK, 2), 136, 238, 1, -20)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("glint", 299, 141, 12), "token": ("orbit", 86, 278, 43)}
    )


def orchid():
    top = pair(
        p(
            "M0 -115 Q-41 -113 -38 -171 Q-32 -185 -11 -174 L-10 -163 Q-38 -158 -24 -141 L0 -152Z",
            "gold",
            INK,
            4,
        ),
        0,
    )
    top += leaf(0, -98, 1.35, 234, "velvet")
    top += flower(0, -162, 39, 5, "trim") + star(0, -161, 15, 5, "bright", 0.55)
    tool = shaft(-146, 104, angle=14, head=top)
    hem = p("M129 254 L231 251 L257 323 L212 316 L203 356 L153 377 L152 351 L113 364Z", "velvet", INK, 5)
    hem += p("M211 265 Q172 315 124 349 L156 335 L158 366 Q216 338 236 288Z", "trim", INK, 3)
    hem += (
        l("M141 358 Q197 307 217 279", GOLD, 4)
        + leaf(175, 334, 1.19, 51, "gold")
        + leaf(162, 343, 0.85, 18)
    )
    chest = p("M127 220 L222 181 L239 210 L148 255 L135 244Z", "trim", INK, 4) + l(
        "M144 246 L226 205", MILK, 3
    )
    chest += pair(leaf(175, 227, 0.58, 64, "bright"))
    shoulders = pair(
        p("M137 182 Q89 174 84 228 L110 216 L129 234Z", "velvet", INK, 4) + flower(112, 202, 17, 5)
    )
    coat = suit(
        hem,
        chest,
        shoulders,
        scarf("lining"),
        belt(flower(185, 263, 17, 5, "bright"), "velvet") + g(flask(), 136, 277, 0.37, -10),
        "wrap",
    )
    hat = hood() + p("M96 65 Q122 28 245 70 L264 91 Q155 54 122 102 L100 90Z", "trim", INK, 4)
    hat += p("M95 86 Q171 27 234 30 L259 56 Q194 56 126 101Z", "velvet", INK, 4)
    hat += (
        l("M107 87 Q159 48 233 42", GOLD, 4) + leaf(221, 60, 1.41, 38, "bright") + flower(222, 66, 33, 5)
    )
    token = g(flask(), 86, 289, 1.05, 8)
    back = pair(
        p("M148 191 Q105 60 34 95 Q15 214 114 240 L50 307 Q37 356 128 327 L174 240Z", "bright", INK, 5)
        + p("M146 209 Q74 99 40 113 Q32 211 146 209Z", "velvet", INK, 3)
        + l("M41 100 L82 177 L145 214 M48 146 L78 171 L70 129 M67 315 L138 264", MILK, 4)
        + p("M126 206 Q-3 185 22 326 Q101 314 149 217Z", "trim", INK, 5)
        + p("M36 297 Q41 225 103 226Z", "velvet", INK, 3)
        + stone(45, 273, 14)
        + beadrow([(37, 228), (48, 218), (61, 211), (73, 207)])
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("moth", 306, 119, 29), "token": ("bubbles", 86, 301, 26)}
    )


def flask():
    return (
        box(-15, -66, 30, 23, 4, "wood", INK, 4)
        + p("M-13 -51 L-14 -30 C-79 11 -25 58 10 46 Q60 40 39 -8 L13 -30 L13 -51Z", "silver", INK, 4)
        + p("M-30 0 C-18 -22 14 2 30 -11 Q58 34 4 39 Q-38 37 -30 0Z", "bright", PINE, 3)
        + l("M-27 -9 Q-24 -16 -18 -17 M-31 12 L-26 20", GLINT, 4)
        + box(-21, -53, 42, 10, 4, "gold", INK, 3)
        + leaf(11, -38, 0.89, 117)
        + stone(9, -40, 9)
    )


def triton():
    blade = pair(
        p("M-6 -99 L-32 -117 L-39 -175 L-27 -162 L-22 -180 L-21 -132 L-8 -122Z", "gold", INK, 4)
        + p("M-33 -154 L-26 -140 L-29 -123Z", "bright", None),
        0,
    )
    blade += p("M0 -224 L17 -166 L8 -170 L9 -96 L-9 -96 L-8 -170 L-16 -166Z", "silver", INK, 4)
    blade += p("M0 -206 L8 -181 L1 -146 L-5 -165Z", "trim", None)
    blade += star(0, -108, 21, 6, "gold", 0.68) + stone(0, -108, 12)
    tool = shaft(-109, 99, material="silver", head=blade)
    skirt = pair(
        p("M128 256 L180 266 L156 353 L140 329 L107 349Z", "lining", INK, 4)
        + l("M139 289 L118 331 L140 313 L153 334", AQUA, 4)
    )
    skirt += p("M146 261 L216 261 Q205 335 180 368 Q150 327 146 261Z", "trim", INK, 4)
    skirt += p("M181 353 Q161 328 160 291 L181 307 L201 292Z", "silver", INK, 3)
    scales = "".join(
        p(f"M{x - 10} {y} Q{x} {y + 23} {x + 10} {y}", fill, INK, 2.5)
        for y, count, fill in [(237, 4, "velvet"), (224, 5, "trim"), (211, 4, "silver")]
        for x in range(180 - (count - 1) * 10, 181 + count * 10 - 10, 20)
    )
    shoulder = pair(
        p("M131 188 L79 164 L84 193 L69 197 L107 230 L139 216Z", "trim", INK, 4)
        + p("M82 202 L111 211 L89 181 L125 199 L113 219Z", "silver", INK, 2.5)
        + stone(123, 207, 8)
    )
    coat = suit(
        skirt, scales, shoulder, scarf("velvet"), belt(stone(180, 265, 16), "gold"), "plate", "plate"
    )
    coral = p(
        "M128 92 L98 63 L98 43 L82 36 L79 20 L89 18 L96 28 L108 29 L111 55 L128 64 L119 39 L122 15 L134 20 L132 37 L151 54 L152 79Z",
        "bright",
        INK,
        4,
    )
    hat = (
        pair(coral)
        + cap_band("silver")
        + pair(leaf(175, 76, 1.24, -45, "trim"))
        + star(180, 61, 32, 5, "gold", 0.58)
        + stone(180, 60, 15, "porcelain")
    )
    ribs = "".join(
        g(p("M0 17 Q-26 -52 -12 -73 Q0 -84 12 -71 L10 15Z", "silver", INK, 3), angle=a)
        for a in range(-70, 71, 28)
    )
    token = g(
        ribs
        + e(0, 15, 50, 23, "velvet", INK, 4)
        + c(0, -5, 26, "porcelain", LINE, 3)
        + e(-6, -14, 10, 5, GLINT, None)
        + p("M-47 15 Q0 35 47 15 L37 45 L17 59 L0 45 L-18 59 L-35 46Z", "trim", INK, 4)
        + l("M-30 26 L-15 47 M0 26 L0 41 M30 26 L15 47", MILK, 3),
        89,
        283,
        0.93,
    )
    back = pair(
        p("M178 233 Q99 202 21 143 Q16 225 72 225 L24 250 Q24 326 151 347 L115 313Z", "velvet", INK, 5)
        + p("M87 216 Q41 201 31 165 L128 229 L39 261 Q68 316 124 328 L76 268 L142 241Z", "trim", INK, 3)
        + l("M46 173 L77 204 M50 188 L76 209 M51 266 L71 268 L82 297", AQUA, 3)
        + beadrow([(37, 192), (44, 202), (52, 210), (37, 279), (45, 292), (54, 303)], 4, MILK)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("glint", 306, 92, 10), "token": ("bubbles", 90, 272, 27)}
    )


def maple_leaf(x, y, s):
    return g(
        p(
            "M0 -29 L7 -12 L21 -23 L16 -5 L28 -4 L10 10 L16 16 L3 13 L0 25 L-3 13 L-17 17 L-12 9 L-26 -5 L-14 -3 L-20 -21 L-7 -12Z",
            "gold",
            INK,
            2.4,
        )
        + l("M0 13 L0 -15 M-13 -8 L0 6 L12 -7", COPPER, 2),
        x,
        y,
        s,
    )


def maple():
    blade = p("M-8 -129 Q29 -151 16 -229 Q-26 -204 -23 -149Z", "silver", INK, 4)
    blade += p("M-10 -142 Q-13 -173 10 -210 Q-1 -180 -1 -141Z", "velvet", None)
    blade += p("M-24 -136 L24 -145 L13 -126 L-18 -120Z", "gold", INK, 4)
    blade += l("M19 -137 L31 -115", INK, 4) + g(lantern(), 31, -85, 0.68, -12)
    tool = shaft(-137, 107, angle=11, head=blade, material="shadow")
    hem = p("M124 251 Q105 334 110 366 Q181 378 251 362 Q253 334 233 249Z", "lining", INK, 4)
    hem += pair(
        p("M133 274 L173 275 L151 356 L103 344Z", "velvet", INK, 4)
        + l("M126 295 L115 337 L143 345", GOLD, 3)
        + maple_leaf(143, 312, 0.52)
    )
    hem += pair(l("M170 313 L164 363", MILK, 2, 0.75))
    chest = pair(p("M142 193 L190 238 L171 252 L120 213Z", "trim", INK, 3))
    chest += p("M217 187 L150 244 L175 252 L234 210Z", "porcelain", INK, 4) + l(
        "M218 202 L169 244", COPPER, 3
    )
    shoulder = pair(
        p("M132 194 Q88 188 77 243 L62 274 L114 255Z", "velvet", INK, 4)
        + p("M76 252 L116 233 L111 253 L69 267Z", "trim", INK, 3)
        + maple_leaf(104, 220, 0.56)
    )
    coat = suit(hem, chest, shoulder, scarf("lining"), belt(maple_leaf(180, 263, 0.8), "gold"), "wrap")
    mask = p("M0 -24 L34 -50 L35 -12 Q50 8 7 37 L-7 37 Q-46 9 -36 -12 L-35 -50Z", "porcelain", INK, 4)
    mask += pair(
        p("M-29 -36 L-22 -10 L-11 -19Z M-33 6 L-17 2 L-8 12 L-23 13Z", "velvet", None)
        + l("M-28 -4 Q-18 -13 -9 -5 M-23 5 L-12 10", INK, 3),
        0,
    )
    mask += maple_leaf(0, -9, 0.43) + e(0, 23, 6, 4, INK, None)
    hat = cap_band("lining", maple_leaf(174, 76, 0.66)) + g(mask, 225, 68, 0.93, 14)
    fan = "".join(
        g(
            p("M0 38 L-16 -61 Q0 -79 16 -61Z", f, INK, 2.6) + l("M0 37 L0 -36", GOLD, 2.6),
            angle=-78 + i * 26,
        )
        for i, f in enumerate(["velvet", "trim"] * 3 + ["velvet"])
    )
    token = g(
        fan + maple_leaf(0, -23, 0.75) + box(-6, 26, 12, 35, 5, "gold", INK, 3) + stone(0, 31, 10),
        84,
        280,
        0.96,
        -13,
    )
    back = pair(
        "".join(
            g(
                p("M0 0 Q-39 -46 0 -134 Q24 -85 0 0Z", f, INK, 4)
                + p("M-3 -127 L-11 -98 L8 -73 L4 -105Z", "lining", None)
                + l("M-5 -16 L-3 -91", GOLD, 3),
                x,
                y,
                1,
                a,
            )
            for x, y, a, f in [
                (115, 205, -41, "porcelain"),
                (116, 247, -49, "silver"),
                (129, 278, -54, "porcelain"),
                (133, 313, -53, "velvet"),
            ]
        )
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("flame", 311, 198, 9), "hat": ("glint", 226, 52, 7)}
    )


def lantern():
    return (
        box(-23, -30, 46, 58, 14, "bright", INK, 4)
        + box(-18, -37, 36, 10, 4, "velvet", INK, 3)
        + box(-18, 25, 36, 11, 4, "gold", INK, 3)
        + l("M-21 12 L21 12 M-21 -16 L21 -16 M-14 -25 L-14 23 M14 -25 L14 23", COPPER, 2.8)
        + p("M0 37 L-7 57 L7 57Z", "velvet", INK, 2.5)
    )
