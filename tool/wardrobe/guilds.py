"""Textiles, cottage trades, the mariner and the clock tower."""

from ink import (
    INK,
    MILK,
    GLINT,
    GOLD,
    COPPER,
    NAVY,
    AQUA,
    PINE,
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
    flower,
    bow,
)
from tailoring import Look, cap_band, hood, scarf, shaft
from details import cog, ring, stitch_button, feather, droplet, book, buttons, uniform


def plume(x, y, s=1, a=0):
    return g(feather(fill="velvet") + droplet(7, -69, 26, "trim") + stone(8, -66, 15), x, y, s, a)


def brocade():
    tool = shaft(
        -89,
        63,
        "silver",
        14,
        p("M0 -229 L11 -111 Q16 -54 0 -62 Q-22 -55 -10 -114Z", "silver", INK, 4)
        + e(0, -90, 5, 18, "lining", INK, 2)
        + l("M0 -88 C49 -149 55 -49 15 -50 Q-5 -50 -6 -33", "@accent", 6)
        + flower(2, -49, 15, 5),
    )
    coat = uniform(
        "L245 363 L202 340 L180 296 L151 341 L111 360",
        pair(plume(157, 275, 0.72, 200)) + p("M157 279 L180 345 L200 280Z", "trim", INK, 3),
        pair(l("M135 221 C170 194 158 257 180 235 M144 244 Q154 228 162 236", GOLD, 3)),
        "puff",
        scarf("velvet"),
        stitch_button(180, 265, 13),
        "cuff",
    )
    hat = hood("trim") + plume(218, 79, 0.74, 45) + cap_band("velvet", stitch_button(178, 77, 16))
    spool = box(-34, -40, 68, 82, 6, "trim", INK, 4) + l(
        "M-30 -27 L33 4 L-30 26 L31 9 L-30 -5 L31 -17", MILK, 3
    )
    token = g(
        spool
        + box(-43, -52, 86, 17, 5, "gold")
        + box(-43, 36, 86, 16, 5, "gold")
        + l("M21 23 Q65 7 46 54 Q36 73 8 59", "@accent", 6)
        + stitch_button(0, 0, 16),
        85,
        279,
        1.03,
        -13,
    )
    back = pair(
        "".join(
            plume(x, y, s, a)
            for x, y, s, a in [
                (132, 240, 1.58, -30),
                (132, 249, 1.3, -56),
                (145, 259, 1.15, -80),
                (155, 281, 1.31, -112),
                (136, 301, 1.27, -141),
            ]
        )
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("glint", 315, 88, 11), "back": ("firefly", 52, 183, 21)}
    )


def copper():
    kettle = (
        box(-38, -175, 76, 78, 10, "trim", INK, 5)
        + box(-44, -179, 18, 88, 7, "silver", INK, 4)
        + box(23, -179, 18, 88, 7, "silver", INK, 4)
    )
    kettle += (
        l("M-14 -181 Q-20 -225 14 -206 L15 -181", INK, 11)
        + l("M-14 -181 Q-20 -225 14 -206 L15 -181", GOLD, 5)
        + cog(0, -139, 24)
    )
    tool = shaft(-160, 57, "wood", 14, kettle)
    apron = p(
        "M150 188 L161 191 L159 218 L199 218 L204 188 L215 191 L231 324 Q180 345 127 324Z",
        "leather",
        INK,
        4,
    )
    apron += l("M154 224 L207 224 L219 312 Q174 331 139 314Z", GOLD, 2.5) + buttons(2, 18)
    coat = uniform(
        "L250 314 L219 350 L144 350 L107 309",
        pair(l("M120 307 L145 342 L168 341", MILK, 3)),
        apron,
        "rolled",
        scarf("lining"),
        cog(181, 269, 21),
        "cuff",
        "gold",
    )
    hat = (
        hood("leather")
        + cap_band("velvet", box(163, 57, 35, 21, 3, "gold"))
        + pair(
            e(140, 64, 34, 29, "trim", INK, 4)
            + e(140, 64, 25, 21, "silver", INK, 3)
            + l("M125 62 L134 52 M136 68 L151 53", MILK, 4)
            + stone(106, 63, 6)
        )
    )
    token = g(
        l("M-35 -4 Q-28 -91 21 -49 Q40 -32 35 0", INK, 13)
        + l("M-35 -4 Q-28 -91 21 -49 Q40 -32 35 0", GOLD, 6)
        + p("M-40 -15 L-21 -32 L-6 -20 L14 -39 L35 -9Z", "shadow", INK, 4)
        + p("M-48 -14 L48 -14 L33 49 L-32 49Z", "trim", INK, 4)
        + box(-49, -16, 98, 12, 3, "gold")
        + l("M-34 34 L34 34", COPPER, 4)
        + droplet(0, 12, 16, "bright"),
        89,
        281,
        1,
        -10,
    )
    back = pair(
        box(42, 123, 41, 181, 13, "trim", INK, 4)
        + box(29, 112, 64, 25, 8, "gold", INK, 5)
        + box(28, 145, 64, 14, 5, "leather")
        + box(32, 205, 76, 130, 22, "velvet", INK, 5)
        + l("M53 164 L53 196 M46 224 V302", MILK, 5)
        + cog(76, 321, 39)
    )
    return Look(
        tool, coat, hat, token, back, {"back": ("steam", 60, 116, 35), "token": ("flame", 85, 259, 19)}
    )


