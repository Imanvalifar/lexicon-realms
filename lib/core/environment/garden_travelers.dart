part of 'traveler_renderer.dart';

extension _GardenVisitors on TravelerRenderer {
  static final _forewing = Path()
    ..moveTo(0, 0)
    ..cubicTo(2, -10, 9, -17, 15, -15)
    ..quadraticBezierTo(19, -7, 9, -2)
    ..close();
  static final _hindwing = Path()
    ..moveTo(0, -2)
    ..cubicTo(11, -8, 16, 1, 10, 5)
    ..quadraticBezierTo(4, 9, 0, -2)
    ..close();

  void _monarch(Canvas c, double t, double facing, bool detail) {
    const copper = Color(0xfff57026);
    // Alternate quick paired wingbeats and long glides. Keep the thorax
    // upright while the wings bank independently on either side of it.
    final beat = math.sin(t * 13) * (.52 + .48 * math.cos(3 * t));
    c.translate(0, 2 * math.sin(t * 3));
    c.rotate(.27 * facing + .08 * math.sin(t * 4));
    for (final side in [-1.0, 1.0]) {
      final spread = .68 + .29 * beat - .15 * facing * side;
      c.save();
      c.scale(side * spread, 1);
      c.rotate(.23 * beat);
      _shape(c, _hindwing, _ink);
      _shape(c, _forewing, _ink);
      c.scale(.82, .8);
      _shape(c, _hindwing, _gold);
      _shape(c, _forewing, copper);
      if (detail) {
        _segment(c, _ink, 1.1, 1, -1, 13, -13);
        _segment(c, _ink, .9, 8, -8, 15, -9);
        _segment(c, _ink, 1, 1, -.5, 10, 4);
        _oval(c, _ivory, 15, -16, 2.5, 2.2);
        _oval(c, _ivory, 17, -12, 1.9, 2);
      }
      c.restore();
      _segment(c, _ink, .85, 0, -4, 3.6 * side, -8);
    }
    _oval(c, _ink, 0, .2, 3.5, 12);
    _oval(c, _ink, 0, -5, 4.7, 4.7);
    if (detail) _oval(c, _ivory, .6, -5.6, 1.6, 1.6);
  }

  void _skink(
    Canvas c,
    double t,
    double facing,
    double distance,
    double speed,
    bool detail,
  ) {
    const scales = Color(0xff1e9d9b);
    const stripe = Color(0xff9fffd2);
    const toes = Color(0xff174454);
    final stride = 2 * math.pi * distance;
    final swing = speed * math.sin(stride);
    final front = 1 - facing.abs();
    _oval(c, _shadow, 0, 0, 32 - front * 14, 4);
    // Each successive segment follows the hips a little later. The tail
    // curls toward the viewer as the lizard turns to face the other bank.
    var x = -5 * facing;
    var y = -4.0;
    for (var i = 1; i <= 7; i++) {
      final nextX = x - facing * 3.2 + front * 2 * math.cos(i * .48);
      final nextY =
          -4 -
          i * .5 +
          2.5 * math.sin(stride - i * .38) * speed +
          math.sin(t * 2 - i * .4) -
          front * i;
      _segment(c, scales, 5.4 - i * .64, x, y, nextX, nextY);
      x = nextX;
      y = nextY;
    }
    // Opposite fore and hind feet move as a pair.
    for (final hip in [-1.0, 1.0]) {
      for (final side in [-1.0, 1.0]) {
        final joint = hip * 5 * facing + side * (3 + front);
        final toe = joint + hip * side * swing * 3;
        final lift = math.max(0.0, hip * side * math.cos(stride) * speed);
        _segment(c, toes, 2.6, joint, -4, toe, -1 - lift * 2);
        _oval(c, toes, toe + facing, -.9 - lift * 2, 4.7, 1.9);
      }
    }
    _oval(c, scales, 0, -5, 18 - 7 * front, 9);
    _oval(c, stripe, 0, -3.6, 15 - 6 * front, 2.1);
    final hx = 9 * facing;
    final hy = -7 + .48 * swing + .42 * math.sin(3 * t);
    _oval(c, scales, hx, hy, 12, 9.7);
    _oval(c, _ivory, hx + 1.4 * facing, hy + 2.1, 9, 3.1);
    for (final eye in [1.0, if (front > .5) -1.0]) {
      final ex = hx + 2.6 * front * eye;
      _oval(c, _gold, ex, hy - 1, 4.3, 4.3);
      _oval(c, _ink, ex, hy - 1, 2.7, 3.3);
    }
    if (detail) {
      for (var i = -1; i <= 1; i++) {
        _oval(c, _gold, i * 3.6, -7.4, 1.9, 1.9);
      }
    }
  }
}
