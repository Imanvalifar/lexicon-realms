"""Generates torn starter hero outfits and four enemy suit progression tiers."""
from pathlib import Path

from build_hero_assets import (
    DEFS, INK, OUT, _lin, arm_pair, boots_and_legs, brows, circ, doc, ell, face_base,
    gem_facet, p, polygon, rrect, star_pts, write_part,
)

ENEMY_OUT = Path(__file__).resolve().parents[1] / "assets" / "images" / "enemies"
ENEMY_OUT.mkdir(parents=True, exist_ok=True)


def write_enemy(name, body):
    (ENEMY_OUT / f"{name}.svg").write_text(doc(body), encoding="utf-8")


EXTRA_RAG_DEFS = "<defs>" + "".join([
    _lin("ragBlue", [("0%", "#8FA3B5", "1"), ("50%", "#64748B", "1"), ("100%", "#475569", "1")]),
    _lin("ragCream", [("0%", "#DDD0B8", "1"), ("50%", "#B8A88E", "1"), ("100%", "#8C7B64", "1")]),
    _lin("ragBrown", [("0%", "#8B735B", "1"), ("50%", "#64503E", "1"), ("100%", "#3E2F23", "1")]),
    _lin("oldIron", [("0%", "#CBD5E1", "1"), ("45%", "#78716C", "1"), ("100%", "#44403C", "1")]),
]) + "</defs>"

# Sandals with bare worn feet (clearly poor starter footwear)
def ragged_legs(pants_fill):
    out = []
    out.append(rrect(165, 172, 30, 34, 10, "#E4A986", INK, 3))
    # Torn trousers rolled unevenly above ankles
    out.append(p("M134,292 L172,292 L170,350 L152,356 L132,348Z", pants_fill, INK, 3.2))
    out.append(p("M188,292 L226,292 L228,348 L208,356 L190,350Z", pants_fill, INK, 3.2))
    # Bare lower shins and feet in sandals
    out.append(rrect(138, 350, 30, 40, 10, "#E8B08E", INK, 2.8))
    out.append(rrect(192, 350, 30, 40, 10, "#E8B08E", INK, 2.8))
    out.append(p("M132,386 Q154,378 174,388 L174,400 Q148,404 130,400Z", "#E8B08E", INK, 2.8))
    out.append(p("M186,388 Q206,378 228,386 L230,400 Q212,404 186,400Z", "#E8B08E", INK, 2.8))
    # Leather sandal soles & straps
    out.append(p("M126,398 Q150,404 176,398 L176,405 Q148,410 124,404Z", "#3B2518", INK, 2.4))
    out.append(p("M184,398 Q210,404 234,398 L236,404 Q212,410 184,405Z", "#3B2518", INK, 2.4))
    out.append(p("M136,384 L168,390 M140,392 L164,384", "none", "#5C3A21", 4))
    out.append(p("M192,390 L224,384 M196,384 L220,392", "none", "#5C3A21", 4))
    return "".join(out)


# Ragged knight starter clothes (Aldric before purchases)
b = [EXTRA_RAG_DEFS, ragged_legs("url(#ragBrown)")]
b.append(p("M124,212 Q180,198 236,212 L232,274 L240,304 L218,298 L204,310 L184,300 L162,312 L142,300 L118,306 L128,274Z", "url(#ragBlue)", INK, 3.4))
# Torn elbow cut & bare skin patch on side
b.append(p("M124,252 L136,246 L132,264Z", "#E8B08E", INK, 2))
# Sewn square patch + stitch marks
b.append(rrect(192, 236, 26, 24, 3, "#8D6E53", "#4E3B2C", 2))
b.append(p("M194,232 L218,232 M194,264 L218,264", "none", "#E7E5E4", 1.6, 0.8))
# Frayed collar and frayed hem threads
b.append(p("M158,210 Q180,224 202,210", "none", "#334155", 4))
b.append(p("M132,306 L130,316 M146,302 L145,312 M166,308 L166,316 M198,304 L200,314 M224,300 L226,310", "none", "#475569", 2.4))
# Dirt smudges
b.append(ell(150, 252, 11, 6, "#475569", None, 0, 0.35))
b.append(ell(208, 278, 9, 5, "#475569", None, 0, 0.3))
# Twisted rope belt
b.append(p("M124,282 Q180,294 236,282", "none", "#C8AD7F", 7))
b.append(p("M124,282 Q180,294 236,282", "none", "#6B5135", 1.5))
b.append(p("M176,290 L168,318 M182,290 L192,316", "none", "#C8AD7F", 4))
# Plain rolled sleeves, cloth wrap on forearm, bare hands
b += arm_pair("url(#ragBlue)", "#B8A88E", "url(#skin)", None)
write_part("outfit_rags_knight", "".join(b))

