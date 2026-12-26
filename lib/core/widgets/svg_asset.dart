import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an `.svg` asset from `assets/images/` using [SvgPictureCache].
class SvgAsset extends StatefulWidget {
  const SvgAsset(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.colorFilter,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final ColorFilter? colorFilter;

  @override
  State<SvgAsset> createState() => _SvgAssetState();
}

class _SvgAssetState extends State<SvgAsset> {
  ParsedSvg? _svg;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant SvgAsset oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _load();
    }
  }

  Future<void> _load() async {
    final path = widget.assetPath;
    final parsed = await SvgPictureCache.load(path);
    if (mounted && path == widget.assetPath) {
      setState(() => _svg = parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: _svg == null
          ? const SizedBox.shrink()
          : CustomPaint(
              painter: _SvgPainter(
                svg: _svg!,
                fit: widget.fit,
                colorFilter: widget.colorFilter,
              ),
            ),
    );
  }
}

class _SvgPainter extends CustomPainter {
  const _SvgPainter({
    required this.svg,
    required this.fit,
    this.colorFilter,
  });

  final ParsedSvg svg;
  final BoxFit fit;
  final ColorFilter? colorFilter;

  @override
  void paint(Canvas canvas, Size size) {
    SvgPictureCache.paintInto(
      canvas,
      svg,
      Offset.zero & size,
      fit: fit,
      colorFilter: colorFilter,
    );
  }

  @override
  bool shouldRepaint(covariant _SvgPainter oldDelegate) {
    return oldDelegate.svg != svg ||
        oldDelegate.fit != fit ||
        oldDelegate.colorFilter != colorFilter;
  }
}
