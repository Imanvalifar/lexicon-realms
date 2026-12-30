import 'dart:math' as math;

import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../catalog/hero_visual_catalog.dart';
import '../painters/hero_character_painter.dart';

/// Paints a crop rectangle of a 360x460 layered SVG asset into the widget box.
class HeroSvgCrop extends StatefulWidget {
  const HeroSvgCrop({
    super.key,
    required this.assetPaths,
    required this.cropRect,
    this.fitInk = false,
    this.width,
    this.height,
    this.colorFilter,
  });

  final List<String> assetPaths;
  final Rect cropRect;
  final bool fitInk;
  final double? width;
  final double? height;
  final ColorFilter? colorFilter;

  @override
  State<HeroSvgCrop> createState() => _HeroSvgCropState();
}

class _HeroSvgCropState extends State<HeroSvgCrop> {
  Map<String, ParsedSvg> _parts = const {};

  @override
  void initState() {
    super.initState();
    _resolveParts();
  }

  @override
  void didUpdateWidget(covariant HeroSvgCrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPaths.join('|') != widget.assetPaths.join('|')) {
      _resolveParts();
    }
  }

  void _resolveParts() {
    final cached = HeroPartCache.peek(widget.assetPaths);
    if (widget.assetPaths.every(cached.containsKey)) {
      _parts = cached;
      return;
    }
    // Several pets share eyes. Reserve the crop while a new face loads so
    // a cold preview cannot show just the eyes or a previously worn hat.
    _parts = const {};
    _load();
  }

  Future<void> _load() async {
    final key = widget.assetPaths.join('|');
    final loaded = await HeroPartCache.preload(widget.assetPaths);
    if (!mounted || widget.assetPaths.join('|') != key) return;
    setState(() => _parts = loaded);
  }

  @override
  Widget build(BuildContext context) {
    if (_parts.isEmpty) {
      return SizedBox(width: widget.width, height: widget.height);
    }
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _MultiLayerCropPainter(
            paths: widget.assetPaths,
            parts: _parts,
            cropRect: widget.fitInk && _parts.length == 1
                ? HeroPartCache.inkBounds(_parts.values.single)
                : widget.cropRect,
            colorFilter: widget.colorFilter,
          ),
        ),
      ),
    );
  }
}

class _MultiLayerCropPainter extends CustomPainter {
  const _MultiLayerCropPainter({
    required this.paths,
    required this.parts,
    required this.cropRect,
    this.colorFilter,
  });

  final List<String> paths;
  final Map<String, ParsedSvg> parts;
  final Rect cropRect;
  final ColorFilter? colorFilter;

  @override
  void paint(Canvas canvas, Size size) {
    final effective = math.min(
      size.width / cropRect.width,
      size.height / cropRect.height,
    );
    final tx =
        (size.width - cropRect.width * effective) / 2 -
        cropRect.left * effective;
    final ty =
        (size.height - cropRect.height * effective) / 2 -
        cropRect.top * effective;
    final bounds = Rect.fromLTWH(tx, ty, 360 * effective, 460 * effective);

    canvas.save();
    // Clip to the widget bounds so overlapping tall weapon layers stay clean.
    canvas.clipRect(Offset.zero & size);
    for (final path in paths) {
      final svg = parts[path];
      if (svg == null) continue;
      if (colorFilter == null && paths.length > 1) {
        canvas.save();
        canvas.translate(tx, ty);
        canvas.scale(effective);
        HeroPartCache.drawLayer(canvas, svg, effective);
        canvas.restore();
      } else {
        SvgPictureCache.paintInto(
          canvas,
          svg,
          bounds,
          colorFilter: colorFilter,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MultiLayerCropPainter old) =>
      old.parts.length != parts.length ||
      old.cropRect != cropRect ||
      old.colorFilter != colorFilter ||
      old.paths.join('|') != paths.join('|');
}

/// Crisp vector gear icon for a shop item (weapons, shields, hats, gear).
class HeroGearIcon extends StatelessWidget {
  const HeroGearIcon({
    super.key,
    required this.itemId,
    this.size = 64,
    this.width,
    this.height,
    this.colorFilter,
  });

  final String itemId;
  final double size;
  final double? width;
  final double? height;
  final ColorFilter? colorFilter;

  @override
  Widget build(BuildContext context) {
    final path = HeroVisualCatalog.itemAssetPath(itemId);
    if (path == null) return SizedBox.square(dimension: size);
    return HeroSvgCrop(
      assetPaths: [path],
      cropRect: HeroVisualCatalog.thumbRect(itemId),
      fitInk: CompanionCatalog.setsByItem.containsKey(itemId),
      width: width ?? size,
      height: height ?? size,
      colorFilter: colorFilter,
    );
  }
}

/// Bust portrait of a fantasy hero (head, hair, eyes, hat and shoulders)
/// rendered from the real character SVG layers.
class HeroBustAvatar extends StatelessWidget {
  const HeroBustAvatar({
    super.key,
    required this.companionId,
    this.size = 52,
    this.equippedItems = const {},
    this.borderColor,
    this.backgroundColor,
  });

  final String companionId;
  final double size;
  final Map<String, String> equippedItems;
  final Color? borderColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final spec = CompanionCatalog.byId(companionId);
    final layer = HeroVisualCatalog.resolveLayers(companionId, equippedItems);
    final assets = [
      layer.bodyPath,
      ?layer.costumePath,
      layer.headPath,
      ?layer.eyesPath,
      ?layer.hatPath,
    ];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [
            backgroundColor ?? spec.primaryColor.withValues(alpha: 0.32),
            const Color(0xFF151B33),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: borderColor ?? spec.primaryColor, width: 2),
      ),
      child: ClipOval(
        child: HeroSvgCrop(
          assetPaths: assets,
          cropRect: layer.isAnimal
              ? const Rect.fromLTWH(23, -8, 314, 314)
              : const Rect.fromLTWH(78, 20, 204, 204),
          width: size,
          height: size,
        ),
      ),
    );
  }
}
