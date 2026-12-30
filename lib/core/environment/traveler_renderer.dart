import 'dart:math' as math;
import 'dart:ui';

import 'environment_art.dart';
import 'passage.dart';

part 'flying_travelers.dart';
part 'walking_travelers.dart';
part 'small_travelers.dart';
part 'garden_travelers.dart';
part 'riverside_travelers.dart';
part 'water_and_wind.dart';

const _ink = Color(0xff2e233c);
const _ivory = Color(0xfffff7d9);
const _gold = Color(0xffffc345);
const _shadow = Color(0x48281b36);
const _teal = Color(0xff17808e);

/// Small articulated scenery, drawn on the existing environment clock.
/// The artwork itself never enters the moving silhouette. Time drives a
/// continuous out-and-back path, so nothing dissolves or respawns at a join.
class TravelerRenderer {
  TravelerRenderer(this.paths, int seed) : phase = (seed % 19) * .37;

  final List<Passage> paths;
  final double phase;

  // Build each clip once, outside the frame loop. The painting stays
  // untouched underneath, even when two nearby outlines overlap.
  late final _clips = <Foreground, Path>{
    for (final foreground
        in paths.map((p) => p.foreground).whereType<Foreground>())
      foreground: _visibleRegion(foreground),
  };

  static Path _visibleRegion(Foreground foreground) {
    var region = Path()
      ..addRect(Rect.fromLTWH(0, 0, foreground.width, foreground.height));
    for (final outline in foreground.outlines) {
      final shape = Path()
        ..addPolygon([for (final (x, y) in outline) Offset(x, y)], true);
      region = Path.combine(PathOperation.difference, region, shape);
    }
    return region;
  }

  final _paperFold = Path();
  final _fill = Paint();
  final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _oval(Canvas c, Color tint, double x, double y, double w, double h) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: w, height: h),
      _fill..color = tint,
    );
  }

  void _shape(Canvas c, Path path, Color tint) =>
      c.drawPath(path, _fill..color = tint);

  void _segment(
    Canvas c,
    Color tint,
    double width,
    double x1,
    double y1,
    double x2,
    double y2,
  ) {
    c.drawLine(
      Offset(x1, y1),
      Offset(x2, y2),
      _line
        ..color = tint
        ..strokeWidth = width,
    );
  }

  void paint(
    Canvas canvas,
    Rect picture,
    Size viewport,
    double span,
    double time,
    double density,
  ) {
    final panel = span > 0;
    // A panel uses the same units in portrait and split-bank mode.
    final unit =
        (panel
                ? picture.height / PanelSpace.height
                : picture.shortestSide / 504)
            .clamp(.34, 2.1);
    double x(double percent) =>
        picture.left +
        picture.width *
            (panel
                ? PanelSpace.bankX(percent / 100, span) / span
                : percent / 100);
    for (var i = 0; i < paths.length; i++) {
      final path = paths[i];
      final t = time + phase + i * 1.63;
      final angle = t * math.pi / path.seconds + .61;
      final progress = .5 - .5 * math.cos(angle);
      final first = x(path.startX);
      final last = x(path.endX);
      final height = picture.height / 100;
      final u = first + (last - first) * progress;
      final v =
          picture.top +
          height *
              (path.startY +
                  (path.endY - path.startY) * progress -
                  4 * path.rise * progress * (1 - progress));
      final scale = unit * path.scale;
      final radius = 38 * scale;
      if (u < -radius ||
          v < -radius ||
          u > viewport.width + radius ||
          v > viewport.height + radius) {
        continue;
      }
      final velocity = math.sin(angle);
      final facing = (velocity * (first > last ? -10 : 10)).clamp(-1.0, 1.0);
      canvas.save();
      if (path.foreground case final foreground?) {
        final sx = picture.width / foreground.width;
        final sy = picture.height / foreground.height;
        canvas.translate(picture.left, picture.top);
        canvas.scale(sx, sy);
        canvas.clipPath(_clips[foreground]!);
        canvas.translate((u - picture.left) / sx, (v - picture.top) / sy);
        canvas.scale(scale / sx, scale / sy);
      } else {
        canvas.translate(u, v);
        canvas.scale(scale);
      }
      final detail = density > .57 && scale > .48;
      switch (path.actor) {
        case Traveler.courier:
        case Traveler.scholar:
        case Traveler.climber:
          final dy = (path.endY - path.startY) * height;
          final travel = math.sqrt((last - first) * (last - first) + dy * dy);
          // Lock stride to distance travelled, including the slowdown at a turn.
          final steps = progress * travel / (scale * 17);
          _walk(canvas, path.actor, t, facing, steps, velocity.abs(), detail);
        case Traveler.firefly:
          _firefly(canvas, t, facing, detail);
        case Traveler.kite:
          _kite(canvas, t, velocity, detail);
        case Traveler.monarch:
          _monarch(canvas, t, facing, detail);
        case Traveler.skink:
        case Traveler.mouse:
        case Traveler.crab:
        case Traveler.rabbit:
          final dx = last - first;
          final dy = (path.endY - path.startY) * height;
          final stride = progress * math.sqrt(dx * dx + dy * dy) / (scale * 22);
          if (path.actor == Traveler.skink) {
            _skink(canvas, t, facing, stride, velocity.abs(), detail);
          } else {
            _scurry(
              canvas,
              path.actor,
              t,
              facing,
              stride,
              velocity.abs(),
              detail,
            );
          }
        case Traveler.koi:
        case Traveler.reefFish:
          _swim(canvas, path.actor, t, facing, detail);
        case Traveler.balloon:
        case Traveler.paperPlane:
          _drift(canvas, path.actor, t, facing, detail);
        case Traveler.bee:
        case Traveler.dragonfly:
        case Traveler.moth:
          _hover(canvas, path.actor, t, facing, detail);
        case Traveler.swift:
        case Traveler.gull:
        case Traveler.owl:
        case Traveler.hummingbird:
        case Traveler.bat:
          _fly(canvas, path.actor, t, facing, detail);
      }
      canvas.restore();
    }
  }
}
