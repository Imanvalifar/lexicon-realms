"""Court of the Lion, the gate maze, astral observatory, fjord and dunes."""

from ink import (
    INK,
    LINE,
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
    beadrow,
)
from tailoring import Look, cap_band, hood, scarf, shaft
from details import ring, uniform


def leonine():
    crown = p(
        "M100 78 L84 24 L132 55 L144 23 L160 40 L180 11 L200 40 L216 23 L228 55 L276 24 L260 78Z",
        "gold",
        INK,
        5,
    )
    crown += p(
        "M115 70 L103 46 L135 65 L146 43 L159 53 L180 28 L201 53 L214 43 L225 65 L257 46 L245 70Z",
        "velvet",
        INK,
        2.7,
    )
    crown += pair(c(85, 24, 6, "gold") + stone(142, 31, 6))
    crown += cap_band("gold", p("M180 40 L203 68 L180 98 L157 68Z", "gold") + stone(180, 68, 14))
    lion = star(0, 0, 55, 11, "gold", 0.81, INK, 4, 15)
    lion += star(0, 0, 44, 10, "leather", 0.82, INK, 2.5)
    lion += pair(c(-23, -20, 11, "gold") + c(-23, -20, 5, "velvet", LINE, 2), 0)
    lion += p("M-26 -15 L-14 -25 L0 -21 L14 -25 L26 -15 L21 10 L0 31 L-21 10Z", "gold")
    lion += pair(p("M-22 -11 L-6 -5 L-10 2 L-16 1Z", INK, None) + l("M-18 -7 L-13 -5", AQUA, 2.8), 0)
    lion += pair(e(-7, 12, 10, 9, "porcelain", INK, 2.2), 0) + p("M-9 4 H9 L0 13Z", INK, INK, 2)
    lion += stone(0, -17, 6)
    guard = p("M27 232 Q86 219 141 232 L134 302 Q124 326 84 349 Q43 331 34 302Z", "gold", INK, 5)
    guard += p("M37 241 L131 241 L124 298 Q114 319 84 337 Q58 320 45 299Z", "velvet", INK, 3)
    guard += g(lion, 84, 279, 0.87)
    robe = uniform(
        "L241 327 L195 344 L180 321 L165 344 L119 327",
        pair(
            p("M136 265 L162 271 L169 326 L158 338 L128 324Z", "trim", INK, 3)
            + l("M137 318 L151 289 L161 324Z", LINE, 3)
            + stone(148, 314, 7)
        ),
        pair(l("M119 202 Q141 249 180 241 M123 199 Q141 233 180 229", GOLD, 4)),
        style="gold",
        shoes="cuff",
        hand="gold",
        neck=pair(
            p("M106 181 Q143 206 180 196 V215 L153 225 Q109 222 102 196Z", "porcelain", INK, 3)
            + p("M118 201 L124 213 L129 203 L137 211 L137 198Z", INK, None)
        )
        + stone(180, 217, 12),
        buckle=g(lion, 180, 265, 0.34),
    )
    head = pair(
        p("M-7 -111 Q-45 -128 -41 -164 L-21 -142 L-17 -174 L0 -153 L0 -114Z", "gold", INK, 3.7), 0
    )
    head += (
        p("M0 -201 L24 -162 L0 -119 L-24 -162Z", "gold")
        + stone(0, -162, 17)
        + box(-17, -118, 34, 12, 4, "velvet")
    )
    staff = shaft(-124, 64, "gold", 12, head, "velvet", 14)
    train = pair(
        p("M154 173 Q74 158 46 233 Q6 310 12 379 L72 353 L169 383Z", "velvet", INK, 6)
        + p("M126 185 Q52 196 25 351 L69 326 L111 343Z", "lining", None)
        + p("M20 311 Q7 355 12 379 L79 360 L103 344 L78 328Z", "porcelain", INK, 4)
        + l("M25 298 Q46 208 109 199", GOLD, 6)
        + beadrow([(30, 346), (51, 341), (73, 336)], 4, INK)
    )
    return Look(
        staff,
        robe,
        crown,
        guard,
        train,
        {"tool": ("rays", 298, 118, 30), "hat": ("glint", 174, 62, 9)},
    )


