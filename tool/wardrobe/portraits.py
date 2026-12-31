"""Dress portraits for the eight human companions.

The saved character ID, eye artwork and gaze pivots stay on the original rig.
Draw the whole head in one layer so a fringe, beard or lens follows the face
even while blinking. Hair highlights follow each character's original palette.
"""

from ink import GLINT, GOLD, MILK, c, e, g, gradient, l, p, pair, star, tint

EDGE = "#1b132d"
SILK = "#fff5ce"


def portrait(back, hair, skin, shades, *, lip=False, ears=True, detail=""):
    defs = gradient("face", skin) + gradient("hair", shades)
    shadow = tint(skin[2], "#9d3145", 0.42)
    side = ""
    if ears:
        side = pair(
            p("M129 125 Q97 108 107 139 Q113 156 135 156Z", shadow, EDGE, 3)
            + p("M124 144 Q112 140 111 128 Q119 129 124 144Z", "#95363d", None)
        )
    face = p(
        "M117 102 Q134 58 181 60 Q232 65 243 106 L235 151 Q222 176 181 188 Q139 176 125 151Z",
        shadow,
        EDGE,
        4,
    )
    face += p(
        "M125 99 L167 76 L215 78 L234 105 L231 147 Q219 171 181 183 Q148 172 133 149Z", "face", None
    )
    face += p(
        "M128 100 L144 86 L218 79 L230 112 L206 92 L161 102 L145 96 L128 121Z M179 140 L184 150 L176 149Z",
        shadow,
        None,
    )
    face += p("M176 145 L180 140 V146Z", SILK, None)
    brow = (
        "M136 106 Q145 98 170 111 L169 116 Q150 105 136 106Z"
        if lip
        else "M135 103 Q147 100 171 112 L168 117 Q146 109 135 103Z"
    )
    face += pair(
        p(brow, tint(shades[-1], EDGE, 0.28), None)
        + p("M136 145 L148 150 L139 153Z", shadow, None, alpha=0.56)
    )
    if lip:
        face += p("M167 159 Q175 156 180 158 L185 156 L194 158 Q184 171 167 159Z", "#aa3751", None)
        face += l("M167 159 Q180 161 194 157", "#602238", 2.6) + l("M178 163 H183", "#ffae9e", 1.8)
    else:
        face += l("M167 160 Q179 162 193 158", "#69303a", 3.4) + l("M177 166 L185 165", shadow, 2)
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 360 460" stroke-linejoin="round" stroke-linecap="round">\n'
        + f"<defs>{defs}</defs>\n"
        + back
        + side
        + face
        + hair
        + detail
        + "</svg>\n"
    )


def aldric():
    back = p(
        "M117 155 Q80 106 108 68 L160 48 L230 53 L259 94 L244 154 L232 141 L227 96 H123Z",
        "#502337",
        EDGE,
        4,
    )
    wave = p(
        "M121 131 Q92 115 101 95 Q73 87 92 52 Q103 67 132 49 Q174 17 212 46 Q267 45 252 116 L238 135 L222 91 L207 79 Q179 102 116 93Z",
        "hair",
        EDGE,
        5,
    )
    wave += p(
        "M106 76 Q145 69 158 50 Q187 38 213 57 L223 92 L203 76 Q173 100 138 100 L151 87 Q126 91 106 76Z",
        "#ffe09c",
        EDGE,
        3,
    )
    wave += p("M124 78 Q168 71 169 52 L191 49 L161 72 L185 62 Q157 84 124 78Z", "#ffffdc", None)
    wave += p("M190 72 L208 63 L217 84 L204 73 L156 95Z", "#b56344", None)
    wave += l("M105 102 L115 111 M110 96 L119 104 M229 69 Q244 81 242 104", "#bc5e44", 3.7)
    plaster = p("M135 157 L147 149 L153 154 L141 163Z", MILK, "#bd603d", 1.6) + l(
        "M142 157 L147 154", "#d48a55", 2.5
    )
    return portrait(
        back, wave, ("#ffad79", "#ffd99e", "#ffad78"), ("#ad523d", "#592037", "#2f152f"), detail=plaster
    )


def lyra():
    back = p(
        "M114 83 Q83 124 100 175 L123 164 L137 184 L177 169 L225 182 L251 153 L242 94Z",
        "#591133",
        EDGE,
        4,
    )
    back += e(98, 151, 30, 31, "hair", EDGE, 4) + l(
        "M87 132 Q66 149 91 167 Q107 174 113 150", "#e73567", 4
    )
    hair = p(
        "M120 152 Q70 116 123 57 Q151 24 211 46 Q254 49 255 99 Q252 127 235 137 Q244 99 208 81 Q167 114 120 99 Q107 115 120 152Z",
        "hair",
        EDGE,
        5,
    )
    hair += p(
        "M100 109 Q119 54 169 48 L156 61 L198 51 Q139 94 100 109Z M217 58 Q240 63 247 98 L231 79 L234 100Z",
        "#f43866",
        None,
    )
    hair += l("M119 87 L150 66 M171 57 L179 54", "#ff9e92", 4.3)
    hair += p("M125 99 Q163 92 211 60 Q170 110 125 99Z M206 75 L220 68 L236 101Z", "#5a1438", None)
    earrings = pair(
        l("M114 149 L114 162", GOLD, 3)
        + star(114, 165, 11, 4, "#ffcf5e", 0.52, EDGE, 2)
        + c(112, 162, 3, GLINT, None)
    )
    return portrait(
        back,
        hair,
        ("#ce6351", "#ffba80", "#ec855e"),
        ("#ef2569", "#8c124d", "#361132"),
        lip=True,
        detail=earrings,
    )


