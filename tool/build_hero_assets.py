"""Legacy reference generator. Writes only to build/legacy_art/.

Generates layered fantasy RPG character & gear SVG assets.

All character layers share a 360x460 canvas so they can be rigged with separate
transform pivots (cape sway, breathing, head tilt, blinking, weapon flourish).
Uses gradients, strokes and closed paths supported by SvgPictureCache.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "build" / "legacy_art" / "companions"
ICON_DIR = OUT / "icons"
OUT.mkdir(parents=True, exist_ok=True)
ICON_DIR.mkdir(parents=True, exist_ok=True)

INK = "#2B1D2E"
INK_SOFT = "#4A2F3A"


def _lin(gid, stops, x1="0%", y1="0%", x2="0%", y2="100%"):
    stop_xml = "".join(
        f'<stop offset="{off}" stop-color="{col}" stop-opacity="{op}"/>'
        for off, col, op in stops
    )
    return (
        f'<linearGradient id="{gid}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}">'
        f"{stop_xml}</linearGradient>"
    )


def _rad(gid, stops, cx="35%", cy="28%", r="75%"):
    stop_xml = "".join(
        f'<stop offset="{off}" stop-color="{col}" stop-opacity="{op}"/>'
        for off, col, op in stops
    )
    return f'<radialGradient id="{gid}" cx="{cx}" cy="{cy}" r="{r}">{stop_xml}</radialGradient>'


DEFS = "<defs>" + "".join([
    _lin("skin", [("0%", "#FFF1DE", "1"), ("55%", "#FAD0B0", "1"), ("100%", "#E8A882", "1")]),
    _rad("blush", [("0%", "#FB7185", "0.55"), ("100%", "#FB7185", "0")]),
    _lin("gold", [("0%", "#FFF3B0", "1"), ("30%", "#FCD34D", "1"), ("70%", "#D97706", "1"), ("100%", "#92400E", "1")], "10%", "0%", "90%", "100%"),
    _lin("goldSoft", [("0%", "#FEF08A", "1"), ("100%", "#F59E0B", "1")]),
    _lin("silver", [("0%", "#FFFFFF", "1"), ("28%", "#E2E8F0", "1"), ("62%", "#94A3B8", "1"), ("100%", "#475569", "1")], "15%", "0%", "85%", "100%"),
    _lin("silverDark", [("0%", "#CBD5E1", "1"), ("55%", "#64748B", "1"), ("100%", "#1E293B", "1")]),
    _lin("steelDark", [("0%", "#64748B", "1"), ("45%", "#334155", "1"), ("100%", "#0F172A", "1")]),
    _lin("blueCloth", [("0%", "#60A5FA", "1"), ("45%", "#2563EB", "1"), ("100%", "#1E3A8A", "1")]),
    _lin("blueDeep", [("0%", "#3B82F6", "1"), ("100%", "#172554", "1")]),
    _lin("greenCloth", [("0%", "#4ADE80", "1"), ("40%", "#16A34A", "1"), ("100%", "#14532D", "1")]),
    _lin("greenDark", [("0%", "#15803D", "1"), ("100%", "#052E16", "1")]),
    _lin("purpleCloth", [("0%", "#C084FC", "1"), ("38%", "#8B5CF6", "1"), ("100%", "#4C1D95", "1")]),
    _lin("purpleDeep", [("0%", "#7C3AED", "1"), ("100%", "#2E1065", "1")]),
    _lin("redCloth", [("0%", "#F87171", "1"), ("42%", "#DC2626", "1"), ("100%", "#7F1D1D", "1")]),
    _lin("crimsonDark", [("0%", "#B91C1C", "1"), ("100%", "#3B0712", "1")]),
    _lin("whiteCloth", [("0%", "#FFFFFF", "1"), ("55%", "#F8FAFC", "1"), ("100%", "#CBD5E1", "1")]),
    _lin("obsidian", [("0%", "#4C1D24", "1"), ("35%", "#27272A", "1"), ("100%", "#09090B", "1")]),
    _lin("leather", [("0%", "#B45309", "1"), ("50%", "#78350F", "1"), ("100%", "#451A03", "1")]),
    _lin("leatherDark", [("0%", "#57534E", "1"), ("50%", "#3F3F46", "1"), ("100%", "#18181B", "1")]),
    _lin("wood", [("0%", "#D97706", "1"), ("45%", "#92400E", "1"), ("100%", "#451A03", "1")]),
    _lin("hairBrown", [("0%", "#B45309", "1"), ("30%", "#7C3F23", "1"), ("100%", "#3B1F16", "1")]),
    _lin("hairRed", [("0%", "#FB923C", "1"), ("40%", "#EA580C", "1"), ("100%", "#7C2D12", "1")]),
    _lin("hairDark", [("0%", "#475569", "1"), ("45%", "#1E293B", "1"), ("100%", "#0F172A", "1")]),
    _lin("beardWhite", [("0%", "#FFFFFF", "1"), ("50%", "#E2E8F0", "1"), ("100%", "#94A3B8", "1")]),
    _rad("eyeBlue", [("0%", "#E0F2FE", "1"), ("45%", "#38BDF8", "1"), ("100%", "#1D4ED8", "1")], "50%", "65%", "60%"),
    _rad("eyeGreen", [("0%", "#D1FAE5", "1"), ("45%", "#34D399", "1"), ("100%", "#047857", "1")], "50%", "65%", "60%"),
    _rad("eyeBrown", [("0%", "#FDE68A", "1"), ("45%", "#D97706", "1"), ("100%", "#451A03", "1")], "50%", "65%", "60%"),
    _rad("eyeRed", [("0%", "#FECDD3", "1"), ("40%", "#FB7185", "1"), ("100%", "#BE123C", "1")], "50%", "65%", "60%"),
    _rad("eyeAmber", [("0%", "#FEF9C3", "1"), ("45%", "#F59E0B", "1"), ("100%", "#B45309", "1")], "50%", "65%", "60%"),
    _rad("cyanOrb", [("0%", "#FFFFFF", "1"), ("30%", "#A5F3FC", "1"), ("70%", "#06B6D4", "1"), ("100%", "#1E40AF", "1")], "35%", "30%", "70%"),
    _rad("amberOrb", [("0%", "#FFFBEB", "1"), ("30%", "#FDE047", "1"), ("70%", "#F59E0B", "1"), ("100%", "#B45309", "1")], "35%", "30%", "70%"),
    _rad("violetOrb", [("0%", "#F5F3FF", "1"), ("35%", "#C084FC", "1"), ("100%", "#6D28D9", "1")], "35%", "30%", "70%"),
    _lin("iceBlade", [("0%", "#FFFFFF", "1"), ("45%", "#A5F3FC", "1"), ("100%", "#0284C7", "1")], "0%", "0%", "100%", "100%"),
    _lin("fireBlade", [("0%", "#FFFBEB", "1"), ("35%", "#FDE047", "1"), ("75%", "#F97316", "1"), ("100%", "#DC2626", "1")]),
    _lin("crimsonBlade", [("0%", "#FB7185", "1"), ("35%", "#E11D48", "1"), ("75%", "#881337", "1"), ("100%", "#1F2937", "1")], "0%", "0%", "100%", "80%"),
]) + "</defs>"


def doc(body, view="0 0 360 460"):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{view}" width="{view.split()[2]}" height="{view.split()[3]}">'
        f"{DEFS}{body}</svg>\n"
    )


def write_part(name, body):
    (OUT / f"{name}.svg").write_text(doc(body), encoding="utf-8")


def write_icon(name, body):
    (ICON_DIR / f"{name}.svg").write_text(doc(body, "0 0 128 128"), encoding="utf-8")


def p(d, fill="none", stroke=INK, sw=3.2, opacity=None, extra=""):
    attrs = [f'd="{d}"', f'fill="{fill}"']
    if stroke is not None and sw > 0:
        attrs.append(f'stroke="{stroke}"')
        attrs.append(f'stroke-width="{sw}"')
        attrs.append('stroke-linecap="round" stroke-linejoin="round"')
    if opacity is not None:
        attrs.append(f'opacity="{opacity}"')
    if extra:
        attrs.append(extra)
    return "<path " + " ".join(attrs) + "/>"


def circ(cx, cy, r, fill, stroke=INK, sw=3, opacity=None):
    op = f' opacity="{opacity}"' if opacity is not None else ""
    st = f' stroke="{stroke}" stroke-width="{sw}"' if stroke and sw > 0 else ""
    return f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{fill}"{st}{op}/>'


def ell(cx, cy, rx, ry, fill, stroke=INK, sw=3, opacity=None, transform=None):
    op = f' opacity="{opacity}"' if opacity is not None else ""
    st = f' stroke="{stroke}" stroke-width="{sw}"' if stroke and sw > 0 else ""
    tr = f' transform="{transform}"' if transform else ""
    return f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{fill}"{st}{op}{tr}/>'


def rrect(x, y, w, h, rx, fill, stroke=INK, sw=3):
    st = f' stroke="{stroke}" stroke-width="{sw}"' if stroke and sw > 0 else ""
    return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}"{st}/>'


def star_pts(cx, cy, r1, r2, n=5, rot=-90):
    import math
    pts = []
    for i in range(n * 2):
        r = r1 if i % 2 == 0 else r2
        a = math.radians(rot + i * 180 / n)
        pts.append(f"{cx + r * math.cos(a):.1f},{cy + r * math.sin(a):.1f}")
    return " ".join(pts)


def polygon(pts, fill, stroke=INK, sw=3):
    st = f' stroke="{stroke}" stroke-width="{sw}"' if stroke and sw > 0 else ""
    return f'<polygon points="{pts}" fill="{fill}" stroke-linejoin="round"{st}/>'


def sparkle(cx, cy, r, color="#FEF08A"):
    return p(
        f"M{cx},{cy - r} Q{cx + r*0.2},{cy - r*0.2} {cx + r},{cy} Q{cx + r*0.2},{cy + r*0.2} {cx},{cy + r} Q{cx - r*0.2},{cy + r*0.2} {cx - r},{cy} Q{cx - r*0.2},{cy - r*0.2} {cx},{cy - r}Z",
        color, "none", 0,
    )


def gem_facet(cx, cy, r, fill="url(#cyanOrb)"):
    body = polygon(f"{cx},{cy-r} {cx+r*0.85},{cy-r*0.2} {cx},{cy+r} {cx-r*0.85},{cy-r*0.2}", fill, INK, 2.5)
    body += p(f"M{cx},{cy-r} L{cx},{cy+r} L{cx+r*0.85},{cy-r*0.2} Z", "#FFFFFF", None, 0, 0.32)
    return body


# ---------------------------------------------------------------------------
# Eyes (separate layer for blinking)
# ---------------------------------------------------------------------------
def eyes_svg(eye_grad, feminine=False, fierce=False):
    out = []
    for cx, mirror in ((157, 1), (203, -1)):
        lash = (
            f"M{cx - 14*mirror},{130 - 3} Q{cx - 4*mirror},{112} {cx + 13*mirror},{121}"
            if fierce
            else f"M{cx - 14*mirror},{126} Q{cx - 1*mirror},{110} {cx + 14*mirror},{123}"
        )
        out.append(ell(cx, 130, 13, 15, "#FFFFFF", INK, 2.6))
        out.append(circ(cx + mirror * 1.2, 131, 10.2, f"url(#{eye_grad})", None, 0))
        out.append(circ(cx + mirror * 1.2, 131.5, 5.2, "#1B1026", None, 0))
        out.append(circ(cx - 3.5, 125, 4.2, "#FFFFFF", None, 0))
        out.append(circ(cx + 5, 137, 1.9, "#FFFFFF", None, 0, 0.95))
        out.append(p(lash, "none", "#241324", 4.6))
        if feminine:
            out.append(p(f"M{cx - 13*mirror},124 L{cx - 20*mirror},117", "none", "#241324", 3.5))
    return "".join(out)


EYES_SPECS = {
    "aldric": ("eyeBlue", False, False),
    "sylva": ("eyeGreen", True, False),
    "orin": ("eyeBlue", False, False),
    "kael": ("eyeGreen", False, True),
    "lyra": ("eyeAmber", True, False),
    "malakor": ("eyeRed", False, True),
}
for key, (grad, fem, fierce) in EYES_SPECS.items():
    write_part(f"eyes_{key}", eyes_svg(grad, fem, fierce))


# ---------------------------------------------------------------------------
# Head base (face, ears, hair / beard / mask — no removable hat)
# ---------------------------------------------------------------------------
def face_base(skin_op=1.0, smile=True, stern=False):
    out = []
    # Ears
    out.append(ell(121, 132, 12, 16, "url(#skin)", INK, 3))
    out.append(ell(239, 132, 12, 16, "url(#skin)", INK, 3))
    out.append(p("M117,129 Q123,126 124,135", "none", "#D88C6A", 2.4))
    out.append(p("M243,129 Q237,126 236,135", "none", "#D88C6A", 2.4))
    # Face shape
    out.append(p("M180,68 C216,68 238,92 238,128 C238,163 213,184 180,184 C147,184 122,163 122,128 C122,92 144,68 180,68Z", "url(#skin)", INK, 3.4))
    # Cheek soft highlight
    out.append(ell(164, 112, 24, 18, "#FFFFFF", None, 0, 0.18))
    # Blush
    out.append(ell(142, 149, 16, 11, "url(#blush)", None, 0))
    out.append(ell(218, 149, 16, 11, "url(#blush)", None, 0))
    # Nose
    out.append(p("M178,139 Q182,145 176,147", "none", "#C97B5C", 2.6))
    if stern:
        out.append(p("M171,161 Q180,158 190,161", "none", "#7C2D3A", 3))
    elif smile:
        out.append(p("M169,158 Q180,161 191,157 C190,173 171,174 169,158Z", "#9F1239", "#7C2D3A", 2.2))
        out.append(p("M172,161 Q180,163 188,160 L187,163 Q180,165 173,163Z", "#FFFFFF", None, 0))
        out.append(ell(180, 168, 6, 3, "#FB7185", None, 0))
    return "".join(out)


def brows(color, fierce=False):
    if fierce:
        d1, d2 = "M141,113 L169,118", "M219,113 L191,118"
    else:
        d1, d2 = "M141,111 Q156,103 170,109", "M219,111 Q204,103 190,109"
    return p(d1, "none", color, 5) + p(d2, "none", color, 5)


# Aldric - spiky chestnut hair
b = []
b.append(p("M114,142 C102,96 122,56 178,52 C232,50 256,88 246,142 C242,158 228,160 224,144 L134,146 C130,160 118,156 114,142Z", "url(#hairBrown)", INK, 3.4))
b.append(face_base())
b.append(p("M116,122 C110,92 126,62 158,56 L148,78 L176,52 L172,80 L204,54 L198,80 L230,64 L220,94 L246,88 C244,108 236,120 228,126 L218,106 L204,122 L190,100 L172,120 L158,98 L142,120 L132,106Z", "url(#hairBrown)", INK, 3.2))
# Hair sheen locks
b.append(p("M132,84 Q146,66 166,62", "none", "#D97742", 4))
b.append(p("M180,62 L178,78", "none", "#D97742", 3.5))
b.append(p("M206,64 Q220,72 224,84", "none", "#D97742", 3.5))
b.append(brows("#4A2518"))
write_part("head_aldric", "".join(b))

# Sylva - copper red ponytail + elf ears + bangs
b = []
b.append(p("M146,72 C118,46 78,54 66,88 C58,112 68,132 62,154 C58,174 66,196 52,212 C80,214 108,198 116,176 C124,154 112,126 122,104Z", "url(#hairRed)", INK, 3.6))
b.append(p("M124,68 C94,68 78,92 80,122 C88,104 102,92 122,90Z", "#FDBA74", None, 0, 0.55))
b.append(p("M96,92 C84,118 96,146 86,176 C98,162 104,134 104,112Z", "#FDBA74", None, 0, 0.4))
b.append(p("M116,70 C104,58 90,62 86,70 C98,72 108,78 112,86Z", "#92400E", INK, 2))
# Elf pointed ears
b.append(p("M126,136 C110,134 98,120 96,114 C110,114 124,120 132,128Z", "url(#skin)", INK, 3))
b.append(p("M234,136 C250,134 262,120 264,114 C250,114 236,120 228,128Z", "url(#skin)", INK, 3))
b.append(p("M120,142 C104,142 96,130 106,92 C120,58 230,58 248,100 C254,124 248,144 240,146 L132,148Z", "url(#hairRed)", INK, 3.2))
b.append(face_base())
b.append(p("M118,120 C114,84 138,58 180,58 C222,58 244,82 242,120 C228,104 214,92 198,90 C186,104 164,114 138,114 L146,100 C134,106 124,112 118,120Z", "url(#hairRed)", INK, 3.2))
b.append(p("M134,84 Q164,66 198,72", "none", "#FDBA74", 4.5))
# Leaf hairpin
b.append(p("M216,96 C224,82 238,82 240,86 C236,98 224,102 216,96Z", "url(#greenCloth)", "#14532D", 2))
b.append(brows("#9A3412"))
write_part("head_sylva", "".join(b))

# Orin - silver hair, kind wrinkled eyes area, big wizard beard & moustache
b = []
b.append(ell(122, 124, 15, 28, "url(#beardWhite)", INK, 3))
b.append(ell(238, 124, 15, 28, "url(#beardWhite)", INK, 3))
b.append(face_base(smile=False))
b.append(brows("#E2E8F0"))
# Forehead wrinkles
b.append(p("M160,100 Q180,96 200,100", "none", "#D8A488", 1.8))
# Beard behind moustache
b.append(p("M124,144 C114,178 126,206 148,224 C164,236 174,232 180,240 C186,232 198,236 214,222 C234,204 246,178 236,144 C222,156 204,160 180,160 C156,160 138,156 124,144Z", "url(#beardWhite)", INK, 3.4))
# Beard strand shading
for d in [
    "M142,170 C140,192 150,212 162,222",
    "M162,174 C160,198 170,218 178,230",
    "M198,174 C200,198 190,218 182,230",
    "M218,170 C220,192 210,212 198,222",
]:
    b.append(p(d, "none", "#CBD5E1", 2.6))
# Rosy wizard nose
b.append(ell(180, 144, 10, 8, "#F4A261", "#B4654A", 2.2))
# Moustache wings
b.append(p("M180,150 C166,142 146,146 134,160 C150,164 166,164 180,156Z", "url(#beardWhite)", INK, 3))
b.append(p("M180,150 C194,142 214,146 226,160 C210,164 194,164 180,156Z", "url(#beardWhite)", INK, 3))
write_part("head_orin", "".join(b))

# Kael - dark hair + crimson lower-face ninja mask
b = []
b.append(p("M114,140 C104,96 124,58 180,56 C236,58 254,96 246,142 L228,154 L132,154Z", "url(#hairDark)", INK, 3.2))
b.append(face_base(smile=False))
b.append(brows("#1E293B", fierce=True))
b.append(p("M120,118 C118,86 142,64 182,64 C220,64 240,86 240,118 L222,102 L210,118 L194,98 L178,118 L160,100 L144,118Z", "url(#hairDark)", INK, 3))
b.append(p("M152,80 L176,70", "none", "#94A3B8", 3, 0.6))
# Red ninja mask covering nose & mouth
b.append(p("M124,142 Q180,158 236,142 L228,180 Q180,196 132,180Z", "url(#redCloth)", INK, 3.2))
b.append(p("M136,158 Q180,172 224,158", "none", "#7F1D1D", 2.6))
b.append(p("M140,150 Q180,164 220,150", "none", "#FCA5A5", 2.2, 0.55))
write_part("head_kael", "".join(b))

# Lyra - long wavy chestnut hair
b = []
b.append(p("M122,92 C96,124 98,184 106,232 C118,240 138,234 142,218 L218,218 C222,236 244,240 254,230 C262,182 264,122 238,92Z", "url(#hairBrown)", INK, 3.4))
b.append(p("M112,152 Q108,192 118,220", "none", "#D97742", 4, 0.6))
b.append(p("M248,152 Q252,192 242,220", "none", "#D97742", 4, 0.6))
b.append(face_base())
b.append(p("M118,118 C114,78 146,56 180,56 C216,56 246,78 242,118 C230,100 208,88 188,86 C172,102 148,114 126,116 L134,102 C126,106 122,112 118,118Z", "url(#hairBrown)", INK, 3.2))
b.append(p("M136,80 Q164,64 192,68", "none", "#D97742", 4))
# Gold braid ring
b.append(rrect(230, 196, 14, 9, 4, "url(#gold)", INK, 2))
b.append(brows("#5B2E1D"))
write_part("head_lyra", "".join(b))

# Malakor - shadow hair (mostly worn beneath horned helm)
b = []
b.append(p("M114,140 C106,96 126,58 180,58 C234,58 252,96 246,140 L228,128 L132,128Z", "url(#hairDark)", INK, 3))
b.append(face_base(smile=False, stern=True))
b.append(brows("#18181B", fierce=True))
b.append(p("M120,118 L134,82 L146,106 L166,74 L180,102 L204,74 L214,106 L238,84 L240,118Z", "url(#hairDark)", INK, 3))
write_part("head_malakor", "".join(b))


# ---------------------------------------------------------------------------
# Outfits / bodies (hand centers L=96,276 and R=264,276)
# ---------------------------------------------------------------------------
def boots_and_legs(pants_fill, boot_fill, cuff_fill="url(#silver)", sole_color="#1E293B", knee=None):
    out = []
    # Neck
    out.append(rrect(165, 172, 30, 34, 10, "#E9B08E", INK, 3))
    # Legs
    out.append(p("M134,292 L172,292 L170,364 L132,364Z", pants_fill, INK, 3.2))
    out.append(p("M188,292 L226,292 L228,364 L190,364Z", pants_fill, INK, 3.2))
    # Left boot
    out.append(p("M128,344 L174,344 L174,378 C174,388 164,392 152,394 L120,398 C112,398 110,388 116,380 L128,366Z", boot_fill, INK, 3.4))
    out.append(p("M114,396 L174,388 L175,402 C156,408 128,410 112,406Z", sole_color, INK, 3))
    out.append(rrect(126, 342, 48, 14, 6, cuff_fill, INK, 2.6))
    # Right boot
    out.append(p("M186,344 L232,344 L232,366 L244,380 C250,388 248,398 240,398 L208,394 C196,392 186,388 186,378Z", boot_fill, INK, 3.4))
    out.append(p("M186,388 L246,396 L248,406 C232,410 204,408 185,402Z", sole_color, INK, 3))
    out.append(rrect(186, 342, 48, 14, 6, cuff_fill, INK, 2.6))
    if knee:
        out.append(ell(152, 332, 20, 15, knee, INK, 2.8))
        out.append(ell(208, 332, 20, 15, knee, INK, 2.8))
    return "".join(out)


def arm_pair(sleeve_fill, bracer_fill, glove_fill, pauldron_fill=None, pauldron_trim="url(#gold)"):
    out = []
    # Sleeves
    out.append(p("M122,214 C104,222 94,242 88,260 L110,270 C118,254 126,242 134,230Z", sleeve_fill, INK, 3.2))
    out.append(p("M238,214 C256,222 266,242 272,260 L250,270 C242,254 234,242 226,230Z", sleeve_fill, INK, 3.2))
    # Bracers
    out.append(p("M88,250 L112,258 L106,280 L82,272Z", bracer_fill, INK, 2.8))
    out.append(p("M272,250 L248,258 L254,280 L278,272Z", bracer_fill, INK, 2.8))
    # Hands / gloves
    for hx, dirn in ((96, 1), (264, -1)):
        out.append(circ(hx, 276, 11.5, glove_fill, INK, 3))
        out.append(circ(hx + dirn * 8, 271, 5.2, glove_fill, INK, 2.2))
        out.append(p(f"M{hx-5},278 L{hx+5},280", "none", INK, 1.6, 0.45))
    if pauldron_fill:
        # Left pauldron
        out.append(p("M86,228 C82,202 104,188 130,198 C142,204 142,226 134,236 C114,240 96,238 86,228Z", pauldron_fill, INK, 3.4))
        out.append(p("M92,224 C96,206 112,200 130,206", "none", pauldron_trim, 3.5))
        out.append(circ(102, 222, 3.2, pauldron_trim, INK, 1.2))
        out.append(circ(118, 226, 3.2, pauldron_trim, INK, 1.2))
        # Right pauldron
        out.append(p("M274,228 C278,202 256,188 230,198 C218,204 218,226 226,236 C246,240 264,238 274,228Z", pauldron_fill, INK, 3.4))
        out.append(p("M268,224 C264,206 248,200 230,206", "none", pauldron_trim, 3.5))
        out.append(circ(258, 222, 3.2, pauldron_trim, INK, 1.2))
        out.append(circ(242, 226, 3.2, pauldron_trim, INK, 1.2))
    return "".join(out)


# Knight body
b = [boots_and_legs("url(#blueDeep)", "url(#silverDark)", "url(#silver)", knee="url(#silver)")]
b.append(p("M122,210 Q180,194 238,210 L232,290 L244,318 Q180,334 116,318 L128,290Z", "url(#silver)", INK, 3.5))
# Blue surcoat tabard
b.append(p("M152,208 L208,208 L208,318 Q180,324 152,318Z", "url(#blueCloth)", INK, 2.8))
b.append(p("M158,214 L164,214 L164,314 L158,314Z", "#FCD34D", None, 0, 0.85))
b.append(p("M196,214 L202,214 L202,314 L196,314Z", "#FCD34D", None, 0, 0.85))
# Chest cross / emblem
b.append(p("M175,232 L185,232 L185,246 L198,246 L198,256 L185,256 L185,272 L175,272 L175,256 L162,256 L162,246 L175,246Z", "url(#gold)", INK, 2.2))
# Breastplate rim & collar
b.append(p("M146,208 Q180,224 214,208", "none", "url(#gold)", 5))
b.append(p("M128,262 Q146,272 152,268", "none", "#F8FAFC", 2.5, 0.8))
# Belt
b.append(rrect(124, 282, 112, 15, 6, "url(#leather)", INK, 2.8))
b.append(rrect(166, 278, 28, 23, 6, "url(#gold)", INK, 2.8))
b.append(rrect(173, 284, 14, 11, 3, "url(#blueOrb)" if False else "#2563EB", INK, 2))
b += arm_pair("url(#blueCloth)", "url(#silver)", "url(#silverDark)", "url(#silver)", "url(#gold)")
write_part("outfit_knight", "".join(b))

# Ranger body
b = [boots_and_legs("url(#greenDark)", "url(#leather)", "#5B3418", knee="#451A03")]
b.append(p("M120,210 Q180,196 240,210 L230,288 L244,318 L206,324 L180,314 L154,324 L116,318 L130,288Z", "url(#greenCloth)", INK, 3.4))
# Leaf skirt trim
for x in (128, 152, 176, 200):
    b.append(p(f"M{x},302 L{x+12},322 L{x+24},300", "none", "#A3E635", 2.6))
# Cross body leather strap
b.append(p("M134,208 L148,204 L224,290 L210,296Z", "url(#leather)", INK, 2.6))
b.append(rrect(182, 248, 20, 18, 4, "url(#gold)", INK, 2))
# Collar & buckle
b.append(p("M154,206 L180,226 L206,206 L198,202 L180,214 L162,202Z", "#78350F", INK, 2.4))
b.append(circ(180, 222, 8, "url(#gold)", INK, 2))
b.append(rrect(126, 282, 108, 14, 6, "url(#leather)", INK, 2.8))
b.append(rrect(168, 280, 24, 19, 5, "url(#gold)", INK, 2.6))
# Pouch on hip
b.append(rrect(112, 294, 24, 24, 6, "#92400E", INK, 2.4))
b += arm_pair("url(#greenCloth)", "url(#leather)", "url(#skin)", "url(#leather)", "#A3E635")
write_part("outfit_ranger", "".join(b))

# Mage robe (covers upper boots; draw robe over legs)
b = [boots_and_legs("#3B0764", "#2E1065", "url(#gold)")]
b.append(p("M118,210 Q180,196 242,210 L266,378 Q180,396 94,378Z", "url(#purpleCloth)", INK, 3.6))
# Robe folds
b.append(p("M144,240 L132,372", "none", "#5B21B6", 3.5, 0.65))
b.append(p("M216,240 L228,372", "none", "#5B21B6", 3.5, 0.65))
b.append(p("M180,244 L180,378", "none", "#4C1D95", 3, 0.55))
# Gold hem & center stole
b.append(p("M98,364 Q180,382 262,364 L264,377 Q180,395 96,377Z", "url(#gold)", INK, 2.4))
b.append(p("M162,212 L198,212 L204,376 L156,376Z", "url(#purpleDeep)", INK, 2.4))
b.append(p("M166,216 L164,370", "none", "#FCD34D", 3))
b.append(p("M194,216 L196,370", "none", "#FCD34D", 3))
# Chest star & collar
b.append(p("M148,206 Q180,228 212,206 L218,214 Q180,240 142,214Z", "url(#gold)", INK, 2.4))
b.append(polygon(star_pts(180, 256, 17, 7, 6), "url(#gold)", INK, 2.2))
b.append(circ(180, 256, 5, "#38BDF8", INK, 1.5))
# Rope belt
b.append(p("M120,286 Q180,300 240,286", "none", "#FDE047", 9))
b.append(p("M120,286 Q180,300 240,286", "none", INK, 2.5, 0.4))
b.append(p("M176,294 L168,324 M184,294 L192,322", "none", "#F59E0B", 5))
# Wide wizard sleeves + skin hands on top
b.append(p("M124,214 C96,224 76,252 72,274 L112,286 C122,264 130,244 138,228Z", "url(#purpleCloth)", INK, 3.4))
b.append(p("M236,214 C264,224 284,252 288,274 L248,286 C238,264 230,244 222,228Z", "url(#purpleCloth)", INK, 3.4))
b.append(p("M74,270 L114,282", "none", "url(#gold)", 6))
b.append(p("M286,270 L246,282", "none", "url(#gold)", 6))
b.append(circ(96, 280, 10.5, "url(#skin)", INK, 2.8))
b.append(circ(264, 280, 10.5, "url(#skin)", INK, 2.8))
write_part("outfit_mage", "".join(b))

# Rogue body
b = [boots_and_legs("url(#leatherDark)", "#27272A", "#52525B", knee="#3F3F46")]
b.append(p("M120,210 Q180,198 240,210 L232,292 L238,316 L180,324 L122,316 L128,292Z", "url(#leatherDark)", INK, 3.5))
# Crimson under-tunic & straps
b.append(p("M158,208 L202,208 L198,282 L162,282Z", "url(#crimsonDark)", INK, 2.2))
b.append(p("M132,210 L216,286 M228,210 L144,286", "none", "#18181B", 9))
b.append(p("M132,210 L216,286 M228,210 L144,286", "none", "#78716C", 2, 0.6))
b.append(rrect(172, 240, 18, 16, 3, "url(#silver)", INK, 2))
# Crimson sash
b.append(p("M124,282 Q180,294 236,282 L238,297 Q180,310 122,297Z", "url(#redCloth)", INK, 2.8))
b.append(p("M136,294 L126,338 L146,334 L154,298Z", "url(#redCloth)", INK, 2.6))
b += arm_pair("#27272A", "url(#leatherDark)", "#3F3F46", "url(#steelDark)", "#A1A1AA")
write_part("outfit_rogue", "".join(b))

# Paladin white-gold regalia
b = [boots_and_legs("#E2E8F0", "url(#gold)", "url(#silver)", knee="url(#gold)")]
# Long skirt panels behind belt
b.append(p("M126,280 L234,280 L254,372 Q180,386 106,372Z", "url(#whiteCloth)", INK, 3.2))
b.append(p("M162,286 L152,374 M198,286 L208,374", "none", "#CBD5E1", 3))
b.append(p("M110,358 Q180,374 250,358 L252,372 Q180,388 108,372Z", "url(#gold)", INK, 2.4))
# Cuirass
b.append(p("M122,210 Q180,194 238,210 L230,286 Q180,300 130,286Z", "url(#whiteCloth)", INK, 3.5))
b.append(p("M134,220 Q154,248 180,262 Q206,248 226,220", "none", "url(#gold)", 4.5))
b.append(p("M146,212 Q180,228 214,212", "none", "url(#gold)", 4))
b.append(gem_facet(180, 242, 13, "url(#amberOrb)"))
# Gold belt
b.append(rrect(124, 280, 112, 16, 7, "url(#gold)", INK, 2.8))
b.append(circ(180, 288, 9, "#38BDF8", INK, 2))
b += arm_pair("url(#whiteCloth)", "url(#gold)", "url(#silver)", "url(#gold)", "#FFFFFF")
write_part("outfit_paladin", "".join(b))

# Dark Lord obsidian warplate
b = [boots_and_legs("#18181B", "url(#obsidian)", "url(#steelDark)", knee="#3F3F46")]
b.append(p("M120,210 Q180,192 240,210 L234,290 L248,320 L184,326 L120,320 L126,290Z", "url(#obsidian)", INK, 3.8))
# Glowing crimson armor seams
b.append(p("M142,214 L158,248 L180,260 L202,248 L218,214", "none", "#EF4444", 3.2))
b.append(p("M134,262 L180,276 L226,262", "none", "#EF4444", 2.8))
b.append(p("M180,260 L180,282", "none", "#EF4444", 3))
# Chest core gem
b.append(gem_facet(180, 238, 14, "url(#crimsonBlade)"))
# Belt & tassets
b.append(rrect(124, 282, 112, 14, 5, "#18181B", "#EF4444", 2))
b.append(gem_facet(180, 289, 8, "#EF4444"))
b += arm_pair("url(#obsidian)", "url(#steelDark)", "#27272A", "url(#obsidian)", "#DC2626")
# Spikes on pauldrons
b.append(p("M98,202 L86,178 L112,196Z", "url(#steelDark)", INK, 2.6))
b.append(p("M126,198 L126,174 L142,198Z", "url(#steelDark)", INK, 2.6))
b.append(p("M262,202 L274,178 L248,196Z", "url(#steelDark)", INK, 2.6))
b.append(p("M234,198 L234,174 L218,198Z", "url(#steelDark)", INK, 2.6))
write_part("outfit_darklord", "".join(b))


# ---------------------------------------------------------------------------
# Back capes, quiver, wings, halo (pivot 180,210)
# ---------------------------------------------------------------------------
# Blue billowing cape
b = []
b.append(p("M132,208 C96,206 62,226 48,268 C36,308 40,352 52,386 Q72,374 88,384 Q108,370 126,378 L176,348 L216,324 L224,212Z", "url(#blueCloth)", INK, 3.8))
b.append(p("M128,222 C96,242 74,300 78,374 L92,378 C96,320 112,262 146,226Z", "#1E3A8A", None, 0, 0.55))
b.append(p("M56,380 Q74,370 88,378 Q108,366 124,372", "none", "#FBBF24", 3.2, 0.9))
write_part("back_blue", "".join(b))

# Emerald cloak + quiver with arrows
b = []
b.append(p("M124,210 C104,240 94,296 98,344 L124,332 L146,348 L178,334 L210,348 L240,338 C244,292 236,242 230,210Z", "url(#greenCloth)", INK, 3.4))
b.append(p("M104,206 L126,196 L144,262 L120,268Z", "url(#leather)", INK, 3, extra='transform="rotate(-12 120 230)"'))
# Arrows sticking above left shoulder
for ax, top, tilt in ((112, 146, -12), (124, 138, -8), (134, 150, -4)):
    b.append(f'<g transform="rotate({tilt} {ax} 200)">')
    b.append(p(f"M{ax},200 L{ax},{top}", "none", "#B45309", 3.5))
    b.append(p(f"M{ax},{top} L{ax-7},{top+16} L{ax},{top+12} L{ax+7},{top+16}Z", "#F8FAFC", INK, 1.6))
    b.append("</g>")
write_part("back_emerald", "".join(b))

# Violet wizard cape
b = []
b.append(p("M122,210 C104,256 96,326 90,378 Q180,404 270,378 C264,326 256,256 238,210Z", "url(#purpleDeep)", INK, 3.5))
for sx, sy in ((116, 300), (236, 290), (110, 344), (248, 340)):
    b.append(polygon(star_pts(sx, sy, 7, 3, 5), "#FDE047", None, 0))
write_part("back_violet", "".join(b))

# Shadow assassin cape + fluttering crimson scarf tails
b = []
b.append(p("M128,210 C100,236 84,288 76,340 L98,328 L108,352 L130,332 L154,344 L204,318 L228,212Z", "url(#hairDark)", INK, 3.6))
b.append(p("M124,214 C96,206 68,186 44,176 C58,196 74,212 106,226Z", "url(#redCloth)", INK, 3))
b.append(p("M120,222 C92,228 66,226 48,236 C72,246 98,244 126,234Z", "url(#redCloth)", INK, 2.8))
write_part("back_shadow", "".join(b))

# Ivory-gold paladin cape (sweeps right)
b = []
b.append(p("M134,210 C148,238 154,306 140,352 L168,346 L192,366 L218,352 L242,368 L268,352 L288,362 C296,306 270,238 230,210Z", "url(#whiteCloth)", INK, 3.4))
b.append(p("M146,348 L168,340 L192,358 L218,346 L242,360 L268,346 L286,354", "none", "url(#gold)", 5))
b.append(p("M226,222 C258,250 276,304 274,346", "none", "#FDE68A", 5, 0.8))
write_part("back_ivory", "".join(b))

# Malakor huge tattered crimson/black war cape
b = []
b.append(p("M130,206 C84,200 44,228 28,282 C18,322 24,368 32,402 L56,384 L70,408 L94,386 L116,404 L144,382 L172,396 L232,334 L234,208Z", "url(#crimsonDark)", INK, 4))
b.append(p("M126,220 C86,232 62,276 58,352 L88,334 L108,366 L134,340 L188,314 L214,222Z", "url(#redCloth)", INK, 2.6, 0.85))
b.append(p("M36,392 L56,378 L70,400 L94,380 L116,396 L142,376", "none", "#0F172A", 4))
write_part("back_crimson", "".join(b))

# Royal crimson mantle (shop)
b = []
b.append(p("M126,210 C94,232 76,300 74,368 L100,358 L124,376 L154,362 L188,374 L218,358 L246,370 L266,354 C268,298 254,234 232,210Z", "url(#redCloth)", INK, 3.8))
b.append(p("M82,356 L102,346 L124,364 L154,350 L188,362 L218,346 L244,358 L260,346", "none", "url(#gold)", 5))
write_part("cloak_crimson", "".join(b))

# Celestial radiant wings
b = []
for mirror in (1, -1):
    # Outer glow silhouette
    def mx(x):
        return 180 + (x - 180) * mirror
    glow_d = (
        f"M{mx(140)},222 C{mx(108)},156 {mx(62)},104 {mx(18)},98 "
        f"C{mx(44)},140 {mx(46)},168 {mx(20)},164 "
        f"C{mx(40)},198 {mx(44)},218 {mx(16)},226 "
        f"C{mx(44)},252 {mx(52)},272 {mx(26)},288 "
        f"C{mx(74)},300 {mx(120)},282 {mx(140)},252Z"
    )
    b.append(p(glow_d, "#38BDF8", None, 0, 0.28))
    # Main feathers (layered)
    feathers = [
        (f"M{mx(136)},228 C{mx(110)},164 {mx(72)},110 {mx(22)},96 C{mx(48)},138 {mx(80)},188 {mx(138)},240Z"),
        (f"M{mx(138)},236 C{mx(104)},190 {mx(62)},150 {mx(24)},148 C{mx(52)},184 {mx(90)},222 {mx(140)},250Z"),
        (f"M{mx(138)},246 C{mx(98)},222 {mx(58)},202 {mx(28)},210 C{mx(56)},240 {mx(100)},260 {mx(142)},258Z"),
        (f"M{mx(138)},254 C{mx(102)},248 {mx(68)},250 {mx(48)},274 C{mx(84)},284 {mx(118)},276 {mx(142)},264Z"),
    ]
    for i, fd in enumerate(feathers):
        b.append(p(fd, "url(#iceBlade)" if i % 2 == 0 else "url(#whiteCloth)", "#0369A1", 2.4))
    # Golden wing base
    b.append(p(f"M{mx(136)},224 L{mx(152)},220 L{mx(152)},262 L{mx(134)},258Z", "url(#gold)", INK, 2.6))
write_part("wings_celestial", "".join(b))

# Arcane rotating halo / magic circle
b = []
b.append(circ(180, 224, 142, "none", "#38BDF8", 4, 0.75))
b.append(circ(180, 224, 130, "none", "#FDE68A", 2, 0.85))
b.append(circ(180, 224, 112, "none", "#38BDF8", 2, 0.5))
# Star geometry lines
for r1, col in ((126, "#7DD3FC"), (112, "#FDE68A")):
    pts = []
    import math
    for i in range(6):
        a = math.radians(i * 120 - 90)
        pts.append((180 + r1 * math.cos(a), 224 + r1 * math.sin(a)))
    order = [0, 2, 4, 1, 3, 5, 0]
    d = " ".join(("M" if i == 0 else "L") + f"{pts[idx][0]:.1f},{pts[idx][1]:.1f}" for i, idx in enumerate(order))
    b.append(p(d, "none", col, 1.8, 0.55))
# Rune ticks & diamond nodes
for i in range(24):
    a = math.radians(i * 15)
    x1, y1 = 180 + 130 * math.cos(a), 224 + 130 * math.sin(a)
    x2, y2 = 180 + (141 if i % 3 == 0 else 136) * math.cos(a), 224 + (141 if i % 3 == 0 else 136) * math.sin(a)
    b.append(p(f"M{x1:.1f},{y1:.1f} L{x2:.1f},{y2:.1f}", "none", "#BAE6FD", 3))
for i in range(8):
    a = math.radians(i * 45)
    cx, cy = 180 + 112 * math.cos(a), 224 + 112 * math.sin(a)
    b.append(gem_facet(round(cx, 1), round(cy, 1), 7, "#38BDF8"))
write_part("aura_halo", "".join(b))


# ---------------------------------------------------------------------------
# Headgear (drawn above head & eyes)
# ---------------------------------------------------------------------------
# Steel knight helm with open face window + blue plume
b = []
b.append(p("M176,58 C196,28 236,26 258,44 C242,48 240,62 252,76 C226,76 198,70 176,58Z", "url(#redCloth)", INK, 3.2))
b.append(p("M182,58 C204,40 226,38 242,44", "none", "#FCA5A5", 3, 0.7))
outer = "M114,166 C104,112 118,60 180,54 C242,60 256,112 246,166 L226,182 L220,156 L140,156 L134,182Z"
inner = "M132,104 Q180,88 228,104 L226,152 Q180,172 134,152Z"
b.append(p(f"{outer} {inner}", "url(#silver)", INK, 3.6, extra='fill-rule="evenodd"'))
b.append(p("M124,100 Q180,78 236,100", "none", "url(#gold)", 4))
b.append(p("M132,84 Q156,66 182,66", "none", "#FFFFFF", 5, 0.75))
# Nose guard above window
b.append(rrect(174, 82, 12, 20, 4, "url(#gold)", INK, 2.4))
b.append(circ(180, 92, 3, "#38BDF8", INK, 1.4))
# Side ear guards
b.append(rrect(112, 126, 20, 38, 7, "url(#silverDark)", INK, 3))
b.append(rrect(228, 126, 20, 38, 7, "url(#silverDark)", INK, 3))
write_part("hat_steel_helm", "".join(b))

# Ranger hood ring (leaves hair bangs & face visible)
b = []
hood_outer = "M106,182 C94,116 108,54 178,48 C248,54 266,116 254,182 L230,184 L128,184Z"
hood_window = "M128,182 C122,152 124,114 142,98 C162,80 198,80 218,96 C236,114 238,152 232,182Z"
b.append(p(f"{hood_outer} {hood_window}", "url(#greenCloth)", INK, 3.6, extra='fill-rule="evenodd"'))
# Hood peak tip
b.append(p("M178,50 C158,30 126,30 110,46 C130,48 140,58 144,68Z", "url(#greenCloth)", INK, 3))
b.append(p("M118,112 C120,80 144,62 178,60", "none", "#86EFAC", 3.5, 0.6))
# Gold leaf clasp
b.append(p("M228,172 C240,158 252,164 250,170 C246,182 234,184 228,172Z", "url(#gold)", INK, 2.4))
write_part("hat_ranger_hood", "".join(b))

# Grand purple wizard hat (lifted slightly so eyes and brows stay clear)
b = ['<g transform="translate(0 -16)">']
# Cone
b.append(p("M118,106 C124,74 142,44 162,22 C146,20 126,24 92,40 C118,46 134,60 136,78 L112,104Z", "url(#purpleDeep)", INK, 3.2))
b.append(p("M118,106 C128,64 158,24 176,20 C196,30 210,62 244,104 Q180,118 118,106Z", "url(#purpleCloth)", INK, 3.5))
# Stars on cone
for sx, sy, sr in ((172, 52, 8), (196, 76, 6), (150, 84, 5)):
    b.append(polygon(star_pts(sx, sy, sr, sr * 0.42, 5), "#FDE047", "#B45309", 1.2))
# Brim
b.append(p("M72,112 C108,86 252,86 288,112 C298,126 258,140 180,138 C102,140 62,126 72,112Z", "url(#purpleCloth)", INK, 3.8))
b.append(p("M80,120 Q180,134 280,120 Q250,134 180,134 Q110,134 80,120Z", "#3B0764", None, 0, 0.55))
b.append(p("M80,110 Q180,90 280,110", "none", "#C084FC", 3, 0.7))
# Gold band & buckle
b.append(p("M114,96 Q180,82 246,96 L250,110 Q180,98 110,110Z", "url(#gold)", INK, 2.8))
b.append(rrect(164, 88, 32, 24, 5, "none", "#FEF08A", 4))
b.append(rrect(164, 88, 32, 24, 5, "none", INK, 2))
b.append("</g>")
write_part("hat_wizard_hat", "".join(b))

# Shadow cowl (open face window)
b = []
outer = "M108,184 C98,122 118,58 180,36 C242,58 262,122 252,184 L228,186 L132,186Z"
window = "M132,182 C124,150 128,112 146,96 C164,82 196,82 214,96 C232,112 236,150 228,182Z"
b.append(p(f"{outer} {window}", "url(#hairDark)", INK, 3.8, extra='fill-rule="evenodd"'))
b.append(p("M122,150 C120,110 134,82 180,58 C218,80 238,110 238,148", "none", "#64748B", 2.5, 0.65))
b.append(p("M180,36 L166,68 L180,60 L196,68Z", "#0F172A", None, 0))
b.append(circ(126, 178, 7, "url(#silverDark)", INK, 2.4))
b.append(circ(126, 178, 3, "#34D399", None, 0))
write_part("hat_shadow_cowl", "".join(b))

# Lyra golden tiara
b = []
b.append(p("M124,106 Q180,90 236,106 L234,94 L210,94 L180,66 L150,94 L126,94Z", "url(#gold)", INK, 2.8))
b.append(gem_facet(180, 94, 11, "url(#cyanOrb)"))
b.append(circ(126, 96, 5, "#F472B6", INK, 1.8))
b.append(circ(234, 96, 5, "#F472B6", INK, 1.8))
b.append(p("M132,104 Q180,90 228,104", "none", "#FFFBEB", 2.6))
write_part("hat_gold_tiara", "".join(b))

# Royal sovereign crown (shop item, taller jewel crown)
b = []
b.append(p("M120,112 L108,66 L142,90 L158,52 L180,86 L202,52 L218,90 L252,66 L240,112 Q180,124 120,112Z", "url(#gold)", INK, 3.4))
b.append(p("M120,110 Q180,120 240,110 L238,124 Q180,134 122,124Z", "url(#goldSoft)", INK, 2.8))
for cx, col in ((140, "#EF4444"), (180, "#38BDF8"), (220, "#EF4444")):
    b.append(gem_facet(cx, 113, 8 if cx != 180 else 10, col))
for cx, cy in ((108, 64), (158, 50), (202, 50), (252, 64)):
    b.append(circ(cx, cy, 5.5, "#FEF3C7", INK, 2))
write_part("hat_royal_crown", "".join(b))

# Horned dark lord closed helm with glowing red visor
b = []
# Horns behind helm
b.append(p("M136,88 C104,82 86,50 96,14 C106,38 124,52 150,60Z", "url(#silver)", INK, 3.6))
b.append(p("M224,88 C256,82 274,50 264,14 C254,38 236,52 210,60Z", "url(#silver)", INK, 3.6))
b.append(p("M118,64 L104,44 M130,74 L114,58", "none", "#64748B", 2.6))
b.append(p("M242,64 L256,44 M230,74 L246,58", "none", "#64748B", 2.6))
# Helm dome & cheek guards
b.append(p("M114,162 C104,108 120,58 180,54 C240,58 256,108 246,162 L224,184 L136,184Z", "url(#obsidian)", INK, 3.8))
# Forehead horn ridge
b.append(p("M168,56 L180,38 L192,56 L180,102Z", "url(#steelDark)", INK, 2.8))
# Visor faceplate
b.append(p("M126,108 L180,96 L234,108 L226,160 L180,178 L134,160Z", "url(#steelDark)", INK, 3.2))
# Glowing red eye visor
b.append(p("M138,120 L172,128 L170,141 L136,131Z", "#FF1E42", "#450A0A", 2))
b.append(p("M222,120 L188,128 L190,141 L224,131Z", "#FF1E42", "#450A0A", 2))
b.append(p("M142,124 L167,130 M218,124 L193,130", "none", "#FFE4E6", 2.4))
# Forehead red gem
b.append(gem_facet(180, 108, 10, "url(#crimsonBlade)"))
# Grill vents
for gx in (162, 171, 180, 189, 198):
    b.append(p(f"M{gx},150 L{gx},164", "none", "#EF4444", 2.4))
write_part("hat_horned_helm", "".join(b))


# ---------------------------------------------------------------------------
# Weapons (grip around 264,276; drawn behind hands)
# ---------------------------------------------------------------------------
# Steel knight sword
b = []
b.append('<g transform="rotate(22 264 276)">')
b.append(p("M253,248 L250,104 L264,76 L278,104 L275,248Z", "url(#silver)", INK, 3.4))
b.append(p("M264,86 L264,248 L253,248 L250,104Z", "#CBD5E1", None, 0, 0.5))
b.append(p("M264,86 L264,246", "none", "#64748B", 2, 0.6))
b.append(p("M230,252 Q246,240 264,246 Q282,240 298,252 L292,262 Q278,256 264,258 Q250,256 236,262Z", "url(#gold)", INK, 3))
b.append(rrect(257, 258, 14, 44, 5, "url(#blueDeep)", INK, 2.8))
for yy in (266, 276, 286):
    b.append(p(f"M258,{yy} L270,{yy+5}", "none", "#93C5FD", 1.8))
b.append(circ(264, 308, 10, "url(#gold)", INK, 2.6))
b.append(circ(264, 308, 4, "#3B82F6", None, 0))
b.append("</g>")
write_part("weapon_steel_sword", "".join(b))

# Sunfire greatsword
b = []
b.append('<g transform="rotate(24 264 276)">')
# Flame aura silhouette
b.append(p("M244,250 C232,214 238,178 232,150 C246,156 246,134 244,116 C256,120 258,94 264,66 C272,94 274,120 286,116 C282,138 286,156 298,150 C290,178 296,214 284,250Z", "#F97316", None, 0, 0.38))
b.append(p("M252,246 L246,108 L264,74 L282,108 L276,246Z", "url(#fireBlade)", "#B45309", 3.2))
b.append(p("M260,232 L258,112 L264,96 L270,112 L268,232Z", "#FFFBEB", None, 0, 0.75))
# Winged sun guard
b.append(p("M214,252 L238,236 L264,244 L290,236 L314,252 L298,262 L278,256 L264,264 L250,256 L230,262Z", "url(#gold)", INK, 3.2))
b.append(circ(264, 253, 10, "#EF4444", INK, 2.4))
b.append(rrect(256, 262, 16, 46, 5, "url(#leather)", INK, 2.8))
b.append(gem_facet(264, 314, 10, "#F59E0B"))
b.append("</g>")
write_part("weapon_sunfire", "".join(b))

# Astral halberd (existing armory_astral_lance)
b = []
b.append('<g transform="rotate(12 264 276)">')
b.append(rrect(258, 112, 12, 246, 6, "url(#silverDark)", INK, 3))
b.append(rrect(254, 268, 20, 18, 4, "url(#gold)", INK, 2.4))
# Crescent blades & crystal spear
b.append(p("M258,118 C222,110 214,78 222,62 C232,86 246,92 262,92Z", "url(#silver)", INK, 3))
b.append(p("M270,118 C306,110 314,78 306,62 C296,86 282,92 266,92Z", "url(#silver)", INK, 3))
b.append(gem_facet(264, 74, 28, "url(#cyanOrb)"))
b.append(circ(264, 74, 38, "#38BDF8", None, 0, 0.18))
b.append(ell(264, 114, 32, 10, "none", "#7DD3FC", 3, 0.8, "rotate(-18 264 114)"))
b.append("</g>")
write_part("weapon_halberd", "".join(b))

# Blue orb wizard staff (Orin default)
b = []
b.append('<g transform="rotate(-5 264 276)">')
b.append(p("M258,360 C262,296 256,224 254,124 L266,124 C268,224 272,296 268,360Z", "url(#wood)", INK, 3.2))
b.append(p("M261,350 C264,280 258,210 258,132", "none", "#D97706", 2.5, 0.8))
# Glow halo behind orb
b.append(circ(260, 92, 44, "#22D3EE", None, 0, 0.2))
# Gold claws
b.append(p("M238,126 C222,108 224,84 236,72 L242,80 C234,92 234,106 246,118Z", "url(#gold)", INK, 2.8))
b.append(p("M282,126 C298,108 296,84 284,72 L278,80 C286,92 286,106 274,118Z", "url(#gold)", INK, 2.8))
b.append(circ(260, 92, 25, "url(#cyanOrb)", "#E0F2FE", 2.5))
b.append(ell(251, 82, 8, 5, "#FFFFFF", None, 0, 0.85, "rotate(-30 251 82)"))
b.append(ell(260, 118, 28, 8, "url(#gold)", INK, 2.6))
b.append(ell(260, 92, 36, 11, "none", "#67E8F9", 2.5, 0.85, "rotate(-24 260 92)"))
b.append(sparkle(216, 66, 9))
b.append(sparkle(304, 72, 7, "#67E8F9"))
b.append("</g>")
write_part("weapon_blue_staff", "".join(b))

# Golden radiant staff (Lyra default)
b = []
b.append('<g transform="rotate(-4 264 276)">')
b.append(rrect(258, 108, 12, 252, 6, "#F8FAFC", "#B45309", 3))
for yy in range(140, 350, 32):
    b.append(rrect(255, yy, 18, 7, 3, "url(#gold)", INK, 1.8))
# Lotus sun cradle
b.append(p("M236,112 C216,96 220,72 232,62 C232,82 240,94 250,100 L258,58 L264,42 L270,58 L278,100 C288,94 296,82 296,62 C308,72 312,96 292,112Z", "url(#gold)", INK, 3))
b.append(gem_facet(264, 92, 22, "url(#amberOrb)"))
b.append(circ(264, 92, 34, "#FDE047", None, 0, 0.18))
b.append(sparkle(222, 52, 8))
b.append(sparkle(308, 58, 8))
b.append("</g>")
write_part("weapon_gold_staff", "".join(b))

# Elven longbow + nocked arrow
b = []
b.append('<g transform="rotate(-6 264 276)">')
# String
b.append(p("M254,142 L254,376", "none", "#F8FAFC", 2.4))
# Limbs
b.append(p("M248,138 C312,158 326,222 270,276 L258,270 C308,222 298,166 244,146Z", "url(#wood)", INK, 3.2))
b.append(p("M270,276 C326,330 312,394 248,380 L244,372 C298,386 308,330 258,282Z", "url(#wood)", INK, 3.2))
# Gold leaf ornaments on limbs
b.append(p("M276,172 Q298,190 298,214", "none", "#FCD34D", 4))
b.append(p("M276,340 Q298,322 298,298", "none", "#FCD34D", 4))
b.append(rrect(256, 256, 18, 40, 6, "url(#leather)", INK, 2.6))
# Nocked glowing arrow
b.append(p("M230,276 L324,268", "none", "#D97706", 3.5))
b.append(p("M334,267 L316,258 L318,276Z", "url(#iceBlade)", "#065F46", 2))
b.append(p("M232,276 L246,267 L250,274 L248,283Z", "#F8FAFC", INK, 1.8))
b.append("</g>")
write_part("weapon_elven_bow", "".join(b))

# Twin daggers (both hands L=96,276 and R=264,276)
def dagger_svg(hx, hy, angle):
    s = [f'<g transform="rotate({angle} {hx} {hy})">']
    s.append(p(f"M{hx-8},{hy-8} L{hx-10},{hy-56} Q{hx},{hy-82} {hx+14},{hy-92} C{hx+8},{hy-64} {hx+8},{hy-28} {hx+8},{hy-8}Z", "url(#silver)", INK, 3))
    s.append(p(f"M{hx-4},{hy-12} L{hx+4},{hy-70}", "none", "#38BDF8", 2.2))
    s.append(p(f"M{hx-16},{hy-6} Q{hx},{hy-12} {hx+16},{hy-6} L{hx+14},{hy+2} L{hx-14},{hy+2}Z", "url(#gold)", INK, 2.4))
    s.append(rrect(hx - 5, hy, 10, 26, 4, "#1E293B", INK, 2.4))
    s.append(circ(hx, hy + 29, 6, "#10B981", INK, 2))
    s.append("</g>")
    return "".join(s)

write_part("weapon_twin_daggers", dagger_svg(264, 276, 38) + dagger_svg(96, 276, -38))

# Crimson greatsword (Malakor default)
b = []
b.append('<g transform="rotate(28 264 276)">')
b.append(p("M240,248 L230,116 L244,104 L238,88 L264,52 L290,88 L284,104 L298,116 L288,248Z", "#EF4444", None, 0, 0.25))
b.append(p("M244,246 L236,116 L264,58 L292,116 L284,246Z", "url(#crimsonBlade)", INK, 3.8))
b.append(p("M264,78 L272,124 L266,238 L260,124Z", "#FB7185", None, 0, 0.85))
# Rune slashes
for yy in (136, 158, 180, 202):
    b.append(p(f"M254,{yy} L274,{yy+8}", "none", "#FF2D55", 3.2))
# Obsidian guard
b.append(p("M220,254 L244,236 L264,242 L284,236 L308,254 L296,268 L276,258 L264,266 L252,258 L232,268Z", "url(#obsidian)", "#DC2626", 2.8))
b.append(gem_facet(264, 252, 10, "#FF1E42"))
b.append(rrect(256, 264, 16, 54, 5, "#18181B", "#991B1B", 3))
b.append(gem_facet(264, 326, 12, "#EF4444"))
b.append("</g>")
write_part("weapon_crimson_greatsword", "".join(b))

# Frost battle axe
b = []
b.append('<g transform="rotate(14 264 276)">')
b.append(rrect(257, 168, 14, 194, 7, "url(#wood)", INK, 3))
b.append(rrect(254, 276, 20, 14, 4, "url(#leatherDark)", INK, 2.2))
# Double crescent blades
b.append(p("M258,178 C222,168 202,190 198,222 C216,216 232,224 256,238Z", "url(#iceBlade)", INK, 3.4))
b.append(p("M270,178 C306,168 326,190 330,222 C312,216 296,224 272,238Z", "url(#iceBlade)", INK, 3.4))
b.append(p("M204,216 Q226,210 252,228", "none", "#FFFFFF", 3, 0.85))
b.append(p("M324,216 Q302,210 276,228", "none", "#FFFFFF", 3, 0.85))
b.append(rrect(250, 170, 28, 68, 8, "url(#steelDark)", INK, 3))
b.append(gem_facet(264, 202, 11, "url(#cyanOrb)"))
b.append("</g>")
write_part("weapon_frost_axe", "".join(b))

# Dwarven warhammer
b = []
b.append('<g transform="rotate(14 264 276)">')
b.append(rrect(256, 186, 16, 178, 7, "url(#wood)", INK, 3))
for yy in (280, 292, 304):
    b.append(p(f"M257,{yy} L271,{yy+6}", "none", "#1C1917", 3))
# Hammer block
b.append(rrect(208, 168, 112, 62, 12, "url(#silverDark)", INK, 3.8))
b.append(rrect(208, 176, 22, 46, 8, "url(#gold)", INK, 2.6))
b.append(rrect(298, 176, 22, 46, 8, "url(#gold)", INK, 2.6))
b.append(rrect(244, 164, 40, 70, 10, "url(#steelDark)", INK, 3))
b.append(polygon(star_pts(264, 198, 20, 8, 6), "url(#gold)", INK, 2))
b.append(p("M214,178 L298,178", "none", "#F8FAFC", 3, 0.6))
b.append("</g>")
write_part("weapon_war_hammer", "".join(b))


# ---------------------------------------------------------------------------
# Offhand items (left side near 96,276)
# ---------------------------------------------------------------------------
# Citadel blue kite shield
b = []
b.append(p("M34,222 Q82,202 130,222 L124,294 Q82,338 40,294Z", "url(#silver)", INK, 3.8))
b.append(p("M44,230 Q82,214 120,230 L114,288 Q82,324 50,288Z", "url(#blueCloth)", INK, 2.6))
# Gold Nordic cross + star emblem
b.append(p("M76,224 L90,224 L90,258 L112,258 L112,270 L90,270 L90,306 L76,294 L76,270 L52,270 L52,258 L76,258Z", "url(#gold)", INK, 2.4))
for rx, ry in ((44, 234), (120, 234), (54, 290), (110, 290)):
    b.append(circ(rx, ry, 3, "#F8FAFC", INK, 1.2))
write_part("offhand_citadel_shield", "".join(b))

# Aegis of Dawn golden shield
b = []
b.append(p("M28,228 Q82,200 136,228 L128,298 Q82,344 36,298Z", "url(#gold)", INK, 4))
b.append(p("M40,236 Q82,214 124,236 L118,292 Q82,328 46,292Z", "url(#whiteCloth)", INK, 2.6))
# Sunburst rays
for a in range(0, 360, 30):
    import math
    r = math.radians(a)
    x1, y1 = 82 + 24 * math.cos(r), 270 + 24 * math.sin(r)
    x2, y2 = 82 + 36 * math.cos(r), 270 + 36 * math.sin(r)
    b.append(p(f"M{x1:.1f},{y1:.1f} L{x2:.1f},{y2:.1f}", "none", "#F59E0B", 4))
b.append(circ(82, 270, 24, "url(#gold)", INK, 2.6))
b.append(gem_facet(82, 270, 14, "url(#cyanOrb)"))
write_part("offhand_aegis_shield", "".join(b))

# Wooden round buckler
b = []
b.append(circ(82, 268, 50, "url(#silverDark)", INK, 3.8))
b.append(circ(82, 268, 41, "#B45309", "#78350F", 2.5))
for dx in (-22, -8, 8, 22):
    b.append(p(f"M{82+dx},{233} L{82+dx},{303}", "none", "#78350F", 2, 0.55))
b.append(circ(82, 268, 15, "url(#silver)", INK, 3))
b.append(circ(77, 263, 4, "#FFFFFF", None, 0, 0.75))
for dx, dy in ((-30, 0), (30, 0), (0, -30), (0, 30)):
    b.append(circ(82 + dx, 268 + dy, 3, "#CBD5E1", INK, 1.2))
write_part("offhand_wooden_buckler", "".join(b))

# Arcane floating grimoire
b = []
b.append('<g transform="rotate(-14 84 254)">')
b.append(rrect(48, 214, 72, 88, 8, "#E7E5E4", INK, 3))
b.append(rrect(44, 210, 72, 88, 8, "url(#purpleCloth)", INK, 3.4))
b.append(rrect(52, 218, 56, 72, 5, "none", "#FBBF24", 2.6))
# Cover magic seal
b.append(circ(80, 254, 22, "none", "#67E8F9", 2.8))
b.append(polygon(star_pts(80, 254, 19, 8, 5), "url(#gold)", INK, 2))
b.append(rrect(110, 238, 10, 32, 3, "url(#gold)", INK, 2))
# Ribbon bookmark
b.append(p("M74,298 L70,320 L80,314 L88,322 L88,298Z", "#38BDF8", INK, 2))
b.append("</g>")
b.append(sparkle(40, 210, 10, "#C084FC"))
b.append(sparkle(126, 196, 8, "#67E8F9"))
b.append(sparkle(126, 292, 7, "#FDE047"))
write_part("offhand_arcane_tome", "".join(b))

# Levitating mana orb
b = []
b.append(circ(84, 234, 44, "#38BDF8", None, 0, 0.2))
b.append(ell(84, 234, 48, 15, "none", "#FDE68A", 4, 0.95, "rotate(-24 84 234)"))
b.append(circ(84, 234, 28, "url(#violetOrb)", "#E9D5FF", 2.8))
b.append(ell(74, 222, 9, 6, "#FFFFFF", None, 0, 0.85, "rotate(-30 74 222)"))
b.append(p("M70,242 Q84,226 98,240", "none", "#67E8F9", 3))
b.append(circ(96, 276, 16, "#38BDF8", None, 0, 0.2))
b.append(sparkle(46, 214, 8, "#67E8F9"))
b.append(sparkle(124, 204, 9, "#FDE047"))
write_part("offhand_mana_orb", "".join(b))

# Warm arcane lantern (hanging from left hand)
b = []
b.append(circ(84, 312, 46, "#FBBF24", None, 0, 0.18))
# Handle from hand (96,276)
b.append(p("M96,276 C96,262 72,262 72,278 L72,290 L100,290 L100,278 C100,272 98,272 96,276", "none", "#92400E", 4))
b.append(p("M64,292 L108,292 L100,276 L72,276Z", "url(#gold)", INK, 2.8))
b.append(rrect(68, 292, 36, 48, 10, "url(#amberOrb)", INK, 3))
# Flame core
b.append(p("M86,304 C96,314 94,328 86,332 C78,328 76,314 86,304Z", "#FFFBEB", "#F59E0B", 1.8))
# Cage bars
b.append(p("M78,294 L78,338 M94,294 L94,338", "none", "#78350F", 2.6))
b.append(p("M62,340 L110,340 L104,354 L68,354Z", "url(#gold)", INK, 2.8))
write_part("offhand_lantern", "".join(b))


# ---------------------------------------------------------------------------
# Standalone UI / armory icons (128x128 viewBox)
# ---------------------------------------------------------------------------
# Sword icon (diagonal)
b = ['<g transform="rotate(42 64 64)">']
b.append(p("M52,64 L48,26 L64,8 L80,26 L76,64Z", "url(#silver)", INK, 4))
b.append(p("M40,64 Q64,54 88,64 L84,74 L44,74Z", "url(#gold)", INK, 3.5))
b.append(rrect(57, 74, 14, 30, 5, "url(#blueCloth)", INK, 3))
b.append(circ(64, 108, 9, "url(#gold)", INK, 3))
b.append("</g>")
write_icon("icon_sword", "".join(b))

# Shield icon
b = [p("M24,24 Q64,10 104,24 L98,80 Q64,114 30,80Z", "url(#silver)", INK, 5),
     p("M32,30 Q64,18 96,30 L91,76 Q64,102 37,76Z", "url(#blueCloth)", INK, 3),
     p("M58,28 L70,28 L70,54 L88,54 L88,64 L70,64 L70,94 L58,88 L58,64 L40,64 L40,54 L58,54Z", "url(#gold)", INK, 3)]
write_icon("icon_shield", "".join(b))

# Helmet icon
b = [p("M22,92 C14,52 26,20 64,18 C102,20 114,52 106,92 L88,106 L84,76 L44,76 L40,106Z", "url(#silver)", INK, 5, extra='fill-rule="evenodd"'),
     p("M22,92 C14,52 26,20 64,18 C102,20 114,52 106,92 L92,100 C96,62 88,38 64,36 C40,38 32,62 36,100Z", "url(#silver)", INK, 4),
     p("M60,20 L60,74", "none", "#94A3B8", 4),
     p("M28,48 Q64,34 100,48", "none", "url(#gold)", 6),
     p("M60,22 C74,4 100,8 110,20 C94,22 80,24 64,28Z", "url(#redCloth)", INK, 4)]
write_icon("icon_helmet", "".join(b))

# Armor chest icon
b = [p("M30,24 L48,16 Q64,30 80,16 L98,24 L114,44 L98,58 L94,108 Q64,116 34,108 L30,58 L14,44Z", "url(#silver)", INK, 5),
     p("M52,22 L76,22 L80,106 L48,106Z", "url(#blueCloth)", INK, 3),
     p("M60,42 L68,42 L68,54 L78,54 L78,62 L68,62 L68,76 L60,76 L60,62 L50,62 L50,54 L60,54Z", "url(#gold)", INK, 2.5),
     rrect(32, 92, 64, 12, 4, "url(#gold)", INK, 3)]
write_icon("icon_armor", "".join(b))

# Cape icon
b = [p("M36,24 Q64,36 92,24 C108,54 114,88 116,112 L88,104 L64,116 L40,104 L12,112 C14,88 20,54 36,24Z", "url(#redCloth)", INK, 5),
     p("M38,26 Q64,40 90,26", "none", "url(#gold)", 8),
     p("M48,42 C40,68 38,90 40,102", "none", "#7F1D1D", 4, 0.6)]
write_icon("icon_cape", "".join(b))

# Crown icon
b = [p("M16,92 L10,38 L40,62 L64,22 L88,62 L118,38 L112,92Z", "url(#gold)", INK, 5),
     rrect(16, 90, 96, 20, 7, "url(#goldSoft)", INK, 4),
     gem_facet(64, 76, 13, "url(#cyanOrb)"),
     gem_facet(36, 82, 8, "#EF4444"),
     gem_facet(92, 82, 8, "#EF4444")]
write_icon("icon_crown", "".join(b))

# Coins icon
b = [ell(52, 86, 34, 16, "url(#gold)", INK, 4),
     ell(52, 78, 34, 16, "url(#goldSoft)", INK, 4),
     ell(76, 58, 34, 18, "url(#gold)", INK, 4),
     ell(76, 50, 34, 18, "url(#goldSoft)", INK, 4),
     polygon(star_pts(76, 50, 13, 6, 5), "#B45309", None, 0)]
write_icon("icon_coin", "".join(b))

# Heart icon
b = [p("M64,110 C20,78 10,50 24,30 C36,14 56,20 64,34 C72,20 92,14 104,30 C118,50 108,78 64,110Z", "url(#redCloth)", INK, 5),
     ell(40, 42, 11, 7, "#FFFFFF", None, 0, 0.5, "rotate(-30 40 42)")]
write_icon("icon_heart", "".join(b))

# Gem icon
b = [polygon("64,12 108,42 64,116 20,42", "url(#cyanOrb)", INK, 5),
     polygon("64,12 108,42 64,54", "#FFFFFF", None, 0),
     polygon("64,12 64,116 20,42", "#E0F2FE", None, 0)]
write_icon("icon_gem", "".join(b))

# Potion icon
b = [rrect(48, 14, 32, 16, 4, "#B45309", INK, 4),
     p("M50,30 L78,30 L80,48 C104,60 110,88 94,106 C78,118 50,118 34,106 C18,88 24,60 48,48Z", "#E0F2FE", INK, 5),
     p("M30,78 C48,70 80,86 100,76 C100,96 92,108 64,108 C36,108 28,96 30,78Z", "url(#redCloth)", None, 0),
     ell(42, 76, 6, 12, "#FFFFFF", None, 0, 0.7)]
write_icon("icon_potion", "".join(b))

# Chest icon
b = [rrect(16, 52, 96, 54, 10, "url(#wood)", INK, 5),
     p("M16,56 C16,26 112,26 112,56 L112,62 L16,62Z", "url(#leather)", INK, 5),
     rrect(20, 54, 12, 50, 2, "url(#gold)", INK, 3),
     rrect(96, 54, 12, 50, 2, "url(#gold)", INK, 3),
     rrect(54, 54, 20, 26, 5, "url(#gold)", INK, 3.5),
     circ(64, 67, 4, INK, None, 0)]
write_icon("icon_chest", "".join(b))

# Scroll icon
b = [p("M34,28 L98,28 L98,98 L34,98Z", "#FEF3C7", INK, 4),
     p("M24,20 C40,18 40,42 26,40 L40,40 L40,22Z", "#FDE68A", INK, 4),
     rrect(26, 18, 20, 22, 8, "#FDE68A", INK, 4),
     rrect(82, 88, 20, 22, 8, "#FDE68A", INK, 4),
     p("M46,46 L86,46 M46,60 L86,60 M46,74 L72,74", "none", "#B45309", 3.5)]
write_icon("icon_scroll", "".join(b))

# Star & bolt icons
write_icon("icon_star", polygon(star_pts(64, 68, 54, 24, 5), "url(#gold)", INK, 5))
write_icon("icon_bolt", polygon("72,8 26,72 58,72 50,120 102,50 68,50", "url(#goldSoft)", INK, 5))

print(f"Generated hero SVG assets in {OUT}")
