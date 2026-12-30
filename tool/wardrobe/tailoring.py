"""Shared pivots, hands, shoes and seams for the five interchangeable layers."""

from dataclasses import dataclass

from ink import GOLD, INK, LINE, MILK, NAVY, beadrow, box, c, g, l, p, pair, stone


@dataclass(frozen=True)
class Look:
    tool: str
    coat: str
    hat: str
    token: str
    back: str
    # Small articulated details in source coordinates. Painted above their host.
    motion: dict
    # Cups and similar hand props should stay upright through cast reactions.
    steady: bool = False


def boots(kind):
    foot = p("M139 285 L177 296 L156 383 L111 390 L120 337Z", "lining", INK, 5)
    foot += l("M133 327 L148 343 M129 341 L135 348", "@shine", 3, 0.55)
    foot += p(
        "M112 338 L160 346 L153 391 L157 408 L85 408 L87 396 Q90 388 109 383Z",
        "leather" if kind in ("trail", "cuff") else "velvet",
        INK,
        5,
    )
    foot += p("M88 398 L155 398 L157 409 L84 409Z", "shadow", INK, 3)
    foot += p("M87 396 Q93 380 119 382 L135 398Z", "silver" if kind == "plate" else "trim", INK, 3)
    foot += l("M96 392 Q103 386 113 387", MILK, 2.8)
    if kind == "trail":
        foot += box(115, 355, 37, 23, 3, "lining", INK, 3)
        foot += l("M119 354 L143 367 L116 375 M149 355 L122 365 L143 377", GOLD, 3)
        foot += p("M108 332 L167 342 L152 355 L111 347Z", "trim", INK, 4)
    elif kind == "plate":
        foot += p("M111 350 L126 323 L164 342 L143 393 L124 378Z", "silver", INK, 4)
        foot += p("M126 334 L154 345 L141 375Z", "velvet", INK, 2)
        foot += stone(134, 349, 7)
    elif kind == "cuff":
        foot += p("M100 331 Q133 326 169 342 L157 365 Q131 348 107 356Z", "trim", INK, 4)
        foot += l("M108 339 Q122 335 153 347", MILK, 3)
        foot += box(110, 363, 39, 10, 4, "velvet", INK, 2)
        foot += stone(117, 366, 6)
    else:
        foot += p("M105 342 Q124 338 159 349 L151 366 L111 355Z", "gold", INK, 3)
        foot += p("M108 369 L155 374 L152 384 L108 378Z", "trim", INK, 2.6)
        foot += c(116, 353, 4, MILK, INK, 1.8)
    return pair(foot)


def gloves(kind):
    armor = kind in ("plate", "gold")
    shell = "silver" if kind == "plate" else ("gold" if armor else "leather")
    arms = p("M119 204 L149 215 L140 243 L109 282 L85 268 Q92 219 119 204Z", "lining", INK, 5)
    arms += p("M92 238 Q110 236 132 256 L115 281 L83 262Z", shell, INK, 4)
    arms += l("M98 243 Q109 243 120 254", MILK, 2.7)
    arms += p("M82 255 L119 269 L115 281 L78 266Z", "trim", INK, 3)
    arms += stone(96, 265, 5.5)
    arms += p("M79 266 L98 267 L112 279 L105 296 L85 296 L75 288Z", shell, INK, 4)
    arms += l("M79 276 L94 278 M78 284 L93 286", LINE, 2.7)
    arms += p("M103 286 Q90 270 99 266 Q107 262 116 277 L111 288Z", shell, INK, 3)
    arms += l("M85 270 L93 272 M102 270 L106 275", MILK, 2)
    return pair(arms)


def suit(hem, chest, shoulders, collar, clasp, shoes="trail", hand="leather"):
    body = p(
        "M108 209 L142 178 L213 178 L249 208 L223 249 L225 273 L134 273 L135 251Z", "velvet", INK, 5
    )
    shadow = p(
        "M118 213 L135 206 L165 259 L143 251Z M222 199 L245 209 L216 247 L212 263 L189 260Z",
        NAVY,
        None,
        alpha=0.32,
    )
    return boots(shoes) + gloves(hand) + hem + body + shadow + chest + shoulders + clasp + collar


