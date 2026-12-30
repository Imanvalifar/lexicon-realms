"""Excavation tools, tea implements, soft dinosaurs and bakery toys."""

from details import kid_pattern, uniform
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
    face,
    flower,
    g,
    heart,
    l,
    leaf,
    p,
    pair,
    radial,
    stone,
)
from tailoring import Look, cap_band, hood, kid_brim, scarf, shaft


def _shell(x, y, s=1):
    shell = p(
        "M-4 43 C-74 32 -51 -50 5 -46 C58 -43 54 26 15 33 Q-8 39 -17 17 L-9 32 L-14 43Z",
        "gold",
        INK,
        4,
    )
    shell += p(
        "M-9 27 C-49 14 -31 -36 5 -33 C45 -30 45 18 10 23 C-14 26 -25 -8 -2 -14 Q17 -19 17 -3 Q17 11 4 9 Q-3 8 0 -1 Q0 3 6 1 Q6 -6 -1 -4 Q-10 0 -3 9 Q6 18 19 6 C36 -14 2 -36 -15 -12 Q-27 7 -9 27Z",
        "lining",
        INK,
        2,
    )
    shell += l(
        "M-30 5 L-46 9 M-32 -5 L-46 -8 M-26 -18 L-37 -26 M-16 -27 L-23 -39 M-4 -32 L-4 -44 M11 -32 L14 -43 M23 -25 L32 -34 M30 -13 L42 -16 M31 0 L44 3 M26 14 L35 19 M12 24 L14 32",
        INK,
        2.4,
    )
    return g(shell, x, y, s, 14)


def relic():
    hat = hood("leather") + p("M86 87 L105 57 L254 57 L274 87 L257 92 H102Z", "trim")
    hat += pair(
        p("M115 75 Q86 61 82 20 Q104 46 151 44 L161 65Z", "porcelain")
        + l("M106 41 L101 56 M122 46 L115 68", LINE, 2.6)
    )
    hat += cap_band("velvet", _shell(180, 70, 0.69))
    satchel = (
        box(124, 282, 45, 40, 6, "leather")
        + p("M121 283 H171 L163 300 L144 304 L122 296Z", "trim", INK, 3)
        + stone(145, 299, 5)
    )
    body = uniform(
        "L250 338 L190 327 L180 312 L170 327 L110 338",
        pair(satchel),
        p("M143 203 L159 197 L222 242 L216 253Z", "leather", INK, 3)
        + l("M158 209 L208 244", GOLD, 2),
        style="trim",
        neck=scarf("porcelain"),
        buckle=_shell(180, 265, 0.38),
    )
    # Clear amber lens with a trapped fern and a gold frame.
    lens = c(0, -133, 44, "gold", INK, 5) + c(0, -133, 35, "bright")
    lens += p("M-29 -141 Q-17 -167 18 -158 L-20 -114Z", GLINT, None, alpha=0.52)
    lens += leaf(-8, -110, 1.25, 25, "velvet") + leaf(-9, -112, 0.72, -23, "velvet")
    lens += box(-13, -91, 26, 22, 6, "gold") + stone(0, -77, 7)
    tool = shaft(-83, 49, "leather", 13, lens)
    shield = p(
        "M22 279 L39 238 L84 221 L129 238 L144 279 L118 326 L71 343 L34 318Z", "velvet", INK, 5
    )
    shield += _shell(84, 279, 1.16)
    pack = box(36, 158, 108, 184, 22, "leather", INK, 5) + box(22, 137, 104, 51, 16, "porcelain")
    pack += box(43, 134, 20, 61, 6, "trim") + stone(53, 165, 7)
    pack += l("M46 221 V304 H94", GOLD, 4)
    tools = g(
        box(-7, -48, 14, 181, 5, "wood")
        + p("M-11 -41 Q-15 -51 -19 -89 L23 -89 L13 -40Z", "porcelain")
        + l("M-11 -83 L-6 -58 M10 -83 L6 -58", LINE, 3)
        + box(-15, -60, 30, 19, 2, "gold"),
        287,
        202,
        1,
        20,
    )
    back = (
        pack
        + box(225, 187, 79, 156, 15, "leather")
        + tools
        + box(241, 260, 74, 36, 6, "velvet")
        + stone(300, 277, 8)
    )
    return Look(
        tool,
        body,
        hat,
        shield,
        back,
        {"tool": ("glint", 308, 127, 13), "token": ("orbit", 84, 279, 38)},
    )


