"""Formal tailoring for the human rig. Keep the moving grip on the glove
at (264, 276) and the trouser break just above the polished shoes.
"""

from ink import GLINT, GOLD, INK, LINE, MILK, beadrow, box, c, e, g, l, p, pair, star, stone
from tailoring import Look

BLACK = "#17182d"
SHIRT = "#fffaf0"
SATIN = "#58607b"
CAMEL = "#cb8656"
BLUE = "#345486"


def sleeves(fabric="velvet", gloves="shadow", lining=SHIRT):
    hand = p("M82 258 Q65 284 82 294 Q103 304 111 285 L108 262Z", gloves, INK, 4)
    hand += l("M76 276 L88 280 M77 284 L87 288", INK, 2)
    hand += p("M110 289 Q91 279 99 268 Q106 262 115 279Z", gloves, INK, 3)
    arm = p("M135 188 Q96 193 77 257 L111 272 L147 213Z", fabric, BLACK, 4.5)
    arm += p("M128 206 L120 250 L111 269 L99 265Z", "@welt", None)
    arm += l("M90 236 Q103 207 118 204 M87 243 L96 240", "@shine", 3)
    cuff = p("M78 252 L116 268 L111 277 L74 262Z", lining, INK, 3)
    cuff += c(87, 262, 3.8, "gold", LINE, 1.5)
    cuff += c(88, 249, 2.7, "gold", INK, 1.3) + c(91, 242, 2.7, "gold", INK, 1.3)
    return pair(hand + arm + cuff)


def oxfords(leather="shadow", heel=False):
    shoe = p("M109 368 L150 367 L157 404 Q104 406 83 403 Q87 387 109 381Z", leather, BLACK, 4)
    shoe += p("M84 399 Q116 404 156 397 L157 409 H83Z", BLACK, BLACK, 3)
    shoe += l("M88 401 Q120 406 154 400", "#b97754", 2)
    shoe += l("M94 394 Q100 388 113 389", GLINT, 3.2)
    if heel:
        shoe += p("M106 375 Q126 400 149 371 L149 361 L108 361Z", "trim", BLACK, 3)
        shoe += box(109, 381, 18, 10, 3, "gold", INK, 2)
    else:
        shoe += l("M110 385 Q121 387 126 398 M117 382 L132 384 M122 379 L135 381", SATIN, 2.8)
    return pair(shoe)


def trousers(fabric="lining", shine=SATIN, wide=False):
    if wide:
        leg = p("M125 278 L181 284 L181 300 L161 387 Q121 391 93 377 L105 339Z", fabric, BLACK, 4.6)
        leg += p("M155 304 L138 379 L158 382 L175 308Z", "@welt", None)
        leg += l("M138 307 L115 376 M102 371 Q123 380 155 379", shine, 3)
    else:
        leg = p("M124 273 L181 274 L180 308 L154 381 Q124 376 102 383 L113 341Z", fabric, BLACK, 4.5)
        leg += p("M175 298 L151 375 L126 373 L149 363 L139 354 L154 355Z", BLACK, None, alpha=0.38)
        leg += l("M140 310 L124 357 M119 365 L137 361", shine, 2.7)
    return p("M130 273 H230 L180 311Z", fabric, None) + pair(leg)


def shirt():
    return p("M138 180 H222 L211 230 L179 259 L141 226Z", "porcelain", INK, 3) + pair(
        p("M149 176 L180 191 L159 214 L140 185Z", SHIRT, INK, 2.7)
    )


def tie(color="trim"):
    return (
        p("M179 198 L168 239 L180 253 L192 239 L181 198Z", color, INK, 3)
        + p("M165 190 L180 187 L195 190 L186 207 H174Z", color, INK, 3)
        + l("M178 214 L173 234 M173 194 L182 192", "@shine", 2.3)
    )


def handle(x, y, width=22):
    path = f"M{x - width} {y + 26} V{y + 9} Q{x - width} {y} {x} {y} Q{x + width} {y} {x + width} {y + 9} V{y + 26}"
    return l(path, BLACK, 12) + l(path, "#985336", 6)


