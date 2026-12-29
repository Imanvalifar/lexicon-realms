import 'dart:ui';

import 'package:lexicon_realms/core/services/svg_picture_cache.dart';

/// Optional floor contact for a character standing inside a landscape.
/// The menu and battle renderers use their normal rig when this is absent.
class FootContact {
  const FootContact(this.cast);
  final double cast;

  // Space below the soles for the penumbra, as a fraction of the figure.
  static const aspect = .90;
  static const baseline = .95;
  static final _soles = Expando<double>();

  /// Use the installed body, including replacement boots. The rounded paws'
  /// Bézier controls extend below the visible edge at 411. Shorter feet
  /// (notably the owl) end above that line.
  static double sole(ParsedSvg body, bool animal) {
    final cached = _soles[body];
    if (cached != null) return cached;
    var y = 0.0;
    for (final item in body.paths) {
      final bottom = item.path.getBounds().bottom + item.strokeWidth / 2;
      if (bottom > y) y = bottom;
    }
    final edge = y.clamp(395.0, animal ? 411.0 : 414.0);
    _soles[body] = edge;
    return edge;
  }

  static final _shade = Paint()
    ..shader = Gradient.radial(
      Offset.zero,
      1,
      const [Color(0xff170f24), Color(0x94170f24), Color(0x00170f24)],
      const [0, .45, 1],
    );

  void paint(Canvas canvas, Offset feet, double scale, bool animal) {
    canvas.save();
    canvas.translate(feet.dx, feet.dy);
    canvas.scale(scale);
    void shade(double x, double y, double w, double h, double opacity) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(w, h);
      canvas.drawCircle(
        Offset.zero,
        1,
        _shade..color = Color.fromRGBO(0, 0, 0, opacity),
      );
      canvas.restore();
    }

    final stride = animal ? 42.0 : 59.0;
    shade(35 * cast, 4, animal ? 115 : 144, 16, .32);
    for (final side in [-1, 1]) {
      shade(side * stride, -2, animal ? 40 : 53, 10, .71);
    }
    canvas.restore();
  }
}
