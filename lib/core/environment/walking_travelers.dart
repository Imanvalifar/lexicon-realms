part of 'traveler_renderer.dart';

/// The path is the line under the shoes. The far boot and swinging arm
/// pass behind the coat. The bag, scarf and front hand stay above it.
extension _Walkers on TravelerRenderer {
  static final _mantle = Path()
    ..moveTo(-3, -17)
    ..quadraticBezierTo(-6, -12, -10, -8)
    ..lineTo(-6, -8)
    ..lineTo(-7, -6)
    ..quadraticBezierTo(-3, -6, 1, -9)
    ..lineTo(1, -15)
    ..close();
  static final _coat = Path()
    ..moveTo(-3, -16)
    ..quadraticBezierTo(1, -18, 3, -15)
    ..lineTo(5, -6)
    ..quadraticBezierTo(0, -4, -5, -6)
    ..close();
  static final _cap = Path()
    ..moveTo(-5, -20)
    ..quadraticBezierTo(-5, -27, 2, -25)
    ..lineTo(4, -22)
    ..lineTo(7, -21)
    ..quadraticBezierTo(4, -20, -5, -20);
  static final _scholarHat = Path()
    ..moveTo(-6, -21)
    ..lineTo(-3, -22)
    ..quadraticBezierTo(-2, -25, -5, -29)
    ..quadraticBezierTo(1, -28, 4, -22)
    ..lineTo(6, -21)
    ..quadraticBezierTo(2, -19, -6, -21);
  void _walk(
    Canvas canvas,
    Traveler actor,
    double t,
    double facing,
    double steps,
    double speed,
    bool detail,
  ) {
    final (coat, accent, hood) = switch (actor) {
      Traveler.climber => (
        const Color(0xffc94340),
        const Color(0xffffdd60),
        const Color(0xff15637e),
      ),
      Traveler.scholar => (
        const Color(0xff59438e),
        const Color(0xff9ce5ed),
        const Color(0xff352658),
      ),
      _ => (_teal, const Color(0xffffa733), const Color(0xff98344a)),
    };
    final gait = steps * math.pi * 2;
    final frontal = 1 - facing.abs();
    final stride = math.sin(gait) * 3.4 * facing.abs() + 2.3 * frontal;
    final lift = math.cos(gait) * 2.4;
    _oval(canvas, _shadow, 0, 0, 13, 2.8);
    // Keep the boots planted as the body turns at each end.
    for (final side in [-1.0, 1.0]) {
      final foot = side * stride;
      final y = -1 - math.max(0.0, side * lift) * speed;
      final knee =
          foot * (.48 + .38 * frontal) + facing * (.65 + (-1 - y) * .7);
      _segment(canvas, _ink, 2.3, 0, -7, knee, -4.1);
      _segment(canvas, _ink, 2.1, knee, -4.1, foot, y);
      _segment(canvas, _ink, 2.0, foot, y, foot + facing * 1.6, y);
    }
    canvas.translate(0, -.6 * speed * math.cos(2 * gait));
    canvas.save();
    canvas.scale(facing, 1);
    canvas.translate(-1, -15);
    canvas.rotate(.07 * math.sin(4.3 * t) + .09 * speed);
    canvas.translate(1, 15);
    _shape(canvas, _mantle, hood);
    canvas.restore();
    _shape(canvas, _coat, _ink);
    canvas.save();
    canvas.translate(0, -.5);
    canvas.scale(.87, 1);
    _shape(canvas, _coat, coat);
    canvas.restore();
    if (detail) {
      _segment(canvas, accent, 1.1, -3, -7, 3, -7);
      _segment(
        canvas,
        const Color(0xff714532),
        1.3,
        3 * facing,
        -15,
        -3 * facing,
        -8,
      );
    }
    final hand = -stride * .72 - 1;
    _segment(canvas, hood, 2.9, -2 * facing, -14, hand * facing, -10.5);
    _oval(canvas, const Color(0xffffcb87), hand * facing, -10, 2.7, 2.7);
    if (actor == Traveler.climber) {
      final stick = 6 * (facing + frontal) + stride * .45;
      _segment(canvas, _ink, 1.1, stick, -15, stick - stride * .6, -1);
      _segment(canvas, coat, 2, 2 * facing, -14, stick, -12);
      _oval(canvas, accent, stick, -15, 2, 2);
    } else if (actor == Traveler.scholar) {
      _segment(
        canvas,
        const Color(0xff863e30),
        3.6,
        1 * facing,
        -10,
        5 * facing,
        -11,
      );
      _segment(canvas, _ivory, 1.8, 1.2 * facing, -10, 4.8 * facing, -11);
    } else {
      final x = -4 * facing;
      _oval(canvas, const Color(0xff703b2c), x, -10, 6, 6);
      _segment(canvas, const Color(0xffd98940), 3.8, x - 1, -11, x + 1, -11);
      _oval(canvas, _gold, x, -10, 1.6, 1.6);
    }
    _oval(canvas, hood, 0, -19.4, 10, 10);
    _oval(canvas, const Color(0xfff3b67c), 1.8 * facing, -18.8, 7, 6);
    _oval(canvas, _ink, 3.35 * facing + 1.65 * frontal, -19.3, 1.35, 1.8);
    if (frontal > .12) {
      _oval(
        canvas,
        _ink,
        1.85 * facing - 1.65 * frontal,
        -19.3,
        1.35 * frontal,
        1.8,
      );
    }
    _segment(canvas, accent, 2.1, -3, -15.6, 3, -15.3);
    _segment(
      canvas,
      accent,
      1.8,
      -2 * facing,
      -15.6,
      -7 * facing,
      -14.2 + math.sin(t * 6),
    );
    if (actor == Traveler.climber) {
      _oval(canvas, _ivory, 0, -24.3, 3.9, 3.9);
      _segment(canvas, accent, 2, -4, -21, 4, -21);
    } else {
      canvas.scale(facing < 0 ? -1 : 1, 1);
      _shape(canvas, actor == Traveler.scholar ? _scholarHat : _cap, hood);
      if (detail) _segment(canvas, accent, 1.2, -3, -22, 2, -22);
    }
  }
}