def consul():
    coat = oxfords("leather") + trousers("velvet", "#8095b6") + sleeves()
    coat += p(
        "M111 201 L147 176 H213 L249 201 L228 258 L239 303 L199 315 L180 287 L161 315 L121 303 L132 258Z",
        "velvet",
        BLACK,
        5,
    )
    # Waistcoat, rolled lapels and fine pocket watch chain.
    coat += p(
        "M139 194 L151 181 H209 L221 194 L206 278 L189 294 L179 283 L167 294 L151 278Z",
        "#1c2944",
        BLACK,
        3,
    )
    coat += shirt() + tie()
    coat += pair(
        p("M127 196 L148 177 L180 252 L129 218 L143 211Z", "velvet", BLACK, 3.5)
        + l("M145 185 L171 239 M134 220 L157 237", "#96b6dc", 2.8)
        + l(
            "M127 227 L137 256 L129 298 M139 236 L148 263 L143 303 M153 247 L160 269 L156 306",
            "#7994b3",
            2.2,
        )
        + p("M128 266 L154 272 L151 283 L126 277Z", "lining", INK, 2.5)
    )
    coat += beadrow([(180, 254), (180, 267), (180, 280)], 3.7)
    coat += p("M202 236 L211 224 L214 230 L224 227 L222 238Z", SHIRT, INK, 2)
    coat += l("M201 238 L225 235", BLACK, 4) + l("M180 267 Q154 291 137 273", GOLD, 2.8)
    coat += c(91, 263, 12, "gold", BLACK, 3) + c(91, 263, 8, SHIRT, LINE, 1.6)
    hat = p("M87 75 L104 32 Q110 12 160 16 Q179 19 216 13 Q246 8 252 32 L274 80Z", "velvet", BLACK, 5)
    hat += p("M116 29 Q135 21 167 28 Q201 29 234 21 Q206 46 162 38Z", "lining", None)
    hat += p("M94 54 Q187 72 263 50 L272 81 L89 85Z", "trim", INK, 3)
    hat += p("M70 64 Q134 88 247 67 L295 54 Q285 104 176 99 Q76 99 70 64Z", "velvet", BLACK, 4.5)
    hat += l("M84 72 Q176 103 278 65 M132 53 L126 46", "#97b4d4", 3.4)
    hat += box(221, 54, 15, 19, 3, "gold", INK, 2.5)
    pen = (
        box(-9, -61, 18, 119, 7, "shadow", BLACK, 4)
        + box(-10, -53, 20, 10, 2, "gold")
        + box(-9, 27, 18, 8, 2, "gold")
    )
    pen += p("M-8 -60 L-16 -88 L0 -121 L16 -88 L8 -60Z", "gold", INK, 3.6)
    pen += (
        l("M0 -116 V-87", INK, 2.7)
        + c(0, -85, 4, INK, None)
        + l("M-5 -36 V10 M-10 -89 L-6 -77", GLINT, 3)
    )
    case = handle(83, 273) + box(24, 296, 116, 72, 9, "leather", BLACK, 4.5)
    case += box(31, 302, 102, 59, 6, "#743833", "#f5bb79", 2)
    case += p("M26 304 Q29 294 38 294 H128 Q139 294 139 306 L133 327 H32Z", "leather", INK, 3)
    case += l("M33 314 H132", "#eab779", 2.6)
    for x in (45, 106):
        case += box(x, 295, 13, 71, 3, "#462538", INK, 1.8) + box(x - 2, 319, 17, 16, 3, "gold", INK, 2)
    case += box(72, 318, 20, 18, 5, "gold", INK, 2) + c(82, 327, 3, BLACK, None)
    scarf = p(
        "M133 184 Q197 178 231 186 Q291 240 319 364 L261 340 Q245 278 210 252 L125 236 Q91 253 65 325 L29 314 Q68 219 133 184Z",
        "trim",
        BLACK,
        5,
    )
    scarf += l("M48 285 L70 293 M42 297 L67 305 M262 312 L304 329 M266 326 L309 343", GOLD, 4)
    scarf += p("M211 198 Q272 229 292 315 L271 297Z", "#731d3d", None)
    return Look(
        g(pen, 264, 276, angle=26),
        coat,
        hat,
        case,
        scarf,
        {"coat": ("clock", 91, 263, 6.5), "tool": ("glint", 315, 171, 8)},
        True,
    )


