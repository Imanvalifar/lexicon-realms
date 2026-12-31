"""Smart clothes for the plush rigs. Keep paws visible below the cuffs
and collars broad enough to read around the elephant's trunk and lion's mane.
"""

from ink import GLINT, GOLD, INK, LINE, MILK, bow, box, c, e, face, g, l, leaf, p, pair, star, stone
from tailoring import Look, kid_coat, kid_collar

CREAM = "#fff8e4"
CHALK = "#c3efde"
BERRY = "#ed4b54"
MIDNIGHT = "#252847"


def prefect():
    jacket = pair(
        p("M101 287 L180 279 V339 L171 363 Q131 367 92 347Z", "shadow", LINE, 4)
        + l("M98 340 Q127 355 165 354", CHALK, 4)
    )
    jacket += kid_coat("M100 314 Q128 338 159 332 L180 309 L199 332 Q233 337 260 314", sleeve="velvet")
    jacket += p("M133 212 H227 L180 280Z", "porcelain", LINE, 3)
    jacket += p("M166 227 H194 L187 238 L195 263 L180 278 L165 263 L173 238Z", "trim", LINE, 2.6)
    jacket += l("M172 247 L187 239 M171 260 L191 249", GOLD, 4)
    jacket += pair(
        p("M128 212 L111 233 L131 236 L121 246 L180 286 L146 212Z", "lining", LINE, 3)
        + l("M116 232 L136 234 L126 246 L174 280 M78 245 L108 259", GOLD, 3.5)
        + box(113, 289, 37, 13, 4, "lining", INK, 2.3)
        + l("M118 292 H145", CHALK, 3)
    )
    jacket += c(180, 288, 6, "gold", LINE, 2) + c(180, 307, 6, "gold", LINE, 2)
    jacket += p("M213 258 L242 255 Q247 278 229 284 Q211 280 213 258Z", "trim", INK, 2.8) + star(
        227, 268, 11, 5, "gold", 0.48, None
    )
    cap = p("M97 75 Q111 22 180 26 Q255 23 264 76Z", "velvet", LINE, 4)
    cap += l("M179 29 Q141 42 146 68 M182 29 Q217 42 214 68", CHALK, 3) + e(
        180, 26, 13, 7, "gold", LINE, 2
    )
    cap += p("M96 68 Q178 51 264 68 L263 86 H96Z", "lining", INK, 4)
    cap += p("M97 84 Q175 65 263 84 Q235 110 179 96 Q119 108 97 84Z", "velvet", LINE, 3)
    cap += l("M111 85 Q180 72 249 85", GOLD, 3) + star(180, 64, 19, 5, "gold", 0.51, LINE, 2.6)
    pencil = box(-16, -55, 32, 113, 5, "gold", LINE, 4) + box(-15, 37, 30, 25, 7, BERRY, LINE, 3)
    pencil += l("M-8 -50 V30", "#fff7af", 6) + box(-17, 27, 34, 15, 3, "silver", LINE, 3)
    pencil += p("M-16 -55 L-2 -87 L3 -87 L16 -55 L8 -50 L0 -55 L-9 -49Z", "porcelain", LINE, 3.6)
    pencil += p("M-8 -73 L0 -89 L9 -73Z", MIDNIGHT, INK, 2) + face(0, -19, 0.61)
    bag = l("M46 272 V250 Q75 228 104 251 V274", INK, 12) + l(
        "M46 272 V250 Q75 228 104 251 V274", "#b3694b", 6
    )
    bag += box(21, 263, 107, 79, 15, "leather", LINE, 4)
    bag += p("M21 272 Q21 257 41 257 H111 Q129 257 129 274 L125 307 Q79 323 25 307Z", "trim", LINE, 3.5)
    bag += l("M28 297 Q71 314 121 297", GOLD, 3)
    bag += p("M75 286 C41 274 49 324 70 322 L76 320 C100 331 107 273 75 286Z", "gold", LINE, 3)
    bag += leaf(75, 286, 0.63, 56, "velvet") + e(65, 295, 3, 5, GLINT, None)
    pack = pair(
        p("M180 208 Q51 159 34 242 L37 311 Q63 352 141 323Z", "leather", LINE, 4)
        + box(28, 228, 62, 94, 13, "trim", LINE, 3.6)
        + box(36, 238, 33, 75, 8, "gold", LINE, 3)
        + l("M40 253 L59 253 M40 300 H59", MILK, 4)
    )
    pack += p("M39 254 L32 183 L76 176 L83 223Z", "velvet", LINE, 4) + l(
        "M39 191 L72 186 M45 201 L68 198", CREAM, 4
    )
    return Look(g(pencil, 284, 279, angle=18), jacket, cap, bag, pack, {"hat": ("glint", 176, 58, 7)})


