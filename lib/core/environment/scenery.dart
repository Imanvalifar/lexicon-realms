/// Rectangles are percentages of the uncropped painting. Fields describe
/// independent additions only. Nothing here samples or moves painted pixels.
enum Effect {
  flurry, petal, leaf, butterfly, pollen, glint, ripple, cascade, bubble,
  smoke, sand, ember, lantern, magic, cloud,
}

class Field {
  const Field(this.effect, this.count, this.x, this.y, this.w, this.h,
      {this.speed = 1, this.scale = 1});

  final Effect effect;
  final int count;
  final double x, y, w, h, speed, scale;
}

class Scenery {
  const Scenery(this.fields, {this.aspect, this.panel = false});

  final List<Field> fields;
  final double? aspect;
  final bool panel;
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

/// Landscape profiles follow the physical proportions of the three source sets.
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
    _snow, Field(Effect.ripple, 16, 23, 66, 60, 12),
    Field(Effect.glint, 8, 67, 7, 29, 34),
    Field(Effect.cascade, 5, 82, 50, 3, 12),
  ], aspect: 774 / 482),
  'grove': Scenery([
    Field(Effect.cascade, 8, 36, 48, 4, 20),
    Field(Effect.cascade, 10, 64, 62, 5, 21),
    Field(Effect.cascade, 6, 48, 36, 3, 18),
    Field(Effect.butterfly, 2, 9, 46, 41, 28),
    _pollen, Field(Effect.leaf, 5, 0, 0, 90, 80),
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
    Field(Effect.butterfly, 2, 24, 68, 50, 19), _pollen,
  ], aspect: 750 / 498),
  'meadow': Scenery([
    Field(Effect.lantern, 1, 19, 22, 0, 0),
    Field(Effect.lantern, 1, 56, 11, 0, 0),
    Field(Effect.butterfly, 3, 11, 46, 70, 38),
    _pollen, Field(Effect.petal, 6, 0, 0, 94, 86),
  ], aspect: 750 / 498),
  'snow': Scenery([
    _snow, Field(Effect.smoke, 4, 26, 1, 3, 15),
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
};