def skipper():
    steel = p("M-10 -49 Q-24 -194 34 -230 Q0 -157 15 -48Z", "silver", INK, 4)
    steel += l("M3 -60 Q-4 -154 18 -190", GLINT, 4)
    steel += p("M-32 -55 Q60 -74 44 7 L4 41 L4 18 Q51 -26 21 -38 L-32 -35Z", "gold", INK, 4) + stone(
        0, -45, 14
    )
    tool = shaft(-52, 42, "leather", 10, steel)
    coat = uniform(
        "L268 361 L216 341 L181 288 L144 348 L99 366",
        pair(
            p("M117 345 L134 282 L152 288 L142 333Z", "trim", INK, 2.5)
            + l("M118 354 L144 339 L163 305", GOLD, 4)
        ),
        pair(p("M117 188 L156 191 L168 254 L145 235Z", "trim", INK, 3)) + buttons(),
        "epaulet",
        scarf("porcelain"),
        stone(181, 269, 14),
        "cuff",
    )
    hat = p("M71 32 L130 57 L180 14 L231 57 L290 32 L258 92 L102 92Z", "lining", INK, 5)
    hat += (
        l("M86 45 L132 68 L180 26 L226 69 L275 46", GOLD, 6)
        + cap_band("trim", star(180, 66, 28, 8, "gold", 0.55))
        + stone(180, 67, 14)
    )
    token = g(
        c(0, -61, 15, "gold", INK, 4)
        + c(0, -61, 7, "lining", INK, 2)
        + ring(0, 0, 59, "porcelain", 24)
        + star(0, 0, 41, 8, "velvet", 0.33)
        + star(0, 0, 33, 4, "silver", 0.22, tilt=45)
        + stone(0, 0, 8),
        85,
        282,
    )
    back = pair(
        p("M109 145 Q12 153 25 289 L100 264 L71 319 L127 299Z", "porcelain", INK, 5)
        + p("M100 163 Q57 168 39 241 L82 177Z", "trim", None)
        + l("M27 274 L89 253", COPPER, 4)
        + g(box(-4, -117, 9, 247, 3, "wood", INK, 3), 104, 225, 1, 9)
        + p("M117 114 L33 111 L51 128 L25 148 L113 142Z", "trim", INK, 4)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("needle", 85, 282, 38), "tool": ("glint", 301, 135, 9)}
    )


def watch(x, y, r):
    return g(
        ring(0, 0, 50, "porcelain") + radial(l("M0 -28 V-36", INK, 3), 12) + stone(0, 0, 8), x, y, r / 50
    )