def cipher():
    head = p("M-13 -186 Q-31 -190 -45 -178 V-157 L-36 -147 H-13Z", "gold", INK, 4)
    head += p("M-45 -150 V-127 H-25 V-137 H-11 V-113 H-39 V-102 H-9 V-147Z", "gold", INK, 4)
    head += box(-11, -199, 22, 151, 5, "gold", INK, 4) + box(-16, -95, 32, 17, 4, "velvet", INK, 3)
    head += stone(0, -84, 9) + l("M-4 -189 L-4 -103", MILK, 3)
    tool = shaft(-114, 30, "gold", 14, head)
    tool += g(
        p("M0 20 L34 52 L0 84 L-34 52Z", "gold", INK, 4)
        + p("M0 35 L17 52 L0 69 L-17 52Z", "velvet", INK, 3)
        + stone(0, 52, 8),
        264,
        276,
        1,
        14,
    )
    hooding = p(
        "M102 78 L95 30 H120 V51 H139 V20 H163 V39 H196 V20 H220 V51 H240 V30 H265 L258 78Z", "velvet"
    )
    hooding += pair(l("M104 39 L111 71 H147 V31 H157", GOLD, 4))
    hooding += cap_band(
        "gold",
        box(159, 47, 42, 45, 4, "velvet")
        + c(180, 62, 8, "bright", INK, 2.7)
        + p("M178 65 L171 82 L189 82 L182 65Z", "bright", INK, 2.2),
    )
    pad = p(
        "M46 257 V238 C46 174 126 174 126 238 V257 H110 V239 C110 202 64 202 64 239 V257Z",
        "gold",
        INK,
        5,
    )
    pad += l("M54 225 Q66 194 96 204", MILK, 3)
    pad += box(26, 236, 117, 97, 15, "velvet", INK, 5) + box(32, 241, 104, 86, 12, "gold", INK, 2.5)
    pad += g(
        p("M-41 -32 H5 V-22 H31 L41 -12 V31 H-41Z", "lining", INK, 3)
        + l(
            "M-36 -25 H-24 V-9 H-33 V14 H-26 V24 M24 -12 H34 V0 H27 V21 H34 M-20 -27 H-10 M1 18 V28 H19 V17",
            GOLD,
            3.5,
        )
        + ring(0, 0, 24, "bright", 8),
        84,
        284,
    )
    pad += c(84, 280, 8, INK, None) + p("M81 283 L76 297 L92 297 L87 283Z", INK, None)
    coat = uniform(
        "L231 340 L180 355 L129 340",
        pair(
            l("M142 274 V333 H160 V320 H149 V293 H160 V281 H168 V307 H161", GOLD, 4)
            + p("M170 276 V341 L180 348 L180 281Z", "lining", None)
        ),
        pair(l("M142 208 V234 H152 V218 H164 V244 H178 V233", GOLD, 4)),
        style="rolled",
        neck=scarf("lining"),
        shoes="plate",
        buckle=box(164, 251, 32, 28, 6, "gold") + stone(180, 265, 10),
    )
    stairs = pair(
        p(
            "M169 140 H116 V165 H87 V187 H57 V210 H27 V363 L56 356 V339 H84 V319 H111 V301 H153Z",
            "lining",
            INK,
            5,
        )
        + l("M124 150 V174 H95 V196 H66 V219 H38 V344 H46 V328 H72 V309 H101 V291 H127", GOLD, 6)
        + l("M91 192 V168 H66 V146 H39 V122 H18 V174 H42 V196 H66 V222", "@accent", 5)
        + p("M18 115 L39 143 L18 165 L7 143Z", "bright", INK, 4)
    )
    return Look(
        tool,
        coat,
        hooding,
        pad,
        stairs,
        {"token": ("orbit", 84, 284, 29), "tool": ("glint", 304, 98, 10)},
    )


