import 'dart:math' as math;
import 'dart:ui';

/// The playable rectangle describes travel of the ball's centre. Rail
/// thickness, the ball radius and text labels are outside that rectangle.
/// One unit is the distance between the two side cushions.
class PrismCourse {
  PrismCourse({
    required this.lanes,
    required this.children,
    required this.seed,
    required this.depth,
  }) : assert(lanes > 0),
       assert(depth > 0) {
    final random = math.Random(seed);
    tee = Offset(0.35 + random.nextDouble() * 0.30, depth * 0.87);
    final candidates = [
      for (var i = 0; i < 10; i++)
        Offset(
          i.isEven ? 0.12 + random.nextDouble() * 0.31
              : 0.57 + random.nextDouble() * 0.31,
          depth * (0.25 + random.nextDouble() * 0.37),
        ),
    ]..shuffle(random);

    // Keep an unobstructed bank shot to EVERY word. The builder has no
    // access to the answer, so the table cannot give the answer away.
    final accepted = <Offset>[];
    for (final p in candidates) {
      if (accepted.any((b) => (b - p).distance < 2 * collisionRadius + 0.04)) {
        continue;
      }
      final trial = [...accepted, p];
      if (List.generate(lanes, (i) => i).every((i) => _bank(i, trial) != null)) {
        accepted.add(p);
        if (accepted.length == (children ? 1 : 2)) break;
      }
    }
    bumpers = List.unmodifiable(accepted);
    routes = List.unmodifiable([
      for (var i = 0; i < lanes; i++) _bank(i, bumpers)!,
    ]);
    // Put the star on a verified route. Vary its distance from the pocket
    // to keep neighboring pickups separate and clear of the bumpers.
    final pickups = <Offset>[];
    for (final route in routes) {
      final last = route.points.last;
      final bank = route.points[route.points.length - 2];
      for (final t in [0.59, 0.74, 0.44, 0.86]) {
        final p = Offset.lerp(bank, last, t)!;
        if (p.dy < starRadius || p.dx < starRadius || p.dx > 1 - starRadius) {
          continue;
        }
        if (pickups.any((s) => (p - s).distance < starRadius * 2.45)) continue;
        pickups.add(p);
        break;
      }
    }
    stars = List.unmodifiable(pickups);
  }

  final int lanes;
  final int seed;
  final double depth;
  final bool children;
  late final Offset tee;
  late final List<Offset> bumpers;
  late final List<PrismShot> routes;
  late final List<Offset> stars;

  double get radius => depth > 1.8 ? 0.060 : 0.046;
  double get bumperRadius => depth > 1.8 ? 0.105 : 0.077;
  double get collisionRadius => radius + bumperRadius;
  double get starRadius => radius * 0.81;
  double get halfMouth => (children ? 0.46 : 0.34) / lanes;
  double center(int index) => (index + 0.5) / lanes;
  static const maxAngle = 1.46;
  static const _epsilon = 1e-7;

  PrismShot? _bank(int lane, List<Offset> obstacles) {
    for (final offset in [0.0, -0.55, 0.55]) {
      final x = center(lane) + offset * halfMouth;
      // Reflect the destination, not the ball, to find a one-rail shot.
      for (final reflected in x < 0.5 ? [-x, 2 - x] : [2 - x, -x]) {
        final shot = _trace(math.atan2(reflected - tee.dx, tee.dy), obstacles);
        if (shot.pocket == lane && shot.banks == 1) return shot;
      }
    }
    return null;
  }

  /// A deliberate, bonus-free alternative for taps, keyboard and semantics.
  PrismShot assist(int lane) {
    final direct = shoot(math.atan2(center(lane) - tee.dx, tee.dy));
    return direct.pocket == lane ? direct : routes[lane];
  }

  PrismShot shoot(double angle) =>
      _trace(angle.clamp(-maxAngle, maxAngle), bumpers);

  /// Swept intersections give deterministic contact points at any frame rate.
  /// Preview and playback use this exact same path. A miss returns to the tee.
  PrismShot _trace(double angle, List<Offset> obstacles) {
    var position = tee;
    var velocity = Offset(math.sin(angle), -math.cos(angle));
    final points = [tee];
    for (var bounce = 0; bounce <= 5; bounce++) {
      final tx = _wall(position.dx, velocity.dx, 1);
      final ty = _wall(position.dy, velocity.dy, depth);
      var distance = math.min(tx, ty);
      Offset? bumper;
      for (final obstacle in obstacles) {
        final d = position - obstacle;
        final dot = _dot(d, velocity);
        if (dot >= 0) continue;
        final discriminant = dot * dot - d.distanceSquared +
            collisionRadius * collisionRadius;
        if (discriminant <= _epsilon) continue;
        final t = -dot - math.sqrt(discriminant);
        if (t > _epsilon && t < distance) {
          distance = t;
          bumper = obstacle;
        }
      }
      position += velocity * distance;
      points.add(position);
      if (bumper != null) {
        final normal = (position - bumper) / collisionRadius;
        velocity -= normal * (2 * _dot(velocity, normal));
      } else {
        if (ty <= tx && velocity.dy < 0) {
          final lane = (position.dx * lanes).floor().clamp(0, lanes - 1).toInt();
          if ((position.dx - center(lane)).abs() <= halfMouth) {
            return PrismShot(angle, points, lane);
          }
        }
        velocity = Offset(
          tx <= ty + _epsilon ? -velocity.dx : velocity.dx,
          ty <= tx + _epsilon ? -velocity.dy : velocity.dy,
        );
      }
    }
    return PrismShot(angle, points, null);
  }

  static double _wall(double p, double v, double limit) {
    if (v.abs() < _epsilon) return double.infinity;
    return ((v > 0 ? limit : 0.0) - p) / v;
  }

  static double _dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;
}

class PrismShot {
  PrismShot(this.angle, List<Offset> path, this.pocket)
      : points = List.unmodifiable(path) {
    for (var i = 1; i < points.length; i++) {
      _distances.add(_distances.last + (points[i] - points[i - 1]).distance);
    }
  }

  final double angle;
  final List<Offset> points;
  final int? pocket;
  final _distances = [0.0];
  double get length => _distances.last;
  int get banks => points.length - 2;

  Offset at(double distance) {
    if (distance <= 0) return points.first;
    for (var i = 1; i < points.length; i++) {
      if (_distances[i] >= distance) {
        final t = (distance - _distances[i - 1]) /
            (_distances[i] - _distances[i - 1]);
        return Offset.lerp(points[i - 1], points[i], t)!;
      }
    }
    return points.last;
  }

  double contact(int vertex) => _distances[vertex];

  /// Distance to a pickup along the shot. Each star can be collected once.
  double pickup(Offset star, double radius) {
    for (var i = 1; i < points.length; i++) {
      final delta = points[i] - points[i - 1];
      final t = (PrismCourse._dot(star - points[i - 1], delta) /
          delta.distanceSquared).clamp(0.0, 1.0);
      final nearest = points[i - 1] + delta * t;
      if ((nearest - star).distanceSquared <= radius * radius) {
        return _distances[i - 1] + t * (_distances[i] - _distances[i - 1]);
      }
    }
    return double.infinity;
  }
}
