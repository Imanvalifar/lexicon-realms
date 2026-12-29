part of 'traveler_renderer.dart';

/// Scaled at the shoulder joint. The far wing leads slightly, giving the
/// bird a readable silhouette even during the horizontal part of a beat.
extension _Fliers on TravelerRenderer {
  static final _feathers = Path()
    ..moveTo(-2, 1)
    ..quadraticBezierTo(-7, -1, -12, -12)
    ..lineTo(-8, -9)
    ..lineTo(-11, -14)
    ..lineTo(-6, -11)
    ..lineTo(-8, -15)
    ..quadraticBezierTo(1, -10, 3, -2)
    ..lineTo(2, 1)
    ..close();
  static final _crest = Path()
    ..moveTo(-5, -8)
    ..quadraticBezierTo(0, -5, 2, 0)
    ..quadraticBezierTo(-4, -1, -5, -8);
  static final _sickle = Path()
    ..moveTo(-2, 1)
    ..quadraticBezierTo(-4, -7, -14, -14)
    ..quadraticBezierTo(0, -11, 3, 0)
    ..close();
  static final _membrane = Path()
    ..moveTo(-2, 2)
    ..quadraticBezierTo(-4, -4, -7, -1)
    ..quadraticBezierTo(-8, -7, -13, -6)
    ..quadraticBezierTo(-12, -9, -17, -11)
    ..lineTo(-4, -11)
    ..lineTo(-1, -14)
    ..lineTo(3, -1)
    ..close();
  static final _rudder = Path()
    ..moveTo(-4, 0)
    ..lineTo(-15, -5)
    ..lineTo(-11, 0)
    ..lineTo(-15, 3)
    ..close();

  void _fly(Canvas c, Traveler actor, double t, double facing, bool detail) {
    final swift = actor == Traveler.swift;
    final owl = actor == Traveler.owl;
    final bat = actor == Traveler.bat;
    final hum = actor == Traveler.hummingbird;
    final (plumage, breast, tip, frequency) = switch (actor) {
      Traveler.gull => (
        _ivory,
        const Color(0xffd7e6eb),
        const Color(0xff586179),
        8.0,
      ),
      Traveler.swift => (
        const Color(0xff243258),
        _ivory,
        const Color(0xff516394),
        14.4,
      ),
      Traveler.owl => (
        const Color(0xff9b5036),
        const Color(0xffffd68b),
        const Color(0xff562e37),
        9.1,
      ),
      Traveler.bat => (
        const Color(0xff3f2b66),
        const Color(0xff735599),
        _ink,
        16.7,
      ),
      _ => (_teal, const Color(0xffff6b47), const Color(0xff52dab6), 30.1),
    };
    final wing = bat
        ? _membrane
        : (swift || hum)
        ? _sickle
        : _feathers;
    final gliding = (bat || hum)
        ? 0.0
        : (.55 + math.sin(t * 1.48)).clamp(0.0, 1.0);
    final beat = math.sin(t * frequency);
    final spread = .91 * (1 - gliding) * beat + .38 * gliding;
    c.translate(0, math.sin(2.25 * t) * 1.9 + spread * .65);
    c.rotate(facing * (hum ? -.46 : -.09));
    if (!owl && !bat) {
      c.save();
      c.scale(facing, swift ? 1 : .68);
      _shape(c, _rudder, plumage);
      c.restore();
    }
    // Mirror only the forward sweep. Both wings still span the body
    // when a turn brings the bird momentarily head on.
    final yaw = 1 - facing.abs();
    c.save();
    c.scale(facing * .39 - yaw, .12 - spread * .74);
    _shape(c, wing, tip);
    c.restore();
    final w = (owl ? 15 : 18.0) - yaw * 7;
    final h = owl ? 11.0 : 8.0;
    _oval(c, _ink, 0, 0, w + .65, h + .7);
    _oval(c, plumage, 0, 0, w, h);
    _oval(c, breast, 1.4 * facing, 1.25, w * .69, h * .64);
    c.save();
    c.scale(facing + yaw, spread + .13);
    _shape(c, wing, bat ? _ink : plumage);
    if (detail) {
      if (bat) {
        _segment(c, plumage, 1.1, 0, -1, -4, -10);
        _segment(c, plumage, 1.1, -4, -10, -14, -10);
      } else if (!swift && !hum) {
        _shape(c, _crest, tip);
        _segment(c, tip, 1.25, -7, -10, -9.5, -12.2);
      } else {
        _segment(c, tip, 1.12, -1, -3, -5, -9);
      }
    }
    c.restore();
    final head = (owl ? 4.0 : 6.75) * facing;
    final r = owl
        ? 10.8
        : bat
        ? 8.4
        : 7.0;
    if (owl || bat) {
      for (final side in [-1.0, 1.0]) {
        _segment(
          c,
          plumage,
          2.6,
          head + side * 1.7,
          -4,
          head + side * 3.6,
          -8.4,
        );
      }
    } else {
      _segment(
        c,
        hum ? _ink : _gold,
        hum ? 1.3 : 2.1,
        head,
        -2.9,
        head + (hum ? 10 : 6) * facing,
        -2.3,
      );
    }
    _oval(c, plumage, head, -3, r, r);
    if (owl || bat) {
      for (final side in [-1.0, 1.0]) {
        final x = head + side * r * .18;
        _oval(c, bat ? _gold : breast, x, -3.25, r * .39, r * .45);
        _oval(c, _ink, x + .48 * facing, -3.1, r * .18, r * .25);
      }
      if (owl) _oval(c, _gold, head, -1, 1.9, 2.2);
    } else {
      final x = head + 1.15 * facing + yaw * 1.7;
      if (detail) _oval(c, _ivory, x, -3.5, 3.1, 3.1);
      _oval(c, _ink, x, -3.4, 1.9, 1.9);
      if (yaw > .1) {
        _oval(c, _ink, x - 3.4 * yaw, -3.4, 1.9 * yaw, 1.9);
        _oval(c, _gold, head + facing * 2.5, -1.4, 2.2 * yaw, 1.5);
      }
    }
  }