# Ragged dress-tunic starter clothes (Lyra before purchases)
b = [EXTRA_RAG_DEFS, ragged_legs("url(#ragBrown)")]
b.append(p("M122,212 Q180,198 238,212 L234,280 L248,346 L220,340 L198,352 L178,342 L152,350 L132,340 L112,346 L126,280Z", "url(#ragCream)", INK, 3.4))
# Faded dusty-rose worn bodice panel
b.append(p("M148,210 L212,210 L216,280 L144,280Z", "#A98588", INK, 2.4, 0.85))
b.append(p("M126,274 L136,266 L134,286Z", "#E8B08E", INK, 2))
# Patches and frayed hem threads
b.append(rrect(136, 296, 24, 22, 3, "#8B7A64", "#4E3B2C", 2))
b.append(rrect(194, 308, 22, 20, 3, "#7B8794", "#4E3B2C", 2))
b.append(p("M122,344 L120,354 M140,340 L138,350 M164,346 L162,354 M204,346 L206,354 M232,342 L234,352", "none", "#8C7B64", 2.2))
b.append(ell(212, 236, 10, 5, "#6B7280", None, 0, 0.3))
# Rope belt
b.append(p("M124,282 Q180,294 236,282", "none", "#C8AD7F", 7))
b.append(p("M124,282 Q180,294 236,282", "none", "#6B5135", 1.5))
b.append(p("M180,290 L174,316", "none", "#C8AD7F", 4))
b += arm_pair("url(#ragCream)", "#C8B89E", "url(#skin)", None)
write_part("outfit_rags_paladin", "".join(b))

# Rusty chipped starter sword (grip 264,276)
b = ['<g transform="rotate(20 264 276)">']
b.append(p("M254,248 L252,116 L260,104 L258,92 L264,78 L276,96 L273,132 L276,152 L274,248Z", "url(#oldIron)", "#292524", 3.2))
b.append(p("M264,90 L264,244", "none", "#57534E", 2.5))
# Rust spots on blade
b.append(ell(258, 150, 4, 9, "#9A3412", None, 0, 0.7))
b.append(ell(269, 198, 4, 11, "#7C2D12", None, 0, 0.65))
b.append(ell(258, 222, 3.5, 6, "#9A3412", None, 0, 0.6))
# Bent worn guard & frayed handle
b.append(p("M236,252 L256,244 L272,246 L292,256 L288,264 L270,258 L252,258 L240,262Z", "#78716C", INK, 2.8))
b.append(rrect(257, 258, 14, 44, 5, "#5C4033", INK, 2.8))
for yy in (266, 276, 286):
    b.append(p(f"M257,{yy} L271,{yy+3}", "none", "#A8A29E", 2))
b.append(circ(264, 308, 8, "#57534E", INK, 2.6))
b.append("</g>")
write_part("weapon_rusty_sword", "".join(b))

# Gnarled wooden starter staff with twine and small dull stone (grip 264,276)
b = ['<g transform="rotate(-6 264 276)">']
b.append(p("M258,358 C266,310 252,252 260,196 C266,164 248,136 254,112 L266,112 C262,138 276,164 268,198 C262,252 274,310 268,358Z", "url(#wood)", INK, 3.2))
b.append(p("M261,350 C266,300 258,250 264,140", "none", "#D97706", 2, 0.55))
# Twig fork and twine cradle
b.append(p("M258,122 C240,112 232,96 236,84", "none", "#78350F", 8))
b.append(p("M258,122 C240,112 232,96 236,84", "none", INK, 2.4))
b.append(ell(258, 94, 13, 15, "#94A3B8", INK, 2.8))
b.append(p("M244,104 Q258,114 272,102 M244,110 Q258,120 272,108 M238,122 L264,128 M239,130 L265,136", "none", "#C8AD7F", 3.2))
b.append("</g>")
write_part("weapon_worn_staff", "".join(b))