def overture():
    dinner = oxfords() + trousers("trim") + sleeves(gloves="porcelain")
    dinner += pair(l("M117 369 L130 300", "#9295ab", 3.2))
    dinner += p(
        "M107 199 L149 174 H211 L253 199 L232 258 L236 303 Q202 319 180 285 Q158 319 124 303 L128 258Z",
        "velvet",
        INK,
        4.8,
    )
    dinner += shirt() + p("M144 245 Q180 263 216 245 L210 276 Q180 287 150 276Z", "trim", INK, 3)
    dinner += l("M152 261 Q180 271 208 261 M156 271 Q180 277 204 271", SATIN, 2.8)
    dinner += pair(
        p("M146 176 Q129 188 128 206 Q144 235 180 269 Q159 221 146 176Z", "trim", BLACK, 3)
        + l("M143 188 Q137 207 161 236", "#7787ac", 4)
        + l("M127 275 L153 279", "#9a6047", 4)
    )
    dinner += pair(
        p("M180 195 Q146 177 154 211 L180 202Z", "trim", BLACK, 3)
        + l("M159 194 L170 199 L159 203", SATIN, 2.4)
    )
    dinner += box(173, 190, 14, 16, 5, "trim", BLACK, 2.6)
    dinner += beadrow([(180, 217), (180, 229), (180, 241)], 3, BLACK) + c(180, 271, 5, "gold", INK, 2)
    dinner += p("M204 229 L215 212 L221 223 L232 217 L227 231Z", "bright", LINE, 2.2) + l(
        "M203 232 L230 229", INK, 3
    )
    hat = p("M91 18 Q182 1 269 18 L251 79 H109Z", "trim", BLACK, 5)
    hat += p("M115 24 L145 19 L149 71 L126 73Z", SATIN, None) + l("M123 28 L129 52", "#969bb7", 3.5)
    hat += p("M109 56 Q180 45 251 56 L248 79 H114Z", "velvet", INK, 3)
    hat += p("M80 70 Q182 87 280 70 Q268 109 180 92 Q92 109 80 70Z", "trim", BLACK, 4)
    hat += l("M100 78 Q176 90 263 79", SATIN, 3.6) + stone(229, 66, 11)
    mic = box(-8, -54, 16, 100, 6, "shadow", BLACK, 4)
    mic += p(
        "M-38 -90 Q-42 -38 0 -38 Q42 -38 38 -90 H29 Q33 -48 0 -48 Q-33 -48 -29 -90Z", "gold", BLACK, 3
    )
    mic += box(-26, -124, 52, 67, 23, "silver", BLACK, 4)
    mic += l("M0 -121 V-62", MILK, 5)
    for y in (-107, -96, -85, -74):
        mic += l(f"M-18 {y} H-6 M6 {y} H18", BLACK, 5)
    mic += l("M-4 -32 V9 M-4 28 V36", "#9aaacc", 3)
    mic += box(-10, 16, 20, 8, 2, "gold", BLACK, 2)
    glass = l("M47 268 L100 276", BLACK, 17) + l("M47 267 L102 275", GOLD, 8)
    for x, y in [(48, 270), (99, 276)]:
        glass += box(x - 13, y - 32, 26, 44, 6, "trim", BLACK, 3) + box(
            x - 16, y - 26, 32, 10, 3, "gold", INK, 2
        )
        glass += c(x, y + 10, 25, "gold", BLACK, 4) + c(x, y + 10, 18, "#31538e", INK, 3)
        glass += p(f"M{x - 13} {y + 12} Q{x - 10} {y - 7} {x + 8} {y + 1}Z", "#76dedf", None) + c(
            x + 7, y + 17, 4, GLINT, None
        )
    tails = pair(
        p("M141 187 Q88 198 80 275 L61 371 Q144 350 180 247 L180 184Z", "trim", BLACK, 5)
        + p("M141 200 Q101 234 98 308 L76 351 Q122 333 144 272Z", "bright", INK, 3)
        + l("M75 358 Q129 333 150 269", GOLD, 3)
    )
    return Look(
        g(mic, 264, 276, angle=25),
        dinner,
        hat,
        glass,
        tails,
        {"tool": ("note", 324, 180, 23), "token": ("glint", 44, 270, 8)},
        True,
    )