  static final _silkWing = Path()
    ..moveTo(0, 0)
    ..cubicTo(5, -5, 11, -13, 14, -9)
    ..quadraticBezierTo(15, 0, 4, 1)
    ..quadraticBezierTo(14, 2, 7, 9)
    ..quadraticBezierTo(3, 7, 0, 0);
  static final _glassWing = Path()
    ..moveTo(0, 0)
    ..cubicTo(1, -10, 12, -13, 9, -7)
    ..quadraticBezierTo(8, -3, 0, 0);

  void _hover(Canvas c, Traveler actor, double t, double facing, bool detail) {
    final bee = actor == Traveler.bee;
    final moth = actor == Traveler.moth;
    final pulse = math.sin(
      t *
          (bee
              ? 27
              : moth
              ? 11
              : 22),
    );
    c.translate(0, 3 * math.cos(t * 2.6) + .6 * pulse);
    c.rotate(.19 * math.sin(t * 2.8));
    if (moth) {
      for (final side in [-1.0, 1.0]) {
        c.save();
        c.scale(side * (.6 + .34 * pulse), .85);
        _shape(c, _silkWing, const Color(0xff554678));
        c.scale(.91, .86);
        _shape(c, _silkWing, const Color(0xffb8f6d1));
        _oval(c, const Color(0xff81528c), 9, -4, 4, 4);
        if (detail) {
          _oval(c, _gold, 9, -4, 2.5, 2.5);
          _segment(c, const Color(0xff2b867b), 1.4, 4, 3, 7, 6);
        }
        c.restore();
        _segment(c, _ink, 1, 0, -3, side * 3, -7);
      }
      _oval(c, _ink, 0, 0, 4, 11);
      _oval(c, _ivory, 0, -1.5, 2.8, 5);
      return;
    }
    final yaw = 1 - facing.abs();
    if (bee) {
      _segment(c, _ink, 1.4, 0, 0, -9 * facing, 1.6);
      _oval(c, _ink, 0, 0, 14 - 5 * yaw, 9.3);
      _oval(c, _gold, 0, 0, 12 - 5 * yaw, 8);
      _segment(c, _ink, 2.6, -1 * facing, -3.5, -2 * facing, 3.5);
    } else {
      for (var i = 0; i < 7; i++) {
        final x = (-2.5 * i + 2) * facing;
        _oval(
          c,
          i.isEven ? _teal : const Color(0xff78f5ed),
          x,
          i * .27,
          3.7,
          3.4 - i * .24,
        );
      }
    }
    for (final side in [-1.0, 1.0]) {
      c.save();
      if (!bee) {
        c.save();
        c.rotate(side * 1.25);
        c.scale(.87 * side, .62 - pulse * .23);
        _shape(c, _glassWing, _teal);
        c.scale(.85, .89);
        _shape(c, _glassWing, const Color(0xff9aeece));
        c.restore();
      }
      c.rotate((bee ? .13 : -.49) * side + facing * .37);
      c.scale((bee ? .74 : 1.26) * side, .7 + pulse * .3);
      _shape(c, _glassWing, bee ? const Color(0xff99c7ef) : _teal);
      c.scale(.85, .87);
      _shape(c, _glassWing, bee ? _ivory : const Color(0xffb2f6ff));
      if (detail) _segment(c, const Color(0xff88b9c4), .7, 1, -1, 7, -7);
      c.restore();
    }
    final x = (bee ? 5.25 : 4.25) * facing;
    if (bee) _segment(c, _ink, 1.1, x, -2, x + 2 * facing, -6);
    _oval(c, _ink, x, -.8, 7.2, 7.2);
    _oval(
      c,
      bee ? _ivory : const Color(0xff8dffeb),
      x + 1.3 * facing,
      -1.3,
      2.5,
      3.3,
    );
    if (detail) _oval(c, _ink, x + 1.9 * facing, -1.2, 1.3, 2);
  }
}
