part of 'traveler_renderer.dart';

extension _GroundVisitors on TravelerRenderer {
  static final _tail = Path()
    ..moveTo(-4, -5)
    ..cubicTo(-14, 1, -16, -9, -20, -3);
  static final _claw = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(-5, -1, -3, -7)
    ..lineTo(0, -4)
    ..lineTo(3, -8)
    ..quadraticBezierTo(6, -3, 1, 0)
    ..close();
  void _scurry(
    Canvas c,
    Traveler actor,
    double t,
    double facing,
    double distance,
    double speed,
    bool detail,
  ) {
    final step = distance * 2 * math.pi;
    final beat = math.sin(step);
    final rabbit = actor == Traveler.rabbit;
    final base = rabbit ? _ivory : const Color(0xffb47855);
    final foot = rabbit ? const Color(0xffdca786) : const Color(0xff7d423a);
    _oval(c, _shadow, 0, 0, 21, 3.2);
    if (actor == Traveler.crab) {
      _crab(c, beat, t, facing, detail);
      return;
    }
    final jump = rabbit ? (1 - math.cos(step)) * speed * 3 : speed * beat * .7;
    final back = -5 * facing;
    c.translate(0, -jump);
    if (rabbit) {
      _oval(c, _ivory, back * 1.9, -6 + beat, 6, 6);
    } else {
      c.save();
      c.scale(facing, 1);
      c.rotate(beat * .18);
      c.drawPath(
        _tail,
        _line
          ..color = foot
          ..strokeWidth = 1.35,
      );
      c.restore();
    }
    _oval(c, foot, -4 + beat * 1.5, -1.3, 7, 2.9);
    _oval(c, foot, 4 - beat * 1.5, -1.5, 6, 3);
    _oval(c, base, 0, -6, 13 + 4 * facing.abs(), rabbit ? 13 : 10);
    final frontal = 1 - facing.abs();
    final x = 6.9 * facing;
    final y = rabbit ? -11.2 : -7.2;
    _oval(c, foot, back, -5.6, 5.9, 7.7);
    _oval(c, base, back - .45 * facing, -5.5, 5.9, 7.7);
    if (rabbit) {
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.translate(x + side * 1.8, y - 2);
        c.rotate(
          side * .2 + math.sin(t * 4) * .13 - facing * (.19 + .43 * speed),
        );
        _oval(c, base, 0, -5, 4.3, 13);
        _oval(c, const Color(0xfff6a8a2), 0, -5, 2.3, 10);
        c.restore();
      }
      _segment(c, _teal, 2.9, x * .5 - 3, -10, x * .5 + 3, -10.8);
    } else {
      for (final side in [-1.0, 1.0]) {
        final ear = x - 2.9 * facing + side * 4.8 * frontal;
        _oval(c, foot, ear, y - 3, 8.6, 8.6);
        _oval(c, const Color(0xfffab1a0), ear, y - 3.4, 6, 6);
      }
    }
    _oval(c, base, x, y, 11.7, 10);
    _oval(c, _ivory, x + 2.8 * facing, y + 1.65, 6.3, 4.6);
    _oval(c, _ink, x + 1.5 * facing + frontal * 2.7, y - .8, 2.1, 2.6);
    if (frontal > .1) {
      _oval(
        c,
        _ink,
        x + 1.5 * facing - frontal * 2.7,
        y - .8,
        2.1 * frontal,
        2.6,
      );
    }
    _oval(c, foot, x + 5.6 * facing, y + 1.15, 2.2, 1.8);
    if (detail) {
      _oval(
        c,
        const Color(0xfff28f85),
        x - 1.3 * facing - 3.3 * frontal,
        y + 1,
        2.7,
        1.7,
      );
    }
  }

  void _crab(Canvas c, double beat, double t, double facing, bool detail) {
    const coral = Color(0xffeb4c3a);
    const maroon = Color(0xff9c3134);
    for (final side in [-1.0, 1.0]) {
      for (var j = 0; j < 3; j++) {
        final x = side * (4.0 + 3 * j);
        _segment(c, maroon, 1.7, x * .75, -6, x + side * 1.5, -4);
        _segment(c, maroon, 1.7, x + side * 1.5, -4, x + beat, -1.2);
      }
      final x = side * 10;
      _segment(c, coral, 2.2, side * 4, -6, x, -10);
      c.save();
      c.translate(x, -10);
      c.rotate(side * .29 + .31 * math.cos(t * 4 + side));
      _shape(c, _claw, coral);
      c.restore();
    }
    _oval(c, maroon, 0, -6.6, 17, 10);
    _oval(c, coral, 0, -7, 16, 9.5);
    for (final side in [-1.0, 1.0]) {
      final x = side * 4;
      _segment(c, maroon, 2.2, x, -9, x, -13);
      _oval(c, _ivory, x, -13, 4.6, 4.6);
      _oval(c, _ink, x + facing, -13, 2.25, 2.6);
      if (detail) _oval(c, _gold, x, -7, 2.6, 1.9);
    }
    _segment(c, maroon, 1.3, -1, -6.4, 1, -6.4);
  }
}