def dial():
    top = ring(0, -168, 39, "lining") + c(0, -168, 23, "bright", INK, 3) + c(0, -168, 13, "shadow")
    top += p("M-5 -96 L-32 -96 L-32 -116 L-15 -116 L-15 -109 L-5 -109Z", "gold", INK, 3) + cog(
        0, -131, 17
    )
    tool = shaft(-139, 88, "gold", 13, top, width=17)
    coat = uniform(
        "L244 326 L200 345 L179 304 L151 334 L110 337",
        cog(134, 305, 24) + cog(212, 304, 31) + cog(175, 314, 16),
        pair(l("M120 200 Q153 213 151 253 M138 210 L180 252", GOLD, 3)) + buttons(2),
        "silver",
        scarf(),
        cog(178, 266, 22),
        "plate",
        "gold",
        fabric="lining",
    )
    hat = box(112, 12, 136, 76, 10, "lining", INK, 4) + box(109, 13, 142, 18, 6, "velvet", INK, 4)
    hat += (
        p("M81 62 Q188 83 280 61 L266 91 Q177 80 94 94Z", "trim", INK, 4)
        + cog(210, 54, 31)
        + cog(146, 53, 19)
    )
    token = g(
        l("M-30 -66 Q-3 -90 20 -58", GOLD, 5) + box(-13, -72, 26, 19, 4, "gold") + watch(0, 0, 61),
        89,
        287,
    )
    back = pair(
        cog(74, 190, 64, "trim", 12)
        + cog(80, 288, 40, "silver", 7)
        + l("M39 235 L42 324", INK, 8)
        + l("M39 235 L42 324", GOLD, 4)
        + droplet(42, 339, 21, "bright")
        + l("M120 233 L66 299", GOLD, 7)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("clock", 89, 287, 37), "back": ("gear", 74, 190, 22)}
    )


def herbs(x, y, s):
    blossom = "".join(
        g(e(0, 0, 8, 11, "bright", INK, 2), i * 5, -33 - i * 12, 1 - i * 0.09, 27) for i in range(5)
    )
    return g(
        leaf(0, 4, 1.52, -39) + leaf(0, 4, 1.32, 69) + l("M0 17 Q-16 -46 16 -71", PINE, 5) + blossom,
        x,
        y,
        s,
    )


def sage():
    top = l("M-8 -67 C66 -104 -77 -124 -7 -164 Q41 -181 22 -141", INK, 19) + l(
        "M-8 -67 C66 -104 -77 -124 -7 -164 Q41 -181 22 -141", PINE, 12
    )
    top += (
        e(22, -144, 10, 14, "velvet", INK, 3)
        + c(24, -143, 3, MILK, None)
        + leaf(0, -185, 1, -49)
        + stone(0, -184, 17)
    )
    tool = shaft(-182, 99, "wood", 13, top)
    coat = uniform(
        "L246 347 Q194 371 174 335 Q136 360 108 337",
        pair(box(132, 292, 31, 33, 6, "velvet") + l("M114 332 Q128 342 165 332", GOLD, 3)),
        l("M214 201 Q143 224 149 261", PINE, 9) + buttons(3, 23),
        "leaf",
        scarf("velvet"),
        flower(176, 265, 16, 6, "bright"),
        "trail",
        fabric="porcelain",
    )
    hat = (
        hood("velvet")
        + cap_band("trim", leaf(181, 91, 1.05, 44))
        + g(herbs(0, 0, 0.75), 128, 81, 1, -45)
    )
    token = g(
        herbs(-11, -26, 0.72)
        + g(herbs(0, 0, 0.65), 8, -18, 1, 35)
        + box(-46, -25, 92, 79, 14, "leather", INK, 4)
        + p("M-48 -26 L46 -26 L41 7 L0 21 L-45 7Z", "trim", INK, 4)
        + l("M-35 39 L31 39", GOLD, 3)
        + leaf(0, 27, 1, 26),
        88,
        284,
    )
    back = pair(
        herbs(75, 249, 1.54)
        + g(herbs(0, 0, 1.52), 99, 300, 1, -33)
        + leaf(123, 325, 3, -96)
        + leaf(121, 291, 2.74, -125, "trim")
    )
    return Look(
        tool, coat, hat, token, back, {"back": ("bee", 67, 181, 22), "hat": ("moth", 112, 65, 24)}
    )


