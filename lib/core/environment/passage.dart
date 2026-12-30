enum Traveler {
  swift,
  gull,
  hummingbird,
  owl,
  bee,
  dragonfly,
  moth,
  koi,
  reefFish,
  courier,
  scholar,
  climber,
  paperPlane,
  balloon,
  bat,
  rabbit,
  mouse,
  crab,
  skink,
  monarch,
  firefly,
  kite,
}

/// Each closed polygon covers one foreground object in source pixels.
/// Overlapping polygons are a union, including where the posts meet a rail.
class Foreground {
  const Foreground(this.width, this.height, this.outlines);

  final double width, height;
  final List<List<(double, double)>> outlines;
}

/// An actor's path on the original artwork, in percentages. On a map, each
/// endpoint stays with its bank when the clearing expands. A rising arc can
/// follow a bridge, a stretch of water or a flight between two perches.
class Passage {
  const Passage(
    this.actor,
    this.startX,
    this.startY,
    this.endX,
    this.endY, {
    this.foreground,
    this.rise = 0,
    this.scale = 1,
    this.seconds = 7,
  }) : assert(startX >= 0 && startX <= 100),
       assert(startY >= 0 && startY <= 100),
       assert(endX >= 0 && endX <= 100),
       assert(endY >= 0 && endY <= 100),
       assert(seconds > 0 && scale > 0);

  final Traveler actor;
  final Foreground? foreground;
  final double startX, startY, endX, endY;

  /// One-way travel time. The return journey keeps the same trajectory.
  final double seconds;
  final double rise, scale;
}