def _crescent(x, y, s=1, a=0, fill="gold"):
    return g(
        p(
            "M11 -39 C-49 -40 -50 45 12 37 C27 34 36 22 39 12 Q18 24 4 12 Q-17 -10 11 -39Z",
            fill,
            INK,
            4,
        )
        + l("M-26 -4 Q-24 -22 -10 -27", MILK, 3),
        x,
        y,
        s,
        a,
    )


def umbra():
    moon = _crescent(0, -153, 1.08, -21) + star(11, -166, 21, 5, "bright", 0.45, INK, 3)
    moon += pair(p("M0 -124 L-22 -117 L-7 -95 L0 -73Z", "trim", INK, 3.3), 0) + stone(0, -114, 10)
    tool = shaft(-118, 76, "lining", 10, moon, "gold")
    tiara = pair(
        p("M180 58 Q139 75 83 30 Q95 68 119 71 L101 77 L110 89 Q157 72 180 96Z", "silver", INK, 4)
        + p("M180 64 L116 57 L147 74 L180 79Z", "trim", INK, 2)
        + star(124, 64, 9)
        + star(150, 48, 8, 4, "bright")
    )
    tiara += _crescent(180, 46, 0.97, -56) + stone(180, 40, 14, "trim")
    coat = uniform(
        "L249 350 L213 333 L180 382 L147 333 L111 350",
        pair(
            p("M173 275 L161 344 L130 311 L140 275Z", "trim", INK, 3)
            + l("M126 331 L139 284 L158 313 L167 289", MILK, 3)
            + star(151, 308, 11, 4, "gold", 0.38, INK, 2)
        )
        + p("M155 274 L180 288 L205 274 L180 363Z", "lining", INK, 2)
        + star(180, 316, 19, 4, "bright", 0.31),
        pair(p("M134 199 Q142 221 180 239 L180 253 Q138 243 122 200Z", "silver", INK, 3.2)),
        style="puff",
        neck=scarf("lining") + star(180, 220, 14),
        buckle=_crescent(180, 264, 0.47, -39),
        shoes="plate",
        hand="plate",
    )
    orrery = box(60, 322, 53, 13, 5, "velvet") + p(
        "M68 322 Q85 308 80 284 H92 Q87 308 104 322Z", "gold"
    )
    orrery += (
        ring(86, 267, 52, "lining", 15)
        + c(86, 267, 29, "trim", INK, 3)
        + p("M59 264 Q62 237 90 238 L81 251 L90 268 L75 282Z", "velvet", INK, 2.5)
    )
    orrery += g(
        e(0, 0, 64, 15, "none", INK, 8) + e(0, 0, 64, 15, "none", GOLD, 4) + stone(-53, -9, 9),
        86,
        267,
        1,
        -32,
    )
    rings = g(
        e(0, 0, 175, 65, "none", INK, 12)
        + e(0, 0, 175, 65, "none", "@accent", 6)
        + e(0, 0, 165, 52, "none", GOLD, 3)
        + stone(-144, -32, 23)
        + star(141, 39, 21, 4, "bright", 0.42, INK, 4),
        180,
        240,
        1,
        31,
    )
    rings += g(
        e(0, 0, 174, 75, "none", INK, 10)
        + e(0, 0, 174, 75, "none", GOLD, 5)
        + star(-149, 38, 22, 4, "trim")
        + stone(136, -48, 19),
        180,
        240,
        1,
        -34,
    )
    return Look(
        tool,
        coat,
        tiara,
        orrery,
        rings,
        {"token": ("orbit", 86, 267, 40), "hat": ("glint", 181, 36, 10)},
    )


def _ice(x, y, r):
    return g(
        radial(l("M0 0 V-27 M-8 -21 L0 -13 L8 -21", NAVY, 7), 6)
        + radial(l("M0 0 V-27 M-8 -21 L0 -13 L8 -21", AQUA, 3.5), 6)
        + stone(0, 0, 7),
        x,
        y,
        r / 30,
    )