def atelier():
    # A long diagonal closure, ivory shell and soft knife-pleat trousers.
    suit = oxfords(heel=True) + trousers("velvet", "#59b3a2", wide=True) + sleeves(gloves="leather")
    suit += p(
        "M110 200 L146 177 H214 L250 200 L223 258 L245 306 L199 296 L180 276 L162 309 L117 299 L137 253Z",
        "velvet",
        INK,
        4.5,
    )
    suit += p("M145 180 H215 Q207 216 173 249Z", "porcelain", LINE, 3)
    suit += p("M148 177 L176 246 L134 217 L144 206 L123 198Z", "trim", INK, 3)
    suit += p("M212 178 L239 198 L220 205 L230 216 L154 272Z", "trim", INK, 3)
    suit += l("M215 189 L169 251 M145 189 L163 232", SHIRT, 3)
    suit += p("M134 247 Q173 260 224 251 L227 267 Q180 278 130 264Z", "lining", INK, 3)
    suit += box(144, 250, 32, 21, 4, "gold", INK, 2.6) + box(151, 256, 17, 9, 2, "lining", LINE, 1)
    suit += l("M164 271 L151 297 M186 274 L174 294 M223 278 L196 284", "#71ccbb", 3.5)
    suit += p("M180 191 Q212 191 190 202 L178 231 L167 202 Q148 198 163 189Z", SHIRT, LINE, 2)
    suit += stone(179, 201, 9, "velvet")
    # A comb perched on one temple. This piece leaves the hair visible.
    comb = p(
        "M-41 6 L-48 -17 L-29 -13 L-29 -34 L-11 -29 L0 -51 L13 -28 L29 -34 L29 -12 L47 -16 L40 7Z",
        "gold",
        INK,
        3.7,
    )
    for x in (-22, 0, 22):
        comb += g(
            p("M0 3 L-8 -10 L0 -32 L8 -10Z", "velvet", INK, 2) + l("M0 -24 V-7", "@accent", 2.6),
            x,
            2,
            0.83 if x else 1,
            x * 1.65,
        )
    comb += l("M-43 8 Q0 1 43 8", INK, 10) + l("M-43 8 Q0 1 43 8", GOLD, 5) + stone(0, 4, 10, "trim")
    plans = box(-17, -93, 34, 152, 6, SHIRT, INK, 3.6)
    plans += box(-11, -80, 21, 133, 2, BLUE, None)
    plans += l(
        "M-5 -66 H7 M1 -71 V-42 M-8 -60 H6 V-49 H-6 V-39 M-5 31 H6 V44 H0 M-5 37 H3", "#c4edff", 2.4
    )
    plans += e(0, -92, 17, 7, "porcelain", INK, 3) + e(3, -92, 9, 4, "@welt", INK, 2)
    plans += box(-20, -40, 40, 17, 3, "leather", INK, 2.5) + box(-7, -41, 15, 18, 3, "gold", LINE, 2)
    plans += e(0, 56, 17, 4, "porcelain", INK, 2)
    bag = handle(84, 267, 27) + p("M46 289 H120 L137 351 Q79 363 27 351Z", "leather", BLACK, 4.3)
    bag += p("M53 291 L43 344 Q83 348 121 343 L114 291Z", "velvet", INK, 3)
    bag += p("M42 291 Q80 284 124 291 L120 310 L83 324 L45 310Z", "trim", INK, 3.2)
    bag += l("M44 292 H121 M48 304 L83 317 L116 304", GOLD, 3.2) + stone(83, 316, 10, "velvet")
    chiffon = p(
        "M129 188 Q212 172 238 194 Q321 239 331 326 L304 315 L296 351 L262 335 Q261 235 172 231 Q97 221 32 321 L53 245Z",
        "trim",
        INK,
        4,
    )
    chiffon += p(
        "M233 199 Q308 266 295 334 L279 282 L286 326 Q261 236 233 199Z M90 230 L54 281 L111 227Z",
        "velvet",
        None,
    )
    chiffon += l("M265 229 Q304 258 317 308 M275 259 Q292 296 292 316 M85 232 L52 278", SHIRT, 4)
    return Look(
        g(plans, 264, 276, angle=26),
        suit,
        g(comb, 220, 78, angle=28),
        bag,
        chiffon,
        {"hat": ("glint", 232, 55, 8), "token": ("glint", 80, 313, 6)},
        True,
    )


