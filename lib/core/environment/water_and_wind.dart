part of 'traveler_renderer.dart';

extension _WaterAndWind on TravelerRenderer {
  static final _tailFin = Path()
    ..moveTo(0, 0)
    ..lineTo(-7, -5)
    ..quadraticBezierTo(-4, -1, -7, 5)
    ..close();
  static final _silk = Path()
    ..moveTo(-2, 2)
    ..cubicTo(-14, -9, -8, -17, 0, -17)
    ..cubicTo(8, -17, 14, -9, 2, 2)
    ..close();
  void _swim(Canvas c, Traveler actor, double t, double facing, bool detail) {
    final koi = actor == Traveler.koi;
    final stripe = koi ? const Color(0xffed6340) : const Color(0xff19678d);
    final body = koi ? _ivory : _gold;
    final wave = math.sin(t * 5.5);
    c.translate(0, math.cos(t * 1.6) * 1.25);
    c.rotate(wave * .09);
    _oval(c, const Color(0x53203753), 0, 3, 16, 6);
    // Turn edge-on with an opaque head, never crossfade between two poses.
    c.save();
    c.scale(facing, 1);
    c.save();
    c.translate(-6, 0);
    c.rotate(.31 * wave);
    _shape(c, _tailFin, stripe);
    c.restore();
    _oval(c, stripe, 0, -3, 7, 4);
    _oval(c, body, 0, 0, 17, koi ? 7 : 9);
    _oval(c, stripe, -2, -1, 4.5, 6);
    if (detail) {
      _oval(c, stripe, 3, -2, 3, 3);
      _segment(c, _ivory, 1.1, -4, -2, -1, -2.6);
      _oval(c, stripe, -1, 2.3 + wave, 4, 2.6);
    }
    c.restore();
    final frontal = 1 - facing.abs();
    if (frontal > .05) {
      for (final side in [-1.0, 1.0]) {
        _segment(
          c,
          stripe,
          2.5 * frontal,
          0,
          0,
          side * 7.4 * frontal,
          1.2 + wave,
        );
      }
      _oval(c, stripe, 0, -3, 4 * frontal, 5);
    }
    _oval(c, body, 5 * facing, 0, 6 + frontal * 3, 6.3 + frontal * 2);
    _oval(c, _ink, 5.7 * facing + frontal * 2.1, -.8, 1.9, 1.9);
    if (frontal > .1) {
      _oval(c, _ink, 5.7 * facing - frontal * 2.1, -.8, 1.9 * frontal, 1.9);
      _oval(c, stripe, 6.8 * facing, 1.3, frontal * 2.2, 1.25);
    }
  }

  void _drift(Canvas c, Traveler actor, double t, double facing, bool detail) {
    c.translate(0, math.sin(t * 1.35) * 2);
    if (actor == Traveler.paperPlane) {
      c.rotate(facing * (.18 * math.sin(t * 2.7) - .15));
      // Project the paper folds separately. When the nose turns toward
      // us the two wing tips spread apart instead of collapsing to a line.
      final spread = math.sqrt(1 - facing * facing);
      final nose = 14 * facing;
      final tail = -9 * facing;
      for (final side in [-1.0, 1.0]) {
        _paperFold
          ..reset()
          ..moveTo(nose, 3 * spread)
          ..lineTo(tail + side * 12 * spread, 6 * side - 4 * spread)
          ..lineTo(tail + facing * 3, 2 - 4 * spread)
          ..close();
        _shape(c, _paperFold, side > 0 ? const Color(0xff8ac8ef) : _ivory);
      }
      _segment(
        c,
        const Color(0xff436b9c),
        1.5,
        tail + 2 * facing,
        2 - 4 * spread,
        nose,
        3 * spread,
      );
      if (detail) {
        _segment(
          c,
          const Color(0xffdf554d),
          1.8,
          tail + 3 * facing - 8 * spread,
          -4 - 3 * spread,
          tail + 5 * facing,
          1 - 3 * spread,
        );
      }
      return;
    }
    c.rotate(math.sin(t * 1.37) * .082);
    _segment(c, _ink, 1, -3, 0, -2, 7);
    _segment(c, _ink, 1, 3, 0, 2, 7);
    _shape(c, _silk, const Color(0xffbf3850));
    c.save();
    c.scale(.61, 1);
    _shape(c, _silk, _ivory);
    c.scale(.54, 1);
    _shape(c, _silk, const Color(0xfff27535));
    c.restore();
    _segment(c, _gold, 1.6, -7.5, -7, 7.5, -7);
    _segment(c, const Color(0xff8f4c32), 4, -1.2, 8, 1.2, 8);
    _segment(c, _gold, 1.6, -2.8, 6.5, 2.8, 6.5);
    if (detail) _oval(c, _ivory, -4, -13, 2.3, 3);
  }
}
