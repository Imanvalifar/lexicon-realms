"""Drawing tools for the companion rig. Only the SVG subset read by SvgPictureCache."""

from math import cos, pi, sin
from xml.sax.saxutils import escape

INK = "#302039"
LINE = "#5d3850"
MILK = "#fff5d9"
GLINT = "#fffff3"
GOLD = "#ffd86e"
COPPER = "#9a4a29"
NAVY = "#242140"
AQUA = "#78fcf6"
BLUSH = "#fa796d"
PINE = "#25725a"


def fmt(value):
    return f"{value:.2f}".rstrip("0").rstrip(".")


def tint(value, toward, amount):
    def rgb(color):
        return bytes.fromhex(color.lstrip("#"))

    return "#" + "".join(f"{round(a + (b - a) * amount):02x}" for a, b in zip(rgb(value), rgb(toward)))


def gradient(key, stops, diagonal=0):
    body = "".join(
        f'<stop offset="{fmt(i / (len(stops) - 1))}" stop-color="{c}"/>' for i, c in enumerate(stops)
    )
    return f'<linearGradient id="{key}" x1="0" y1="0" x2="{diagonal}" y2="1">{body}</linearGradient>'


def artwork(design, label, drawing):
    primary, contrast, gem = design.colors
    colors = dict(
        porcelain=("#fffcf0", "#f9deae", "#ad6870"),
        gold=("#fff9c8", "#ffdc70", "#ea9a30", "#a54728"),
        silver=("#ffffff", "#b6e3f7", "#7993ba", "#39446c"),
        leather=("#c98656", "#8e473c", "#49263a"),
        wood=("#ffbf74", "#b06140", "#713031"),
        skin=("#ffedca", "#f8be86", "#cb7964"),
        shadow=("#574569", "#322441", "#171b39"),
        velvet=(tint(primary, GLINT, 0.31), primary, tint(primary, INK, 0.53)),
        trim=(tint(contrast, MILK, 0.37), contrast, tint(contrast, INK, 0.44)),
        bright=(tint(gem, GLINT, 0.68), gem, tint(gem, NAVY, 0.47)),
        lining=(tint(primary, INK, 0.24), tint(primary, NAVY, 0.76)),
    )
    for key, color in dict(
        thread=primary,
        accent=contrast,
        bead=gem,
        welt=tint(primary, INK, 0.61),
        shine=tint(primary, GLINT, 0.64),
    ).items():
        drawing = drawing.replace("@" + key, color)
    defs = "".join(
        gradient(k, v, 0.62 if k in ("gold", "silver", "bright") else 0)
        for k, v in colors.items()
        if f"url(#{k})" in drawing
    )
    assert "@" not in drawing, label
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 360 460" '
        'stroke-linejoin="round" stroke-linecap="round">\n'
        f"<title>{escape(label)}</title>\n<defs>{defs}</defs>\n{drawing}</svg>\n"
    )


def shape(tag, geometry, fill, stroke, weight, opacity):
    paint = fill if fill.startswith(("#", "@")) or fill == "none" else "url(#" + fill + ")"
    border = f' stroke="{stroke}" stroke-width="{weight}"' if stroke else ""
    alpha = f' opacity="{opacity}"' if opacity != 1 else ""
    return f'<{tag} {geometry} fill="{paint}"{border}{alpha}/>\n'


def p(d, fill, stroke=INK, w=4, alpha=1):
    return shape("path", f'd="{d}"', fill, stroke, w, alpha)


def l(d, color=INK, w=3, alpha=1):
    return p(d, "none", color, w, alpha)


def e(x, y, rx, ry, fill, stroke=INK, w=3, alpha=1):
    return shape(
        "ellipse", f'cx="{fmt(x)}" cy="{fmt(y)}" rx="{fmt(rx)}" ry="{fmt(ry)}"', fill, stroke, w, alpha
    )


def c(x, y, r, fill, stroke=INK, w=3, alpha=1):
    return e(x, y, r, r, fill, stroke, w, alpha)


def box(x, y, width, height, r, fill, stroke=INK, w=3):
    return shape(
        "rect", f'x="{x}" y="{y}" width="{width}" height="{height}" rx="{r}"', fill, stroke, w, 1
    )


def g(drawing, x=0, y=0, s=1, angle=0, sy=None):
    trans = []
    if x or y:
        trans.append(f"translate({fmt(x)} {fmt(y)})")
    if angle:
        trans.append(f"rotate({fmt(angle)})")
    if s != 1 or sy is not None:
        trans.append(f"scale({fmt(s)} {fmt(s if sy is None else sy)})")
    if not trans:
        return drawing
    return '<g transform="' + " ".join(trans) + '">\n' + drawing + "</g>\n"


def pair(half, center=180):
    return half + g(half, center * 2, 0, -1, sy=1)


def radial(detail, n, x=0, y=0, offset=0):
    return g("".join(g(detail, angle=offset + i * 360 / n) for i in range(n)), x, y)


def star(x, y, r, n=4, fill="gold", inner=0.4, stroke=INK, w=2, tilt=0):
    points = []
    for i in range(n * 2):
        a = i * pi / n + tilt * pi / 180
        dist = r if i % 2 == 0 else r * inner
        points.append(fmt(x + dist * sin(a)) + " " + fmt(y - dist * cos(a)))
    return p("M" + " L".join(points) + "Z", fill, stroke, w)


def stone(x, y, r, fill="bright", ring="gold", outline=INK):
    return (
        c(x, y, r, ring, outline, 2.4)
        + c(x, y, r * 0.69, fill, LINE, 1.4)
        + e(x - r * 0.18, y - r * 0.25, r * 0.26, r * 0.15, GLINT, None)
    )


def beadrow(points, r=3, color=GOLD):
    return "".join(c(x, y, r, color, INK, 1.25) for x, y in points)


def leaf(x, y, s=1, a=0, fill="velvet"):
    return g(
        p("M0 0 Q-19 -15 -1 -36 Q19 -17 0 0Z", fill, INK, 2.7)
        + l("M0 -4 L0 -26 M0 -10 L5 -17 M0 -15 L-4 -21", MILK, 1.6, 0.77),
        x,
        y,
        s,
        a,
    )


def heart(x, y, s=1, fill="trim"):
    return g(
        p("M0 -7 C-9 -23 -26 -8 -12 6 L0 16 L12 6 C26 -8 9 -23 0 -7Z", fill, INK, 2.8)
        + l("M-11 -5 Q-9 -10 -6 -7", GLINT, 2.6),
        x,
        y,
        s,
    )


def flower(x, y, r, petals=6, fill="trim"):
    return g(radial(e(0, -9, 5.6, 8, fill, INK, 2.1), petals) + stone(0, 0, 6.3), x, y, r / 17)


def bow(x, y, s=1, fill="trim"):
    return g(
        pair(
            p("M-3 -5 Q-29 -24 -31 -10 Q-36 20 -20 14 L-2 4Z", fill, INK, 3)
            + l("M-24 -5 L-8 0 L-21 6", MILK, 2.6, 0.7),
            0,
        )
        + box(-7, -9, 14, 18, 5, "gold", INK, 2.8),
        x,
        y,
        s,
    )


def face(x=0, y=0, s=1):
    eye = c(-13, -4, 4, INK, None) + c(-14, -5, 1.6, GLINT, None) + e(-18, 4, 5, 2.7, BLUSH, None)
    return g(pair(eye, 0) + l("M-6 4 Q0 12 6 4", INK, 2.8), x, y, s)
