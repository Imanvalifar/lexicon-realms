/// Rectangles are percentages of the uncropped painting. Fields describe
/// atmospheric details above the independently masked artwork.
enum Effect {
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
    this.aspect,
    this.panel = false,
    this.focusX = .5,
    this.focusY = .5,
  });

  final List<Field> fields;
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
  'academy': Scenery([
    Field(Effect.glint, 22, 6, 2, 72, 49),
    Field(Effect.magic, 1, 30, 17, 0, 0, scale: 2.4),
    Field(Effect.petal, 6, 0, 0, 80, 84, speed: .65),
  ], aspect: 766 / 486),
  'archive': Scenery([
    Field(Effect.cascade, 9, 57, 55, 3.5, 24),
    Field(Effect.cascade, 5, 74, 59, 2, 14),
    Field(Effect.magic, 4, 37, 5, 31, 31),
    Field(Effect.glint, 14, 9, 0, 90, 68),
  ], aspect: 774 / 482),
  'dunes': Scenery([
    Field(Effect.sand, 17, 0, 37, 100, 49),
    Field(Effect.ripple, 7, 32, 68, 23, 5),
    Field(Effect.lantern, 1, 83, 30, 0, 0, scale: 1.6),
    Field(Effect.cloud, 3, 10, 4, 62, 18),
  ], aspect: 774 / 482),
  'forge': Scenery([
    Field(Effect.ember, 25, 3, 9, 94, 74),
    Field(Effect.smoke, 6, 38, 0, 5, 20),
    Field(Effect.lantern, 1, 85, 50, 0, 0, scale: 2),
    Field(Effect.lantern, 1, 32, 58, 0, 0, scale: 1.4),
  ], aspect: 774 / 482),
  'frost': Scenery([
    _snow,
    Field(Effect.ripple, 16, 23, 66, 60, 12),
    Field(Effect.glint, 8, 67, 7, 29, 34),
    Field(Effect.cascade, 5, 82, 50, 3, 12),
  ], aspect: 774 / 482),
  'grove': Scenery([
    Field(Effect.cascade, 8, 36, 48, 4, 20),
    Field(Effect.cascade, 10, 64, 62, 5, 21),
    Field(Effect.cascade, 6, 48, 36, 3, 18),
    Field(Effect.butterfly, 2, 9, 46, 41, 28),
    _pollen,
    Field(Effect.leaf, 5, 0, 0, 90, 80),
  ], aspect: 766 / 486),
  'harbor': Scenery([
    Field(Effect.ripple, 23, 20, 74, 61, 11),
    Field(Effect.lantern, 1, 16, 18, 0, 0),
    Field(Effect.lantern, 1, 11, 32, 0, 0),
    Field(Effect.cloud, 4, 12, 4, 65, 34),
    Field(Effect.petal, 5, 0, 0, 69, 78),
  ], aspect: 766 / 486),
  'village': Scenery([
    Field(Effect.leaf, 13, 6, 1, 86, 93),
    Field(Effect.lantern, 1, 9, 36, 0, 0),
    Field(Effect.lantern, 1, 83, 18, 0, 0, scale: 1.5),
    Field(Effect.cascade, 6, 38, 67, 7, 8),
    Field(Effect.ripple, 10, 41, 76, 35, 4),
  ], aspect: 766 / 486),
  'beach': Scenery([
    Field(Effect.cloud, 5, 0, 0, 95, 29),
    Field(Effect.ripple, 10, 11, 61, 29, 5),
    Field(Effect.lantern, 1, 43, 29, 0, 0),
    Field(Effect.butterfly, 2, 24, 68, 50, 19),
    _pollen,
  ], aspect: 750 / 498),
  'meadow': Scenery([
    Field(Effect.lantern, 1, 19, 22, 0, 0),
    Field(Effect.lantern, 1, 56, 11, 0, 0),
    Field(Effect.butterfly, 3, 11, 46, 70, 38),
    _pollen,
    Field(Effect.petal, 6, 0, 0, 94, 86),
  ], aspect: 750 / 498),
  'snow': Scenery([
    _snow,
    Field(Effect.smoke, 4, 26, 1, 3, 15),
    Field(Effect.lantern, 1, 52, 36, 0, 0),
    Field(Effect.lantern, 1, 81, 41, 0, 0),
    Field(Effect.glint, 7, 5, 64, 90, 26),
  ], aspect: 750 / 498),
  'storybook': Scenery([
    Field(Effect.magic, 6, 15, 18, 64, 59),
    Field(Effect.glint, 14, 2, 5, 94, 75),
    Field(Effect.lantern, 1, 40, 30, 0, 0),
    Field(Effect.butterfly, 2, 19, 63, 63, 19, speed: .75),
  ], aspect: 750 / 498),
  'airmail': Scenery([
    Field(Effect.cloud, 5, 32, 9, 65, 39),
    Field(Effect.ripple, 10, 35, 53, 23, 11),
    Field(Effect.cascade, 5, 29, 55, 3, 9),
    Field(Effect.glint, 8, 1, 17, 83, 36),
  ], aspect: 756 / 500),
  'banquet': Scenery([
    Field(Effect.ripple, 14, 48, 62, 32, 12),
    Field(Effect.lantern, 1, 40, 20, 0, 0, scale: 1.6),
    Field(Effect.petal, 7, 0, 2, 72, 69),
    Field(Effect.cloud, 2, 27, 4, 41, 10),
  ], aspect: 756 / 500),
  'caramel': Scenery([
    Field(Effect.sand, 15, 1, 16, 98, 61),
    Field(Effect.glint, 10, 23, 7, 56, 44),
    Field(Effect.lantern, 1, 65, 43, 0, 0, scale: 1.3),
  ], aspect: 756 / 500),
  'clockport': Scenery([
    Field(Effect.ripple, 18, 24, 61, 58, 10),
    Field(Effect.glint, 10, 1, 9, 91, 56),
    Field(Effect.cloud, 3, 35, 6, 48, 14),
    Field(Effect.lantern, 1, 25, 16, 0, 0, scale: 1.4),
  ], aspect: 756 / 500),
  'cosyvillage': Scenery([
    Field(Effect.smoke, 4, 6, 13, 2, 14),
    Field(Effect.cloud, 4, 20, 4, 62, 16),
    Field(Effect.ripple, 9, 30, 62, 22, 9),
    Field(Effect.petal, 6, 5, 24, 86, 54),
  ], aspect: 756 / 500),
  'dockworks': Scenery([
    Field(Effect.cloud, 4, 35, 2, 57, 29),
    Field(Effect.ripple, 9, 30, 58, 23, 5),
    Field(Effect.glint, 8, 5, 21, 86, 43),
  ], aspect: 756 / 500),
  'dreamstack': Scenery([
    Field(Effect.magic, 7, 33, 8, 53, 58),
    Field(Effect.glint, 17, 1, 1, 96, 66),
    Field(Effect.cascade, 8, 66, 44, 4, 13),
    Field(Effect.cloud, 4, 30, 47, 61, 24),
  ], aspect: 756 / 500),
  'echoes': Scenery([
    Field(Effect.ripple, 12, 1, 60, 41, 11),
    Field(Effect.glint, 14, 2, 0, 59, 35),
    Field(Effect.lantern, 1, 13, 14, 0, 0),
    Field(Effect.lantern, 1, 32, 7, 0, 0, scale: 1.4),
  ], aspect: 756 / 500),
  'exchange': Scenery([
    Field(Effect.cascade, 9, 35, 45, 4, 14),
    Field(Effect.glint, 9, 6, 25, 86, 55),
    Field(Effect.lantern, 1, 54, 53, 0, 0),
  ], aspect: 756 / 500),
  'greenheart': Scenery([
    Field(Effect.pollen, 17, 10, 5, 78, 71),
    Field(Effect.cascade, 8, 68, 55, 9, 10),
    Field(Effect.butterfly, 2, 25, 58, 47, 15),
    Field(Effect.leaf, 6, 8, 0, 89, 80),
  ], aspect: 756 / 500),
  'honor': Scenery([
    Field(Effect.ripple, 11, 36, 61, 39, 8),
    Field(Effect.petal, 13, 2, 6, 97, 71),
    Field(Effect.cloud, 3, 28, 3, 35, 18),
  ], aspect: 756 / 500),
  'labyrinth': Scenery([
    Field(Effect.sand, 21, 3, 32, 96, 53),
    Field(Effect.glint, 9, 19, 5, 58, 43),
    Field(Effect.ripple, 7, 71, 64, 18, 7),
  ], aspect: 756 / 500),
  'lanternhouse': Scenery([
    Field(Effect.ember, 7, 15, 31, 9, 20),
    Field(Effect.lantern, 1, 19, 48, 0, 0, scale: 1.9),
    Field(Effect.glint, 11, 12, 5, 79, 72),
    Field(Effect.cascade, 14, 72, 20, 17, 34),
  ], aspect: 756 / 500),
  'mint': Scenery([
    Field(Effect.pollen, 14, 2, 8, 94, 69),
    Field(Effect.cascade, 9, 76, 29, 3, 14),
    Field(Effect.butterfly, 2, 16, 35, 56, 23),
    Field(Effect.ripple, 6, 60, 33, 11, 5),
  ], aspect: 756 / 500),
  'moonbear': Scenery([
    Field(Effect.magic, 6, 9, 9, 59, 46),
    Field(Effect.glint, 22, 17, 2, 76, 52),
    Field(Effect.cloud, 3, 35, 43, 47, 14),
  ], aspect: 756 / 500),
  'observatory': Scenery([
    Field(Effect.glint, 24, 11, 1, 87, 41),
    Field(Effect.magic, 7, 23, 5, 44, 31),
    Field(Effect.magic, 1, 64, 20, 0, 0, scale: 1.8),
  ], aspect: 756 / 500),
  'patchwork': Scenery([
    Field(Effect.ripple, 14, 35, 39, 24, 17),
    Field(Effect.cloud, 3, 15, 1, 48, 26),
    Field(Effect.petal, 10, 8, 1, 75, 63),
  ], aspect: 756 / 500),
  'peaklet': Scenery([
    Field(Effect.flurry, 28, 1, 0, 98, 92),
    Field(Effect.cloud, 3, 5, 3, 47, 21),
    Field(Effect.glint, 6, 34, 47, 51, 24),
  ], aspect: 756 / 500),
  'penny': Scenery([
    Field(Effect.glint, 15, 9, 16, 73, 43),
    Field(Effect.magic, 3, 38, 29, 24, 13),
    Field(Effect.lantern, 1, 38, 49, 0, 0),
    Field(Effect.lantern, 1, 70, 49, 0, 0),
  ], aspect: 756 / 500),
  'physic': Scenery([
    Field(Effect.pollen, 13, 1, 3, 94, 81),
    Field(Effect.cascade, 7, 52, 46, 4, 12),
    Field(Effect.glint, 10, 9, 22, 78, 36),
    Field(Effect.butterfly, 2, 24, 39, 53, 24),
  ], aspect: 756 / 500),
  'prismatic': Scenery([
    Field(Effect.bubble, 17, 8, 11, 84, 78),
    Field(Effect.magic, 8, 13, 14, 75, 58),
    Field(Effect.glint, 10, 1, 26, 96, 37),
    Field(Effect.ripple, 7, 19, 1, 54, 7),
  ], aspect: 756 / 500),
  'puzzles': Scenery([
    Field(Effect.sand, 10, 12, 20, 71, 58),
    Field(Effect.ripple, 9, 29, 53, 19, 13),
    Field(Effect.cloud, 4, 0, 0, 76, 25),
    Field(Effect.glint, 7, 28, 3, 62, 46),
  ], aspect: 756 / 500),
  'rainreef': Scenery([
    Field(Effect.bubble, 21, 0, 6, 96, 75),
    Field(Effect.magic, 6, 13, 10, 81, 53),
    Field(Effect.glint, 12, 8, 3, 87, 73),
  ], aspect: 756 / 500),
  'rainwood': Scenery([
    Field(Effect.cascade, 30, 10, 0, 76, 63),
    Field(Effect.cascade, 9, 18, 51, 9, 16),
    Field(Effect.ripple, 9, 26, 69, 36, 4),
    Field(Effect.lantern, 1, 75, 43, 0, 0),
  ], aspect: 756 / 500),
  'regalia': Scenery([
    Field(Effect.glint, 13, 1, 6, 95, 56),
    Field(Effect.petal, 6, 11, 3, 84, 73),
    Field(Effect.lantern, 1, 50, 12, 0, 0, scale: 1.8),
  ], aspect: 756 / 500),
  'seasong': Scenery([
    Field(Effect.glint, 10, 18, 15, 74, 48),
    Field(Effect.magic, 5, 19, 36, 56, 19),
    Field(Effect.ripple, 10, 67, 52, 24, 9),
  ], aspect: 756 / 500),
  'shortcake': Scenery([
    Field(Effect.cloud, 3, 34, 8, 56, 19),
    Field(Effect.ripple, 10, 52, 65, 41, 9),
    Field(Effect.lantern, 1, 54, 42, 0, 0, scale: 1.3),
    Field(Effect.petal, 6, 4, 0, 89, 72),
  ], aspect: 756 / 500),
  'silkshore': Scenery([
    Field(Effect.petal, 7, 20, 5, 65, 51),
    Field(Effect.glint, 10, 13, 15, 79, 66),
    Field(Effect.ripple, 7, 46, 49, 14, 5),
  ], aspect: 756 / 500),
  'teacottage': Scenery([
    Field(Effect.smoke, 5, 18, 0, 4, 18),
    Field(Effect.lantern, 1, 28, 51, 0, 0, scale: 1.45),
    Field(Effect.glint, 12, 14, 5, 74, 61),
  ], aspect: 756 / 500),
  'toydocks': Scenery([
    Field(Effect.cloud, 3, 0, 2, 63, 18),
    Field(Effect.ripple, 11, 37, 44, 30, 10),
    Field(Effect.lantern, 1, 93, 26, 0, 0),
    Field(Effect.glint, 6, 27, 21, 49, 30),
  ], aspect: 756 / 500),
  'trial': Scenery([
    Field(Effect.flurry, 18, 2, 0, 96, 87),
    Field(Effect.cloud, 5, 15, 34, 71, 20),
    Field(Effect.glint, 9, 4, 2, 74, 40),
  ], aspect: 756 / 500),
  'warmwing': Scenery([
    Field(Effect.ember, 8, 57, 20, 18, 20),
    Field(Effect.lantern, 1, 66, 35, 0, 0, scale: 1.9),
    Field(Effect.glint, 10, 10, 17, 80, 46),
  ], aspect: 756 / 500),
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
  'bakery': Scenery([
    _petals,
    Field(Effect.lantern, 1, 87, 47, 0, 0),
    Field(Effect.ripple, 5, 54, 81, 16, 7),
  ], panel: true),
  'bazaar': Scenery([
    _sand,
    Field(Effect.lantern, 2, 7, 28, 10, 5),
    Field(Effect.glint, 6, 0, 15, 24, 48),
  ], panel: true),
  'beacon': Scenery([
    _sand,
    Field(Effect.lantern, 1, 20, 14, 0, 0, scale: 1.65),
    Field(Effect.ripple, 5, 21, 68, 13, 14),
  ], panel: true),
  'brook': Scenery([
    _pollen,
    Field(Effect.cascade, 6, 80, 4, 7, 24),
    Field(Effect.ripple, 7, 66, 27, 25, 44),
    Field(Effect.butterfly, 2, 7, 21, 24, 43),
  ], panel: true),
  'canopy': Scenery([
    _leaves,
    Field(Effect.pollen, 10, 2, 11, 92, 74),
    Field(Effect.lantern, 1, 18, 18, 0, 0),
    Field(Effect.butterfly, 1, 63, 18, 25, 40),
  ], panel: true),
  'citadel': Scenery([
    _stars,
    Field(Effect.ember, 5, 23, 22, 9, 23),
    Field(Effect.lantern, 1, 30, 47, 0, 0),
    Field(Effect.lantern, 1, 31, 76, 0, 0),
  ], panel: true),
  'clock': Scenery([
    _petals,
    Field(Effect.glint, 5, 7, 13, 14, 11),
    Field(Effect.ripple, 4, 9, 80, 16, 8),
  ], panel: true),
  'cloth': Scenery([
    _leaves,
    Field(Effect.petal, 5, 64, 6, 28, 62),
    Field(Effect.pollen, 6, 2, 29, 21, 45),
  ], panel: true),
  'coral': Scenery([
    _shoals,
    Field(Effect.bubble, 8, 6, 6, 26, 75),
    Field(Effect.glint, 5, 6, 11, 22, 14),
  ], panel: true),
  'foundry': Scenery([
    _sparks,
    Field(Effect.lantern, 1, 16, 22, 0, 0, scale: 1.6),
    Field(Effect.smoke, 5, 6, 0, 9, 19),
    Field(Effect.lantern, 1, 9, 85, 0, 0),
  ], panel: true),
  'glacier': Scenery([
    _frost,
    Field(Effect.glint, 8, 1, 5, 29, 71),
    Field(Effect.magic, 2, 80, 5, 14, 32),
  ], panel: true),
  'guardian': Scenery([
    _pollen,
    Field(Effect.leaf, 5, 12, 0, 73, 83),
    Field(Effect.magic, 3, 2, 58, 16, 11),
    Field(Effect.butterfly, 1, 62, 47, 24, 26),
  ], panel: true),
  'lava': Scenery([
    _sparks,
    Field(Effect.lantern, 1, 82, 26, 0, 0, scale: 1.9),
    Field(Effect.glint, 5, 77, 30, 18, 42),
    Field(Effect.ember, 5, 70, 53, 24, 32),
  ], panel: true),
  'library': Scenery([
    _crystals,
    Field(Effect.lantern, 1, 14, 44, 0, 0),
    Field(Effect.lantern, 1, 87, 40, 0, 0),
    Field(Effect.glint, 6, 2, 12, 20, 61),
  ], panel: true),
  'lodge': Scenery([
    _frost,
    Field(Effect.lantern, 1, 13, 18, 0, 0),
    Field(Effect.lantern, 1, 85, 61, 0, 0),
    Field(Effect.smoke, 4, 86, 35, 5, 18),
  ], panel: true),
  'market': Scenery([
    _sand,
    Field(Effect.leaf, 5, 66, 2, 32, 56),
    Field(Effect.pollen, 6, 1, 33, 18, 43),
  ], panel: true),
  'mill': Scenery([
    _leaves,
    Field(Effect.butterfly, 2, 56, 24, 29, 37),
    Field(Effect.lantern, 1, 81, 54, 0, 0),
    Field(Effect.cascade, 4, 77, 81, 7, 8),
  ], panel: true),
  'oasis': Scenery([
    _sand,
    Field(Effect.cascade, 4, 13, 13, 6, 8),
    Field(Effect.ripple, 5, 5, 20, 26, 6),
    Field(Effect.leaf, 3, 3, 12, 20, 42),
  ], panel: true),
  'orrery': Scenery([
    _stars,
    Field(Effect.magic, 3, 9, 39, 15, 11),
    Field(Effect.lantern, 1, 16, 45, 0, 0),
  ], panel: true),
  'portal': Scenery([
    _crystals,
    Field(Effect.magic, 1, 92, 50, 0, 0, speed: .7, scale: 2.8),
    Field(Effect.cascade, 5, 83, 63, 5, 14),
    Field(Effect.glint, 5, 67, 22, 21, 19),
  ], panel: true),
  'railway': Scenery([
    _frost,
    Field(Effect.smoke, 6, 74, 61, 5, 13),
    Field(Effect.lantern, 1, 80, 66, 0, 0),
    Field(Effect.glint, 5, 73, 21, 14, 11),
  ], panel: true),
  'sails': Scenery([
    _shoals,
    Field(Effect.glint, 8, 22, 15, 60, 59),
    Field(Effect.ripple, 6, 7, 38, 25, 15),
  ], panel: true),
  'shipyard': Scenery([
    _shoals,
    Field(Effect.lantern, 1, 15, 39, 0, 0),
    Field(Effect.ripple, 7, 28, 16, 29, 61),
  ], panel: true),
  'sphinx': Scenery([
    _sand,
    Field(Effect.glint, 5, 70, 35, 22, 35),
    Field(Effect.sand, 7, 2, 69, 96, 16, speed: 1.4),
  ], panel: true),
  'aerodrome': Scenery([
    _shoals,
    Field(Effect.lantern, 1, 25, 59, 0, 0),
    Field(Effect.glint, 7, 4, 5, 29, 31),
  ], panel: true),
  'apiary': Scenery([
    _pollen,
    Field(Effect.butterfly, 1, 3, 38, 27, 35),
    Field(Effect.glint, 4, 77, 41, 19, 21),
  ], panel: true),
  'bobbin': Scenery([
    _pollen,
    Field(Effect.glint, 10, 2, 12, 21, 64),
    Field(Effect.butterfly, 1, 74, 62, 26, 17),
  ], panel: true),
  'carillon': Scenery([
    _petals,
    Field(Effect.lantern, 1, 18, 18, 0, 0),
    Field(Effect.lantern, 1, 18, 41, 0, 0),
    Field(Effect.glint, 4, 89, 21, 10, 15),
    Field(Effect.ripple, 4, 84, 65, 14, 6),
  ], panel: true),
  'compass': Scenery([
    _shoals,
    Field(Effect.glint, 6, 1, 41, 21, 17),
    Field(Effect.glint, 7, 75, 49, 23, 15),
  ], panel: true),
  'elixir': Scenery([
    _pollen,
    Field(Effect.magic, 5, 5, 43, 9, 9),
    Field(Effect.bubble, 4, 17, 29, 8, 15),
  ], panel: true),
  'ferry': Scenery([
    _leaves,
    Field(Effect.smoke, 3, 5, 29, 6, 9),
    Field(Effect.ripple, 8, 2, 69, 17, 14),
  ], panel: true),
  'hearth': Scenery([
    _petals,
    Field(Effect.lantern, 1, 14, 43, 0, 0, scale: 1.7),
    Field(Effect.butterfly, 2, 63, 39, 24, 35),
  ], panel: true),
  'herbalist': Scenery([
    _leaves,
    Field(Effect.lantern, 1, 17, 39, 0, 0, scale: 1.8),
    Field(Effect.butterfly, 2, 57, 38, 31, 30),
  ], panel: true),
  'indigo': Scenery([
    _leaves,
    Field(Effect.ripple, 5, 75, 42, 20, 5),
    Field(Effect.ripple, 5, 78, 56, 19, 3),
    Field(Effect.ripple, 4, 82, 68, 14, 3),
  ], panel: true),
  'kitchen': Scenery([
    _pollen,
    Field(Effect.ember, 5, 0, 33, 11, 14),
    Field(Effect.smoke, 4, 14, 23, 8, 12),
  ], panel: true),
  'lagoon': Scenery([
    _shoals,
    Field(Effect.cascade, 7, 92, 11, 4, 16),
    Field(Effect.cascade, 5, 85, 56, 4, 15),
    Field(Effect.bubble, 6, 14, 48, 28, 31),
  ], panel: true),
  'owlgate': Scenery([
    _leaves,
    Field(Effect.glint, 4, 7, 18, 19, 15),
    Field(Effect.butterfly, 1, 68, 35, 25, 38),
  ], panel: true),
  'pottery': Scenery([
    _sparks,
    Field(Effect.smoke, 5, 13, 27, 5, 19),
    Field(Effect.butterfly, 1, 70, 24, 28, 32),
  ], panel: true),
  'quayside': Scenery([
    _pollen,
    Field(Effect.lantern, 1, 17, 52, 0, 0),
    Field(Effect.lantern, 1, 17, 74, 0, 0),
    Field(Effect.glint, 6, 3, 36, 15, 9),
  ], panel: true),
  'spring': Scenery([
    _petals,
    Field(Effect.cascade, 7, 81, 25, 6, 20),
    Field(Effect.ripple, 8, 64, 50, 31, 11),
    Field(Effect.smoke, 3, 65, 38, 13, 12),
  ], panel: true),
  'velvet': Scenery([
    _petals,
    Field(Effect.lantern, 1, 27, 29, 0, 0),
    Field(Effect.glint, 6, 3, 46, 22, 27),
  ], panel: true),
  'willow': Scenery([
    _pollen,
    Field(Effect.cascade, 7, 10, 43, 5, 9),
    Field(Effect.ripple, 6, 5, 52, 22, 7),
    Field(Effect.lantern, 1, 80, 23, 0, 0),
    Field(Effect.lantern, 1, 84, 35, 0, 0),
    Field(Effect.lantern, 1, 86, 47, 0, 0),
  ], panel: true),
  'auction': Scenery([
    _petals,
    Field(Effect.glint, 6, 72, 37, 19, 19),
  ], panel: true),
  'basecamp': Scenery([
    _frost,
    Field(Effect.smoke, 4, 5, 10, 9, 14),
    Field(Effect.lantern, 1, 15, 42, 0, 0, scale: 1.7),
  ], panel: true),
  'cable': Scenery([
    _frost,
    Field(Effect.glint, 8, 72, 16, 25, 51),
  ], panel: true),
  'caravan': Scenery([
    _leaves,
    Field(Effect.glint, 7, 6, 27, 23, 33),
    Field(Effect.butterfly, 1, 71, 6, 20, 27),
  ], panel: true),
  'comet': Scenery([
    _crystals,
    Field(Effect.glint, 13, 5, 6, 82, 59),
    Field(Effect.magic, 1, 78, 33, 0, 0, scale: 2),
  ], panel: true),
  'cosmos': Scenery([
    _stars,
    Field(Effect.magic, 4, 7, 18, 13, 26),
    Field(Effect.magic, 2, 74, 39, 16, 16),
  ], panel: true),
  'dhow': Scenery([
    _sand,
    Field(Effect.glint, 6, 67, 43, 25, 15),
    Field(Effect.petal, 3, 76, 9, 18, 63),
  ], panel: true),
  'drydock': Scenery([
    _sand,
    Field(Effect.glint, 8, 69, 4, 26, 33),
    Field(Effect.leaf, 4, 2, 2, 20, 52),
  ], panel: true),
  'echo': Scenery([
    _shoals,
    Field(Effect.cascade, 7, 94, 30, 4, 14),
    Field(Effect.cascade, 8, 89, 58, 7, 14),
    Field(Effect.glint, 4, 1, 15, 24, 16),
  ], panel: true),
  'ink': Scenery([
    _crystals,
    Field(Effect.magic, 3, 73, 43, 24, 14),
    Field(Effect.glint, 4, 3, 35, 16, 16),
  ], panel: true),
  'joust': Scenery([
    _petals,
    Field(Effect.glint, 6, 2, 52, 22, 19),
  ], panel: true),
  'kites': Scenery([
    _sand,
    Field(Effect.glint, 5, 72, 17, 22, 31),
  ], panel: true),
  'letters': Scenery([
    _shoals,
    Field(Effect.glint, 4, 1, 62, 15, 11),
    Field(Effect.bubble, 3, 70, 64, 14, 12),
  ], panel: true),
  'peak': Scenery([
    _frost,
    Field(Effect.glint, 4, 74, 46, 21, 12),
    Field(Effect.glint, 4, 7, 58, 19, 21),
  ], panel: true),
  'ropes': Scenery([
    _sand,
    Field(Effect.lantern, 1, 13, 45, 0, 0, scale: 1.5),
    Field(Effect.glint, 4, 3, 52, 17, 7),
  ], panel: true),
  'rose': Scenery([
    _petals,
    Field(Effect.cascade, 5, 18, 43, 5, 20),
    Field(Effect.ripple, 6, 3, 65, 26, 4),
    Field(Effect.butterfly, 2, 66, 19, 23, 49),
  ], panel: true),
  'sawmill': Scenery([
    _pollen,
    Field(Effect.sand, 7, 5, 40, 24, 26),
    Field(Effect.glint, 5, 2, 41, 17, 14),
  ], panel: true),
  'scrolls': Scenery([
    _leaves,
    Field(Effect.lantern, 1, 77, 24, 0, 0, scale: 1.6),
    Field(Effect.glint, 6, 10, 18, 12, 46),
  ], panel: true),
  'semaphore': Scenery([
    _shoals,
    Field(Effect.lantern, 1, 10, 25, 0, 0),
    Field(Effect.glint, 5, 64, 59, 29, 21),
  ], panel: true),
  'stargazer': Scenery([
    _stars,
    Field(Effect.magic, 5, 24, 14, 53, 53),
    Field(Effect.lantern, 1, 92, 36, 0, 0, scale: 1.6),
  ], panel: true),
  'sundial': Scenery([
    _sand,
    Field(Effect.glint, 6, 0, 37, 26, 21),
    Field(Effect.magic, 1, 89, 48, 0, 0, scale: 1.2),
  ], panel: true),
  'throne': Scenery([
    _stars,
    Field(Effect.glint, 6, 1, 41, 21, 7),
    Field(Effect.petal, 5, 55, 4, 41, 69),
  ], panel: true),
  'treasury': Scenery([
    _stars,
    Field(Effect.glint, 7, 76, 40, 23, 31),
    Field(Effect.butterfly, 1, 68, 4, 22, 16),
  ], panel: true),
  'zodiac': Scenery([
    _stars,
    Field(Effect.magic, 1, 9, 43, 0, 0, scale: 1.9),
    Field(Effect.magic, 7, 14, 31, 61, 22),
  ], panel: true),
};