def _sprig(x, y, s=1):
    leaves = pair(leaf(0, 4, 0.94, -62), 0) + leaf(0, 6, 1.12, 7, "bright")
    return g(leaves + flower(0, 3, 14, 5, "trim"), x, y, s)


def _pot(x, y, s, base):
    pot = e(33, 1, 23, 24, "gold", INK, 3) + e(33, 1, 15, 16, "lining", INK, 2)
    pot += p("M-23 20 Q-49 18 -53 -10 L-67 -23 L-40 -23 Q-37 -1 -21 -6Z", base, INK, 4)
    pot += e(0, 29, 26, 7, "gold") + e(0, 1, 39, 32, base, INK, 4)
    pot += p("M-32 -22 Q0 -49 32 -22 Q0 -17 -32 -22Z", "trim", INK, 3) + stone(0, -36, 8)
    pot += _sprig(0, 10, 0.69)
    return g(pot, x, y, s)


def sencha():
    hat = p("M82 77 Q134 43 178 21 Q207 52 276 77 Q206 98 82 77Z", "velvet", INK, 5)
    hat += pair(l("M97 74 Q117 75 173 32 L146 75", GOLD, 2.7)) + cap_band(
        "lining", _sprig(179, 75, 1.17)
    )
    hat += flower(117, 61, 17, 5, "porcelain") + flower(235, 50, 14, 5)
    body = uniform(
        "L253 353 L121 362 L107 322 L136 287",
        p("M198 271 L245 345 L212 353 L173 275Z", "trim", INK, 3)
        + l("M111 318 L131 349 L248 338 M208 348 L161 271", GOLD, 3)
        + _sprig(163, 319, 0.89),
        p("M117 213 L199 259 L222 253 L134 201Z", "trim", INK, 2)
        + p("M239 206 L165 259 L144 255 L223 197Z", "porcelain", INK, 3),
        style="leaf",
        neck=scarf("lining"),
        buckle=flower(180, 266, 19, 5),
        shoes="cuff",
    )
    staff = pair(p("M-7 -70 Q-63 -136 -11 -175 Q-41 -120 0 -103Z", "gold", INK, 3), 0)
    staff += _sprig(0, -121, 0.97) + stone(0, -89, 11)
    staff += p("M28 -125 Q31 -97 44 -60 L29 -72 L24 -63 L22 -119Z", "trim", INK, 2) + stone(
        26, -121, 7
    )
    tool = shaft(-96, 82, "wood", 12, staff)
    # An open lacquered parasol carried behind the shoulders.
    back = c(180, 201, 153, "trim", INK, 6) + c(180, 201, 140, "velvet", INK, 3)
    back += radial(l("M0 -49 L0 -150", GOLD, 3) + _sprig(0, -112, 0.64), 18, 180, 201)
    back += pair(p("M32 256 L44 255 L51 333 L37 322 L25 335Z", "trim", INK, 3) + stone(38, 259, 10))
    return Look(
        tool,
        body,
        hat,
        _pot(83, 277, 1.03, "porcelain"),
        back,
        {"token": ("steam", 39, 238, 29), "tool": ("moth", 290, 128, 18)},
    )


def _dino(x, y, s):
    spots = c(-22, 5, 4, "bright", LINE, 2) + c(-11, 11, 3, "bright", LINE, 1.5)
    body = p(
        "M-4 12 Q-36 29 -54 -9 Q-39 -1 -26 -9 Q-13 -15 -5 -9 L-5 -21 L9 -22 Q16 6 -4 12Z",
        "velvet",
        LINE,
        3.7,
    )
    leg = box(-29, 8, 11, 13, 4, "velvet", LINE, 3)
    head = e(4, -29, 20, 17, "velvet", LINE, 3.7) + e(15, -24, 16, 11, "bright", LINE, 3)
    head += (
        c(0, -31, 4, INK, None) + c(-1, -32, 1.5, MILK, None) + l("M18 -19 Q22 -17 26 -21", LINE, 2)
    )
    head += e(22, -27, 1.5, 2, LINE, None)
    scales = p(
        "M-36 1 L-29 -19 L-22 -13 L-14 -26 L-4 -14 L-11 -33 L0 -46 L5 -30 L8 2Z", "trim", LINE, 3
    )
    return g(scales + body + spots + head + leg + g(leg, 20), x, y, s)


