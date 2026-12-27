import 'dart:math' as math;
import 'dart:ui';

/// In landscape the table runs from left to right with labels down the
/// right edge. Transform input through the inverse of the paint transform.
/// A resize during a shot reprojects that shot without changing its outcome.
class PrismViewport {
  PrismViewport(this.size, this.lanes);

  final Size size;
  final int lanes;

  bool get wide => size.width > size.height * 1.28;
  double get _across => wide ? size.height : size.width;
  double get _along => wide ? size.width : size.height;
  double get _inset => math.min(_across * 0.084, _along * 0.085);
  double get _label => wide ? math.min(190.0, _along * 0.27)
      : math.min(54.0, _along * 0.16);
  double get _panel => wide ? math.min(112.0, _along * 0.19)
      : math.min(64.0, _along * 0.18);
  double get span => math.max(1.0, _across - 2 * _inset);
  double get run => math.max(1.0, _along - _label - _panel - 2 * _inset);
  double get depth => (run / span).clamp(0.65, 3.4);
  double get unit => math.min(span, run / 0.72);

  Rect get field => wide
      ? Rect.fromLTWH(_panel + _inset, _inset, run, span)
      : Rect.fromLTWH(_inset, _label + _inset, span, run);

  Rect get panel => wide
      ? Rect.fromLTWH(0, 0, _panel, size.height)
      : Rect.fromLTWH(0, size.height - _panel, size.width, _panel);

  Rect label(int lane) {
    final step = _across / lanes;
    return wide
        ? Rect.fromLTWH(size.width - _label, step * lane, _label, step)
        : Rect.fromLTWH(step * lane, 0, step, _label);
  }

  Offset project(Offset p, double depth) => wide
      ? Offset(field.right - p.dy * run / depth, field.top + p.dx * span)
      : Offset(field.left + p.dx * span, field.top + p.dy * run / depth);

  Offset unproject(Offset p, double depth) => wide
      ? Offset((p.dy - field.top) / span, (field.right - p.dx) * depth / run)
      : Offset((p.dx - field.left) / span, (p.dy - field.top) * depth / run);
}
