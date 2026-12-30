import 'passage.dart';
import 'sanctuary_rails.dart';

/// Rectangles are percentages of the uncropped painting. Fields describe
/// atmospheric details above the independently masked artwork.
enum Effect {
  shower,
  flurry,
  petal,
  leaf,
  butterfly,
  pollen,
  glint,
  ripple,
  cascade,
  bubble,
  smoke,
  sand,
  ember,
  lantern,
  magic,
  cloud,
}

class Field {
  const Field(
    this.effect,
    this.count,
    this.x,
    this.y,
    this.w,
    this.h, {
    this.speed = 1,
    this.scale = 1,
  });

  final Effect effect;
  final int count;
  final double x, y, w, h, speed, scale;
}

class Scenery {
  const Scenery(
    this.fields, {
    this.passages = const [],
    this.aspect,
    this.panel = false,
    this.focusX = .5,
    this.focusY = .5,
  });

  final List<Field> fields;
  final List<Passage> passages;
  final double? aspect;
  final bool panel;

  /// Fractions of the excess width and height that crop off the left and top.
  final double focusX, focusY;
}

const _snow = Field(Effect.flurry, 32, 0, 0, 100, 100);
const _petals = Field(Effect.petal, 8, 0, 0, 92, 83);
const _leaves = Field(Effect.leaf, 7, 0, 0, 92, 83);
const _sand = Field(Effect.sand, 13, 0, 6, 100, 75);
const _pollen = Field(Effect.pollen, 13, 2, 8, 96, 80);
const _sparks = Field(Effect.ember, 15, 2, 4, 96, 79);
const _stars = Field(Effect.glint, 14, 4, 4, 92, 76);
const _crystals = Field(Effect.magic, 11, 0, 4, 100, 83);
const _shoals = Field(Effect.ripple, 19, 20, 2, 60, 82);
const _frost = Field(Effect.flurry, 20, 0, 0, 100, 87);