def wrench(x, y, s, a):
    return g(
        p(
            "M-8 31 L-10 -10 Q-51 -42 -18 -74 L-14 -44 L9 -36 L24 -51 L22 -77 Q52 -40 11 -11 L9 31Z",
            "silver",
            INK,
            4,
        )
        + p("M-27 -31 L-4 -21 L21 -29 L8 -13 L-10 -13Z", "trim", INK, 2)
        + l("M-30 -47 L-28 -39 M27 -39 L31 -55", MILK, 3)
        + stone(0, -6, 9),
        x,
        y,
        s,
        a,
    )


def riveter():
    tool = shaft(
        -142,
        74,
        "shadow",
        13,
        wrench(0, -157, 1.03, 0)
        + box(-14, -97, 28, 39, 2, "trim", INK, 4)
        + l("M-12 -82 L12 -94 M-12 -67 L12 -79", MILK, 3),
    )
    bib = pair(
        p("M127 184 L154 184 L165 262 L142 262Z", "leather", INK, 3)
        + box(141, 215, 19, 21, 4, "gold", INK, 3)
        + box(143, 220, 12, 8, 2, "shadow", INK, 1)
    ) + cog(180, 227, 17)
    coat = uniform(
        "L242 308 L202 330 L179 304 L158 331 L108 309",
        pair(
            box(118, 272, 45, 34, 5, "trim", INK, 4) + l("M121 285 H157", MILK, 3) + stone(141, 287, 6)
        ),
        bib,
        "silver",
        scarf("trim"),
        box(167, 257, 26, 18, 4, "silver", INK, 3),
        "plate",
        "leather",
        "lining",
    )
    hat = hood("trim") + box(161, 17, 39, 59, 12, "gold", INK, 4) + l("M181 27 V68", MILK, 4)
    hat += box(80, 69, 200, 21, 8, "trim", INK, 4) + cog(180, 63, 26)
    token = g(
        box(-31, -46, 62, 40, 9, "silver", INK, 4)
        + box(-19, -36, 38, 20, 5, "lining")
        + box(-53, -23, 106, 69, 9, "velvet", INK, 4)
        + box(-56, -23, 112, 25, 7, "trim", INK, 4)
        + pair(box(-40, -10, 11, 23, 3, "gold"), 0)
        + cog(0, 21, 17),
        82,
        274,
        1.04,
        -12,
    )
    back = pair(
        p("M119 294 L61 112 L29 122 L87 305Z", "gold", INK, 4)
        + l("M52 134 L53 154 L79 172 L66 204 L97 227 L89 258", INK, 5)
        + l("M44 124 V197", INK, 5)
        + c(47, 126, 15, "trim", INK, 4)
        + stone(47, 126, 9)
        + p("M37 193 L50 193 L50 211 Q78 242 34 247 L26 226 L39 233 L50 226 L37 213Z", "silver", INK, 3)
        + box(64, 268, 70, 75, 13, "trim", INK, 5)
        + cog(86, 321, 34)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("gear", 86, 295, 10), "tool": ("glint", 285, 139, 12)}
    )


def quill():
    nib = p("M-14 -42 L0 -97 L14 -42 L5 -23 L-6 -23Z", "gold", INK, 3)
    tool = shaft(-104, 76, "trim", 15, feather(0, -85, 1.14, 3) + nib + stone(0, -54, 10))
    tab = pair(
        p("M137 178 Q133 260 119 362 L146 375 Q169 288 163 185Z", "trim", INK, 3)
        + l("M142 210 L131 356 L142 361 L156 221", GOLD, 3)
    )
    coat = uniform(
        "L258 363 L187 389 L180 368 L167 386 L98 361",
        l("M114 356 L158 371 M204 371 L242 356", GOLD, 5),
        tab,
        "puff",
        scarf("velvet") + feather(179, 240, 0.34, 26),
        stone(180, 264, 12),
        "wrap",
        fabric="lining",
    )
    hat = box(117, 42, 124, 48, 9, "lining", INK, 4) + p(
        "M54 39 L182 8 L308 40 L180 73Z", "velvet", INK, 5
    )
    hat += (
        l("M75 40 L180 62 L289 40 M177 35 L267 50 V86", GOLD, 4)
        + stone(180, 35, 9)
        + droplet(267, 93, 12, "gold")
    )
    token = book(89, 271, 1.2, feather(-4, 18, 0.36, 30))
    back = pair(
        p("M131 196 Q44 120 24 209 L32 326 Q26 392 118 364 L151 313Z", "porcelain", INK, 4)
        + box(20, 161, 94, 31, 14, "gold", INK, 4)
        + c(35, 178, 14, "porcelain")
        + c(35, 178, 7, "leather")
        + l("M45 206 L73 201 M48 220 L89 211 M44 322 L104 313 M46 336 L74 330", COPPER, 4)
        + stone(66, 349, 15)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("firefly", 91, 266, 21), "hat": ("glint", 177, 34, 12)}
    )