def grad():
    gown = kid_coat("M100 318 Q180 355 260 318", sleeve="velvet")
    gown += pair(
        p("M121 218 Q93 223 57 256 L110 290 L128 255Z", "velvet", LINE, 4)
        + l("M70 248 L111 273 M80 240 L114 260", GOLD, 4.5)
    )
    gown += p("M114 253 Q87 302 76 345 Q179 393 284 345 Q273 297 246 253Z", "velvet", LINE, 4)
    gown += pair(
        p("M135 268 L112 348 L134 355 L148 269Z", "lining", None) + l("M156 294 L151 354", "@shine", 4)
    )
    gown += l("M86 340 Q181 379 274 340", GOLD, 5)
    gown += p("M123 220 H237 L180 291Z", "porcelain", LINE, 3)
    gown += pair(
        p("M117 214 L137 211 L180 271 L180 298 L110 239Z", "trim", LINE, 3.5)
        + l("M122 229 L165 275", MILK, 4)
    )
    gown += star(180, 288, 21, 5, "bright", 0.55, INK, 3) + stone(180, 287, 7, "gold")
    cap = p("M117 51 Q180 37 244 51 L241 91 Q180 74 119 91Z", "lining", INK, 4)
    cap += p("M68 46 L175 10 L291 47 L177 78Z", "velvet", INK, 4)
    cap += l("M91 46 L174 18 L263 45", "#bba8ff", 3)
    cap += l("M178 43 L262 58 L268 80", INK, 10) + l("M178 43 L262 58 L268 80", GOLD, 5)
    cap += e(178, 42, 12, 7, "gold", LINE, 2)
    cap += p("M268 72 Q253 89 256 106 L286 105 Q283 84 268 72Z", "gold", LINE, 3.5)
    cap += c(269, 76, 7, "bright", LINE, 2)
    paper = (
        box(-23, -62, 46, 125, 8, "porcelain", LINE, 4)
        + e(0, -61, 23, 8, CREAM, LINE, 3)
        + e(4, -61, 13, 4, "gold", LINE, 1.7)
    )
    paper += l("M-11 -46 V43", GLINT, 5) + box(-25, -19, 50, 28, 4, "trim", LINE, 3)
    paper += p("M-12 -6 L-29 37 L-13 30 L-7 46 L4 3 L16 38 L23 25 L38 29 L15 -8Z", "trim", LINE, 2.6)
    paper += star(0, -6, 21, 5, "bright", 0.54, LINE, 3)
    owl = e(73, 303, 44, 42, "leather", LINE, 4) + e(73, 309, 26, 29, "porcelain", LINE, 3)
    owl += p(
        "M33 273 L28 227 L54 239 Q75 228 92 239 L120 227 L114 273 Q113 300 74 301 Q32 298 33 273Z",
        "trim",
        LINE,
        4,
    )
    for x in (54, 94):
        owl += c(x, 266, 20, GLINT, LINE, 2.6) + c(x, 266, 10, INK, None) + c(x - 4, 262, 4, GLINT, None)
        owl += e(x, 340, 11, 7, "gold", LINE, 2.4)
    owl += p("M64 280 L74 293 L84 280Z", "gold", LINE, 2.5) + bow(74, 307, 0.65, "bright")
    stole = pair(
        p("M179 204 Q86 174 58 221 L20 335 L39 327 L54 358 Q88 242 179 248Z", "trim", LINE, 4)
        + l("M36 314 L68 228", MILK, 5)
        + star(53, 277, 16, 5, "bright", 0.54, INK, 2.6)
    )
    return Look(
        g(paper, 287, 280, angle=15),
        gown,
        cap,
        owl,
        stole,
        {"coat": ("glint", 181, 284, 10), "tool": ("glint", 286, 269, 7)},
    )