def dean():
    robe = oxfords() + trousers("trim") + sleeves("trim", "leather", "gold")
    robe += p(
        "M104 207 L134 178 H226 L256 207 L236 257 Q232 283 260 352 L204 369 L180 303 L156 369 L100 352 Q129 259 104 207Z",
        "velvet",
        BLACK,
        5,
    )
    robe += p("M136 184 H224 L210 268 L197 324 L162 324 L150 268Z", "trim", BLACK, 3)
    robe += p("M145 186 H215 L196 208 L200 239 L181 232 L160 239 L164 209Z", "porcelain", LINE, 3)
    robe += l("M180 208 V231", "#ab8269", 2.5)
    robe += pair(
        p(
            "M115 192 L143 172 Q135 231 173 250 L149 364 L125 356 L149 261 Q115 236 115 192Z",
            "trim",
            BLACK,
            4,
        )
        + l("M135 185 Q132 228 161 257 L138 357", GOLD, 4)
        + l(
            "M119 321 L114 345 L144 354 M101 218 L120 225 M96 229 L115 236 M90 240 L111 248",
            "#f5c565",
            3.7,
        )
    )
    robe += l("M131 198 Q141 236 180 253 Q219 236 229 198", "#da9344", 5)
    robe += stone(180, 250, 14, "velvet") + star(180, 249, 8, fill="gold", stroke=None)
    robe += beadrow([(180, 273), (180, 288), (180, 303)], 3.7)
    hat = p(
        "M96 75 Q65 54 101 33 Q118 17 149 21 Q183 8 201 20 Q234 10 252 29 Q296 38 273 70 Q243 93 96 75Z",
        "trim",
        BLACK,
        5,
    )
    hat += l("M112 58 Q106 39 143 30 M154 55 Q148 35 170 26 M223 30 Q248 40 234 56", SATIN, 5)
    hat += p("M96 63 Q171 77 263 57 L259 80 Q181 96 99 85Z", "velvet", BLACK, 3.5)
    hat += l("M99 68 Q179 82 263 63 M105 81 Q180 91 255 76", GOLD, 3.5)
    hat += l("M194 29 Q266 16 276 72", INK, 10) + l("M194 29 Q266 16 276 72", GOLD, 5)
    hat += p("M275 67 Q301 84 296 111 L262 109Z", "gold", INK, 3) + stone(276, 70, 9, "velvet")
    scroll = p("M-13 -99 H18 L14 58 L-16 62Z", "porcelain", INK, 3.8)
    scroll += e(2, -98, 16, 6, "gold", INK, 3) + e(3, -98, 8, 3, LINE, None)
    scroll += l("M-8 -88 L-11 50", GLINT, 3.5)
    scroll += box(-16, -61, 33, 16, 3, "velvet", INK, 3)
    scroll += p(
        "M-4 -58 L-31 -21 L-16 -26 L-9 -14 L6 -51 L25 -20 L31 -31 L39 -30 L10 -59Z", "velvet", INK, 2.5
    )
    scroll += stone(2, -53, 15, "velvet") + star(2, -53, 9, 5, "gold", stroke=None)
    scroll += l("M-11 49 H10 M-8 -85 H14", "#c47933", 4)
    book = box(-41, -47, 82, 101, 5, "leather", INK, 4)
    book += box(-35, -39, 76, 92, 4, "porcelain", INK, 3) + box(-40, -48, 80, 91, 5, "#522037", INK, 3.5)
    book += box(-24, -39, 55, 72, 3, "velvet", GOLD, 2.6) + l(
        "M-31 -43 V36 M-38 -28 H-28 M-38 22 H-28", GOLD, 3
    )
    book += p("M6 44 L7 68 L15 61 L23 68 L23 44Z", "gold", INK, 2)
    book += star(4, -4, 21, 8, "gold", 0.56, LINE, 2) + stone(4, -4, 9, "trim")
    hood = pair(
        p("M180 180 Q62 171 63 282 L47 375 L121 349 L180 237Z", "trim", BLACK, 5)
        + p("M125 200 Q74 227 80 290 L61 363 L93 350Z", "velvet", BLACK, 3)
        + l("M69 359 L81 306 M56 364 L103 348", GOLD, 4)
    )
    return Look(
        g(scroll, 264, 276, angle=25),
        robe,
        hat,
        g(book, 77, 277, angle=-10),
        hood,
        {"token": ("glint", 79, 268, 8)},
        True,
    )