# ---------------------------------------------------------------------------
# Enemy progression tiers (all share hand positions L=96,276 and R=264,276)
# ---------------------------------------------------------------------------
def baked_eyes(iris="#6D4C41", fierce=True):
    out = []
    for cx, m in ((157, 1), (203, -1)):
        out.append(ell(cx, 131, 12, 13, "#FFFFFF", INK, 2.6))
        out.append(circ(cx + m, 131, 8, iris, None, 0))
        out.append(circ(cx + m, 131, 4.2, "#1C1317", None, 0))
        out.append(circ(cx - 3, 126, 3, "#FFFFFF", None, 0))
        lash = f"M{cx-14*m},122 L{cx+13*m},126" if fierce else f"M{cx-13*m},124 Q{cx},115 {cx+13*m},123"
        out.append(p(lash, "none", "#23141F", 4.2))
    return "".join(out)


# Tier 1: Weak bandit in plain normal clothes (nervous/scruffy face, headband)
b = []
b.append(p("M114,140 C104,96 124,60 180,58 C236,60 254,96 246,140 L226,150 L134,150Z", "url(#hairBrown)", INK, 3))
b.append(face_base(smile=False))
b.append(p("M118,126 C112,92 130,66 180,64 C230,66 248,92 242,126 L226,108 L212,120 L198,102 L180,118 L164,102 L146,118Z", "url(#hairBrown)", INK, 3))
b.append(baked_eyes("#6D4C41"))
b.append(brows("#3E2418", fierce=True))
# Crooked nervous frown & dirt smudge + scar on cheek
b.append(p("M168,165 Q180,156 192,164", "none", "#5B2B2B", 3))
b.append(p("M210,142 L220,152", "none", "#A8554A", 2.6))
b.append(ell(140, 146, 12, 7, "#6B5B4C", None, 0, 0.28))
# Dirty red-brown bandana strip across forehead
b.append(p("M120,100 Q180,86 240,100 L238,112 Q180,100 122,112Z", "#9A3412", INK, 2.8))
write_enemy("enemy_head_t1", "".join(b))

b = [EXTRA_RAG_DEFS, boots_and_legs("url(#ragBrown)", "#57534E", "#78716C")]
b.append(p("M124,210 Q180,198 236,210 L230,286 L240,310 L216,306 L198,314 L178,306 L154,314 L120,310 L130,286Z", "url(#ragCream)", INK, 3.4))
b.append(p("M150,228 L166,230 L164,246 L148,244Z", "#7B6B58", "#4E3B2C", 2))
b.append(p("M124,282 Q180,294 236,282", "none", "#4A3324", 8))
b += arm_pair("url(#ragCream)", "#6B5344", "url(#skin)", None)
write_enemy("enemy_body_t1", "".join(b))

# Wooden club with iron studs
b = ['<g transform="rotate(26 264 276)">']
b.append(p("M256,336 L254,210 C244,178 246,140 260,122 C278,124 288,156 280,194 L272,336Z", "url(#wood)", INK, 3.6))
for sx, sy in ((252, 158), (274, 166), (260, 184)):
    b.append(circ(sx, sy, 4.5, "url(#silverDark)", INK, 2))
b.append("</g>")
write_enemy("enemy_weapon_club", "".join(b))

# Tier 2: Leather Raider (studded leather cap + goatee + scar)
b = []
b.append(face_base(smile=False))
b.append(baked_eyes("#7C4A21"))
b.append(brows("#3B2318", fierce=True))
# Smirk & goatee stubble
b.append(p("M170,162 Q182,166 194,158", "none", "#5B2B2B", 3))
b.append(p("M168,172 L176,186 L186,186 L194,170 Q180,176 168,172Z", "#3B2A22", INK, 2))
# Leather skullcap
b.append(p("M114,118 C108,72 136,52 180,52 C224,52 252,72 246,118 L228,104 Q180,90 132,104Z", "url(#leatherDark)", INK, 3.4))
b.append(p("M122,100 Q180,84 238,100", "none", "#A8A29E", 3))
for sx in range(134, 236, 18):
    b.append(circ(sx, 97, 2.4, "#D6D3D1", None, 0))
# Eyebrow scar
b.append(p("M140,108 L152,122", "none", "#B4534B", 2.6))
write_enemy("enemy_head_t2", "".join(b))

b = [boots_and_legs("#27272A", "#3F3F46", "url(#steelDark)", knee="#3F3F46")]
b.append(p("M122,210 Q180,196 238,210 L232,288 L238,314 L180,322 L122,314 L128,288Z", "url(#leatherDark)", INK, 3.4))
b.append(p("M142,214 L218,214 L206,280 L154,280Z", "#57534E", INK, 2.4))
for sx in (156, 180, 204):
    for sy in (226, 246, 266):
        b.append(circ(sx, sy, 2.4, "#D6D3D1", None, 0))