def sylva():
    back = p(
        "M110 91 Q72 137 101 189 L130 177 L148 182 L178 162 L243 186 L262 140 L241 76Z", "hair", EDGE, 4
    )
    ears = pair(
        p("M123 128 L80 104 Q92 142 129 150Z", "#ffce8f", EDGE, 3.4)
        + p("M118 135 L93 116 Q98 134 121 141Z", "#d36b53", None)
        + c(110, 146, 7, "#ffc54e", EDGE, 2)
        + c(108, 144, 2.8, GLINT, None)
    )
    hair = ears + p(
        "M119 138 Q77 78 143 48 Q173 32 199 42 Q251 36 254 90 L238 128 Q239 104 198 75 Q160 101 136 99 L142 91 Q123 100 119 138Z",
        "hair",
        EDGE,
        5,
    )
    hair += p(
        "M107 102 Q108 63 164 46 L145 64 L193 44 Q156 77 107 102Z M200 49 Q234 50 248 79 L223 67 L227 80Z",
        "#68db87",
        None,
    )
    hair += p("M115 104 L178 68 L150 91 L199 63 L196 78 L162 96 L132 102Z", "#0e4c56", None)
    hair += p("M113 84 L137 63 L133 74 L173 51 L147 76 L145 69Z", "#fcffad", None)
    hair += g(
        p("M0 0 Q-23 -27 9 -45 L7 -27 L20 -32 Q21 -11 0 0Z", "#ffc84e", EDGE, 3)
        + l("M1 -5 L11 -33", SILK, 3),
        233,
        102,
        0.8,
        24,
    )
    return portrait(
        back,
        hair,
        ("#ffad79", "#ffd99e", "#ffad78"),
        ("#a0eb83", "#159786", "#0c4859"),
        lip=True,
        ears=False,
    )


def orin():
    back = p(
        "M101 155 C79 117 96 62 137 56 Q193 27 231 53 Q272 74 253 156 L232 161 L218 96 H132 L124 164Z",
        "hair",
        EDGE,
        4,
    )
    hair = p(
        "M119 129 Q80 100 112 68 Q127 35 184 44 Q250 29 253 83 L241 125 L227 97 L204 81 Q177 96 143 91 L152 84 L129 96Z",
        "hair",
        EDGE,
        4.8,
    )
    hair += p(
        "M115 84 Q135 38 182 55 L164 67 L199 57 Q157 88 115 84Z M209 54 Q247 54 244 94Z", GLINT, None
    )
    hair += pair(p("M130 114 Q132 95 166 106 L173 116 Q147 110 130 114Z", SILK, EDGE, 2.4))
    beard = p(
        "M126 143 Q152 174 179 157 Q208 170 234 141 L224 179 L207 175 L180 215 L151 177 L136 180Z",
        "hair",
        EDGE,
        4,
    )
    beard += p("M154 172 L177 177 L202 169 L181 204Z", "#d0e5ff", None)
    beard += pair(p("M180 155 Q154 144 130 164 Q147 180 180 163Z", GLINT, EDGE, 2.6))
    specs = pair(
        e(155, 132, 22, 20, "none", "#95481b", 3.4) + l("M135 126 L125 121 M138 123 L144 116", GOLD, 3)
    )
    return portrait(
        back,
        hair,
        ("#ffad79", "#ffd99e", "#ffad78"),
        ("#f2ffff", "#9fb8e0", "#544771"),
        detail=beard + specs + l("M176 129 Q180 125 184 129", EDGE, 3),
    )


def kael():
    back = p("M112 145 L91 101 L103 60 Q172 12 254 66 L263 106 L241 144 L227 99 H130Z", "hair", EDGE, 4)
    hair = p(
        "M116 125 Q99 90 112 67 Q103 50 123 35 Q132 41 159 36 Q218 19 231 57 L250 54 Q268 101 239 133 L220 84 L192 78 L160 107 L165 89 L127 102Z",
        "hair",
        EDGE,
        5,
    )
    hair += p(
        "M110 51 Q135 37 164 39 Q211 22 226 53 L207 73 L157 105 L175 80 L119 96 L142 72Z",
        "#aac9e9",
        EDGE,
        3.4,
    )
    hair += p(
        "M115 51 L168 44 L149 57 L209 41 L169 70 L170 59 L143 73Z M189 76 L215 59 L196 80Z", GLINT, None
    )
    hair += l("M235 76 L250 68 M235 87 L248 82", "#998fc0", 3.5)
    mask = p("M122 146 L178 154 L233 142 L223 171 L181 191 L137 174Z", "hair", EDGE, 3.5)
    mask += p(
        "M131 151 L174 158 L223 149 L182 166Z M159 173 L179 182 L206 168 L180 176Z", "#8674aa", None
    )
    mask += star(180, 169, 10, 4, "#ca9aff", 0.52, EDGE, 2)
    return portrait(
        back, hair, ("#ff996e", "#d98161", "#9e4145"), ("#5c5484", "#292344", "#140f25"), detail=mask
    )