/// Landscape profiles follow the physical proportions of the source paintings.
const realmProfiles = <String, Scenery>{
  'mangrove': Scenery(
    [
      Field(Effect.lantern, 1, 14, 39, 0, 0),
      Field(Effect.magic, 7, 2, 19, 43, 34),
      Field(Effect.ripple, 4, 52, 54, 27, 11),
      Field(Effect.glint, 6, 64, 56, 14, 7),
    ],
    aspect: 756 / 500,
    focusX: .42,
    passages: [
      Passage(
        Traveler.firefly,
        9,
        44,
        30,
        23,
        rise: 8,
        scale: 1.21,
        seconds: 7,
      ),
      Passage(Traveler.owl, 56, 26, 83, 36, rise: 8, scale: .89, seconds: 9),
    ],
  ),
  'skylark': Scenery(
    [
      Field(Effect.cloud, 3, 0, 11, 21, 17),
      Field(Effect.cloud, 3, 44, 21, 16, 12),
      Field(Effect.pollen, 6, 74, 51, 22, 35),
      Field(Effect.petal, 4, 1, 53, 26, 39),
    ],
    aspect: 756 / 500,
    focusX: .62,
    passages: [
      Passage(Traveler.gull, 11, 38, 55, 31, rise: 4, scale: .79, seconds: 9),
      Passage(
        Traveler.monarch,
        70,
        71,
        87,
        58,
        rise: 5,
        scale: .94,
        seconds: 6,
      ),
    ],
  ),
  'marsh': Scenery(
    [
      Field(Effect.lantern, 1, 70, 32, 0, 0),
      Field(Effect.magic, 5, 22, 7, 36, 23),
      Field(Effect.ripple, 6, 27, 42, 21, 15),
      Field(Effect.petal, 5, 77, 7, 21, 55),
    ],
    aspect: 756 / 500,
    focusX: .59,
    passages: [
      Passage(
        Traveler.dragonfly,
        23,
        40,
        45,
        53,
        rise: 7,
        scale: .9,
        seconds: 4,
      ),
      Passage(
        Traveler.firefly,
        48,
        21,
        65,
        37,
        rise: 4,
        scale: 1.27,
        seconds: 6,
      ),
    ],
  ),
  'whorl': Scenery(
    [
      Field(Effect.cloud, 3, 37, 12, 27, 17),
      Field(Effect.pollen, 7, 7, 52, 34, 33),
      Field(Effect.glint, 3, 69, 16, 12, 14),
    ],
    aspect: 756 / 500,
    focusX: .39,
    passages: [
      Passage(Traveler.kite, 34, 26, 56, 15, rise: 5, scale: 1.17, seconds: 9),
      Passage(Traveler.bee, 68, 62, 89, 53, rise: 6, scale: 1.15, seconds: 4),
    ],
  ),
  'amberhall': Scenery(
    [
      Field(Effect.cascade, 5, 34, 40, 3, 9),
      Field(Effect.lantern, 1, 14, 23, 0, 0),
      Field(Effect.glint, 6, 2, 46, 19, 23),
      Field(Effect.cloud, 2, 21, 15, 27, 14),
    ],
    aspect: 756 / 500,
    focusX: .59,
    passages: [
      Passage(Traveler.swift, 26, 29, 51, 13, rise: 6, scale: .81, seconds: 6),
      Passage(
        Traveler.skink,
        11,
        73.8,
        29,
        71.2,
        rise: .5,
        scale: .83,
        seconds: 5,
      ),
    ],
  ),
  'teahouse': Scenery(
    [
      Field(Effect.petal, 9, 1, 0, 45, 77),
      Field(Effect.smoke, 4, 86, 46, 7, 12, speed: .54),
      Field(Effect.cloud, 5, 37, 24, 58, 16),
      Field(Effect.lantern, 1, 15, 48, 0, 0),
    ],
    aspect: 756 / 500,
    focusX: .4,
    passages: [
      Passage(Traveler.monarch, 8, 39, 27, 15, rise: 5, scale: .84, seconds: 6),
      Passage(Traveler.gull, 47, 26, 82, 14, rise: 4, scale: .74, seconds: 9),
    ],
  ),
  'nestling': Scenery(
    [
      Field(Effect.smoke, 6, 75, 4, 10, 14),
      Field(Effect.cloud, 2, 43, 9, 24, 16),
      Field(Effect.pollen, 10, 18, 14, 59, 46),
      Field(Effect.lantern, 1, 34, 47, 0, 0),
    ],
    aspect: 756 / 500,
    focusX: .37,
    passages: [
      Passage(
        Traveler.dragonfly,
        37,
        15,
        66,
        33,
        rise: 3,
        scale: 1.02,
        seconds: 6,
      ),
      Passage(Traveler.skink, 64, 68, 82, 71, rise: 1, scale: 1.15, seconds: 7),
    ],
  ),
  'picniccup': Scenery(
    [
      Field(Effect.smoke, 4, 3, 24, 7, 13, speed: .59),
      Field(Effect.smoke, 3, 18, 29, 6, 13),
      Field(Effect.petal, 6, 0, 0, 29, 72),
      Field(Effect.lantern, 1, 71, 41, 0, 0),
    ],
    aspect: 756 / 500,
    focusX: .62,
    passages: [
      Passage(
        Traveler.monarch,
        22,
        28,
        50,
        39,
        rise: 10,
        scale: .98,
        seconds: 6,
      ),
      Passage(Traveler.bee, 73, 49, 91, 52, rise: 5, scale: 1.04, seconds: 4),
    ],
  ),
  'stormglass': Scenery(
    [
      Field(Effect.shower, 34, 2, 0, 95, 78),
      Field(Effect.cloud, 3, 33, 31, 64, 23),
      Field(Effect.ripple, 9, 25, 74, 55, 16),
      Field(Effect.magic, 2, 33, 11, 8, 12),
      Field(Effect.glint, 4, 39, 14, 4, 6),
    ],
    aspect: 756 / 500,
    focusX: .46,
    passages: [
      Passage(Traveler.swift, 49, 28, 79, 18, rise: 6, scale: .76, seconds: 5),
      Passage(
        Traveler.courier,
        63.5,
        49.7,
        83.3,
        50.2,
        rise: -1.65,
        scale: .46,
        seconds: 11,
        foreground: stormBridge,
      ),
    ],
  ),
  'footlights': Scenery(
    [
      Field(Effect.leaf, 9, 0, 2, 42, 77),
      Field(Effect.lantern, 1, 37, 15, 0, 0),
      Field(Effect.glint, 8, 41, 21, 46, 41),
      Field(Effect.lantern, 1, 26, 53, 0, 0),
    ],
    aspect: 756 / 500,
    focusX: .57,
    passages: [
      Passage(Traveler.moth, 14, 22, 37, 37, rise: 9, scale: .8, seconds: 6),
      Passage(
        Traveler.scholar,
        61,
        64.3,
        89,
        64,
        rise: .28,
        scale: .64,
        seconds: 10,
      ),
    ],
  ),
  'drizzle': Scenery(
    [
      Field(Effect.shower, 22, 2, 3, 96, 58, speed: .76, scale: 1.23),
      Field(Effect.ripple, 8, 2, 66, 19, 7),
      Field(Effect.ripple, 5, 71, 85, 24, 9),
      Field(Effect.butterfly, 3, 25, 34, 31, 26),
    ],
    aspect: 756 / 500,
    focusX: .52,
    passages: [
      Passage(
        Traveler.dragonfly,
        7,
        64,
        36,
        54,
        rise: 4,
        scale: .85,
        seconds: 5,
      ),
      Passage(Traveler.bee, 80, 35, 94, 54, rise: 3, scale: .91, seconds: 6),
    ],
  ),
  'puppetshow': Scenery(
    [
      Field(Effect.glint, 12, 5, 1, 92, 35),
      Field(Effect.lantern, 1, 46, 40, 0, 0),
      Field(Effect.lantern, 1, 10, 40, 0, 0),
      Field(Effect.pollen, 7, 28, 38, 66, 42),
    ],
    aspect: 756 / 500,
    focusX: .44,
    passages: [
      Passage(Traveler.mouse, 63, 70, 85, 69, scale: .94, seconds: 6),
      Passage(
        Traveler.paperPlane,
        28,
        12,
        73,
        30,
        rise: 3,
        scale: .84,
        seconds: 8,
      ),
    ],
  ),
  'academy': Scenery(
    [
      Field(Effect.glint, 22, 6, 2, 72, 49),
      Field(Effect.magic, 1, 30, 17, 0, 0, scale: 2.4),
      Field(Effect.petal, 6, 0, 0, 80, 84, speed: .65),
    ],
    aspect: 766 / 486,
    passages: [
      Passage(Traveler.owl, 16, 42, 56, 22, rise: 13, scale: .72, seconds: 8),
    ],
  ),
  'archive': Scenery(
    [
      Field(Effect.cascade, 9, 57, 55, 3.5, 24),
      Field(Effect.cascade, 5, 74, 59, 2, 14),
      Field(Effect.magic, 4, 37, 5, 31, 31),
      Field(Effect.glint, 14, 9, 0, 90, 68),
    ],
    aspect: 774 / 482,
    passages: [
      Passage(Traveler.paperPlane, 29, 28, 62, 16, rise: -8, scale: .65),
    ],
  ),
  'dunes': Scenery(
    [
      Field(Effect.sand, 17, 0, 37, 100, 49),
      Field(Effect.ripple, 7, 32, 68, 23, 5),
      Field(Effect.lantern, 1, 83, 30, 0, 0, scale: 1.6),
      Field(Effect.cloud, 3, 10, 4, 62, 18),
    ],
    aspect: 774 / 482,
    passages: [Passage(Traveler.swift, 24, 24, 66, 15, rise: 6, scale: .72)],
  ),
  'forge': Scenery(
    [
      Field(Effect.ember, 25, 3, 9, 94, 74),
      Field(Effect.smoke, 6, 38, 0, 5, 20),
      Field(Effect.lantern, 1, 85, 50, 0, 0, scale: 2),
      Field(Effect.lantern, 1, 32, 58, 0, 0, scale: 1.4),
    ],
    aspect: 774 / 482,
    passages: [Passage(Traveler.bat, 24, 36, 66, 12, rise: 7, scale: .83)],
  ),
  'frost': Scenery(
    [
      _snow,
      Field(Effect.ripple, 16, 23, 66, 60, 12),
      Field(Effect.glint, 8, 67, 7, 29, 34),
      Field(Effect.cascade, 5, 82, 50, 3, 12),
    ],
    aspect: 774 / 482,
    passages: [
      Passage(Traveler.owl, 22, 19, 51, 12, rise: -5, scale: .73, seconds: 9),
    ],
  ),
  'grove': Scenery(
    [
      Field(Effect.cascade, 8, 36, 48, 4, 20),
      Field(Effect.cascade, 10, 64, 62, 5, 21),
      Field(Effect.cascade, 6, 48, 36, 3, 18),
      Field(Effect.butterfly, 2, 9, 46, 41, 28),
      _pollen,
      Field(Effect.leaf, 5, 0, 0, 90, 80),
    ],
    aspect: 766 / 486,
    passages: [
      Passage(Traveler.dragonfly, 32, 41, 58, 58, rise: 11, scale: .92),
    ],
  ),
  'harbor': Scenery(
    [
      Field(Effect.ripple, 23, 20, 74, 61, 11),
      Field(Effect.lantern, 1, 16, 18, 0, 0),
      Field(Effect.lantern, 1, 11, 32, 0, 0),
      Field(Effect.cloud, 4, 12, 4, 65, 34),
      Field(Effect.petal, 5, 0, 0, 69, 78),
    ],
    aspect: 766 / 486,
    passages: [
      Passage(Traveler.gull, 25, 29, 61, 23, rise: 4, scale: .78),
      Passage(Traveler.gull, 32, 15, 46, 10, rise: 1, scale: .48, seconds: 8),
    ],
  ),
  'village': Scenery(
    [
      Field(Effect.leaf, 13, 6, 1, 86, 93),
      Field(Effect.lantern, 1, 9, 36, 0, 0),
      Field(Effect.lantern, 1, 83, 18, 0, 0, scale: 1.5),
      Field(Effect.cascade, 6, 38, 67, 7, 8),
      Field(Effect.ripple, 10, 41, 76, 35, 4),
    ],
    aspect: 766 / 486,
    passages: [
      Passage(Traveler.courier, 28, 86, 64, 82, scale: .79, seconds: 14),
    ],
  ),
  'beach': Scenery(
    [
      Field(Effect.cloud, 5, 0, 0, 95, 29),
      Field(Effect.ripple, 10, 11, 61, 29, 5),
      Field(Effect.lantern, 1, 43, 29, 0, 0),
      Field(Effect.butterfly, 2, 24, 68, 50, 19),
      _pollen,
    ],
    aspect: 750 / 498,
    passages: [
      Passage(Traveler.crab, 29, 67, 44, 63, rise: 1, scale: .68, seconds: 6),
    ],
  ),
  'meadow': Scenery(
    [
      Field(Effect.lantern, 1, 19, 22, 0, 0),
      Field(Effect.lantern, 1, 56, 11, 0, 0),
      Field(Effect.butterfly, 3, 11, 46, 70, 38),
      _pollen,
      Field(Effect.petal, 6, 0, 0, 94, 86),
    ],
    aspect: 750 / 498,
    passages: [
      Passage(Traveler.bee, 8, 28, 31, 38, rise: 9, scale: .95, seconds: 5),
    ],
  ),
  'snow': Scenery(
    [
      _snow,
      Field(Effect.smoke, 4, 26, 1, 3, 15),
      Field(Effect.lantern, 1, 52, 36, 0, 0),
      Field(Effect.lantern, 1, 81, 41, 0, 0),
      Field(Effect.glint, 7, 5, 64, 90, 26),
    ],
    aspect: 750 / 498,
    passages: [
      Passage(Traveler.rabbit, 38, 63, 63, 60, rise: 2, scale: .54, seconds: 8),
    ],
  ),
  'storybook': Scenery(
    [
      Field(Effect.magic, 6, 15, 18, 64, 59),
      Field(Effect.glint, 14, 2, 5, 94, 75),
      Field(Effect.lantern, 1, 40, 30, 0, 0),
      Field(Effect.butterfly, 2, 19, 63, 63, 19, speed: .75),
    ],
    aspect: 750 / 498,
    passages: [Passage(Traveler.moth, 12, 59, 42, 48, rise: 7, scale: .94)],
  ),
  'airmail': Scenery(
    [
      Field(Effect.cloud, 5, 32, 9, 65, 39),
      Field(Effect.ripple, 10, 35, 53, 23, 11),
      Field(Effect.cascade, 5, 29, 55, 3, 9),
      Field(Effect.glint, 8, 1, 17, 83, 36),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(
        Traveler.paperPlane,
        29,
        39,
        67,
        26,
        rise: 4,
        scale: .84,
        seconds: 6,
      ),
    ],
  ),
  'banquet': Scenery(
    [
      Field(Effect.ripple, 14, 48, 62, 32, 12),
      Field(Effect.lantern, 1, 40, 20, 0, 0, scale: 1.6),
      Field(Effect.petal, 7, 0, 2, 72, 69),
      Field(Effect.cloud, 2, 27, 4, 41, 10),
    ],
    aspect: 756 / 500,
    passages: [Passage(Traveler.gull, 41, 35, 59, 23, rise: 5, scale: .67)],
  ),
  'caramel': Scenery(
    [
      Field(Effect.sand, 15, 1, 16, 98, 61),
      Field(Effect.glint, 10, 23, 7, 56, 44),
      Field(Effect.lantern, 1, 65, 43, 0, 0, scale: 1.3),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.swift, 30, 13, 50, 19, rise: 4, scale: .64, seconds: 8),
    ],
  ),
  'clockport': Scenery(
    [
      Field(Effect.ripple, 18, 24, 61, 58, 10),
      Field(Effect.glint, 10, 1, 9, 91, 56),
      Field(Effect.cloud, 3, 35, 6, 48, 14),
      Field(Effect.lantern, 1, 25, 16, 0, 0, scale: 1.4),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.courier, 33, 77, 62, 75, scale: .72, seconds: 14),
      Passage(Traveler.koi, 38, 67, 48, 65, rise: 1, scale: .52, seconds: 6),
    ],
  ),
  'cosyvillage': Scenery(
    [
      Field(Effect.smoke, 4, 6, 13, 2, 14),
      Field(Effect.cloud, 4, 20, 4, 62, 16),
      Field(Effect.ripple, 9, 30, 62, 22, 9),
      Field(Effect.petal, 6, 5, 24, 86, 54),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.rabbit, 29, 84, 61, 81, scale: .66, seconds: 8),
    ],
  ),
  'dockworks': Scenery(
    [
      Field(Effect.cloud, 4, 35, 2, 57, 29),
      Field(Effect.ripple, 9, 30, 58, 23, 5),
      Field(Effect.glint, 8, 5, 21, 86, 43),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.gull, 23, 22, 61, 12, rise: -3, scale: .73, seconds: 9),
    ],
  ),
  'dreamstack': Scenery(
    [
      Field(Effect.magic, 7, 33, 8, 53, 58),
      Field(Effect.glint, 17, 1, 1, 96, 66),
      Field(Effect.cascade, 8, 66, 44, 4, 13),
      Field(Effect.cloud, 4, 30, 47, 61, 24),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.paperPlane, 31, 43, 65, 26, rise: 4, scale: .82),
    ],
  ),
  'echoes': Scenery(
    [
      Field(Effect.ripple, 12, 1, 60, 41, 11),
      Field(Effect.glint, 14, 2, 0, 59, 35),
      Field(Effect.lantern, 1, 13, 14, 0, 0),
      Field(Effect.lantern, 1, 32, 7, 0, 0, scale: 1.4),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.moth, 15, 11, 44, 30, rise: 2, scale: .6, seconds: 6),
    ],
  ),
  'exchange': Scenery(
    [
      Field(Effect.cascade, 9, 35, 45, 4, 14),
      Field(Effect.glint, 9, 6, 25, 86, 55),
      Field(Effect.lantern, 1, 54, 53, 0, 0),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.scholar, 35, 69, 70, 69, scale: .61, seconds: 14),
    ],
  ),
  'greenheart': Scenery(
    [
      Field(Effect.pollen, 17, 10, 5, 78, 71),
      Field(Effect.cascade, 8, 68, 55, 9, 10),
      Field(Effect.butterfly, 2, 25, 58, 47, 15),
      Field(Effect.leaf, 6, 8, 0, 89, 80),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(
        Traveler.hummingbird,
        22,
        54,
        56,
        28,
        rise: 12,
        scale: .89,
        seconds: 5,
      ),
    ],
  ),
  'honor': Scenery(
    [
      Field(Effect.ripple, 11, 36, 61, 39, 8),
      Field(Effect.petal, 13, 2, 6, 97, 71),
      Field(Effect.cloud, 3, 28, 3, 35, 18),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.hummingbird, 19, 44, 39, 33, rise: 7, scale: .74),
      Passage(Traveler.koi, 40, 68, 58, 65, rise: .3, scale: .6, seconds: 6),
    ],
  ),
  'labyrinth': Scenery(
    [
      Field(Effect.sand, 21, 3, 32, 96, 53),
      Field(Effect.glint, 9, 19, 5, 58, 43),
      Field(Effect.ripple, 7, 71, 64, 18, 7),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.swift, 44, 20, 77, 31, rise: 5, scale: .59, seconds: 9),
    ],
  ),
  'lanternhouse': Scenery(
    [
      Field(Effect.ember, 7, 15, 31, 9, 20),
      Field(Effect.lantern, 1, 19, 48, 0, 0, scale: 1.9),
      Field(Effect.glint, 11, 12, 5, 79, 72),
      Field(Effect.cascade, 14, 72, 20, 17, 34),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.mouse, 17, 82, 43, 78, rise: 1, scale: .62, seconds: 6),
    ],
  ),
  'mint': Scenery(
    [
      Field(Effect.pollen, 14, 2, 8, 94, 69),
      Field(Effect.cascade, 9, 76, 29, 3, 14),
      Field(Effect.butterfly, 2, 16, 35, 56, 23),
      Field(Effect.ripple, 6, 60, 33, 11, 5),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.hummingbird, 48, 43, 77, 34, rise: 7, scale: .9),
    ],
  ),
  'moonbear': Scenery(
    [
      Field(Effect.magic, 6, 9, 9, 59, 46),
      Field(Effect.glint, 22, 17, 2, 76, 52),
      Field(Effect.cloud, 3, 35, 43, 47, 14),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.owl, 21, 19, 55, 42, rise: 12, scale: .68, seconds: 9),
    ],
  ),
  'observatory': Scenery(
    [
      Field(Effect.glint, 24, 11, 1, 87, 41),
      Field(Effect.magic, 7, 23, 5, 44, 31),
      Field(Effect.magic, 1, 64, 20, 0, 0, scale: 1.8),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.owl, 17, 40, 52, 19, rise: 8, scale: .69, seconds: 9),
    ],
  ),
  'patchwork': Scenery(
    [
      Field(Effect.ripple, 14, 35, 39, 24, 17),
      Field(Effect.cloud, 3, 15, 1, 48, 26),
      Field(Effect.petal, 10, 8, 1, 75, 63),
    ],
    aspect: 756 / 500,
    passages: [Passage(Traveler.gull, 21, 14, 52, 29, rise: 8, scale: .77)],
  ),
  'peaklet': Scenery(
    [
      Field(Effect.flurry, 28, 1, 0, 98, 92),
      Field(Effect.cloud, 3, 5, 3, 47, 21),
      Field(Effect.glint, 6, 34, 47, 51, 24),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.climber, 29, 76, 62, 72, scale: .74, seconds: 13),
    ],
  ),
  'penny': Scenery(
    [
      Field(Effect.glint, 15, 9, 16, 73, 43),
      Field(Effect.magic, 3, 38, 29, 24, 13),
      Field(Effect.lantern, 1, 38, 49, 0, 0),
      Field(Effect.lantern, 1, 70, 49, 0, 0),
    ],
    aspect: 756 / 500,
    passages: [Passage(Traveler.mouse, 26, 77, 56, 74, scale: .57, seconds: 5)],
  ),
  'physic': Scenery(
    [
      Field(Effect.pollen, 13, 1, 3, 94, 81),
      Field(Effect.cascade, 7, 52, 46, 4, 12),
      Field(Effect.glint, 10, 9, 22, 78, 36),
      Field(Effect.butterfly, 2, 24, 39, 53, 24),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.bee, 18, 41, 48, 54, rise: 6, scale: .93, seconds: 6),
    ],
  ),
  'prismatic': Scenery(
    [
      Field(Effect.bubble, 17, 8, 11, 84, 78),
      Field(Effect.magic, 8, 13, 14, 75, 58),
      Field(Effect.glint, 10, 1, 26, 96, 37),
      Field(Effect.ripple, 7, 19, 1, 54, 7),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(
        Traveler.reefFish,
        29,
        33,
        64,
        42,
        rise: 12,
        scale: .96,
        seconds: 6,
      ),
      Passage(Traveler.reefFish, 51, 52, 79, 43, rise: -6, scale: .72),
    ],
  ),
  'puzzles': Scenery(
    [
      Field(Effect.sand, 10, 12, 20, 71, 58),
      Field(Effect.ripple, 9, 29, 53, 19, 13),
      Field(Effect.cloud, 4, 0, 0, 76, 25),
      Field(Effect.glint, 7, 28, 3, 62, 46),
    ],
    aspect: 756 / 500,
    passages: [Passage(Traveler.koi, 18, 58, 43, 54, rise: -1, scale: .67)],
  ),
  'rainreef': Scenery(
    [
      Field(Effect.bubble, 21, 0, 6, 96, 75),
      Field(Effect.magic, 6, 13, 10, 81, 53),
      Field(Effect.glint, 12, 8, 3, 87, 73),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.reefFish, 21, 34, 65, 46, rise: 9, scale: 1.13),
      Passage(
        Traveler.reefFish,
        52,
        58,
        77,
        50,
        rise: -3,
        scale: .84,
        seconds: 5,
      ),
    ],
  ),
  'rainwood': Scenery(
    [
      Field(Effect.cascade, 30, 10, 0, 76, 63),
      Field(Effect.cascade, 9, 18, 51, 9, 16),
      Field(Effect.ripple, 9, 26, 69, 36, 4),
      Field(Effect.lantern, 1, 75, 43, 0, 0),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(
        Traveler.dragonfly,
        20,
        61,
        46,
        59,
        rise: 8,
        scale: .88,
        seconds: 6,
      ),
    ],
  ),
  'regalia': Scenery(
    [
      Field(Effect.glint, 13, 1, 6, 95, 56),
      Field(Effect.petal, 6, 11, 3, 84, 73),
      Field(Effect.lantern, 1, 50, 12, 0, 0, scale: 1.8),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.courier, 38, 76, 60, 76, scale: .62, seconds: 10),
    ],
  ),
  'seasong': Scenery(
    [
      Field(Effect.glint, 10, 18, 15, 74, 48),
      Field(Effect.magic, 5, 19, 36, 56, 19),
      Field(Effect.ripple, 10, 67, 52, 24, 9),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.gull, 61, 31, 75, 24, rise: 4, scale: .55, seconds: 6),
    ],
  ),
  'shortcake': Scenery(
    [
      Field(Effect.cloud, 3, 34, 8, 56, 19),
      Field(Effect.ripple, 10, 52, 65, 41, 9),
      Field(Effect.lantern, 1, 54, 42, 0, 0, scale: 1.3),
      Field(Effect.petal, 6, 4, 0, 89, 72),
    ],
    aspect: 756 / 500,
    passages: [Passage(Traveler.bee, 9, 20, 26, 42, rise: 3, seconds: 6)],
  ),
  'silkshore': Scenery(
    [
      Field(Effect.petal, 7, 20, 5, 65, 51),
      Field(Effect.glint, 10, 13, 15, 79, 66),
      Field(Effect.ripple, 7, 46, 49, 14, 5),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.moth, 37, 37, 59, 29, rise: 8, scale: .89, seconds: 9),
    ],
  ),
  'teacottage': Scenery(
    [
      Field(Effect.smoke, 5, 18, 0, 4, 18),
      Field(Effect.lantern, 1, 28, 51, 0, 0, scale: 1.45),
      Field(Effect.glint, 12, 14, 5, 74, 61),
    ],
    aspect: 756 / 500,
    passages: [Passage(Traveler.mouse, 43, 68, 69, 65, scale: .77, seconds: 8)],
  ),
  'toydocks': Scenery(
    [
      Field(Effect.cloud, 3, 0, 2, 63, 18),
      Field(Effect.ripple, 11, 37, 44, 30, 10),
      Field(Effect.lantern, 1, 93, 26, 0, 0),
      Field(Effect.glint, 6, 27, 21, 49, 30),
    ],
    aspect: 756 / 500,
    passages: [Passage(Traveler.crab, 34, 78, 62, 74, rise: 1, scale: .68)],
  ),
  'trial': Scenery(
    [
      Field(Effect.flurry, 18, 2, 0, 96, 87),
      Field(Effect.cloud, 5, 15, 34, 71, 20),
      Field(Effect.glint, 9, 4, 2, 74, 40),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.climber, 30, 88, 67, 83, scale: .78, seconds: 14),
    ],
  ),
  'warmwing': Scenery(
    [
      Field(Effect.ember, 8, 57, 20, 18, 20),
      Field(Effect.lantern, 1, 66, 35, 0, 0, scale: 1.9),
      Field(Effect.glint, 10, 10, 17, 80, 46),
    ],
    aspect: 756 / 500,
    passages: [
      Passage(Traveler.bee, 48, 17, 71, 40, rise: -1, scale: .72, seconds: 6),
    ],
  ),
};

