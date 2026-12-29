import 'dart:math' as math;
import 'dart:ui';

import 'environment_art.dart';
import 'scenery.dart';
import 'traveler_renderer.dart';

const _tau = 2 * math.pi;

/// One immutable set of motion parameters per mount. Stagger lifetimes
/// within each field so even short cascades have a steady supply of spray.
class _Sprite {
  _Sprite(this.field, this.index, math.Random rng)
    : phase = (index + rng.nextDouble()) / field.count,
      lane = rng.nextDouble(),
      angle = rng.nextDouble() * _tau,
      speed = (.76 + rng.nextDouble() * .52) * field.speed,
      scale = (.76 + rng.nextDouble() * .55) * field.scale;

  final Field field;
  final int index;
  final double phase, lane, angle, speed, scale;
}

/// The base image, UI and gameplay never enter this painter. All paths and
/// radial falloffs are reused. Only small moving shapes are composited.
class SceneryRenderer {
  SceneryRenderer(this.profile, {this.preview = false, int seed = 0})
    : _visitors = TravelerRenderer(profile.passages, seed) {
    final random = math.Random(9167 + seed);
    for (final field in profile.fields) {
      for (var i = 0; i < field.count; i++) {
        final sprite = _Sprite(field, i, random);
        if (!preview || i % 4 == 0) _sprites.add(sprite);
      }
    }
  }