def eira():
    back = p(
        "M116 82 Q76 134 111 177 L135 165 L145 184 L224 170 L241 187 Q282 131 245 87Z", "hair", EDGE, 4
    )
    back += e(250, 145, 26, 33, "hair", EDGE, 3.7) + l("M246 126 Q276 135 253 164", "#ebffff", 4)
    hair = p(
        "M119 129 Q89 94 115 64 Q122 35 179 38 Q240 25 259 87 Q255 108 237 133 Q234 94 196 77 Q157 107 122 108 L133 96Z",
        "hair",
        EDGE,
        4.5,
    )
    hair += p(
        "M108 92 Q121 47 155 48 L131 70 L186 43 Q152 81 108 92Z M215 52 Q240 54 249 96 L230 78 L235 94Z",
        "#ffffff",
        None,
    )
    hair += p("M124 105 Q182 85 199 53 L221 91 L197 78 Q171 103 124 105Z", "#618acc", None)
    hair += l("M161 86 L195 54 M212 57 Q230 71 240 93", "#c5ffff", 4)
    jewels = pair(
        p("M113 145 L121 157 L113 169 L105 157Z", "#5be9fc", EDGE, 2.4)
        + l("M111 157 L113 152", GLINT, 2.7)
    )
    return portrait(
        back,
        hair,
        ("#f7c5a5", "#ffe3bd", "#f79e87"),
        ("#ffffff", "#b9f0ff", "#4862ae"),
        lip=True,
        detail=jewels,
    )


def nima():
    back = p(
        "M112 150 Q76 120 104 80 L228 55 Q268 68 251 151 L233 142 L220 92 H126Z", "#31213f", EDGE, 4
    )
    hair = ""
    for x, y, r in [
        (115, 95, 19),
        (241, 96, 20),
        (226, 68, 26),
        (193, 57, 26),
        (155, 61, 27),
        (129, 74, 23),
        (157, 82, 21),
        (190, 77, 20),
    ]:
        hair += g(
            c(0, 0, 22, "hair", EDGE, 3.3)
            + p("M-18 0 Q-12 -19 9 -13 L-5 -9 L4 -7 Q-9 -10 -18 0Z", "#ab8197", None)
            + l("M11 -2 Q12 13 -2 11 Q-11 8 -3 3", EDGE, 3),
            x,
            y,
            r / 22,
        )
    # Trading the work goggles for slim rectangular frames keeps his amber irises visible.
    specs = pair(
        p("M132 120 Q148 113 177 121 L174 144 Q160 155 138 146Z", "none", EDGE, 3)
        + l("M133 123 L121 117 M135 121 H152", GOLD, 2.8)
    )
    return portrait(
        back,
        hair,
        ("#b46441", "#f2af6c", "#c7734b"),
        ("#76608b", "#412f55", "#23182d"),
        detail=specs + l("M176 126 H184", EDGE, 3.2),
    )


def azra():
    back = p(
        "M110 148 L92 87 Q125 24 221 50 Q282 67 242 152 L236 132 L215 89 H128 L126 155Z",
        "#951f30",
        EDGE,
        4,
    )
    hair = p(
        "M120 133 Q69 75 144 44 Q169 40 187 26 L192 40 Q257 34 255 93 L240 127 L223 91 L204 77 L177 106 L181 91 L137 104 L144 91Z",
        "hair",
        EDGE,
        5,
    )
    hair += p(
        "M103 86 Q121 56 141 57 L134 68 L184 42 L169 62 L207 48 L162 84 L168 74 L135 88 L141 75Z",
        "#ffdd68",
        None,
    )
    hair += p(
        "M104 105 L159 79 L150 95 L205 60 L178 101 L176 94 L137 106 L143 95 L120 133Z M216 64 L250 90 L233 87 L240 116Z",
        "#a2183a",
        None,
    )
    hair += l("M210 47 Q233 52 246 78 M108 87 L122 76", SILK, 3)
    jewel = pair(c(113, 151, 6, GOLD, EDGE, 2) + c(113, 151, 3, "#146c66", None))
    return portrait(
        back,
        hair,
        ("#8b4242", "#d88351", "#a84839"),
        ("#ffdd54", "#ff7028", "#9a1741"),
        lip=True,
        detail=jewel,
    )


HEADS = (aldric, lyra, sylva, orin, kael, eira, nima, azra)
