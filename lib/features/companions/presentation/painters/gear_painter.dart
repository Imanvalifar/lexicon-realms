import 'dart:math' as math;
import 'dart:ui';

import '../../domain/entities/gear_motion.dart';

/// Articulated hardware and wildlife in the same space as their host SVG.
/// The existing character clock drives these details. No extra image layers,
/// timers or full-screen effects.
abstract final class GearPainter {
  static const _ink = Color(0xff392341);
  static const _white = Color(0xfffff9de);
  static const _gold = Color(0xffffcf49);
  static const _ice = Color(0xff85f6fc);
  static const _rose = Color(0xffff6882);
  static const _mint = Color(0xff5ec880);
  static final _fill = Paint();
  static final _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  static final _blade = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-32, 4, -24, -22)
    ..lineTo(-5, -22)
    ..close();
  static final _spark = Path()
    ..moveTo(0, -10)
    ..lineTo(2, -2)
    ..lineTo(8, 0)
    ..lineTo(2, 2)
    ..lineTo(0, 10)
    ..lineTo(-2, 2)
    ..lineTo(-8, 0)
    ..lineTo(-2, -2)
    ..close();
  static final _fire = Path()
    ..moveTo(-1, 9)
    ..cubicTo(-12, 8, -6, -4, 1, -11)
    ..cubicTo(-1, -1, 7, -6, 6, 3)
    ..quadraticBezierTo(5, 9, -1, 9);
  static final _heart = Path()
    ..moveTo(0, 7)
    ..cubicTo(-15, -2, -5, -12, 0, -5)
    ..cubicTo(5, -12, 15, -2, 0, 7);
  static final _petal = Path()
    ..moveTo(0, 8)
    ..cubicTo(-9, 2, -6, -11, 0, -5)
    ..cubicTo(6, -11, 9, 2, 0, 8);

  static Paint _stroke(Color color, double width) => _line
    ..color = color
    ..strokeWidth = width;

  static void _dot(Canvas c, double x, double y, double r, Color color) {
    c.drawCircle(Offset(x, y), r, _fill..color = color);
  }

  static void paint(Canvas c, GearAccent accent, double t, double intensity) {
    final detail = intensity > .5;
    final r = accent.radius;
    c.save();
    c.translate(accent.x, accent.y);
    switch (accent.kind) {
      case GearMove.petals:
      case GearMove.hearts:
        final falling = accent.kind == GearMove.petals;
        final path = falling ? _petal : _heart;
        for (var i = 0; i < (detail ? 3 : 1); i++) {
          final u = (t * (falling ? .49 : .65) + i / 3) % 1;
          final drift = math.sin(7 * u + 2 * i);
          final scale = math.sin(math.pi * u);
          c.save();
          c.translate(.42 * r * drift, (falling ? 1 : -1) * r * u);
          c.rotate(falling ? 5 * u + i : .25 * drift);
          c.scale(scale * (falling ? .7 + .3 * drift : 1), scale);
          c.drawPath(path, _fill..color = i.isOdd ? _white : _rose);
          c.drawPath(path, _stroke(_ink, 1.3));
          c.restore();
        }
      case GearMove.propeller:
        c.rotate(3.4 * t);
        for (var i = 0; i < 3; i++) {
          c.drawOval(
            Rect.fromCenter(
              center: Offset(0, -r * .51),
              width: r * .51,
              height: r,
            ),
            _fill..color = _gold,
          );
          c.rotate(2 * math.pi / 3);
        }
        _dot(c, 0, 0, r * .28, _ink);
        _dot(c, 0, 0, r * .18, _ice);
      case GearMove.current:
        // The arcs rotate around the glass core in the staff’s local frame.
        c.rotate(t * .42);
        for (var i = 0; i < (detail ? 3 : 2); i++) {
          final start = Offset.fromDirection(-.55, r);
          final bend = Offset.fromDirection(.09 * math.sin(6 * t + i), r * .78);
          final end = Offset.fromDirection(.53, r);
          c.drawLine(start, bend, _stroke(_ice, 3));
          c.drawLine(bend, end, _stroke(_white, 2.6));
          _dot(c, start.dx, start.dy, 3, _gold);
          c.rotate(2 * math.pi / (detail ? 3 : 2));
        }
      case GearMove.needle:
        c.rotate(.49 + .73 * math.sin(1.65 * t) + .15 * math.sin(4 * t));
        for (final color in const [_rose, _ice]) {
          c.drawLine(Offset.zero, Offset(0, -r), _stroke(_ink, 9));
          c.drawLine(Offset.zero, Offset(0, -r), _stroke(color, 5.2));
          c.rotate(math.pi);
        }
        _dot(c, 0, 0, 6, _gold);
      case GearMove.clock:
        c.save();
        c.rotate(1.2 + t * .095);
        c.drawLine(Offset.zero, Offset(0, -r * .64), _stroke(_ink, 5.8));
        c.restore();
        c.rotate(t * 1.14);
        c.drawLine(
          Offset.zero,
          Offset(0, -r),
          _stroke(const Color(0xffb93646), 3.9),
        );
        _dot(c, 0, 0, 4, _gold);
      case GearMove.gear:
        c.rotate(t * .68);
        _dot(c, 0, 0, r, _ink);
        for (var tooth = 0; tooth < 8; tooth++) {
          c.drawLine(Offset.zero, Offset(0, -r * 1.07), _stroke(_gold, 5.8));
          c.rotate(math.pi / 4);
        }
        c.drawCircle(Offset.zero, r * .73, _stroke(_gold, 4));
        _dot(c, 0, 0, 6, _ice);
      case GearMove.glint:
        c.rotate(t * .77);
        c.scale(r * (.67 + .33 * math.sin(3 * t)) / 10);
        c.drawPath(_spark, _fill..color = _white);
      case GearMove.orbit:
        c.rotate(t * .83);
        for (var i = 0; i < (detail ? 3 : 1); i++) {
          c.save();
          c.translate(0, -r);
          c.scale(.62 + .12 * math.sin(3 * t + i));
          c.drawPath(_spark, _fill..color = _white);
          c.restore();
          c.rotate(math.pi * 2 / 3);
        }
      case GearMove.rays:
        // Alternate short and long rays just beyond the solid sun emblem.
        final rays = detail ? 12 : 6;
        c.rotate(.32 * t);
        for (var i = 0; i < rays; i++) {
          final reach = .5 + .5 * math.sin(3.1 * t + (i.isOdd ? math.pi : 0));
          final from = Offset(0, -r * .98);
          final to = Offset(0, -r * (1.08 + .16 * reach));
          c.drawLine(from, to, _stroke(_ink, 4.3));
          c.drawLine(from, to, _stroke(i.isEven ? _white : _gold, 2.5));
          c.rotate(math.pi * 2 / rays);
        }
      case GearMove.snow:
        // Snow settles inside the glass rather than falling over the hand.
        for (var i = 0; i < (detail ? 11 : 5); i++) {
          final fall = (i * .61 + t * (.31 + i % 3 * .037)) % 1;
          final x = .72 * math.sin(i * 2.4) + .13 * math.sin(t * 2 + i);
          final y = (fall * 2 - 1) * math.sqrt(1 - x * x);
          final size = (1.9 + .7 * math.cos(i * 2)) * math.sin(fall * math.pi);
          _dot(c, x * r, y * r, size + .25, _ice);
          _dot(c, x * r, y * r, size, _white);
        }
      case GearMove.constellation:
        // A point of light follows the stitched stars on the moon pillow.
        const stars = [
          Offset(-.37, -.63),
          Offset(.12, -.92),
          Offset(.78, -.54),
          Offset(.55, .21),
          Offset(-.04, .82),
        ];
        final progress = (t * 1.45) % stars.length;
        final index = progress.floor();
        for (var i = 0; i < stars.length; i++) {
          final a = stars[i] * r;
          final b = stars[(i + 1) % stars.length] * r;
          if (detail) c.drawLine(a, b, _stroke(_ice, 1.5));
          _dot(c, a.dx, a.dy, 2.3, _white);
          if (i == index) {
            final at = Offset.lerp(a, b, progress - index)!;
            c.save();
            c.translate(at.dx, at.dy);
            c.scale(.63);
            c.drawPath(_spark, _fill..color = _gold);
            c.restore();
          }
        }
      case GearMove.moth:
      case GearMove.firefly:
      case GearMove.bee:
        final a = t * 1.72;
        c.translate(r * math.cos(a), r * .63 * math.sin(2 * a) - r * .42);
        final bee = accent.kind == GearMove.bee;
        final moth = accent.kind == GearMove.moth;
        c.scale(
          moth
              ? 1.2
              : bee
              ? 1
              : .75,
        );
        c.rotate(.24 * math.sin(2 * t));
        final open = 2.0 + 4 * math.pow(math.sin(t * 9), 2);
        for (final side in [-1, 1]) {
          final wing = Rect.fromCenter(
            center: Offset(side * open, -5),
            width: open * 1.86,
            height: 11,
          );
          c.drawOval(wing, _fill..color = moth ? _rose : _white);
          c.drawOval(wing, _stroke(_ink, 1.35));
        }
        _dot(c, 0, 1, 6.5, _ink);
        _dot(c, 0, 1, 4.9, moth ? _ice : _gold);
        if (bee) {
          c.drawLine(
            const Offset(0, -3),
            const Offset(0, 5),
            _stroke(_ink, 2.4),
          );
        }
        if (detail) _dot(c, -2, -2, 1.6, _white);
      case GearMove.bubbles:
      case GearMove.drops:
      case GearMove.steam:
      case GearMove.note:
        final drops = accent.kind == GearMove.drops;
        for (var i = 0; i < (detail ? 3 : 1); i++) {
          final u = (t * (drops ? .74 : .45) + i * .37) % 1;
          final pulse = math.sin(math.pi * u);
          final dx = r * (.38 * math.sin(i * 2.28 + 5 * u) + .17 * (i - 1));
          c.save();
          c.translate(dx, (drops ? 1 : -1) * r * 1.38 * u);
          c.scale(pulse);
          switch (accent.kind) {
            case GearMove.bubbles:
              final radius = r * (.14 + .055 * i);
              c.drawCircle(Offset.zero, radius, _stroke(_ice, 2.2));
              _dot(c, -radius * .34, -radius * .36, 1.6, _white);
            case GearMove.drops:
              c.drawLine(
                const Offset(0, -4),
                const Offset(-1, 2),
                _stroke(const Color(0xff368fe7), 4),
              );
              _dot(c, -1, 2, 1.5, _ice);
            case GearMove.steam:
              c.drawArc(
                const Rect.fromLTWH(-4, -6, 8, 12),
                -.84,
                2.5,
                false,
                _stroke(_white, 2.8),
              );
            case GearMove.note:
              _dot(c, 0, 0, 3.6, _ink);
              c.drawLine(
                const Offset(2, 0),
                const Offset(2, -9),
                _stroke(_ink, 2.2),
              );
              c.drawLine(
                const Offset(2, -9),
                const Offset(6, -7),
                _stroke(_ink, 2.7),
              );
            default:
              break;
          }
          c.restore();
        }
      case GearMove.flame:
        c.scale(r / 10, r / 10 * (1 + .11 * math.sin(9 * t)));
        c.rotate(.16 * math.sin(5 * t));
        c.drawPath(_fire, _fill..color = const Color(0xffef581d));
        c.translate(0, 3);
        c.scale(.56);
        c.drawPath(_fire, _fill..color = _white);
      case GearMove.wheel:
        c.scale(r / 35);
        c.rotate(1.95 * t + .4 * math.sin(1.85 * t));
        _dot(c, 0, 0, 35, _white);
        for (final color in const [Color(0xff269ace), _rose, _gold, _mint]) {
          c.drawPath(_blade, _fill..color = color);
          c.drawPath(_blade, _stroke(_ink, 2.4));
          if (detail) {
            c.drawLine(
              const Offset(-15, -17),
              const Offset(-7, -13),
              _stroke(_white, 3),
            );
          }
          c.rotate(math.pi / 2);
        }
        _dot(c, 0, 0, 9, _ink);
        _dot(c, 0, 0, 7, _gold);
        _dot(c, -2, -2, 3, _white);
    }
    c.restore();
  }
}