def choir():
    dress = kid_coat("M100 319 Q180 350 260 319", sleeve="velvet")
    dress += p("M113 265 L247 265 L288 344 Q184 384 72 344Z", "trim", INK, 4)
    dress += pair(
        p("M117 268 L136 272 L115 351 L86 344Z M154 272 H166 V360 L135 354Z", "velvet", INK, 2.4)
        + l("M131 279 L110 342 M159 287 L156 349", "#ff9c9d", 3.6)
    )
    dress += l("M82 340 Q183 373 278 340", GOLD, 4.6)
    dress += kid_collar() + p("M112 252 Q180 272 248 252 L253 274 Q180 292 107 274Z", "trim", LINE, 3.5)
    dress += bow(180, 265, 1.06, "gold") + stone(180, 264, 9, "velvet")
    band = l("M96 88 Q170 11 266 83", INK, 21) + l("M96 88 Q170 11 266 83", "#e84963", 13)
    band += l("M106 81 Q145 44 202 56", "#ffb490", 3)
    band += c(231, 61, 42, "trim", INK, 3.6) + c(231, 61, 34, MIDNIGHT, GOLD, 2.7)
    clef = "M220 79 Q239 93 237 74 L225 44 C225 18 257 40 232 49 C190 73 248 84 244 62 Q242 52 231 63"
    band += l(clef, INK, 10) + l(clef, GOLD, 6) + c(220, 79, 5, GOLD, None)
    bell = box(-8, -61, 16, 70, 7, "leather", LINE, 3.4) + stone(0, -60, 14, "velvet")
    bell += c(0, 56, 14, "leather", INK, 3)
    bell += p("M-43 43 C-20 28 -41 -13 0 -14 C41 -13 20 28 43 43Z", "gold", LINE, 4)
    bell += (
        e(0, 43, 44, 10, "gold", LINE, 3)
        + l("M-17 23 Q-17 5 -10 3", GLINT, 6)
        + bow(0, -15, 0.96, "velvet")
    )
    book = p(
        "M17 251 Q42 239 75 258 Q106 239 134 251 L129 327 Q101 319 76 337 Q48 321 21 327Z",
        "porcelain",
        LINE,
        4,
    )
    book += p(
        "M16 258 Q48 250 75 267 Q101 250 136 258 L133 334 Q100 327 76 344 Q46 327 20 334Z",
        "trim",
        INK,
        4,
    )
    book += l(
        "M76 267 V339 M24 269 Q50 264 68 277 M84 277 Q106 266 127 269 M26 324 Q52 319 70 331 M81 331 Q106 318 127 323",
        GOLD,
        3,
    )
    book += (
        l("M44 304 V285 L60 281 V300", MILK, 5)
        + e(39, 305, 8, 6, MILK, None)
        + e(55, 301, 8, 6, MILK, None)
    )
    book += star(103, 298, 17, 5, "gold", 0.52, LINE, 2.2)
    ribbons = pair(
        p("M177 199 Q64 162 18 238 L53 230 L46 259 Q103 213 166 239Z", "velvet", INK, 4)
        + p("M154 218 Q53 288 27 374 L64 353 L82 365 Q76 314 174 251Z", "trim", INK, 4)
        + l("M40 222 Q83 191 130 206 M56 347 L82 301", GOLD, 4)
    )
    return Look(
        g(bell, 287, 277, angle=11), dress, band, book, ribbons, {"tool": ("note", 326, 255, 36)}
    )