def balance():
    scales = box(-49, -170, 98, 12, 4, "gold", INK, 3) + stone(0, -165, 15)
    scales += pair(
        l("M-32 -161 L-49 -110 H-13Z", GOLD, 3) + p("M-50 -114 Q-30 -81 -11 -114Z", "gold", INK, 3), 0
    )
    tool = shaft(-207, 90, "gold", 10, scales + droplet(0, -195, 17, "bright"))
    hem = pair(
        p("M114 336 L153 285 L165 346 L144 363Z", "trim", INK, 3) + star(138, 334, 14, 6, "gold", 0.6)
    )
    coat = uniform(
        "L254 359 Q181 398 107 359",
        hem,
        pair(p("M112 186 L145 257 L177 244 L134 189Z", "trim", INK, 2.7))
        + l("M145 206 Q180 239 215 206 M146 223 Q180 252 214 223", GOLD, 4),
        "gold",
        scarf("porcelain"),
        star(180, 267, 19, 7, "gold", 0.64),
        "wrap",
        "gold",
    )
    hat = hood("porcelain") + p("M102 62 L145 21 L256 56 L261 90Z", "velvet", INK, 4)
    hat += p("M104 82 Q170 34 222 35 L246 52 L115 92Z", "trim", INK, 4) + cap_band(
        "gold", droplet(179, 69, 23, "velvet")
    )
    token = ring(85, 280, 63, "trim") + star(85, 280, 43, 8, "gold", 0.74) + stone(85, 279, 26, "velvet")
    back = pair(
        "".join(
            g(
                p("M-24 0 L-9 -41 L14 -37 L28 2 L8 31Z", "gold", INK, 4)
                + p("M-8 -31 L8 -23 L16 0 L-5 16 L-12 -6Z", "bright", MILK, 2),
                x,
                y,
                s,
                a,
            )
            for x, y, s, a in [
                (78, 124, 0.85, -28),
                (46, 197, 1.2, -32),
                (96, 345, 0.8, 21),
                (54, 312, 1, 31),
            ]
        )
        + l("M58 162 Q2 222 47 282", GOLD, 4)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("orbit", 85, 280, 48), "back": ("glint", 53, 187, 13)}
    )


def bell(x, y, s=1, a=0):
    return g(
        c(0, 24, 9, "bright")
        + p("M-34 16 Q-25 7 -25 -8 C-22 -39 21 -39 25 -8 Q26 8 34 16Z", "gold", INK, 4)
        + l("M-15 -5 Q-15 -17 -6 -18", GLINT, 4)
        + box(-34, 12, 68, 12, 5, "trim", INK, 3),
        x,
        y,
        s,
        a,
    )