def gazette():
    # A checked, collarless cropped jacket over a kick-pleat skirt.
    feet = pair(
        p("M129 306 H173 L147 384 H105Z", "trim", BLACK, 4) + l("M128 342 L119 373", "#aa7f81", 3)
    )
    suit = feet + oxfords("leather", True) + sleeves(gloves="shadow", lining="trim")
    suit += p("M134 241 H226 Q247 273 240 343 Q180 369 120 343 Q112 289 134 241Z", "trim", INK, 5)
    suit += p("M174 352 L213 285 L207 350Z", "#866077", None)
    suit += l("M126 337 Q173 356 234 337 M210 288 L208 345", "#eab77c", 3)
    suit += p(
        "M106 204 Q130 180 151 180 H209 Q230 184 254 204 L233 250 L241 284 L190 288 L180 278 L170 288 L119 284 L127 250Z",
        "velvet",
        INK,
        4.6,
    )
    for pos in range(139, 227, 18):
        suit += l(f"M{pos} 203 V279", "#99503d", 4, 0.7) + l(f"M{pos + 5} 202 V277", "#ffdca1", 2.3)
    for y in range(219, 279, 18):
        suit += l(f"M128 {y} H231", "#914238", 3, 0.62) + l(f"M131 {y + 5} H230", MILK, 2.4)
    suit += p("M134 178 Q148 204 178 238 Q219 196 226 178Z", "trim", BLACK, 3)
    suit += l("M128 194 L180 244 L232 194 M180 244 V278", INK, 11)
    suit += l("M128 194 L180 244 L232 194 M180 244 V278", MILK, 4)
    suit += beadrow(
        [(153, 193), (160, 201), (169, 207), (180, 210), (191, 207), (200, 201), (207, 193)], 4.6, SHIRT
    )
    suit += pair(l("M130 253 H158", INK, 9) + l("M130 253 H158", MILK, 3))
    suit += c(180, 246, 6, "gold", INK, 2) + c(180, 267, 6, "gold", INK, 2)
    hat = p("M-68 -23 Q-55 -50 39 -46 Q68 -43 67 -21 L61 14 Q-2 28 -66 12Z", "velvet", INK, 4)
    hat += p("M-66 -8 Q-2 6 65 -8 L62 9 Q-2 23 -66 7Z", "trim", INK, 3)
    hat += l("M-56 -27 Q-17 -39 51 -28", "#ffe4ab", 3.7)
    hat += p("M-21 2 Q-56 -22 -55 -3 Q-53 21 -24 7 Q3 29 9 6 Q13 -14 -21 2Z", "trim", INK, 2.5)
    hat += stone(-21, 4, 11, "porcelain")
    lens = box(-8, -54, 16, 101, 5, "leather", BLACK, 4) + box(-11, -44, 22, 12, 4, "gold", INK, 3)
    lens += l("M-4 -26 V25", "#efac7a", 2.8)
    lens += c(0, -83, 37, "gold", INK, 4) + c(0, -83, 29, "#366f88", INK, 3)
    lens += p(
        "M-24 -80 Q-22 -111 14 -103 L-19 -68Z M-14 -65 L20 -99 L23 -94 L-9 -61Z", "#99e6df", None
    ) + l("M-18 -93 Q-14 -101 -6 -101", GLINT, 4)
    camera = box(28, 254, 100, 70, 10, "shadow", BLACK, 4)
    camera += box(37, 244, 22, 12, 5, "gold", INK, 3) + p(
        "M30 276 V254 H60 L66 237 H92 L103 254 H126 V276Z", "silver", INK, 3
    )
    camera += box(69, 243, 21, 12, 2, "shadow", INK, 2) + box(35, 265, 13, 49, 4, "leather", INK, 2)
    camera += (
        c(84, 289, 32, "silver", BLACK, 3)
        + c(84, 289, 26, BLACK, INK, 2)
        + c(84, 289, 19, "#584798", "#92bdeb", 2.5)
    )
    camera += c(84, 289, 11, BLACK, None) + c(76, 280, 6, GLINT, None) + c(93, 299, 4, "#78ebf8", None)
    wrap = p(
        "M138 185 Q74 164 45 247 L36 307 L115 316 L160 242 L216 237 L278 358 L327 336 Q300 143 214 188Z",
        "trim",
        BLACK,
        5,
    )
    wrap += l(
        "M65 230 L58 301 M94 215 L81 304 M254 212 L295 340 M276 218 L315 335 M253 264 L304 244 M266 307 L316 289",
        CAMEL,
        8,
    )
    wrap += l(
        "M79 224 L68 307 M263 232 L304 340 M271 315 L318 297 M54 246 L96 258 M44 283 L101 292", MILK, 3.5
    )
    wrap += l("M280 352 L325 332 M45 302 L110 308", GOLD, 4)
    return Look(
        g(lens, 264, 276, angle=28),
        suit,
        g(hat, 147, 62, angle=-19),
        camera,
        wrap,
        {"tool": ("glint", 290, 191, 9), "token": ("glint", 108, 263, 8)},
        True,
    )