def narwhal():
    head = p("M-53 -118 Q-30 -183 43 -157 L51 -123 Q-8 -146 -53 -118Z", "silver", INK, 5)
    head += l("M-38 -132 Q-12 -164 34 -150", GLINT, 4)
    head += (
        p("M-18 -171 L8 -181 L24 -156 L12 -119 H-14Z", "velvet")
        + _ice(2, -149, 18)
        + box(-11, -117, 22, 11, 4, "trim")
    )
    tool = shaft(-149, 72, "wood", 12, head)
    cap = hood("velvet") + pair(
        p("M118 69 Q78 47 91 12 Q107 46 144 39 L141 64Z", "porcelain", INK, 4)
        + l("M103 43 L110 34 M115 51 L125 40", COPPER, 2.5)
    )
    cap += p(
        "M96 91 Q76 68 110 61 Q112 46 142 55 Q155 33 176 51 Q204 31 220 54 Q258 44 257 66 Q284 71 263 94 L239 90 L214 97 L189 87 L167 96 L144 87 L117 98Z",
        "silver",
        INK,
        4.5,
    ) + _ice(181, 68, 25)
    mantle = pair(
        p(
            "M180 192 Q132 174 108 190 Q82 192 98 211 Q111 239 133 225 Q139 244 163 225 Q174 237 180 224Z",
            "silver",
            INK,
            3.5,
        )
    )
    coat = uniform(
        "L233 319 L214 330 L194 319 L180 331 L166 319 L146 330 L127 319",
        p(
            "M129 308 L147 304 L165 310 L180 302 L195 310 L213 304 L231 308 L232 317 L212 328 L196 318 L180 329 L164 318 L148 328 L128 317Z",
            "silver",
            INK,
            3,
        )
        + pair(
            p("M135 276 L163 279 L159 301 L135 296Z", "trim", INK, 2.6)
            + l("M141 287 L148 292 L155 286", MILK, 3)
        ),
        l("M177 213 V254 M142 237 H221", "@accent", 6),
        style="trim",
        neck=mantle + _ice(180, 224, 17),
        shoes="cuff",
        hand="plate",
    )
    shield = ring(83, 276, 61, "lining", 16)
    shield += p(
        "M43 292 Q25 254 60 246 Q84 240 97 273 Q113 294 116 265 L108 254 L132 252 L129 278 Q126 305 99 313 Q62 327 43 292Z",
        "trim",
        INK,
        4,
    )
    shield += p("M44 288 Q89 309 123 289 Q112 309 84 311 Q55 313 44 288Z", "porcelain", INK, 2.6)
    shield += c(64, 267, 5, INK, None) + p("M65 249 L39 208 L49 258Z", "gold", INK, 3)
    shield += p("M86 276 Q83 301 105 289Z", "velvet", INK, 2.6)
    sky = pair(
        p(
            "M132 139 L102 309 L62 348 L48 305 L21 331 L24 162 L51 195 L78 138 L94 180Z",
            "lining",
            INK,
            5,
        )
        + p("M30 179 L52 220 L76 159 L93 200 L118 170 L90 240 L67 192 L52 284Z", "bright", None)
        + p("M29 225 L46 282 L32 304Z M60 267 L92 218 L69 315Z", "trim", None)
        + _ice(50, 171, 16)
    )
    return Look(
        tool,
        coat,
        cap,
        shield,
        sky,
        {"token": ("bubbles", 85, 239, 23), "tool": ("snow", 297, 126, 42)},
    )


