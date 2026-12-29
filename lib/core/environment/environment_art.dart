import 'dart:ui';

import 'package:flutter/foundation.dart';

part 'environment_art.g.dart';

/// Each material has a dedicated non-tiling clearing per world.
/// Only open water carries the current through the extended centre.
enum Ground {
  grass,
  meadow,
  shore,
  sand,
  paving,
  basalt,
  sea,
  ice,
  violet,
  wildgrass,
  roseTile,
  honeyBrick,
  lagoon,
  slate,
  mint,
  sawdust,
  amber,
  sapphire,
  powder,
  marble,
  nebula,
  ochre,
  parchment,
  terracotta;

  bool get isWater => this == sea || this == lagoon || this == sapphire;
}

enum Biome {
  forest,
  village,
  coast,
  reef,
  desert,
  alpine,
  forge,
  arcane,
  citadel,
  garden;

  double get current => switch (this) {
    Biome.forge => .48,
    Biome.alpine => .63,
    Biome.reef || Biome.coast => .84,
    _ => 1,
  };

  double get sunlight => switch (this) {
    Biome.arcane || Biome.citadel => .32,
    Biome.forge => .22,
    Biome.desert => 1.24,
    _ => 1,
  };
}

@immutable
class EnvironmentArt {
  const EnvironmentArt(
    this.key,
    this.width,
    this.height,
    this.biome,
    this.wind, [
    this.ground,
    this.rotor,
    this.foreground = const [],
  ]);

  final String key;
  final int width, height;
  final Biome biome;
  final double wind;
  final Ground? ground;
  final Rotor? rotor;

  /// Outline in source pixels that must stay in front of the panel above.
  /// Only needed when a landmark crosses the feathered top overlap.
  final List<Offset> foreground;

  String get source => 'assets/images/$key.avif';
  String get _world => key.split('/').first;
  String get _name => '${_world}_${key.split('/').last}';
  String get mask => 'assets/environment/masks/$_name.png';
  String get layer => 'assets/environment/layers/$_name.webp';
  String get clearing =>
      'assets/environment/ground/${_world}_${ground!.name}.avif';
}

/// Optional independent artwork with a local clean plate. Anchored to
/// the corresponding bank rather than the center of the display.
@immutable
class Rotor {
  const Rotor(this.x, this.y, this.radius, this.radiansPerSecond);
  final double x, y, radius, radiansPerSecond;
}

/// All measurements are source pixels. The two banks move apart by the extra viewport width,
/// revealing an equal-scale crop from a larger, shared clearing.
abstract final class PanelSpace {
  static const width = 492.0;
  static const height = 1024.0;
  static const step = 864.0;
  static const blendStart = 190.0;
  static const maxWidth = 2 * blendStart + height;
  static double widthFor(Size size) =>
      (size.width * height / size.height).clamp(width, maxWidth);

  static double bankX(double u, double span) {
    if (u == .5) return span / 2;
    return u * width + (u < .5 ? 0 : span - width);
  }
}