def harp():
    tool = shaft(
        -197,
        76,
        "trim",
        14,
        box(-41, -192, 82, 12, 4, "gold")
        + stone(0, -196, 13)
        + l("M-27 -185 V-146 M28 -185 V-128", GOLD, 4)
        + bell(-27, -139, 0.62)
        + bell(28, -119, 0.53),
    )
    coat = uniform(
        "L266 340 L211 326 L181 358 L125 332 L95 313",
        pair(star(146, 305, 25, 4, "bright", 0.49) + l("M108 310 L162 335", GOLD, 3)),
        pair(p("M123 193 Q124 231 172 250 L159 196Z", "velvet", INK, 3)) + buttons(3),
        "puff",
        scarf("porcelain") + bow(180, 212, 0.77),
        bell(181, 265, 0.45),
        "cuff",
    )
    hat = p("M106 77 C61 33 135 10 219 23 Q286 34 252 77Z", "velvet", INK, 4)
    hat += feather(210, 66, 0.69, 49, "trim") + cap_band("lining", bell(216, 69, 0.57))
    token = g(
        p(
            "M-15 56 C-41 6 -71 -33 -37 -56 L-18 -52 Q-64 -26 -5 35 L6 35 Q60 -20 18 -51 L39 -56 Q76 -36 13 56Z",
            "gold",
            INK,
            4,
        )
        + box(-39, -42, 78, 12, 4, "trim")
        + l("M-19 -30 V23 M-8 -30 V35 M4 -30 V34 M17 -30 V24", GOLD, 4)
        + box(-26, 33, 52, 24, 8, "velvet")
        + flower(0, 44, 15, 5, "trim"),
        85,
        276,
        1.06,
        13,
    )
    back = pair(
        "".join(
            l(
                f"M136 {210 + y} Q41 {224 + y} 21 {106 + y} M147 {280 + y} Q46 {358 + y} 26 {274 + y}",
                GOLD,
                3,
            )
            for y in (0, 11, 22, 33)
        )
        + bell(50, 181, 0.76, -21)
        + bell(55, 336, 0.72, 15)
        + star(92, 139, 22, 4)
    )
    return Look(
        tool, coat, hat, token, back, {"token": ("note", 69, 242, 29), "back": ("note", 304, 177, 29)}
    )


def falcon():
    pick = p("M-56 -143 Q-42 -200 40 -177 L46 -150 L13 -153 L-5 -136 L-22 -154Z", "silver", INK, 4)
    pick += stone(0, -159, 16) + l("M-32 -160 Q-21 -175 32 -169", AQUA, 3)
    tool = shaft(-212, 97, "trim", 12, g(pick, 0, -31) + box(-10, -84, 20, 36, 4, "lining"))
    coat = uniform(
        "L246 337 Q178 363 114 337",
        pair(box(126, 277, 41, 43, 7, "trim", INK, 3) + l("M128 289 H165", MILK, 4))
        + l("M180 285 V344", AQUA, 4),
        l("M145 196 L224 250 M214 197 L132 248", NAVY, 13)
        + l("M145 196 L224 250 M214 197 L132 248", GOLD, 4),
        "trim",
        scarf("trim"),
        stone(180, 266, 13),
        "plate",
        "plate",
    )
    hat = (
        hood("silver")
        + pair(feather(131, 79, 0.75, -63, "silver"))
        + cap_band(
            "velvet",
            p("M143 47 L181 24 L219 47 L180 99Z", "silver", INK, 4)
            + p("M164 68 L181 49 L200 66 L183 87Z", "gold", INK, 3),
        )
    )
    token = "".join(
        e(86 + i * 6, 271, 45 - i * 2, 55, "none", INK, 15)
        + e(86 + i * 6, 271, 45 - i * 2, 55, "none", color, 9)
        for i, color in enumerate([GOLD, "@accent", GOLD, "@accent"])
    )
    token += g(
        box(-14, -24, 28, 57, 11, "silver") + box(-7, -15, 14, 35, 6, "lining"), 55, 310, 1.14, 30
    ) + box(58, 215, 47, 26, 7, "velvet")
    back = pair(
        p("M148 214 L17 109 L40 261 L137 323Z", "trim", INK, 5)
        + p("M31 130 L117 213 L48 245Z", "velvet", INK, 3)
        + l("M33 140 L124 291 L45 252Z", MILK, 4)
        + box(68, 234, 49, 90, 12, "silver", INK, 4)
        + stone(88, 300, 15)
    )
    return Look(
        tool, coat, hat, token, back, {"tool": ("glint", 305, 76, 13), "back": ("glint", 45, 169, 8)}
    )