b.append(p("M130,212 L222,290", "none", "#3F2718", 11))
b.append(p("M130,212 L222,290", "none", INK, 2.4))
b.append(rrect(122, 282, 116, 14, 5, "#291B14", INK, 2.4))
b.append(rrect(168, 280, 24, 18, 4, "url(#silverDark)", INK, 2.4))
b += arm_pair("#4B5563", "url(#leatherDark)", "#57534E", "url(#steelDark)", "#A8A29E")
write_enemy("enemy_body_t2", "".join(b))

# Single-bearded battle axe
b = ['<g transform="rotate(16 264 276)">']
b.append(rrect(258, 150, 12, 206, 6, "url(#wood)", INK, 3))
b.append(p("M264,164 C224,160 204,186 206,220 C224,206 246,210 264,226Z", "url(#silverDark)", INK, 3.4))
b.append(p("M212,212 Q232,200 258,214", "none", "#F8FAFC", 2.5, 0.7))
b.append(rrect(256, 158, 16, 66, 5, "url(#steelDark)", INK, 3))
b.append("</g>")
write_enemy("enemy_weapon_axe", "".join(b))

# Tier 3: Iron Dark Knight helm + blackened plate suit + dark sword + dark shield
b = []
b.append(p("M182,60 C200,32 236,34 254,52 C234,54 228,68 240,80 C214,78 192,70 182,60Z", "url(#crimsonDark)", INK, 3))
b.append(p("M112,164 C104,108 120,58 180,54 C240,58 256,108 248,164 L226,182 L134,182Z", "url(#steelDark)", INK, 3.8))
b.append(p("M124,112 L180,96 L236,112 L230,152 L180,168 L130,152Z", "#18181B", INK, 3))
b.append(p("M136,122 L172,128 L170,138 L134,130Z", "#EF4444", None, 0))
b.append(p("M224,122 L188,128 L190,138 L226,130", "#EF4444", None, 0))
b.append(rrect(174, 92, 12, 72, 4, "url(#silverDark)", INK, 2.4))
b.append(p("M126,96 Q180,78 234,96", "none", "#DC2626", 3.2))
b.append(rrect(112, 124, 20, 40, 6, "#1E293B", INK, 2.8))
b.append(rrect(228, 124, 20, 40, 6, "#1E293B", INK, 2.8))
write_enemy("enemy_head_t3", "".join(b))

b = [boots_and_legs("#1E293B", "url(#steelDark)", "#475569", knee="url(#steelDark)")]
b.append(p("M122,210 Q180,196 238,210 L232,290 L242,318 L180,326 L118,318 L128,290Z", "url(#steelDark)", INK, 3.6))
b.append(p("M168,212 L192,212 L194,322 L166,322Z", "url(#crimsonDark)", INK, 2))
b.append(p("M134,220 Q154,252 180,262 Q206,252 226,220", "none", "#DC2626", 3.4))
b.append(rrect(124, 282, 112, 14, 5, "#18181B", "#94A3B8", 2))
b.append(circ(180, 289, 8, "#DC2626", INK, 2))
b += arm_pair("url(#steelDark)", "#1E293B", "url(#silverDark)", "url(#steelDark)", "#DC2626")
write_enemy("enemy_body_t3", "".join(b))

b = ['<g transform="rotate(24 264 276)">']
b.append(p("M250,248 L248,106 L264,76 L280,106 L278,248Z", "url(#obsidian)", INK, 3.4))
b.append(p("M264,86 L264,244", "none", "#EF4444", 2.8))
b.append(p("M232,250 Q248,240 264,246 Q280,240 296,250 L290,260 L264,256 L238,260Z", "url(#silverDark)", INK, 3))
b.append(rrect(257, 258, 14, 46, 5, "#18181B", INK, 2.6))
b.append(circ(264, 308, 9, "#DC2626", INK, 2.6))
b.append("</g>")
write_enemy("enemy_weapon_dark_sword", "".join(b))

b = []
b.append(p("M34,222 Q82,202 130,222 L124,294 Q82,338 40,294Z", "url(#steelDark)", INK, 3.8))
b.append(p("M44,230 Q82,214 120,230 L114,288 Q82,324 50,288Z", "#18181B", "#DC2626", 2.4))
b.append(gem_facet(82, 266, 22, "url(#crimsonBlade)"))
write_enemy("enemy_shield_t3", "".join(b))

print(f"Generated ragged hero and enemy progression assets in {OUT} and {ENEMY_OUT}")