def _egg(x, y, s):
    egg = p(
        "M-40 9 Q-39 -21 -22 -41 Q0 -67 24 -38 Q45 -10 40 14 Q34 41 0 41 Q-39 40 -40 9Z",
        "porcelain",
        LINE,
        4,
    )
    egg += l("M-39 2 L-22 -11 L-11 -2 L3 -16 L16 -5 L25 -15 L39 -4", LINE, 3)
    egg += e(-11, -30, 9, 8, "velvet", LINE, 2) + e(13, -24, 5, 6, "trim", LINE, 2)
    egg += (
        e(0, 13, 11, 14, "trim", LINE, 2)
        + e(-25, 16, 6, 8, "bright", LINE, 2)
        + c(24, 8, 7, "velvet", LINE, 2)
    )
    return g(egg, x, y, s)


def hatch():
    # A row of stuffed plates follows each side of the backpack.
    ridge = p("M71 149 Q103 184 101 302 L50 344 Q16 324 13 291Z", "velvet", LINE, 4)
    ridge += p(
        "M96 198 Q31 207 42 157 Q93 141 96 198Z M51 223 Q-7 213 21 169 Q68 182 51 223Z M59 257 Q5 266 8 221 Q53 214 59 257Z",
        "trim",
        LINE,
        3.6,
    )
    back = pair(ridge + e(53, 314, 21, 18, "bright", LINE, 3))
    hat = p("M86 84 Q91 29 149 48 Q132 22 166 8 Q191 6 218 51 Q262 42 272 82Z", "trim", LINE, 4)
    hat += kid_brim("bright") + _dino(189, 68, 0.94)
    bib = e(180, 284, 48, 52, "bright", LINE, 3) + l(
        "M143 268 H217 M141 286 H219 M148 303 H212", LINE, 2.2, 0.6
    )
    body = kid_pattern(
        "M100 321 Q117 345 180 342 Q233 346 260 321", bib, heart(0, 0, 1.4), neck="porcelain"
    )
    toy = box(250, 273, 62, 43, 13, "trim", LINE, 4) + _dino(300, 281, 1.1)
    toy += box(245, 296, 76, 22, 9, "bright", LINE, 3) + bow(282, 306, 0.74)
    return Look(
        toy,
        body,
        hat,
        _egg(76, 275, 1.02),
        back,
        {"hat": ("glint", 212, 42, 9), "token": ("bubbles", 68, 233, 26)},
    )


def _macaron(x, y, s, a, base):
    biscuit = box(-45, -21, 90, 42, 20, base, LINE, 3.8) + box(
        -46, -5, 92, 11, 5, "porcelain", LINE, 2.6
    )
    biscuit += l("M-31 -10 Q-29 -16 -13 -15", GLINT, 3.7)
    biscuit += beadrow([(-13, -10), (18, -11), (29, 11)], 2.5, MILK)
    return g(biscuit, x, y, s, a)


def macaron():
    back = pair(
        _macaron(72, 299, 1.25, 8, "bright")
        + _macaron(73, 247, 1.27, -3, "trim")
        + _macaron(82, 196, 1.16, -12, "velvet")
    )
    hat = hood("trim") + kid_brim("porcelain") + _macaron(180, 53, 1.17, 0, "velvet")
    hat += flower(228, 65, 21, 6, "bright") + bow(135, 55, 0.8)
    body = kid_pattern(
        "M100 322 Q110 346 140 331 Q180 359 213 331 Q239 345 260 322",
        p("M138 237 H222 L228 317 Q208 331 182 321 Q145 333 130 316Z", "porcelain", LINE, 3),
        _macaron(0, 2, 0.82, -9, "trim"),
        neck="bright",
    )
    body += bow(180, 241, 0.82)
    cup = e(118, 274, 21, 21, "gold", LINE, 3) + e(118, 274, 13, 13, "lining", LINE, 2)
    cup += e(78, 312, 56, 12, "bright", LINE, 3)
    cup += p("M32 255 H122 Q122 307 90 311 H66 Q33 307 32 255Z", "velvet", LINE, 4)
    cup += (
        e(77, 254, 45, 11, "porcelain", LINE, 3)
        + e(77, 255, 37, 7, "wood", LINE, 2)
        + face(77, 285, 1.04)
    )
    tool = _macaron(281, 316, 0.95, 0, "velvet") + _macaron(285, 280, 0.9, 5, "trim")
    tool += _macaron(288, 247, 0.91, -9, "bright") + face(286, 276, 0.74)
    return Look(
        tool, body, hat, cup, back, {"token": ("steam", 74, 249, 33), "tool": ("glint", 313, 241, 10)}
    )