const kidPanels = <String, Scenery>{
  'bakery': Scenery([
    _petals,
    Field(Effect.lantern, 1, 92, 18, 0, 0),
    Field(Effect.butterfly, 2, 20, 33, 47, 34),
  ], panel: true),
  'bazaar': Scenery([
    _sand,
    Field(Effect.lantern, 1, 20, 29, 0, 0),
    Field(Effect.glint, 5, 7, 51, 24, 14),
  ], panel: true),
  'beacon': Scenery([
    _pollen,
    Field(Effect.lantern, 1, 20, 12, 0, 0, scale: 1.5),
    Field(Effect.ripple, 7, 8, 67, 23, 18),
  ], panel: true),
  'brook': Scenery([
    _petals,
    Field(Effect.cascade, 7, 6, 7, 9, 27),
    Field(Effect.ripple, 6, 1, 34, 22, 14),
    Field(Effect.butterfly, 2, 60, 10, 29, 56),
  ], panel: true),
  'canopy': Scenery([
    _pollen,
    Field(Effect.butterfly, 2, 8, 8, 26, 61),
    Field(Effect.lantern, 1, 13, 18, 0, 0),
    Field(Effect.lantern, 1, 87, 58, 0, 0),
  ], panel: true),
  'citadel': Scenery([
    _petals,
    Field(Effect.glint, 6, 1, 7, 22, 28),
    Field(Effect.butterfly, 2, 56, 25, 29, 42),
  ], panel: true),
  'clock': Scenery([
    _petals,
    Field(Effect.ripple, 7, 4, 64, 24, 21),
    Field(Effect.lantern, 1, 88, 30, 0, 0),
    Field(Effect.glint, 4, 7, 21, 18, 9),
  ], panel: true),
  'cloth': Scenery([
    _pollen,
    Field(Effect.petal, 5, 0, 3, 35, 76),
    Field(Effect.butterfly, 1, 65, 34, 24, 39),
  ], panel: true),
  'coral': Scenery([
    _shoals,
    Field(Effect.bubble, 11, 12, 4, 76, 79),
    Field(Effect.glint, 5, 0, 38, 24, 24),
  ], panel: true),
  'foundry': Scenery([
    _pollen,
    Field(Effect.lantern, 1, 17, 16, 0, 0),
    Field(Effect.glint, 7, 76, 10, 19, 55),
  ], panel: true),
  'glacier': Scenery([
    _frost,
    Field(Effect.lantern, 1, 17, 37, 0, 0),
    Field(Effect.glint, 7, 4, 15, 29, 66),
  ], panel: true),
  'guardian': Scenery([
    _petals,
    Field(Effect.magic, 4, 3, 59, 20, 13),
    Field(Effect.glint, 6, 70, 58, 24, 14),
    Field(Effect.butterfly, 2, 58, 13, 31, 47),
  ], panel: true),
  'lava': Scenery([
    _petals,
    Field(Effect.glint, 7, 69, 56, 27, 29),
    Field(Effect.butterfly, 2, 28, 12, 54, 36),
  ], panel: true),
  'library': Scenery([
    _crystals,
    Field(Effect.lantern, 1, 11, 13, 0, 0),
    Field(Effect.lantern, 1, 89, 16, 0, 0),
    Field(Effect.glint, 6, 2, 29, 19, 36),
  ], panel: true),
  'lodge': Scenery([
    _frost,
    Field(Effect.lantern, 1, 15, 14, 0, 0),
    Field(Effect.lantern, 1, 15, 63, 0, 0),
    Field(Effect.smoke, 3, 21, 35, 4, 16),
  ], panel: true),
  'market': Scenery([
    _pollen,
    Field(Effect.butterfly, 2, 6, 15, 25, 64),
    Field(Effect.leaf, 5, 66, 5, 32, 71),
  ], panel: true),
  'mill': Scenery([
    _pollen,
    Field(Effect.petal, 7, 1, 0, 33, 71),
    Field(Effect.butterfly, 2, 50, 21, 35, 54),
  ], panel: true),
  'oasis': Scenery([
    _sand,
    Field(Effect.cascade, 4, 4, 18, 8, 11),
    Field(Effect.ripple, 6, 2, 28, 22, 7),
    Field(Effect.bubble, 4, 75, 37, 19, 26),
  ], panel: true),
  'orrery': Scenery([
    _stars,
    Field(Effect.magic, 3, 8, 41, 16, 9),
    Field(Effect.lantern, 1, 24, 27, 0, 0),
  ], panel: true),
  'portal': Scenery([
    _stars,
    Field(Effect.magic, 5, 79, 15, 15, 17),
    Field(Effect.petal, 5, 10, 0, 65, 76),
  ], panel: true),
  'railway': Scenery([
    _frost,
    Field(Effect.smoke, 5, 61, 29, 8, 17),
    Field(Effect.lantern, 1, 68, 59, 0, 0),
    Field(Effect.lantern, 1, 85, 8, 0, 0),
  ], panel: true),
  'sails': Scenery([
    _shoals,
    Field(Effect.glint, 5, 14, 11, 54, 67),
    Field(Effect.bubble, 6, 15, 24, 18, 48),
  ], panel: true),
  'shipyard': Scenery([
    _shoals,
    Field(Effect.ripple, 7, 18, 66, 56, 15),
    Field(Effect.bubble, 5, 14, 18, 17, 39),
  ], panel: true),
  'sphinx': Scenery([
    _sand,
    Field(Effect.glint, 5, 65, 8, 28, 21),
    Field(Effect.butterfly, 1, 11, 31, 32, 37),
  ], panel: true),
  'aerodrome': Scenery([
    _shoals,
    Field(Effect.bubble, 6, 63, 40, 13, 19),
    Field(Effect.glint, 4, 1, 20, 15, 17),
  ], panel: true),
  'apiary': Scenery([
    _pollen,
    Field(Effect.butterfly, 2, 7, 21, 24, 38),
    Field(Effect.lantern, 1, 84, 23, 0, 0),
    Field(Effect.lantern, 1, 94, 38, 0, 0),
  ], panel: true),
  'bobbin': Scenery([
    _petals,
    Field(Effect.glint, 4, 70, 38, 23, 15),
    Field(Effect.butterfly, 1, 2, 66, 24, 13),
  ], panel: true),
  'carillon': Scenery([
    _pollen,
    Field(Effect.lantern, 1, 12, 70, 0, 0, scale: 1.3),
    Field(Effect.glint, 4, 75, 22, 19, 16),
  ], panel: true),
  'compass': Scenery([
    _shoals,
    Field(Effect.glint, 6, 66, 20, 34, 16),
    Field(Effect.bubble, 4, 6, 34, 17, 31),
  ], panel: true),
  'elixir': Scenery([
    _pollen,
    Field(Effect.magic, 4, 75, 29, 19, 11),
    Field(Effect.glint, 4, 72, 54, 14, 18),
  ], panel: true),
  'ferry': Scenery([
    _petals,
    Field(Effect.ripple, 5, 74, 69, 18, 7),
    Field(Effect.glint, 5, 12, 25, 12, 34),
  ], panel: true),
  'hearth': Scenery([
    _pollen,
    Field(Effect.lantern, 1, 9, 51, 0, 0, scale: 1.7),
    Field(Effect.glint, 4, 65, 43, 21, 18),
  ], panel: true),
  'herbalist': Scenery([
    _pollen,
    Field(Effect.butterfly, 2, 60, 29, 16, 35),
    Field(Effect.glint, 6, 69, 43, 21, 23),
  ], panel: true),
  'indigo': Scenery([
    _pollen,
    Field(Effect.glint, 4, 76, 55, 16, 15),
    Field(Effect.petal, 5, 4, 0, 19, 38),
  ], panel: true),
  'kitchen': Scenery([
    _petals,
    Field(Effect.smoke, 4, 59, 10, 6, 16),
    Field(Effect.lantern, 1, 90, 38, 0, 0),
    Field(Effect.butterfly, 1, 3, 33, 23, 27),
  ], panel: true),
  'lagoon': Scenery([
    _shoals,
    Field(Effect.bubble, 6, 11, 9, 15, 16),
    Field(Effect.glint, 6, 70, 34, 25, 27),
  ], panel: true),
  'owlgate': Scenery([
    _pollen,
    Field(Effect.lantern, 1, 6, 25, 0, 0),
    Field(Effect.lantern, 1, 11, 49, 0, 0),
    Field(Effect.lantern, 1, 9, 71, 0, 0),
  ], panel: true),
  'pottery': Scenery([
    _petals,
    Field(Effect.glint, 4, 67, 15, 19, 14),
    Field(Effect.butterfly, 1, 12, 34, 23, 23),
  ], panel: true),
  'quayside': Scenery([
    _leaves,
    Field(Effect.lantern, 1, 83, 24, 0, 0, scale: 1.6),
    Field(Effect.glint, 5, 12, 38, 14, 22),
  ], panel: true),
  'spring': Scenery([
    _petals,
    Field(Effect.smoke, 3, 15, 16, 8, 11),
    Field(Effect.butterfly, 1, 69, 22, 21, 44),
  ], panel: true),
  'velvet': Scenery([
    _petals,
    Field(Effect.glint, 6, 0, 33, 29, 25),
    Field(Effect.butterfly, 1, 64, 5, 24, 29),
  ], panel: true),
  'willow': Scenery([
    _petals,
    Field(Effect.cascade, 6, 86, 19, 9, 8),
    Field(Effect.cascade, 5, 74, 30, 9, 8),
    Field(Effect.ripple, 6, 70, 55, 19, 6),
  ], panel: true),
  'auction': Scenery([
    _pollen,
    Field(Effect.glint, 4, 6, 53, 21, 22),
  ], panel: true),
  'basecamp': Scenery([
    _frost,
    Field(Effect.lantern, 1, 27, 61, 0, 0, scale: 1.6),
    Field(Effect.ember, 4, 23, 49, 11, 12),
  ], panel: true),
  'cable': Scenery([
    _frost,
    Field(Effect.glint, 6, 69, 29, 19, 16),
  ], panel: true),
  'caravan': Scenery([
    _petals,
    Field(Effect.glint, 7, 64, 36, 31, 21),
  ], panel: true),
  'comet': Scenery([
    _crystals,
    Field(Effect.glint, 7, 13, 12, 18, 19),
    Field(Effect.ember, 4, 79, 55, 11, 9),
  ], panel: true),
  'cosmos': Scenery([
    _stars,
    Field(Effect.glint, 5, 81, 21, 18, 44),
    Field(Effect.magic, 1, 11, 50, 0, 0, scale: 1.3),
  ], panel: true),
  'dhow': Scenery([
    _sand,
    Field(Effect.petal, 4, 2, 8, 22, 61),
    Field(Effect.glint, 4, 75, 52, 22, 9),
  ], panel: true),
  'drydock': Scenery([
    _sand,
    Field(Effect.smoke, 4, 8, 12, 5, 16),
    Field(Effect.ripple, 5, 3, 69, 23, 8),
  ], panel: true),
  'echo': Scenery([
    _shoals,
    Field(Effect.glint, 6, 8, 26, 18, 15),
    Field(Effect.bubble, 6, 65, 22, 14, 18),
  ], panel: true),
  'ink': Scenery([
    _crystals,
    Field(Effect.glint, 5, 71, 52, 17, 8),
    Field(Effect.magic, 3, 2, 42, 17, 13),
  ], panel: true),
  'joust': Scenery([
    _petals,
    Field(Effect.glint, 4, 2, 43, 18, 21),
  ], panel: true),
  'kites': Scenery([
    _sand,
    Field(Effect.glint, 5, 69, 43, 21, 17),
  ], panel: true),
  'letters': Scenery([
    _shoals,
    Field(Effect.ripple, 4, 62, 54, 25, 5),
    Field(Effect.bubble, 4, 24, 51, 11, 19),
  ], panel: true),
  'peak': Scenery([_frost, Field(Effect.glint, 6, 2, 41, 16, 21)], panel: true),
  'ropes': Scenery([
    _sand,
    Field(Effect.glint, 6, 68, 66, 21, 14),
  ], panel: true),
  'rose': Scenery([
    _petals,
    Field(Effect.butterfly, 1, 60, 14, 21, 24),
    Field(Effect.ripple, 6, 67, 65, 27, 6),
  ], panel: true),
  'sawmill': Scenery([
    _pollen,
    Field(Effect.glint, 5, 7, 48, 20, 18),
    Field(Effect.butterfly, 1, 12, 8, 21, 16),
  ], panel: true),
  'scrolls': Scenery([
    _petals,
    Field(Effect.glint, 4, 2, 28, 14, 33),
    Field(Effect.magic, 2, 76, 49, 19, 13),
  ], panel: true),
  'semaphore': Scenery([
    _shoals,
    Field(Effect.glint, 6, 2, 41, 17, 13),
    Field(Effect.bubble, 4, 76, 54, 13, 12),
  ], panel: true),
  'stargazer': Scenery([
    _stars,
    Field(Effect.lantern, 1, 9, 36, 0, 0),
    Field(Effect.magic, 3, 58, 26, 19, 16),
  ], panel: true),
  'sundial': Scenery([
    _sand,
    Field(Effect.glint, 6, 69, 54, 26, 7),
    Field(Effect.butterfly, 1, 2, 25, 24, 24),
  ], panel: true),
  'throne': Scenery([
    _stars,
    Field(Effect.petal, 4, 52, 3, 38, 46),
  ], panel: true),
  'treasury': Scenery([
    _stars,
    Field(Effect.glint, 5, 70, 49, 23, 17),
    Field(Effect.petal, 4, 8, 5, 46, 51),
  ], panel: true),
  'zodiac': Scenery([
    _stars,
    Field(Effect.magic, 5, 55, 54, 27, 9),
    Field(Effect.glint, 8, 1, 30, 32, 42),
  ], panel: true),
};