  final TravelerRenderer _visitors;
  final Scenery profile;
  final bool preview;
  final _sprites = <_Sprite>[];
  final _ink = Paint();
  final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  static Paint _halo(Color center, Color edge) => Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      [center, edge, const Color(0x00000000)],
      const [0, .35, 1],
    );

  static final _warm = _halo(const Color(0xfffff4ad), const Color(0x9fffaa36));
  static final _cool = _halo(const Color(0xfffaf4ff), const Color(0x9477ecff));
  static final _mist = _halo(const Color(0xffffffff), const Color(0x96fff8f1));
  static final _leaf = Path()
    ..moveTo(-1, 0)
    ..quadraticBezierTo(-.22, -1.08, 1, -.28)
    ..quadraticBezierTo(.15, .81, -1, 0);
  static final _wing = Path()
    ..moveTo(0, 0)
    ..cubicTo(1, -1.8, 1.5, -.8, .72, .03)
    ..cubicTo(1, .47, .36, 1.13, 0, 0);
  static final _star = Path()
    ..moveTo(0, -1)
    ..quadraticBezierTo(.09, -.12, .78, 0)
    ..quadraticBezierTo(.09, .12, 0, 1)
    ..quadraticBezierTo(-.09, .12, -.78, 0)
    ..quadraticBezierTo(-.09, -.12, 0, -1);
  static final _wave = Path()
    ..moveTo(-1, 0)
    ..quadraticBezierTo(-.5, -.23, 0, 0)
    ..quadraticBezierTo(.5, .23, 1, 0);

  static double panelX(double u, double width) => PanelSpace.bankX(u, width);

  void paint(Canvas canvas, Size size, double seconds, {double density = 1}) {
    if (size.isEmpty) return;
    final aspect = profile.aspect;
    // Anchor landmark emitters to their bank. Airborne particles use the
    // whole view, including the newly revealed clearing.
    final panel = profile.panel;
    final span = panel ? PanelSpace.widthFor(size) : 0.0;
    final w = panel
        ? span * size.height / PanelSpace.height
        : aspect == null
        ? size.width
        : math.max(size.width, size.height * aspect);
    final h = aspect == null ? size.height : w / aspect;
    final dx = (size.width - w) * profile.focusX;
    final dy = (size.height - h) * profile.focusY;
    final unit = panel
        ? 1.25 * size.height / PanelSpace.height
        : (size.shortestSide / 415).clamp(preview ? .32 : .65, 1.65).toDouble();
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    if (!preview && profile.passages.isNotEmpty) {
      _visitors.paint(
        canvas,
        Rect.fromLTWH(dx, dy, w, h),
        size,
        span,
        seconds,
        density,
      );
    }
    for (final s in _sprites) {
      final f = s.field;
      // Preserve lone landmark emitters. Fade optional particles by index
      // rather than respawning a different distribution on quality changes.
      final quality = s.index == 0
          ? 1.0
          : (density * f.count - s.index).clamp(0.0, 1.0).toDouble();
      if (quality == 0) continue;
      final t = seconds * s.speed * (preview ? .72 : 1);
      final a = s.angle;
      final wind = math.sin(.78 * t + a);
      var u = s.lane;
      var v = s.phase;
      var opacity = quality * (preview ? .8 : 1.0);
      var r = unit * s.scale;
      // All periodically translated objects go fully transparent at both
      // endpoints. Oscillators use continuous time, never a repeated clock.
      switch (f.effect) {
        case Effect.glint:
        case Effect.lantern:
        case Effect.magic:
          opacity *= .67 + .21 * math.sin(t * 1.65 + a) + .11 * wind;
          if (f.effect == Effect.magic) {
            u += .043 * wind;
            v += .05 * math.cos(.51 * t + a);
          }
        case Effect.ripple:
          final life = (t / 3.8 + s.phase) % 1;
          opacity *= math.sin(math.pi * life);
          v = .08 + .84 * (a / _tau);
          u = .07 + u * .76 + .1 * life;
          r *= .6 + .4 * opacity;
        case Effect.shower:
          v = (s.phase + t / 1.46) % 1;
          u = .08 + .92 * s.lane - .08 * v;
          opacity *= math.min(1.0, 6 * math.min(v, 1 - v));
        case Effect.cascade:
          v = (s.phase + t / 1.13) % 1;
          opacity *= math.sin(math.pi * v);
        case Effect.butterfly:
          u = .5 + .42 * math.sin(.49 * t + a);
          v = .52 + .31 * math.sin(.91 * t + a) + .07 * math.cos(2.6 * t + a);
        case Effect.sand:
        case Effect.cloud:
          u = (s.phase + t / (f.effect == Effect.cloud ? 46 : 13)) % 1;
          v = s.lane * .86 + .07 + .05 * wind;
          opacity *= math.sin(math.pi * u);
        case Effect.smoke:
        case Effect.ember:
        case Effect.bubble:
        case Effect.pollen:
          final duration = switch (f.effect) {
            Effect.smoke => 5.8,
            Effect.ember => 8.5,
            Effect.bubble => 14.0,
            _ => 22.0,
          };
          v = 1 - (s.phase + t / duration) % 1;
          opacity *= math.sin(math.pi * v);
          u += wind * .045 + (f.effect == Effect.smoke ? .46 * (1 - v) : 0);
          if (f.effect == Effect.smoke) r *= .38 + (1 - v);
        case Effect.flurry:
        case Effect.petal:
        case Effect.leaf:
          v = (s.phase + t / (f.effect == Effect.flurry ? 13 : 17)) % 1;
          u = .84 * u + .15 * v + .056 * wind + .03 * math.sin(t * .37);
          opacity *= math.min(1.0, 7 * math.min(v, 1 - v));
      }
      final x = (f.x + u * f.w) * .01;
      final y = (f.y + v * f.h) * .01;
      final anchored = panel && f.w < 50;
      final px = dx + (anchored ? panelX(x, span) * w / span : x * w);
      final py = dy + y * h;
      if (profile.panel) {
        opacity *= ((.875 - y) * 22).clamp(0.0, 1.0);
      }
      if (opacity < .01 ||
          px < -60 ||
          px > size.width + 60 ||
          py < -60 ||
          py > size.height + 60) {
        continue;
      }
      final at = Offset(px, py);
      switch (f.effect) {
        case Effect.flurry:
          _ink.color = const Color(0xffffffff).withValues(alpha: .8 * opacity);
          canvas.drawCircle(at, 1.75 * r, _ink);
        case Effect.sand:
          _stroke
            ..color = const Color(0xffffebac).withValues(alpha: .46 * opacity)
            ..strokeWidth = 1.2 * r;
          canvas.drawLine(at, Offset(px + 5 * r, py - wind * r), _stroke);
        case Effect.pollen:
        case Effect.ember:
          final fire = f.effect == Effect.ember;
          _glow(canvas, at, _warm, r * 5, r * 5, .45 * opacity);
          _ink.color =
              (fire ? const Color(0xffff9642) : const Color(0xfffff9a4))
                  .withValues(alpha: .82 * opacity);
          canvas.drawCircle(at, r * 1.45, _ink);
        case Effect.lantern:
        case Effect.magic:
          final warm = f.effect == Effect.lantern;
          final radius = r * (warm ? 24 : 12);
          _glow(
            canvas,
            at,
            warm ? _warm : _cool,
            radius,
            radius,
            .78 * opacity,
          );
        case Effect.cloud:
          _glow(canvas, at, _mist, 83 * r, 19 * r, .24 * opacity);
          _glow(
            canvas,
            Offset(px - 22 * r, py - 8 * r),
            _mist,
            38 * r,
            22 * r,
            .19 * opacity,
          );
        case Effect.smoke:
          _glow(canvas, at, _mist, 10 * r, 13 * r, .39 * opacity);
        case Effect.bubble:
          _stroke
            ..strokeWidth = r
            ..color = const Color(0xffdfffff).withValues(alpha: .5 * opacity);
          canvas.drawCircle(at, 4 * r, _stroke);
          _ink.color = const Color(0xffffffff).withValues(alpha: .8 * opacity);
          canvas.drawCircle(Offset(px - r, py - 2 * r), r, _ink);
        case Effect.shower:
          _stroke
            ..color = const Color(0xffddfbff).withValues(alpha: .48 * opacity)
            ..strokeWidth = r;
          canvas.drawLine(at, Offset(px - 1.2 * r, py + 8 * r), _stroke);
        case Effect.cascade:
          _stroke
            ..color = const Color(0xffecffff).withValues(alpha: .54 * opacity)
            ..strokeWidth = r * 1.55;
          canvas.drawLine(at, Offset(px - .35 * r, py + 9 * r), _stroke);
        case Effect.ripple:
          canvas.save();
          canvas.translate(px, py);
          canvas.scale(7 * r, 4 * r);
          _stroke
            ..color = const Color(0xffedffff).withValues(alpha: .68 * opacity)
            ..strokeWidth = .32;
          canvas.drawPath(_wave, _stroke);
          canvas.restore();
        case Effect.glint:
          canvas.save();
          canvas.translate(px, py);
          canvas.scale(6 * r * opacity);
          _ink.color = const Color(0xfffffada).withValues(alpha: opacity);
          canvas.drawPath(_star, _ink);
          canvas.restore();
        case Effect.butterfly:
          canvas.save();
          canvas.translate(px, py);
          canvas.rotate(.35 * wind);
          final span = (.62 + .38 * math.sin(t * 18 + a)) * r * 5.6;
          canvas.scale(span, r * 5);
          _ink.color =
              (s.index.isEven
                      ? const Color(0xffffbc54)
                      : const Color(0xff91f9ff))
                  .withValues(alpha: .93 * opacity);
          _stroke
            ..strokeWidth = .15
            ..color = const Color(0xff632e69).withValues(alpha: .69 * opacity);
          for (var side = 0; side < 2; side++) {
            canvas.drawPath(_wing, _ink);
            canvas.drawPath(_wing, _stroke);
            canvas.scale(-1, 1);
          }
          canvas.restore();
        case Effect.petal:
        case Effect.leaf:
          canvas.save();
          canvas.translate(px, py);
          canvas.rotate(.8 * t + a + wind);
          canvas.scale(4.5 * r, (2.8 + 1.3 * wind) * r);
          final tint = f.effect == Effect.petal
              ? const Color(0xffffb1c6)
              : (s.index.isEven
                    ? const Color(0xffe6a84b)
                    : const Color(0xffb3ca58));
          _ink.color = tint.withValues(alpha: .84 * opacity);
          canvas.drawPath(_leaf, _ink);
          canvas.restore();
      }
    }
    canvas.restore();
  }

  void _glow(
    Canvas canvas,
    Offset at,
    Paint paint,
    double rx,
    double ry,
    double alpha,
  ) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(rx, ry);
    paint.color = const Color(0xffffffff).withValues(alpha: alpha);
    canvas.drawCircle(Offset.zero, 1, paint);
    canvas.restore();
  }
}