def belt(center=None, leather="leather"):
    return (
        p("M131 248 Q182 264 227 249 L232 269 Q186 286 126 268Z", leather, INK, 4)
        + l("M135 255 L164 261 M197 262 L221 255", GOLD, 2.3)
        + pair(beadrow([(141, 263), (154, 266)], 2.5))
        + (center or stone(180, 266, 14))
    )


def scarf(color="trim"):
    return (
        p("M119 180 Q181 202 242 177 L235 203 Q215 209 193 224 Q153 219 122 198Z", color, INK, 4.2)
        + l("M130 194 Q171 211 210 207", MILK, 3, 0.75)
        + p("M202 212 L235 190 L226 202Z", NAVY, None, alpha=0.5)
    )


def plates(fill="trim"):
    return pair(
        p("M141 194 L125 225 L94 228 L76 244 L82 211 L107 188Z", fill, INK, 4.5)
        + p("M86 214 L109 193 L128 199 L108 203 L85 231Z", "gold", None)
        + p("M96 222 L128 201 L119 220Z", NAVY, None, alpha=0.45)
        + stone(105, 209, 7)
    )


def shaft(top, bottom=58, material="wood", angle=13, head="", grip="trim", width=12):
    pole = box(-width // 2, top, width, bottom - top, 5, material, INK, 4)
    pole += l(f"M-2 {top + 5} L-2 -34", MILK, 2, 0.67)
    pole += box(-9, -33, 18, 60, 5, grip, INK, 3)
    pole += l("M-8 -23 L8 -31 M-8 -13 L9 -21 M-8 18 L7 11 M-6 26 L9 20", GOLD, 2)
    pole += box(-11, 22, 22, 8, 2, "gold", INK, 2)
    pole += stone(0, bottom, 10)
    return g(pole + head, 264, 276, 1, angle)


def cap_band(fill="trim", jewel=None):
    return (
        p("M95 77 Q181 50 265 77 L258 98 Q181 80 102 98Z", fill, INK, 4.3)
        + l("M104 79 Q178 59 256 79", MILK, 3.5)
        + pair(beadrow([(116, 85), (130, 82), (144, 80)], 2.6))
        + (jewel or stone(180, 80, 17))
    )


def hood(fill="velvet"):
    return (
        p("M100 79 Q99 34 145 30 Q207 7 244 45 Q263 60 260 84Z", fill, INK, 4)
        + l("M113 65 Q120 39 166 37", MILK, 4, 0.8)
        + p("M211 30 Q229 53 218 72 L252 80 Q254 48 211 30Z", INK, None, alpha=0.23)
    )


def kid_coat(hem="M100 321 Q180 379 260 321", fill="velvet", sleeve="trim"):
    arms = p("M120 211 Q78 222 63 259 L103 280 L133 247Z", sleeve, LINE, 4)
    arms += l("M74 253 L105 267", MILK, 4)
    return (
        pair(arms)
        + p(hem + " Q260 252 235 213 L124 213 Q100 257 100 321Z", fill, LINE, 4)
        + p("M106 309 L119 250 L122 322Z M246 294 L240 242 L254 310Z", INK, None, alpha=0.16)
    )


def kid_collar(fill="trim"):
    return pair(p("M108 219 Q124 276 180 235 L180 216Z", fill, LINE, 3.4)) + l(
        "M118 228 Q129 251 154 239 M242 228 Q231 251 206 239", MILK, 2.7
    )


def kid_brim(fill="trim"):
    return p(
        "M91 84 Q104 54 181 58 Q248 56 269 84 Q263 102 228 93 Q176 83 128 94 Q103 99 91 84Z",
        fill,
        LINE,
        4,
    ) + l("M105 82 Q143 58 218 71", MILK, 4)


def grip(wood="wood", angle=15, length=85):
    return g(
        box(-6, -length + 42, 12, length, 5, wood, LINE, 3)
        + l(f"M-2 {-length + 52} L-2 32", MILK, 2)
        + box(-8, 28, 16, 12, 4, "trim", LINE, 2),
        282,
        281,
        1,
        angle,
    )