const nightSky = Scenery([
  Field(Effect.glint, 24, 0, 0, 100, 100),
  Field(Effect.magic, 8, 0, 0, 100, 100),
]);
const daySky = Scenery([
  Field(Effect.cloud, 6, 0, 0, 100, 55),
  Field(Effect.pollen, 20, 0, 0, 100, 100),
]);

const adultPanels = <String, Scenery>{
  'moonroot': Scenery(
    [
      Field(Effect.lantern, 1, 27, 25, 0, 0),
      Field(Effect.magic, 6, 4, 37, 32, 28),
      Field(Effect.ripple, 4, 72, 27, 24, 42),
    ],
    panel: true,
    passages: [
      Passage(Traveler.firefly, 8, 57, 26, 32, rise: 3, scale: 1.4, seconds: 7),
    ],
  ),
  'heron': Scenery(
    [
      Field(Effect.cascade, 8, 78, 45, 2, 17),
      Field(Effect.ripple, 5, 68, 60, 16, 9),
      Field(Effect.petal, 4, 75, 11, 17, 38),
    ],
    panel: true,
    passages: [
      Passage(Traveler.koi, 9, 33, 26, 60, rise: 3, scale: 1.1, seconds: 9),
    ],
  ),
  'goldprow': Scenery(
    [
      Field(Effect.glint, 4, 4, 27, 14, 32),
      Field(Effect.lantern, 1, 14, 47, 0, 0),
      Field(Effect.ripple, 3, 3, 70, 24, 10),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.firefly,
        71,
        57,
        90,
        24,
        rise: 4,
        scale: 1.36,
        seconds: 8,
      ),
    ],
  ),
  'haycart': Scenery(
    [
      Field(Effect.leaf, 7, 44, 12, 54, 63),
      Field(Effect.pollen, 6, 58, 34, 32, 19),
    ],
    panel: true,
    passages: [
      Passage(Traveler.mouse, 7, 60, 27, 72, rise: 1, scale: 1.18, seconds: 5),
    ],
  ),
  'windrose': Scenery(
    [
      Field(Effect.pollen, 9, 60, 43, 33, 39),
      Field(Effect.petal, 4, 84, 40, 13, 36),
    ],
    panel: true,
    passages: [
      Passage(Traveler.kite, 13, 27, 27, 19, rise: 3, scale: 1.24, seconds: 8),
    ],
  ),
  'kestrel': Scenery(
    [
      Field(Effect.glint, 7, 0, 24, 28, 22),
      Field(Effect.leaf, 4, 80, 6, 17, 59),
    ],
    panel: true,
    passages: [
      Passage(Traveler.swift, 74, 56, 91, 28, rise: 5, scale: 1.17, seconds: 6),
    ],
  ),
  'frill': Scenery(
    [
      Field(Effect.sand, 8, 2, 2, 91, 75),
      Field(Effect.glint, 5, 53, 33, 18, 12),
    ],
    panel: true,
    passages: [
      Passage(Traveler.skink, 21, 43, 27, 33, scale: 1.08, seconds: 4),
    ],
  ),
  'digsite': Scenery(
    [
      Field(Effect.glint, 7, 0, 49, 25, 15),
      Field(Effect.leaf, 3, 76, 13, 18, 64),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 75, 32, 88, 52, rise: 5, scale: 1.1, seconds: 6),
    ],
  ),
  'amberlift': Scenery(
    [
      Field(Effect.magic, 3, 58, 49, 34, 23),
      Field(Effect.glint, 5, 51, 50, 24, 16),
      Field(Effect.leaf, 5, 2, 5, 26, 67),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        76,
        52,
        91,
        26,
        rise: 4,
        scale: 1.14,
        seconds: 6,
      ),
    ],
  ),
  'verdure': Scenery(
    [
      Field(Effect.lantern, 1, 34, 37, 0, 0),
      Field(Effect.smoke, 3, 7, 42, 4, 11),
      Field(Effect.ember, 3, 3, 51, 8, 6),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.monarch,
        71,
        58,
        93,
        26,
        rise: 4,
        scale: 1.1,
        seconds: 8,
      ),
    ],
  ),
  'millpond': Scenery(
    [
      Field(Effect.cascade, 6, 84, 13, 4, 10),
      Field(Effect.cascade, 6, 74, 59, 4, 8),
      Field(Effect.ripple, 4, 68, 67, 10, 7),
      Field(Effect.leaf, 5, 2, 8, 27, 60),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        77,
        73,
        92,
        54,
        rise: 4,
        scale: 1.03,
        seconds: 5,
      ),
    ],
  ),
  'teacart': Scenery(
    [
      Field(Effect.petal, 8, 72, 4, 27, 73),
      Field(Effect.lantern, 1, 31, 35, 0, 0),
      Field(Effect.glint, 4, 7, 44, 16, 11),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        74,
        44,
        90,
        22,
        rise: 4,
        scale: .99,
        seconds: 6,
      ),
    ],
  ),
  'tempest': Scenery(
    [
      Field(Effect.magic, 4, 2, 32, 26, 18),
      Field(Effect.shower, 21, 2, 3, 96, 78),
      Field(Effect.glint, 9, 6, 22, 22, 31),
    ],
    panel: true,
    passages: [
      Passage(Traveler.swift, 71, 45, 91, 23, rise: 4, scale: 1.05, seconds: 5),
    ],
  ),
  'cistern': Scenery(
    [
      Field(Effect.cascade, 7, 80, 41, 3, 13),
      Field(Effect.ripple, 6, 77, 53, 17, 4),
      Field(Effect.cascade, 6, 81, 66, 3, 11),
      Field(Effect.lantern, 1, 74, 17, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        71,
        58,
        87,
        37,
        rise: 3,
        scale: .87,
        seconds: 7,
      ),
    ],
  ),
  'mooring': Scenery(
    [
      Field(Effect.shower, 25, 0, 6, 98, 73),
      Field(Effect.lantern, 1, 93, 66, 0, 0),
      Field(Effect.glint, 6, 5, 33, 19, 28),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.courier,
        73,
        56,
        77,
        31,
        rise: .1,
        scale: 1.08,
        seconds: 8,
      ),
    ],
  ),
  'proscenium': Scenery(
    [
      Field(Effect.leaf, 10, 0, 0, 65, 80),
      Field(Effect.glint, 8, 58, 6, 36, 34),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 74, 36, 92, 30, rise: 4, scale: 1.02, seconds: 5),
    ],
  ),
  'carousel': Scenery(
    [
      Field(Effect.lantern, 1, 31, 26, 0, 0),
      Field(Effect.lantern, 1, 29, 56, 0, 0),
      Field(Effect.glint, 6, 3, 49, 19, 19),
      Field(Effect.leaf, 8, 73, 3, 25, 74),
    ],
    panel: true,
    passages: [
      Passage(Traveler.scholar, 72, 69, 75, 46, scale: .96, seconds: 10),
    ],
  ),
  'costumes': Scenery(
    [
      Field(Effect.leaf, 11, 3, 0, 94, 77),
      Field(Effect.lantern, 1, 58, 54, 0, 0),
      Field(Effect.glint, 7, 65, 39, 23, 33),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 15, 59, 29, 71, scale: 1.1, seconds: 4)],
  ),
  'bakery': Scenery(
    [
      _petals,
      Field(Effect.lantern, 1, 87, 47, 0, 0),
      Field(Effect.ripple, 5, 54, 81, 16, 7),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 78, 44, 93, 25, rise: 8, scale: .95, seconds: 5),
    ],
  ),
  'bazaar': Scenery(
    [
      _sand,
      Field(Effect.lantern, 2, 7, 28, 10, 5),
      Field(Effect.glint, 6, 0, 15, 24, 48),
    ],
    panel: true,
    passages: [
      Passage(Traveler.courier, 76, 38, 71, 62, scale: .92, seconds: 11),
    ],
  ),
  'beacon': Scenery(
    [
      _sand,
      Field(Effect.lantern, 1, 20, 14, 0, 0, scale: 1.65),
      Field(Effect.ripple, 5, 21, 68, 13, 14),
    ],
    panel: true,
    passages: [
      Passage(Traveler.gull, 70, 51, 90, 32, rise: 3, scale: .83, seconds: 6),
    ],
  ),
  'brook': Scenery(
    [
      _pollen,
      Field(Effect.cascade, 6, 80, 4, 7, 24),
      Field(Effect.ripple, 7, 66, 27, 25, 44),
      Field(Effect.butterfly, 2, 7, 21, 24, 43),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        73,
        30,
        88,
        24,
        rise: 3,
        scale: 1.1,
        seconds: 5,
      ),
    ],
  ),
  'canopy': Scenery(
    [
      _leaves,
      Field(Effect.pollen, 10, 2, 11, 92, 74),
      Field(Effect.lantern, 1, 18, 18, 0, 0),
      Field(Effect.butterfly, 1, 63, 18, 25, 40),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        12,
        35,
        26,
        24,
        rise: 7,
        scale: .97,
        seconds: 5,
      ),
    ],
  ),
  'citadel': Scenery(
    [
      _stars,
      Field(Effect.ember, 5, 23, 22, 9, 23),
      Field(Effect.lantern, 1, 30, 47, 0, 0),
      Field(Effect.lantern, 1, 31, 76, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(Traveler.swift, 76, 34, 90, 22, rise: -1, scale: .86, seconds: 6),
    ],
  ),
  'clock': Scenery(
    [
      _petals,
      Field(Effect.glint, 5, 7, 13, 14, 11),
      Field(Effect.ripple, 4, 9, 80, 16, 8),
    ],
    panel: true,
    passages: [Passage(Traveler.moth, 14, 59, 26, 37, rise: 1, scale: .86)],
  ),
  'cloth': Scenery(
    [
      _leaves,
      Field(Effect.petal, 5, 64, 6, 28, 62),
      Field(Effect.pollen, 6, 2, 29, 21, 45),
    ],
    panel: true,
    passages: [
      Passage(Traveler.courier, 25, 24, 28, 47, scale: .9, seconds: 10),
    ],
  ),
  'coral': Scenery(
    [
      _shoals,
      Field(Effect.bubble, 8, 6, 6, 26, 75),
      Field(Effect.glint, 5, 6, 11, 22, 14),
    ],
    panel: true,
    passages: [Passage(Traveler.reefFish, 29, 39, 30, 55, scale: .84)],
  ),
  'foundry': Scenery(
    [
      _sparks,
      Field(Effect.lantern, 1, 16, 22, 0, 0, scale: 1.6),
      Field(Effect.smoke, 5, 6, 0, 9, 19),
      Field(Effect.lantern, 1, 9, 85, 0, 0),
    ],
    panel: true,
    passages: [Passage(Traveler.bat, 76, 60, 88, 31, rise: 3, scale: 1.12)],
  ),
  'glacier': Scenery(
    [
      _frost,
      Field(Effect.glint, 8, 1, 5, 29, 71),
      Field(Effect.magic, 2, 80, 5, 14, 32),
    ],
    panel: true,
    passages: [
      Passage(Traveler.owl, 13, 42, 25, 29, rise: 3, scale: .98, seconds: 8),
    ],
  ),
  'guardian': Scenery(
    [
      _pollen,
      Field(Effect.leaf, 5, 12, 0, 73, 83),
      Field(Effect.magic, 3, 2, 58, 16, 11),
      Field(Effect.butterfly, 1, 62, 47, 24, 26),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 12, 70, 23, 57, rise: 5, seconds: 6)],
  ),
  'lava': Scenery(
    [
      _sparks,
      Field(Effect.lantern, 1, 82, 26, 0, 0, scale: 1.9),
      Field(Effect.glint, 5, 77, 30, 18, 42),
      Field(Effect.ember, 5, 70, 53, 24, 32),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bat, 11, 24, 26, 49, rise: 3, scale: .91, seconds: 5),
    ],
  ),
  'library': Scenery(
    [
      _crystals,
      Field(Effect.lantern, 1, 14, 44, 0, 0),
      Field(Effect.lantern, 1, 87, 40, 0, 0),
      Field(Effect.glint, 6, 2, 12, 20, 61),
    ],
    panel: true,
    passages: [Passage(Traveler.owl, 74, 39, 89, 24, rise: 1, seconds: 8)],
  ),
  'lodge': Scenery(
    [
      _frost,
      Field(Effect.lantern, 1, 13, 18, 0, 0),
      Field(Effect.lantern, 1, 85, 61, 0, 0),
      Field(Effect.smoke, 4, 86, 35, 5, 18),
    ],
    panel: true,
    passages: [
      Passage(Traveler.climber, 71, 42, 74, 60, scale: .95, seconds: 10),
    ],
  ),
  'market': Scenery(
    [
      _sand,
      Field(Effect.leaf, 5, 66, 2, 32, 56),
      Field(Effect.pollen, 6, 1, 33, 18, 43),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        9,
        36,
        26,
        60,
        rise: 6,
        scale: 1.1,
        seconds: 6,
      ),
    ],
  ),
  'mill': Scenery(
    [
      _leaves,
      Field(Effect.butterfly, 2, 56, 24, 29, 37),
      Field(Effect.lantern, 1, 81, 54, 0, 0),
      Field(Effect.cascade, 4, 77, 81, 7, 8),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 73, 53, 89, 39, rise: 4, scale: 1.2, seconds: 6),
    ],
  ),
  'oasis': Scenery(
    [
      _sand,
      Field(Effect.cascade, 4, 13, 13, 6, 8),
      Field(Effect.ripple, 5, 5, 20, 26, 6),
      Field(Effect.leaf, 3, 3, 12, 20, 42),
    ],
    panel: true,
    passages: [
      Passage(Traveler.dragonfly, 14, 26, 26, 34, rise: 4, seconds: 4),
    ],
  ),
  'orrery': Scenery(
    [
      _stars,
      Field(Effect.magic, 3, 9, 39, 15, 11),
      Field(Effect.lantern, 1, 16, 45, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 77, 39, 89, 60, rise: 4, scale: .86, seconds: 5),
    ],
  ),
  'portal': Scenery(
    [
      _crystals,
      Field(Effect.magic, 1, 92, 50, 0, 0, speed: .7, scale: 2.8),
      Field(Effect.cascade, 5, 83, 63, 5, 14),
      Field(Effect.glint, 5, 67, 22, 21, 19),
    ],
    panel: true,
    passages: [Passage(Traveler.bat, 11, 64, 27, 44, rise: 4, seconds: 8)],
  ),
  'railway': Scenery(
    [
      _frost,
      Field(Effect.smoke, 6, 74, 61, 5, 13),
      Field(Effect.lantern, 1, 80, 66, 0, 0),
      Field(Effect.glint, 5, 73, 21, 14, 11),
    ],
    panel: true,
    passages: [Passage(Traveler.owl, 15, 36, 24, 60, rise: 3, scale: .88)],
  ),
  'sails': Scenery(
    [
      _shoals,
      Field(Effect.glint, 8, 22, 15, 60, 59),
      Field(Effect.ripple, 6, 7, 38, 25, 15),
    ],
    panel: true,
    passages: [Passage(Traveler.gull, 75, 42, 91, 52, rise: 4, seconds: 6)],
  ),
  'shipyard': Scenery(
    [
      _shoals,
      Field(Effect.lantern, 1, 15, 39, 0, 0),
      Field(Effect.ripple, 7, 28, 16, 29, 61),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 28, 31, 30, 40, scale: .88, seconds: 5),
    ],
  ),
  'sphinx': Scenery(
    [
      _sand,
      Field(Effect.glint, 5, 70, 35, 22, 35),
      Field(Effect.sand, 7, 2, 69, 96, 16, speed: 1.4),
    ],
    panel: true,
    passages: [Passage(Traveler.swift, 73, 61, 89, 40, rise: 7, seconds: 8)],
  ),
  'aerodrome': Scenery(
    [
      _shoals,
      Field(Effect.lantern, 1, 25, 59, 0, 0),
      Field(Effect.glint, 7, 4, 5, 29, 31),
    ],
    panel: true,
    passages: [Passage(Traveler.gull, 70, 49, 87, 32, rise: 5, scale: .92)],
  ),
  'apiary': Scenery(
    [
      _pollen,
      Field(Effect.butterfly, 1, 3, 38, 27, 35),
      Field(Effect.glint, 4, 77, 41, 19, 21),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 13, 42, 29, 57, rise: 6, scale: 1.11, seconds: 6),
    ],
  ),
  'bobbin': Scenery(
    [
      _pollen,
      Field(Effect.glint, 10, 2, 12, 21, 64),
      Field(Effect.butterfly, 1, 74, 62, 26, 17),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 71, 65, 75, 76, scale: .96, seconds: 6)],
  ),
  'carillon': Scenery(
    [
      _petals,
      Field(Effect.lantern, 1, 18, 18, 0, 0),
      Field(Effect.lantern, 1, 18, 41, 0, 0),
      Field(Effect.glint, 4, 89, 21, 10, 15),
      Field(Effect.ripple, 4, 84, 65, 14, 6),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        10,
        43,
        23,
        28,
        rise: 1,
        scale: .91,
        seconds: 6,
      ),
    ],
  ),
  'compass': Scenery(
    [
      _shoals,
      Field(Effect.glint, 6, 1, 41, 21, 17),
      Field(Effect.glint, 7, 75, 49, 23, 15),
    ],
    panel: true,
    passages: [Passage(Traveler.reefFish, 70, 30, 71, 20, seconds: 6)],
  ),
  'elixir': Scenery(
    [
      _pollen,
      Field(Effect.magic, 5, 5, 43, 9, 9),
      Field(Effect.bubble, 4, 17, 29, 8, 15),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 73, 60, 87, 39, rise: 5, scale: .94, seconds: 5),
    ],
  ),
  'ferry': Scenery(
    [
      _leaves,
      Field(Effect.smoke, 3, 5, 29, 6, 9),
      Field(Effect.ripple, 8, 2, 69, 17, 14),
    ],
    panel: true,
    passages: [Passage(Traveler.koi, 5, 76, 11, 69, scale: .9, seconds: 6)],
  ),
  'hearth': Scenery(
    [
      _petals,
      Field(Effect.lantern, 1, 14, 43, 0, 0, scale: 1.7),
      Field(Effect.butterfly, 2, 63, 39, 24, 35),
    ],
    panel: true,
    passages: [Passage(Traveler.moth, 9, 60, 24, 44, rise: 1, seconds: 8)],
  ),
  'herbalist': Scenery(
    [
      _leaves,
      Field(Effect.lantern, 1, 17, 39, 0, 0, scale: 1.8),
      Field(Effect.butterfly, 2, 57, 38, 31, 30),
    ],
    panel: true,
    passages: [
      Passage(Traveler.rabbit, 24, 71, 29, 58, scale: .93, seconds: 6),
    ],
  ),
  'indigo': Scenery(
    [
      _leaves,
      Field(Effect.ripple, 5, 75, 42, 20, 5),
      Field(Effect.ripple, 5, 78, 56, 19, 3),
      Field(Effect.ripple, 4, 82, 68, 14, 3),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 12, 53, 27, 35, rise: 6, seconds: 6)],
  ),
  'kitchen': Scenery(
    [
      _pollen,
      Field(Effect.ember, 5, 0, 33, 11, 14),
      Field(Effect.smoke, 4, 14, 23, 8, 12),
    ],
    panel: true,
    passages: [Passage(Traveler.rabbit, 70, 37, 71, 24, scale: .85)],
  ),
  'lagoon': Scenery(
    [
      _shoals,
      Field(Effect.cascade, 7, 92, 11, 4, 16),
      Field(Effect.cascade, 5, 85, 56, 4, 15),
      Field(Effect.bubble, 6, 14, 48, 28, 31),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.reefFish,
        27,
        31,
        29,
        59,
        rise: 1,
        scale: 1.14,
        seconds: 9,
      ),
    ],
  ),
  'owlgate': Scenery(
    [
      _leaves,
      Field(Effect.glint, 4, 7, 18, 19, 15),
      Field(Effect.butterfly, 1, 68, 35, 25, 38),
    ],
    panel: true,
    passages: [Passage(Traveler.owl, 70, 43, 89, 22, rise: 2, scale: .85)],
  ),
  'pottery': Scenery(
    [
      _sparks,
      Field(Effect.smoke, 5, 13, 27, 5, 19),
      Field(Effect.butterfly, 1, 70, 24, 28, 32),
    ],
    panel: true,
    passages: [Passage(Traveler.courier, 71, 68, 73, 53, seconds: 9)],
  ),
  'quayside': Scenery(
    [
      _pollen,
      Field(Effect.lantern, 1, 17, 52, 0, 0),
      Field(Effect.lantern, 1, 17, 74, 0, 0),
      Field(Effect.glint, 6, 3, 36, 15, 9),
    ],
    panel: true,
    passages: [
      Passage(Traveler.courier, 70, 67, 73, 46, scale: .97, seconds: 10),
    ],
  ),
  'spring': Scenery(
    [
      _petals,
      Field(Effect.cascade, 7, 81, 25, 6, 20),
      Field(Effect.ripple, 8, 64, 50, 31, 11),
      Field(Effect.smoke, 3, 65, 38, 13, 12),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        74,
        53,
        90,
        49,
        rise: 5,
        scale: .95,
        seconds: 5,
      ),
    ],
  ),
  'velvet': Scenery(
    [
      _petals,
      Field(Effect.lantern, 1, 27, 29, 0, 0),
      Field(Effect.glint, 6, 3, 46, 22, 27),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        71,
        30,
        85,
        51,
        rise: 4,
        scale: 1.07,
        seconds: 5,
      ),
    ],
  ),
  'willow': Scenery(
    [
      _pollen,
      Field(Effect.cascade, 7, 10, 43, 5, 9),
      Field(Effect.ripple, 6, 5, 52, 22, 7),
      Field(Effect.lantern, 1, 80, 23, 0, 0),
      Field(Effect.lantern, 1, 84, 35, 0, 0),
      Field(Effect.lantern, 1, 86, 47, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        9,
        53,
        23,
        49,
        rise: 4,
        scale: .94,
        seconds: 5,
      ),
    ],
  ),
  'auction': Scenery(
    [_petals, Field(Effect.glint, 6, 72, 37, 19, 19)],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        9,
        25,
        23,
        49,
        rise: 4,
        scale: .97,
        seconds: 6,
      ),
    ],
  ),
  'basecamp': Scenery(
    [
      _frost,
      Field(Effect.smoke, 4, 5, 10, 9, 14),
      Field(Effect.lantern, 1, 15, 42, 0, 0, scale: 1.7),
    ],
    panel: true,
    passages: [
      Passage(Traveler.rabbit, 25, 56, 29, 36, scale: .92, seconds: 8),
    ],
  ),
  'cable': Scenery(
    [_frost, Field(Effect.glint, 8, 72, 16, 25, 51)],
    panel: true,
    passages: [Passage(Traveler.owl, 74, 49, 89, 27, rise: 2, scale: .9)],
  ),
  'caravan': Scenery(
    [
      _leaves,
      Field(Effect.glint, 7, 6, 27, 23, 33),
      Field(Effect.butterfly, 1, 71, 6, 20, 27),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 25, 77, 29, 69, scale: .86, seconds: 6)],
  ),
  'comet': Scenery(
    [
      _crystals,
      Field(Effect.glint, 13, 5, 6, 82, 59),
      Field(Effect.magic, 1, 78, 33, 0, 0, scale: 2),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        11,
        30,
        28,
        45,
        rise: 6,
        scale: .96,
        seconds: 6,
      ),
    ],
  ),
  'cosmos': Scenery(
    [
      _stars,
      Field(Effect.magic, 4, 7, 18, 13, 26),
      Field(Effect.magic, 2, 74, 39, 16, 16),
    ],
    panel: true,
    passages: [
      Passage(Traveler.scholar, 25, 80, 30, 75, scale: .87, seconds: 6),
    ],
  ),
  'dhow': Scenery(
    [
      _sand,
      Field(Effect.glint, 6, 67, 43, 25, 15),
      Field(Effect.petal, 3, 76, 9, 18, 63),
    ],
    panel: true,
    passages: [Passage(Traveler.crab, 23, 71, 30, 59, seconds: 6)],
  ),
  'drydock': Scenery(
    [
      _sand,
      Field(Effect.glint, 8, 69, 4, 26, 33),
      Field(Effect.leaf, 4, 2, 2, 20, 52),
    ],
    panel: true,
    passages: [
      Passage(Traveler.gull, 16, 36, 26, 26, rise: 4, scale: .95, seconds: 6),
    ],
  ),
  'echo': Scenery(
    [
      _shoals,
      Field(Effect.cascade, 7, 94, 30, 4, 14),
      Field(Effect.cascade, 8, 89, 58, 7, 14),
      Field(Effect.glint, 4, 1, 15, 24, 16),
    ],
    panel: true,
    passages: [Passage(Traveler.gull, 72, 47, 83, 32, rise: 4, scale: .98)],
  ),
  'ink': Scenery(
    [
      _crystals,
      Field(Effect.magic, 3, 73, 43, 24, 14),
      Field(Effect.glint, 4, 3, 35, 16, 16),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        74,
        32,
        88,
        45,
        rise: -1,
        scale: 1.1,
        seconds: 6,
      ),
    ],
  ),
  'joust': Scenery(
    [_petals, Field(Effect.glint, 6, 2, 52, 22, 19)],
    panel: true,
    passages: [
      Passage(Traveler.courier, 70, 76, 72, 54, scale: .88, seconds: 11),
    ],
  ),
  'kites': Scenery(
    [_sand, Field(Effect.glint, 5, 72, 17, 22, 31)],
    panel: true,
    passages: [
      Passage(
        Traveler.balloon,
        10,
        65,
        24,
        45,
        rise: 3,
        scale: 1.1,
        seconds: 13,
      ),
    ],
  ),
  'letters': Scenery(
    [
      _shoals,
      Field(Effect.glint, 4, 1, 62, 15, 11),
      Field(Effect.bubble, 3, 70, 64, 14, 12),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 20, 32, 25, 54, rise: 3, scale: 1.08),
    ],
  ),
  'peak': Scenery(
    [
      _frost,
      Field(Effect.glint, 4, 74, 46, 21, 12),
      Field(Effect.glint, 4, 7, 58, 19, 21),
    ],
    panel: true,
    passages: [Passage(Traveler.climber, 23, 31, 29, 20, scale: .98)],
  ),
  'ropes': Scenery(
    [
      _sand,
      Field(Effect.lantern, 1, 13, 45, 0, 0, scale: 1.5),
      Field(Effect.glint, 4, 3, 52, 17, 7),
    ],
    panel: true,
    passages: [
      Passage(Traveler.swift, 19, 34, 29, 48, rise: 6, scale: .98, seconds: 6),
    ],
  ),
  'rose': Scenery(
    [
      _petals,
      Field(Effect.cascade, 5, 18, 43, 5, 20),
      Field(Effect.ripple, 6, 3, 65, 26, 4),
      Field(Effect.butterfly, 2, 66, 19, 23, 49),
    ],
    panel: true,
    passages: [
      Passage(Traveler.hummingbird, 75, 52, 91, 30, rise: 3, scale: 1.12),
    ],
  ),
  'sawmill': Scenery(
    [
      _pollen,
      Field(Effect.sand, 7, 5, 40, 24, 26),
      Field(Effect.glint, 5, 2, 41, 17, 14),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 70, 69, 72, 76, scale: .87, seconds: 5)],
  ),
  'scrolls': Scenery(
    [
      _leaves,
      Field(Effect.lantern, 1, 77, 24, 0, 0, scale: 1.6),
      Field(Effect.glint, 6, 10, 18, 12, 46),
    ],
    panel: true,
    passages: [Passage(Traveler.moth, 12, 54, 24, 34, rise: 1, scale: .92)],
  ),
  'semaphore': Scenery(
    [
      _shoals,
      Field(Effect.lantern, 1, 10, 25, 0, 0),
      Field(Effect.glint, 5, 64, 59, 29, 21),
    ],
    panel: true,
    passages: [Passage(Traveler.gull, 75, 34, 85, 51, rise: 2, seconds: 5)],
  ),
  'stargazer': Scenery(
    [
      _stars,
      Field(Effect.magic, 5, 24, 14, 53, 53),
      Field(Effect.lantern, 1, 92, 36, 0, 0, scale: 1.6),
    ],
    panel: true,
    passages: [Passage(Traveler.moth, 75, 34, 87, 60, rise: 5, scale: 1.12)],
  ),
  'sundial': Scenery(
    [
      _sand,
      Field(Effect.glint, 6, 0, 37, 26, 21),
      Field(Effect.magic, 1, 89, 48, 0, 0, scale: 1.2),
    ],
    panel: true,
    passages: [
      Passage(Traveler.swift, 73, 54, 85, 30, rise: 1, scale: .97, seconds: 6),
    ],
  ),
  'throne': Scenery(
    [
      _stars,
      Field(Effect.glint, 6, 1, 41, 21, 7),
      Field(Effect.petal, 5, 55, 4, 41, 69),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 9, 26, 22, 40, rise: 2, scale: .88, seconds: 6),
    ],
  ),
  'treasury': Scenery(
    [
      _stars,
      Field(Effect.glint, 7, 76, 40, 23, 31),
      Field(Effect.butterfly, 1, 68, 4, 22, 16),
    ],
    panel: true,
    passages: [
      Passage(Traveler.scholar, 71, 55, 73, 36, scale: .82, seconds: 10),
    ],
  ),
  'zodiac': Scenery(
    [
      _stars,
      Field(Effect.magic, 1, 9, 43, 0, 0, scale: 1.9),
      Field(Effect.magic, 7, 14, 31, 61, 22),
    ],
    panel: true,
    passages: [
      Passage(Traveler.owl, 77, 64, 89, 43, rise: 2, scale: .9, seconds: 8),
    ],
  ),
};

