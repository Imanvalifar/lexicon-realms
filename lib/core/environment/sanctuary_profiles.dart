import 'scenery.dart';

/// Independently composed portrait and landscape scenes.
const sanctuaryProfiles = <String, Scenery>{
  'adult/realms/saffron': Scenery(
    [
      Field(Effect.glint, 18, 13, 1, 74, 24),
      Field(Effect.petal, 6, 5, 5, 88, 54),
      Field(Effect.ripple, 9, 36, 52, 57, 5),
      Field(Effect.cascade, 4, 89, 45, 2, 9),
    ],
    aspect: 2 / 3,
    focusX: .62,
    focusY: .24,
  ),
  'adult/realms/saffron_wide': Scenery(
    [
      Field(Effect.glint, 19, 14, 3, 82, 28),
      Field(Effect.petal, 7, 4, 1, 86, 57),
      Field(Effect.ripple, 19, 2, 60, 88, 6),
      Field(Effect.cascade, 6, 88, 47, 1, 16),
    ],
    aspect: 3 / 2,
    focusY: .32,
  ),
  'adult/realms/skydock': Scenery(
    [
      Field(Effect.cloud, 6, 3, 35, 89, 19),
      Field(Effect.glint, 10, 20, 9, 68, 28),
      Field(Effect.leaf, 5, 7, 31, 79, 37),
    ],
    aspect: 2 / 3,
    focusX: .62,
    focusY: .24,
  ),
  'adult/realms/skydock_wide': Scenery(
    [
      Field(Effect.cloud, 6, 2, 44, 87, 12),
      Field(Effect.glint, 13, 12, 10, 71, 38),
      Field(Effect.leaf, 4, 4, 32, 82, 36),
    ],
    aspect: 3 / 2,
    focusY: .32,
  ),
  'adult/realms/terrace': Scenery(
    [
      Field(Effect.petal, 8, 6, 0, 88, 68),
      Field(Effect.cloud, 3, 20, 6, 31, 14),
      Field(Effect.glint, 8, 39, 9, 44, 28),
      Field(Effect.ripple, 12, 5, 52, 86, 6),
      Field(Effect.cascade, 6, 72, 42, 2, 8),
    ],
    aspect: 2 / 3,
    focusX: .62,
    focusY: .24,
  ),
  'adult/realms/terrace_wide': Scenery(
    [
      Field(Effect.petal, 10, 2, 0, 95, 71),
      Field(Effect.glint, 8, 36, 4, 43, 28),
      Field(Effect.ripple, 19, 13, 58, 64, 8),
      Field(Effect.cascade, 5, 76, 40, 2, 13),
      Field(Effect.cascade, 6, 84, 18, 2, 19),
    ],
    aspect: 3 / 2,
    focusY: .32,
  ),
  'kid/realms/buttonberry': Scenery(
    [
      Field(Effect.pollen, 16, 3, 13, 90, 61),
      Field(Effect.petal, 6, 7, 1, 73, 60),
      Field(Effect.smoke, 4, 88, 34, 7, 8),
      Field(Effect.ripple, 8, 20, 51, 18, 5),
    ],
    aspect: 2 / 3,
    focusX: .62,
    focusY: .24,
  ),
  'kid/realms/buttonberry_wide': Scenery(
    [
      Field(Effect.pollen, 16, 1, 11, 98, 65),
      Field(Effect.petal, 7, 1, 6, 86, 72),
      Field(Effect.smoke, 4, 82, 17, 6, 11),
      Field(Effect.ripple, 7, 10, 50, 15, 8),
    ],
    aspect: 3 / 2,
    focusY: .32,
  ),
  'kid/realms/firefly': Scenery(
    [
      Field(Effect.glint, 14, 20, 1, 70, 23),
      Field(Effect.smoke, 5, 80, 12, 6, 6),
      Field(Effect.smoke, 3, 16, 24, 6, 5),
      Field(Effect.ripple, 9, 22, 42, 23, 5),
      Field(Effect.magic, 6, 16, 35, 60, 23),
    ],
    aspect: 2 / 3,
    focusX: .62,
    focusY: .24,
  ),
  'kid/realms/firefly_wide': Scenery(
    [
      Field(Effect.glint, 22, 9, 2, 86, 30),
      Field(Effect.smoke, 5, 64, 11, 6, 8),
      Field(Effect.smoke, 4, 36, 18, 7, 8),
      Field(Effect.ripple, 9, 13, 49, 39, 10),
      Field(Effect.magic, 8, 13, 30, 75, 27),
    ],
    aspect: 3 / 2,
    focusY: .32,
  ),
  'kid/realms/snowbell': Scenery(
    [
      Field(Effect.flurry, 33, 1, 1, 98, 97),
      Field(Effect.smoke, 6, 31, 24, 9, 12),
      Field(Effect.glint, 8, 36, 24, 43, 19),
      Field(Effect.ripple, 6, 37, 50, 32, 5),
    ],
    aspect: 2 / 3,
    focusX: .62,
    focusY: .24,
  ),
  'kid/realms/snowbell_wide': Scenery(
    [
      Field(Effect.flurry, 39, 1, 0, 99, 91),
      Field(Effect.smoke, 6, 19, 15, 12, 20),
      Field(Effect.glint, 10, 38, 27, 54, 31),
      Field(Effect.ripple, 5, 13, 56, 18, 8),
    ],
    aspect: 3 / 2,
    focusY: .32,
  ),
};
