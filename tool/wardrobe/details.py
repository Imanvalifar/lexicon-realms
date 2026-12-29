"""Seam details and miniature enamel badges, in local drawing coordinates."""

from ink import INK, LINE, MILK, GOLD, GLINT, p, l, box, c, e, g, radial, stone, leaf, pair
from tailoring import suit, scarf, belt, plates, kid_coat, kid_collar


def cog(x, y, r, inside="velvet", count=9):
    teeth = radial(box(-5, -40, 10, 15, 2, "gold", INK, 2), count)
    return g(
        teeth
        + c(0, 0, 30, "gold", INK, 3)
        + c(0, 0, 21, inside, INK, 3)
        + radial(l("M0 -20 L0 -6", GOLD, 3.5), 5)
        + stone(0, 0, 9),
        x,
        y,
        r / 40,
    )


def ring(x, y, r, inner="velvet", n=12):
    return g(
        c(0, 0, 40, "gold", INK, 3) + c(0, 0, 31, inner, INK, 2) + radial(c(0, -35, 1.9, MILK, None), n),
        x,
        y,
        r / 40,
    )


def stitch_button(x, y, r=10, fill="bright"):
    return g(
        c(0, 0, 14, fill, LINE, 2.5)
        + c(0, 0, 10, "none", MILK, 1.6)
        + l("M-4 -4 L4 4 M-4 4 L4 -4", LINE, 3),
        x,
        y,
        r / 14,
    )


def feather(x=0, y=0, s=1, a=0, fill="porcelain"):
    return g(
        p("M0 0 Q-32 -31 -10 -82 Q-5 -102 17 -116 L23 -74 L8 -62 L24 -65 Q26 -23 0 0Z", fill, INK, 3.5)
        + l("M-4 18 Q4 -71 14 -99 M-1 -23 L-11 -41 M1 -39 L17 -53 M6 -62 L-3 -76", GOLD, 3),
        x,
        y,
        s,
        a,
    )


def droplet(x, y, r, fill="trim"):
    return g(
        p("M0 -31 Q35 4 15 19 Q0 31 -16 18 Q-33 4 0 -31Z", fill, INK, 3)
        + l("M-12 8 Q-15 0 -9 -6", GLINT, 3.6),
        x,
        y,
        r / 24,
    )


def book(x, y, s, crest):
    page = p(
        "M-45 -52 L37 -52 Q24 -40 38 -30 L39 55 L-39 55 Q-53 55 -53 44 L-53 -39 Q-53 -49 -45 -52Z",
        "leather",
        INK,
        4,
    )
    page += box(-48, -46, 82, 16, 6, "porcelain", INK, 2) + l("M-38 -37 L27 -37", LINE, 1.5)
    page += box(-45, -30, 93, 86, 4, "velvet", INK, 4) + box(-40, -28, 12, 81, 3, "trim", INK, 2)
    page += l("M-20 -21 L37 -21 L37 46 L-20 46Z", GOLD, 3)
    page += p("M19 -41 L32 -41 L30 -8 L23 -17 L17 -12Z", "bright", INK, 2.5)
    return g(page + g(crest, 8, 14), x, y, s, -9)


def buttons(count=3, side=16):
    return pair("".join(c(180 - side, 217 + y * 12, 3.6, "gold", INK, 1.8) for y in range(count)))


def sleeves(style):
    if style == "puff":
        return pair(
            e(112, 213, 30, 24, "trim", INK, 4)
            + l("M103 197 Q91 224 110 233 M121 196 Q106 221 124 232", MILK, 3)
            + p("M89 222 L118 235 L112 244 L85 234Z", "gold", INK, 2.5)
        )
    if style == "epaulet":
        return pair(
            box(81, 200, 45, 25, 5, "gold", INK, 4)
            + l("M89 210 V223 M99 209 V227 M109 208 V227 M119 207 V222", MILK, 3)
            + p("M78 214 Q75 193 127 187 L135 204Z", "trim", INK, 4)
            + stone(106, 200, 7)
        )
    if style == "rolled":
        return pair(
            p("M134 194 Q97 177 81 235 L118 249 L138 210Z", "porcelain", INK, 4)
            + p("M82 220 Q107 218 126 238 L119 249 L77 235Z", "trim", INK, 3)
            + c(92, 231, 4, GOLD, None)
        )
    if style == "leaf":
        return pair(leaf(132, 193, 1.64, -125, "trim") + leaf(125, 203, 1.4, -150) + stone(124, 198, 7))
    return plates(style)


def uniform(
    edge,
    decor,
    bib,
    style="epaulet",
    neck=None,
    buckle=None,
    shoes="trail",
    hand="leather",
    fabric="velvet",
):
    hem = p("M132 247 L228 247 " + edge + "Z", fabric, INK, 4.7) + decor
    return suit(
        hem, bib, sleeves(style), neck if neck is not None else scarf(), belt(buckle), shoes, hand
    )


def kid_pattern(edge, bib, center, base="velvet", sleeve="trim", neck="trim"):
    return kid_coat(edge, base, sleeve) + bib + (kid_collar(neck) if neck else "") + g(center, 180, 288)


def handle(x=291, y=269, angle=10):
    return g(
        box(-8, -22, 16, 76, 7, "trim", LINE, 3)
        + box(-10, 37, 20, 11, 5, "bright", LINE, 2)
        + l("M-3 0 L-3 29", MILK, 2.8),
        x,
        y,
        1,
        angle,
    )
