part of 'traveler_renderer.dart';

extension _RiversideTravelers on TravelerRenderer {
  void _firefly(Canvas c, double t, double facing, bool detail) {
    const amber = Color(0xffffa12c);
    const lemon = Color(0xffffff94);
    const wing = Color(0xffa7f8eb);
    final flash = .5 + .5 * math.cos(t * 3.2);
    final beat = math.sin(t * 28);
    c.translate(0, 2 * math.sin(t * 4));
    c.rotate(facing * .84 + .13 * math.cos(t * 3));
    // The surrounding light pulses independently of the solid insect.
    final span = 15 + 11 * flash;
    _oval(c, const Color(0x36ffe748), 0, 4, span, span);
    if (detail) _oval(c, const Color(0x65fffd86), 0, 4, span * .6, span * .6);
    _oval(c, _ink, 0, 2, 9, 15);
    _oval(c, Color.lerp(amber, lemon, flash)!, 0, 5, 6, 6.2);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.rotate(beat * .76);
      _oval(c, _ink, 6, 0, 12, 5);
      _oval(c, wing, 6.4, 0, 9.5, 3.3);
      if (detail) _oval(c, _ivory, 9, -.44, 3, 1.5);
      c.restore();
      _segment(c, _ink, .95, 0, -5, side * 4, -10);
    }
    _oval(c, _ink, 0, -4, 8, 8.5);
    _oval(c, amber, 0, -1.8, 5, 1.5);
    if (detail) _oval(c, _ivory, 1, -5, 2, 2);
  }

  static final _frame = Path()
    ..moveTo(0, -15)
    ..lineTo(13, -4)
    ..lineTo(0, 14)
    ..lineTo(-13, -4)
    ..close();
  static final _silk = Path()
    ..moveTo(0, -13)
    ..lineTo(11, -4)
    ..lineTo(0, 11)
    ..lineTo(-11, -4)
    ..close();
  static final _panels = Path()
    ..moveTo(0, -13)
    ..lineTo(11, -4)
    ..lineTo(0, -4)
    ..close()
    ..moveTo(0, 11)
    ..lineTo(-11, -4)
    ..lineTo(0, -4)
    ..close();

  void _kite(Canvas c, double t, double velocity, bool detail) {
    const vermilion = Color(0xffee3451);
    const blue = Color(0xff1281ae);
    c.rotate(.5 * velocity + .15 * math.sin(t * 2.7));
    // A gust reaches the last bow later than the first.
    var x = 0.0;
    var y = 12.0;
    for (var i = 1; i <= 6; i++) {
      final bend = math.sin(t * 5 - i * .87);
      final dx = 2.4 * bend - velocity;
      final nextX = x + dx;
      final nextY = y + math.sqrt(14 - dx * dx);
      _segment(c, _ink, 1.2, x, y, nextX, nextY);
      x = nextX;
      y = nextY;
      if (i.isEven && (detail || i == 4)) {
        final color = i == 4 ? _gold : vermilion;
        _segment(c, color, 3.3, x - 3, y + dx, x + 3, y - dx);
        _oval(c, _ink, x, y, 2.2, 2.2);
      }
    }
    c.scale(.91 + .09 * math.cos(3.1 * t), 1);
    _shape(c, _frame, _ink);
    _shape(c, _silk, blue);
    _shape(c, _panels, vermilion);
    _segment(c, _ivory, 1.4, 0, -12, 0, 10);
    _segment(c, _ivory, 1.4, -10, -4, 10, -4);
    _oval(c, _gold, 0, -4, 5, 5);
    if (detail) _oval(c, _ivory, .6, -4.6, 2, 2);
  }
}