def khepri():
    crook = p(
        "M-10 -107 V-156 C-9 -208 56 -200 47 -159 Q42 -134 17 -141 L21 -163 Q30 -159 31 -169 C31 -180 10 -180 11 -156 L11 -104Z",
        "gold",
        INK,
        4.4,
    )
    crook += (
        l("M-3 -155 Q-3 -181 20 -186", GLINT, 4)
        + box(-14, -129, 28, 15, 4, "trim")
        + stone(29, -147, 10)
    )
    tool = shaft(-121, 93, "gold", 9, crook, "velvet", 15) + g(
        "".join(box(-8, y, 16, 9, 1, "velvet", INK, 1.7) for y in (-89, -72, -55, 47, 65)),
        264,
        276,
        1,
        9,
    )
    hat = pair(
        p("M171 44 L96 29 L120 89 L179 69Z", "gold", INK, 4)
        + p("M156 47 L117 42 L124 64 L158 63Z", "velvet", INK, 2)
        + l("M133 46 L137 62 M146 48 L149 64", GOLD, 3)
    )
    hat += (
        cap_band("velvet", stone(180, 71, 13))
        + c(180, 43, 33, "gold", INK, 4)
        + c(180, 43, 24, "bright", INK, 2)
        + l("M164 41 Q164 27 181 26", MILK, 3.5)
    )
    hat += pair(p("M180 92 Q132 79 141 24 Q156 73 180 72Z", "gold", INK, 3))
    wrap = uniform(
        "L231 309 L181 351 L129 309",
        pair(
            p("M135 272 L132 309 L180 346 L180 322Z", "porcelain", INK, 3)
            + l("M141 280 L174 310 M143 292 L176 321 M141 302 L173 332", COPPER, 2.7)
        )
        + p("M159 268 L201 268 L193 323 L180 337 L166 323Z", "velvet", INK, 3)
        + stone(180, 302, 11),
        "".join(
            p(f"M{x} {y} l13 0 v7 l-6 6 l-7 -6Z", "gold", INK, 1.6)
            for x in range(139, 215, 14)
            for y in [227, 240]
        ),
        style="gold",
        neck=p("M112 181 Q180 202 248 181 Q211 267 111 194Z", "gold", INK, 4)
        + l("M126 193 Q181 231 230 194", "@thread", 6),
        shoes="gold",
        hand="gold",
    )
    beetle = pair(
        p("M0 -4 L-26 -21 L-54 -47 L-51 -22 L-40 2 L-24 22 L0 16Z", "gold", INK, 3.6)
        + p("M-7 0 L-46 -28 L-39 -7 L-23 12Z", "velvet", INK, 2)
        + l("M-38 -26 L-31 -10 M-27 -17 L-21 1", GOLD, 3),
        0,
    )
    beetle += (
        c(0, -24, 21, "bright", INK, 3)
        + e(0, 9, 22, 29, "gold", INK, 3.7)
        + e(0, 9, 16, 24, "trim", INK, 2)
        + l("M0 2 V31 M-14 2 H14", INK, 3.5)
        + stone(0, -8, 10, "velvet")
    )
    shield = (
        p("M27 221 L85 206 L142 221 L139 285 Q132 328 85 350 Q40 330 30 285Z", "gold", INK, 5)
        + p("M33 227 L85 215 L136 227 L127 294 L84 337 L41 294Z", "lining", INK, 3)
        + g(beetle, 84, 280)
    )
    plumage = pair(
        "".join(
            g(
                p("M6 9 Q-36 -7 -6 -123 Q-4 -141 2 -167 Q33 -86 12 -10Z", color, INK, 4)
                + p("M-13 -83 L-3 -131 L12 -78Z", "gold", INK, 2)
                + l("M-1 -102 L-1 -12", GOLD, 3.4),
                126,
                250,
                0.68,
                a,
            )
            for a, color in [
                (-157, "trim"),
                (-138, "velvet"),
                (-119, "trim"),
                (-100, "velvet"),
                (-81, "trim"),
                (-62, "velvet"),
                (-43, "trim"),
            ]
        )
    )
    return Look(
        tool,
        wrap,
        hat,
        shield,
        plumage,
        {"hat": ("rays", 180, 43, 29), "token": ("glint", 84, 251, 10)},
    )
