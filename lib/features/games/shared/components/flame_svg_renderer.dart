import 'package:flutter/painting.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';

/// Lightweight Flame-side SVG renderer backed by [SvgPictureCache].
///
/// Components call [load] in `onLoad()` and [paint] inside `render(Canvas)`
/// so every Flame world renders crisp vector game elements with zero PNGs.
class FlameSvgRenderer {
  FlameSvgRenderer(this.assetPath);

  final String assetPath;
  ParsedSvg? _svg;

  bool get isLoaded => _svg != null;

  Future<void> load() async {
    try {
      _svg = await SvgPictureCache.load(assetPath);
    } catch (_) {
      // Safe fallback in unit tests where rootBundle may not include all assets.
      _svg = null;
    }
  }

  void paint(
    Canvas canvas,
    Rect bounds, {
    BoxFit fit = BoxFit.contain,
    ColorFilter? colorFilter,
  }) {
    final svg = _svg;
    if (svg == null) return;
    SvgPictureCache.paintInto(
      canvas,
      svg,
      bounds,
      fit: fit,
      colorFilter: colorFilter,
    );
  }
}