const kidPanels = <String, Scenery>{
  'moonroot': Scenery(
    [
      Field(Effect.ripple, 6, 31, 74, 63, 6),
      Field(Effect.glint, 4, 63, 34, 19, 12),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        11,
        37,
        26,
        51,
        rise: 5,
        scale: 1.17,
        seconds: 4,
      ),
    ],
  ),
  'heron': Scenery(
    [
      Field(Effect.leaf, 4, 66, 9, 28, 53),
      Field(Effect.lantern, 1, 93, 44, 0, 0),
      Field(Effect.magic, 4, 65, 44, 11, 9),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.firefly,
        73,
        62,
        88,
        40,
        rise: 4,
        scale: 1.48,
        seconds: 5,
      ),
    ],
  ),
  'goldprow': Scenery(
    [
      Field(Effect.bubble, 7, 4, 22, 25, 15),
      Field(Effect.ripple, 4, 53, 66, 36, 12),
    ],
    panel: true,
    passages: [
      Passage(Traveler.koi, 71, 69, 88, 77, rise: 2, scale: 1.27, seconds: 6),
    ],
  ),
  'haycart': Scenery(
    [
      Field(Effect.cloud, 3, 69, 13, 23, 28),
      Field(Effect.glint, 6, 7, 49, 23, 20),
    ],
    panel: true,
    passages: [
      Passage(Traveler.kite, 83, 41, 91, 29, rise: 6, scale: 1.41, seconds: 7),
    ],
  ),
  'windrose': Scenery(
    [
      Field(Effect.petal, 6, 58, 27, 35, 53),
      Field(Effect.glint, 4, 73, 19, 22, 22),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 72, 61, 91, 41, rise: 6, scale: 1.21, seconds: 5),
    ],
  ),
  'kestrel': Scenery(
    [
      Field(Effect.cloud, 4, 63, 17, 34, 27),
      Field(Effect.pollen, 6, 77, 49, 21, 22),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        73,
        51,
        91,
        63,
        rise: 9,
        scale: 1.2,
        seconds: 5,
      ),
    ],
  ),
  'frill': Scenery(
    [
      Field(Effect.bubble, 9, 47, 19, 23, 32),
      Field(Effect.petal, 5, 0, 9, 26, 66),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.monarch,
        8,
        22,
        28,
        31,
        rise: 3,
        scale: 1.19,
        seconds: 5,
      ),
    ],
  ),
  'digsite': Scenery(
    [
      Field(Effect.pollen, 10, 59, 12, 37, 63),
      Field(Effect.glint, 6, 2, 48, 36, 13),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 78, 57, 89, 25, rise: 2, scale: 1.2, seconds: 6),
    ],
  ),
  'amberlift': Scenery(
    [
      Field(Effect.leaf, 5, 4, 2, 23, 54),
      Field(Effect.glint, 8, 49, 61, 35, 17),
    ],
    panel: true,
    passages: [
      Passage(Traveler.rabbit, 11, 52, 28, 65, scale: 1.24, seconds: 6),
    ],
  ),
  'verdure': Scenery(
    [
      Field(Effect.glint, 5, 78, 12, 19, 13),
      Field(Effect.petal, 6, 0, 15, 21, 65),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.monarch,
        9,
        58,
        23,
        36,
        rise: 4,
        scale: 1.14,
        seconds: 6,
      ),
    ],
  ),
  'millpond': Scenery(
    [
      Field(Effect.smoke, 6, 42, 19, 13, 18),
      Field(Effect.lantern, 1, 54, 67, 0, 0),
      Field(Effect.glint, 4, 75, 41, 19, 12),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 9, 31, 24, 20, rise: 3, scale: 1.28, seconds: 5),
    ],
  ),
  'teacart': Scenery(
    [
      Field(Effect.bubble, 4, 1, 49, 11, 9),
      Field(Effect.glint, 6, 17, 23, 23, 14),
      Field(Effect.lantern, 1, 7, 42, 0, 0),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 71, 46, 75, 64, scale: 1.3, seconds: 6)],
  ),
  'tempest': Scenery(
    [
      Field(Effect.shower, 19, 3, 6, 94, 70, speed: .78),
      Field(Effect.cascade, 6, 62, 34, 4, 9),
      Field(Effect.bubble, 7, 70, 15, 26, 18),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 8, 57, 24, 41, rise: 3, scale: 1.04, seconds: 5),
    ],
  ),
  'cistern': Scenery(
    [
      Field(Effect.shower, 13, 2, 3, 96, 80, speed: .85),
      Field(Effect.butterfly, 3, 71, 20, 29, 55),
      Field(Effect.lantern, 1, 14, 32, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        75,
        61,
        93,
        36,
        rise: 2,
        scale: 1.12,
        seconds: 6,
      ),
    ],
  ),
  'mooring': Scenery(
    [
      Field(Effect.ripple, 8, 53, 71, 39, 8),
      Field(Effect.cascade, 5, 70, 63, 3, 7),
      Field(Effect.glint, 6, 84, 15, 13, 24),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        71,
        69,
        92,
        58,
        rise: 4,
        scale: 1.12,
        seconds: 5,
      ),
    ],
  ),
  'proscenium': Scenery(
    [
      Field(Effect.glint, 12, 59, 6, 34, 31),
      Field(Effect.lantern, 3, 65, 32, 22, 5),
      Field(Effect.pollen, 9, 7, 42, 78, 36),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        8,
        26,
        29,
        47,
        rise: 7,
        scale: .9,
        seconds: 7,
      ),
    ],
  ),
  'carousel': Scenery(
    [
      Field(Effect.lantern, 1, 80, 21, 0, 0),
      Field(Effect.lantern, 1, 83, 44, 0, 0),
      Field(Effect.glint, 9, 2, 32, 29, 36),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 74, 51, 88, 68, rise: 2, scale: .95, seconds: 4),
    ],
  ),
  'costumes': Scenery(
    [
      Field(Effect.glint, 8, 9, 6, 29, 22),
      Field(Effect.pollen, 10, 2, 30, 89, 46),
      Field(Effect.lantern, 1, 24, 29, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.rabbit,
        73,
        37,
        76,
        60,
        rise: .25,
        scale: 1.04,
        seconds: 7,
      ),
    ],
  ),
  'bakery': Scenery(
    [
      _petals,
      Field(Effect.lantern, 1, 92, 18, 0, 0),
      Field(Effect.butterfly, 2, 20, 33, 47, 34),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 23, 68, 30, 78, scale: .88, seconds: 5)],
  ),
  'bazaar': Scenery(
    [
      _sand,
      Field(Effect.lantern, 1, 20, 29, 0, 0),
      Field(Effect.glint, 5, 7, 51, 24, 14),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 74, 51, 87, 31, rise: 7, seconds: 6)],
  ),
  'beacon': Scenery(
    [
      _pollen,
      Field(Effect.lantern, 1, 20, 12, 0, 0, scale: 1.5),
      Field(Effect.ripple, 7, 8, 67, 23, 18),
    ],
    panel: true,
    passages: [
      Passage(Traveler.crab, 71, 77, 81, 72, rise: 1, scale: .92, seconds: 6),
    ],
  ),
  'brook': Scenery(
    [
      _petals,
      Field(Effect.cascade, 7, 6, 7, 9, 27),
      Field(Effect.ripple, 6, 1, 34, 22, 14),
      Field(Effect.butterfly, 2, 60, 10, 29, 56),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        13,
        36,
        24,
        44,
        rise: 5,
        scale: .99,
        seconds: 5,
      ),
    ],
  ),
  'canopy': Scenery(
    [
      _pollen,
      Field(Effect.butterfly, 2, 8, 8, 26, 61),
      Field(Effect.lantern, 1, 13, 18, 0, 0),
      Field(Effect.lantern, 1, 87, 58, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 14, 40, 28, 23, rise: 3, scale: 1.03, seconds: 6),
    ],
  ),
  'citadel': Scenery(
    [
      _petals,
      Field(Effect.glint, 6, 1, 7, 22, 28),
      Field(Effect.butterfly, 2, 56, 25, 29, 42),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.balloon,
        74,
        66,
        86,
        32,
        rise: 1,
        scale: .95,
        seconds: 12,
      ),
    ],
  ),
  'clock': Scenery(
    [
      _petals,
      Field(Effect.ripple, 7, 4, 64, 24, 21),
      Field(Effect.lantern, 1, 88, 30, 0, 0),
      Field(Effect.glint, 4, 7, 21, 18, 9),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        13,
        63,
        25,
        70,
        rise: 6,
        scale: .98,
        seconds: 5,
      ),
    ],
  ),
  'cloth': Scenery(
    [
      _pollen,
      Field(Effect.petal, 5, 0, 3, 35, 76),
      Field(Effect.butterfly, 1, 65, 34, 24, 39),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 25, 42, 30, 55, scale: .95, seconds: 6)],
  ),
  'coral': Scenery(
    [
      _shoals,
      Field(Effect.bubble, 11, 12, 4, 76, 79),
      Field(Effect.glint, 5, 0, 38, 24, 24),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 76, 31, 72, 53, rise: 2, scale: 1.21),
    ],
  ),
  'foundry': Scenery(
    [
      _pollen,
      Field(Effect.lantern, 1, 17, 16, 0, 0),
      Field(Effect.glint, 7, 76, 10, 19, 55),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        72,
        57,
        89,
        32,
        rise: -2,
        scale: .99,
        seconds: 5,
      ),
    ],
  ),
  'glacier': Scenery(
    [
      _frost,
      Field(Effect.lantern, 1, 17, 37, 0, 0),
      Field(Effect.glint, 7, 4, 15, 29, 66),
    ],
    panel: true,
    passages: [
      Passage(Traveler.climber, 73, 61, 86, 39, scale: .99, seconds: 9),
    ],
  ),
  'guardian': Scenery(
    [
      _petals,
      Field(Effect.magic, 4, 3, 59, 20, 13),
      Field(Effect.glint, 6, 70, 58, 24, 14),
      Field(Effect.butterfly, 2, 58, 13, 31, 47),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 75, 43, 88, 61, rise: 3, scale: 1.05, seconds: 6),
    ],
  ),
  'lava': Scenery(
    [
      _petals,
      Field(Effect.glint, 7, 69, 56, 27, 29),
      Field(Effect.butterfly, 2, 28, 12, 54, 36),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 72, 41, 85, 26, rise: 3, seconds: 6)],
  ),
  'library': Scenery(
    [
      _crystals,
      Field(Effect.lantern, 1, 11, 13, 0, 0),
      Field(Effect.lantern, 1, 89, 16, 0, 0),
      Field(Effect.glint, 6, 2, 29, 19, 36),
    ],
    panel: true,
    passages: [
      Passage(Traveler.paperPlane, 9, 36, 25, 23, rise: -2, seconds: 6),
    ],
  ),
  'lodge': Scenery(
    [
      _frost,
      Field(Effect.lantern, 1, 15, 14, 0, 0),
      Field(Effect.lantern, 1, 15, 63, 0, 0),
      Field(Effect.smoke, 3, 21, 35, 4, 16),
    ],
    panel: true,
    passages: [
      Passage(Traveler.rabbit, 73, 38, 79, 61, scale: .93, seconds: 9),
    ],
  ),
  'market': Scenery(
    [
      _pollen,
      Field(Effect.butterfly, 2, 6, 15, 25, 64),
      Field(Effect.leaf, 5, 66, 5, 32, 71),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 9, 62, 24, 38, rise: 5, scale: 1.12)],
  ),
  'mill': Scenery(
    [
      _pollen,
      Field(Effect.petal, 7, 1, 0, 33, 71),
      Field(Effect.butterfly, 2, 50, 21, 35, 54),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        70,
        48,
        84,
        31,
        rise: 4,
        scale: .97,
        seconds: 5,
      ),
    ],
  ),
  'oasis': Scenery(
    [
      _sand,
      Field(Effect.cascade, 4, 4, 18, 8, 11),
      Field(Effect.ripple, 6, 2, 28, 22, 7),
      Field(Effect.bubble, 4, 75, 37, 19, 26),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        10,
        31,
        22,
        25,
        rise: 3,
        scale: .93,
        seconds: 5,
      ),
    ],
  ),
  'orrery': Scenery(
    [
      _stars,
      Field(Effect.magic, 3, 8, 41, 16, 9),
      Field(Effect.lantern, 1, 24, 27, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(Traveler.owl, 74, 33, 85, 51, rise: 5, scale: .87, seconds: 6),
    ],
  ),
  'portal': Scenery(
    [
      _stars,
      Field(Effect.magic, 5, 79, 15, 15, 17),
      Field(Effect.petal, 5, 10, 0, 65, 76),
    ],
    panel: true,
    passages: [Passage(Traveler.moth, 13, 34, 25, 61, rise: 4, scale: 1.02)],
  ),
  'railway': Scenery(
    [
      _frost,
      Field(Effect.smoke, 5, 61, 29, 8, 17),
      Field(Effect.lantern, 1, 68, 59, 0, 0),
      Field(Effect.lantern, 1, 85, 8, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(Traveler.climber, 17, 67, 25, 48, scale: .92, seconds: 8),
    ],
  ),
  'sails': Scenery(
    [
      _shoals,
      Field(Effect.glint, 5, 14, 11, 54, 67),
      Field(Effect.bubble, 6, 15, 24, 18, 48),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 24, 53, 29, 66, scale: .94, seconds: 6),
    ],
  ),
  'shipyard': Scenery(
    [
      _shoals,
      Field(Effect.ripple, 7, 18, 66, 56, 15),
      Field(Effect.bubble, 5, 14, 18, 17, 39),
    ],
    panel: true,
    passages: [Passage(Traveler.gull, 74, 64, 88, 39, rise: 4, scale: 1.05)],
  ),
  'sphinx': Scenery(
    [
      _sand,
      Field(Effect.glint, 5, 65, 8, 28, 21),
      Field(Effect.butterfly, 1, 11, 31, 32, 37),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.balloon,
        14,
        55,
        25,
        27,
        rise: 2,
        scale: .93,
        seconds: 10,
      ),
    ],
  ),
  'aerodrome': Scenery(
    [
      _shoals,
      Field(Effect.bubble, 6, 63, 40, 13, 19),
      Field(Effect.glint, 4, 1, 20, 15, 17),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.reefFish,
        24,
        33,
        30,
        19,
        rise: 1,
        scale: .96,
        seconds: 5,
      ),
    ],
  ),
  'apiary': Scenery(
    [
      _pollen,
      Field(Effect.butterfly, 2, 7, 21, 24, 38),
      Field(Effect.lantern, 1, 84, 23, 0, 0),
      Field(Effect.lantern, 1, 94, 38, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 11, 67, 26, 38, rise: 3, scale: 1.13, seconds: 6),
    ],
  ),
  'bobbin': Scenery(
    [
      _petals,
      Field(Effect.glint, 4, 70, 38, 23, 15),
      Field(Effect.butterfly, 1, 2, 66, 24, 13),
    ],
    panel: true,
    passages: [
      Passage(Traveler.hummingbird, 71, 61, 87, 42, rise: 4, scale: .92),
    ],
  ),
  'carillon': Scenery(
    [
      _pollen,
      Field(Effect.lantern, 1, 12, 70, 0, 0, scale: 1.3),
      Field(Effect.glint, 4, 75, 22, 19, 16),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 71, 57, 84, 43, rise: 1, scale: .89, seconds: 5),
    ],
  ),
  'compass': Scenery(
    [
      _shoals,
      Field(Effect.glint, 6, 66, 20, 34, 16),
      Field(Effect.bubble, 4, 6, 34, 17, 31),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 21, 57, 24, 46, scale: .94, seconds: 6),
    ],
  ),
  'elixir': Scenery(
    [
      _pollen,
      Field(Effect.magic, 4, 75, 29, 19, 11),
      Field(Effect.glint, 4, 72, 54, 14, 18),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        71,
        60,
        89,
        50,
        rise: 4,
        scale: 1.01,
        seconds: 6,
      ),
    ],
  ),
  'ferry': Scenery(
    [
      _petals,
      Field(Effect.ripple, 5, 74, 69, 18, 7),
      Field(Effect.glint, 5, 12, 25, 12, 34),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 76, 75, 81, 69, scale: 1.12, seconds: 6),
    ],
  ),
  'hearth': Scenery(
    [
      _pollen,
      Field(Effect.lantern, 1, 9, 51, 0, 0, scale: 1.7),
      Field(Effect.glint, 4, 65, 43, 21, 18),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 75, 63, 88, 42, rise: 6, scale: .92, seconds: 6),
    ],
  ),
  'herbalist': Scenery(
    [
      _pollen,
      Field(Effect.butterfly, 2, 60, 29, 16, 35),
      Field(Effect.glint, 6, 69, 43, 21, 23),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 12, 56, 21, 37, rise: 1, scale: 1.17, seconds: 5),
    ],
  ),
  'indigo': Scenery(
    [
      _pollen,
      Field(Effect.glint, 4, 76, 55, 16, 15),
      Field(Effect.petal, 5, 4, 0, 19, 38),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 10, 70, 25, 75, rise: 2, scale: .91, seconds: 6),
    ],
  ),
  'kitchen': Scenery(
    [
      _petals,
      Field(Effect.smoke, 4, 59, 10, 6, 16),
      Field(Effect.lantern, 1, 90, 38, 0, 0),
      Field(Effect.butterfly, 1, 3, 33, 23, 27),
    ],
    panel: true,
    passages: [
      Passage(Traveler.bee, 11, 43, 26, 55, rise: 4, scale: .98, seconds: 6),
    ],
  ),
  'lagoon': Scenery(
    [
      _shoals,
      Field(Effect.bubble, 6, 11, 9, 15, 16),
      Field(Effect.glint, 6, 70, 34, 25, 27),
    ],
    panel: true,
    passages: [
      Passage(Traveler.gull, 74, 33, 90, 24, rise: 6, scale: .86, seconds: 6),
    ],
  ),
  'owlgate': Scenery(
    [
      _pollen,
      Field(Effect.lantern, 1, 6, 25, 0, 0),
      Field(Effect.lantern, 1, 11, 49, 0, 0),
      Field(Effect.lantern, 1, 9, 71, 0, 0),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        14,
        29,
        26,
        51,
        rise: 4,
        scale: .93,
        seconds: 5,
      ),
    ],
  ),
  'pottery': Scenery(
    [
      _petals,
      Field(Effect.glint, 4, 67, 15, 19, 14),
      Field(Effect.butterfly, 1, 12, 34, 23, 23),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 28, 39, 30, 56, scale: .9, seconds: 6)],
  ),
  'quayside': Scenery(
    [
      _leaves,
      Field(Effect.lantern, 1, 83, 24, 0, 0, scale: 1.6),
      Field(Effect.glint, 5, 12, 38, 14, 22),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 28, 36, 30, 48, scale: .91, seconds: 6)],
  ),
  'spring': Scenery(
    [
      _petals,
      Field(Effect.smoke, 3, 15, 16, 8, 11),
      Field(Effect.butterfly, 1, 69, 22, 21, 44),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 10, 29, 26, 52, rise: 2, seconds: 6)],
  ),
  'velvet': Scenery(
    [
      _petals,
      Field(Effect.glint, 6, 0, 33, 29, 25),
      Field(Effect.butterfly, 1, 64, 5, 24, 29),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 72, 30, 83, 23, rise: 2, seconds: 4)],
  ),
  'willow': Scenery(
    [
      _petals,
      Field(Effect.cascade, 6, 86, 19, 9, 8),
      Field(Effect.cascade, 5, 74, 30, 9, 8),
      Field(Effect.ripple, 6, 70, 55, 19, 6),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.dragonfly,
        72,
        40,
        86,
        32,
        rise: 3,
        scale: 1.04,
        seconds: 4,
      ),
    ],
  ),
  'auction': Scenery(
    [_pollen, Field(Effect.glint, 4, 6, 53, 21, 22)],
    panel: true,
    passages: [
      Passage(Traveler.bee, 73, 60, 89, 40, rise: 3, scale: 1.05, seconds: 6),
    ],
  ),
  'basecamp': Scenery(
    [
      _frost,
      Field(Effect.lantern, 1, 27, 61, 0, 0, scale: 1.6),
      Field(Effect.ember, 4, 23, 49, 11, 12),
    ],
    panel: true,
    passages: [Passage(Traveler.climber, 21, 25, 26, 16, scale: .98)],
  ),
  'cable': Scenery(
    [_frost, Field(Effect.glint, 6, 69, 29, 19, 16)],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        9,
        55,
        23,
        43,
        rise: 6,
        scale: .89,
        seconds: 6,
      ),
    ],
  ),
  'caravan': Scenery(
    [_petals, Field(Effect.glint, 7, 64, 36, 31, 21)],
    panel: true,
    passages: [Passage(Traveler.mouse, 70, 80, 74, 72, scale: .92, seconds: 5)],
  ),
  'comet': Scenery(
    [
      _crystals,
      Field(Effect.glint, 7, 13, 12, 18, 19),
      Field(Effect.ember, 4, 79, 55, 11, 9),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        72,
        46,
        87,
        23,
        rise: 4,
        scale: .98,
        seconds: 6,
      ),
    ],
  ),
  'cosmos': Scenery(
    [
      _stars,
      Field(Effect.glint, 5, 81, 21, 18, 44),
      Field(Effect.magic, 1, 11, 50, 0, 0, scale: 1.3),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        72,
        57,
        89,
        31,
        rise: 4,
        scale: 1.02,
        seconds: 5,
      ),
    ],
  ),
  'dhow': Scenery(
    [
      _sand,
      Field(Effect.petal, 4, 2, 8, 22, 61),
      Field(Effect.glint, 4, 75, 52, 22, 9),
    ],
    panel: true,
    passages: [Passage(Traveler.crab, 71, 75, 78, 69, scale: .9, seconds: 5)],
  ),
  'drydock': Scenery(
    [
      _sand,
      Field(Effect.smoke, 4, 8, 12, 5, 16),
      Field(Effect.ripple, 5, 3, 69, 23, 8),
    ],
    panel: true,
    passages: [Passage(Traveler.crab, 71, 64, 77, 56, scale: .97, seconds: 6)],
  ),
  'echo': Scenery(
    [
      _shoals,
      Field(Effect.glint, 6, 8, 26, 18, 15),
      Field(Effect.bubble, 6, 65, 22, 14, 18),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 15, 53, 24, 37, rise: 2, scale: 1.21),
    ],
  ),
  'ink': Scenery(
    [
      _crystals,
      Field(Effect.glint, 5, 71, 52, 17, 8),
      Field(Effect.magic, 3, 2, 42, 17, 13),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 75, 45, 86, 27, rise: 3, scale: .97, seconds: 6),
    ],
  ),
  'joust': Scenery(
    [_petals, Field(Effect.glint, 4, 2, 43, 18, 21)],
    panel: true,
    passages: [
      Passage(
        Traveler.balloon,
        12,
        50,
        23,
        27,
        rise: 1,
        scale: 1.03,
        seconds: 13,
      ),
    ],
  ),
  'kites': Scenery(
    [_sand, Field(Effect.glint, 5, 69, 43, 21, 17)],
    panel: true,
    passages: [
      Passage(
        Traveler.balloon,
        74,
        66,
        80,
        46,
        rise: 1,
        scale: .93,
        seconds: 11,
      ),
    ],
  ),
  'letters': Scenery(
    [
      _shoals,
      Field(Effect.ripple, 4, 62, 54, 25, 5),
      Field(Effect.bubble, 4, 24, 51, 11, 19),
    ],
    panel: true,
    passages: [
      Passage(Traveler.gull, 74, 31, 83, 48, rise: 4, scale: .99, seconds: 6),
    ],
  ),
  'peak': Scenery(
    [_frost, Field(Effect.glint, 6, 2, 41, 16, 21)],
    panel: true,
    passages: [Passage(Traveler.owl, 71, 35, 85, 22, rise: 3, scale: .96)],
  ),
  'ropes': Scenery(
    [_sand, Field(Effect.glint, 6, 68, 66, 21, 14)],
    panel: true,
    passages: [
      Passage(Traveler.gull, 14, 61, 25, 37, rise: 5, scale: .94, seconds: 5),
    ],
  ),
  'rose': Scenery(
    [
      _petals,
      Field(Effect.butterfly, 1, 60, 14, 21, 24),
      Field(Effect.ripple, 6, 67, 65, 27, 6),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.hummingbird,
        77,
        29,
        90,
        22,
        rise: 6,
        scale: 1.14,
        seconds: 6,
      ),
    ],
  ),
  'sawmill': Scenery(
    [
      _pollen,
      Field(Effect.glint, 5, 7, 48, 20, 18),
      Field(Effect.butterfly, 1, 12, 8, 21, 16),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.paperPlane,
        12,
        51,
        23,
        40,
        rise: 3,
        scale: .95,
        seconds: 6,
      ),
    ],
  ),
  'scrolls': Scenery(
    [
      _petals,
      Field(Effect.glint, 4, 2, 28, 14, 33),
      Field(Effect.magic, 2, 76, 49, 19, 13),
    ],
    panel: true,
    passages: [Passage(Traveler.bee, 8, 47, 25, 31, rise: 4, scale: 1.01)],
  ),
  'semaphore': Scenery(
    [
      _shoals,
      Field(Effect.glint, 6, 2, 41, 17, 13),
      Field(Effect.bubble, 4, 76, 54, 13, 12),
    ],
    panel: true,
    passages: [
      Passage(Traveler.reefFish, 14, 64, 24, 42, rise: 2, scale: 1.09),
    ],
  ),
  'stargazer': Scenery(
    [
      _stars,
      Field(Effect.lantern, 1, 9, 36, 0, 0),
      Field(Effect.magic, 3, 58, 26, 19, 16),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 18, 24, 29, 36, rise: 4, scale: .98, seconds: 6),
    ],
  ),
  'sundial': Scenery(
    [
      _sand,
      Field(Effect.glint, 6, 69, 54, 26, 7),
      Field(Effect.butterfly, 1, 2, 25, 24, 24),
    ],
    panel: true,
    passages: [Passage(Traveler.mouse, 24, 58, 30, 66, scale: .9, seconds: 6)],
  ),
  'throne': Scenery(
    [_stars, Field(Effect.petal, 4, 52, 3, 38, 46)],
    panel: true,
    passages: [
      Passage(Traveler.bee, 9, 70, 25, 64, rise: 4, scale: .88, seconds: 5),
    ],
  ),
  'treasury': Scenery(
    [
      _stars,
      Field(Effect.glint, 5, 70, 49, 23, 17),
      Field(Effect.petal, 4, 8, 5, 46, 51),
    ],
    panel: true,
    passages: [
      Passage(
        Traveler.balloon,
        76,
        27,
        86,
        19,
        rise: 1,
        scale: .89,
        seconds: 10,
      ),
    ],
  ),
  'zodiac': Scenery(
    [
      _stars,
      Field(Effect.magic, 5, 55, 54, 27, 9),
      Field(Effect.glint, 8, 1, 30, 32, 42),
    ],
    panel: true,
    passages: [
      Passage(Traveler.moth, 12, 67, 24, 50, rise: 5, scale: 1.01, seconds: 5),
    ],
  ),
};
