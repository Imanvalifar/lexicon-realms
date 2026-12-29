import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/environment/environment_image.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:material_ui/material_ui.dart';

import 'courtyard.dart';
import 'home_frame.dart';

/// The same fitted rectangle positions the AVIF, its movement mask, animated
/// props and visitors. Only the HUD and actor avoid system and navigation bars.
class HeroSanctuaryScene extends StatelessWidget {
  const HeroSanctuaryScene({
    super.key,
    required this.accentColor,
    required this.secondaryColor,
    required this.isDark,
    this.worldMode = WorldMode.adult,
    this.mapId,
    this.backdrop,
    this.hud,
  });

  final Color accentColor, secondaryColor;
  final bool isDark;
  final WorldMode worldMode;
  final String? mapId, backdrop;
  final Widget Function(HomeFrame frame)? hud;

  @override
  Widget build(BuildContext context) {
    final base = isDark ? const Color(0xFF151B37) : const Color(0xFF576897);
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        if (!size.isFinite || size.isEmpty) return ColoredBox(color: base);
        final scene = HomePainting.resolve(
          world: worldMode,
          wide: size.width >= size.height,
          mapId: mapId,
          backdrop: backdrop,
        );
        final frame = HomeFrame.fit(
          scene,
          size,
          MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero,
        );
        return ColoredBox(
          color: base,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fromRect(
                rect: frame.image,
                child: EnvironmentImage(
                  art: scene.art,
                  profile: scene.profile,
                  seed: scene.seed,
                  fallback: base,
                ),
              ),
              if (frame.image.top > .001 ||
                  frame.image.bottom < size.height - .001)
                _SceneEdges(frame),
              // A feathered scrim behind the typography leaves the courtyard clear.
              if (hud != null) ...[
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: frame.landscape
                      ? frame.header.bottom + 46
                      : frame.identity.bottom + 95,
                  child: const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x98101A31),
                            Color(0x82101A31),
                            Color(0x00101A31),
                          ],
                          stops: [0, .57, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                if (frame.landscape)
                  Positioned.fromRect(
                    rect: frame.identity.inflate(frame.identity.width * .46),
                    child: const IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [Color(0xc010192f), Color(0x0010192f)],
                            radius: .59,
                          ),
                        ),
                      ),
                    ),
                  ),
                hud!(frame),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Continue the painting through the system bars and controls. Only the
/// peripheral strips use defocus. The live scene and feet are always sharp.
/// Both Image widgets subscribe to the exact same cached AVIF frame.
class _SceneEdges extends StatelessWidget {
  const _SceneEdges(this.frame);
  final HomeFrame frame;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: Image(
        image: AvifAsset(frame.painting.art.source),
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
        frameBuilder: (_, raw, _, _) {
          if (raw is! RawImage || raw.image == null) {
            return const SizedBox.shrink();
          }
          return CustomPaint(painter: _EdgesPainter(raw.image!, frame.image));
        },
      ),
    ),
  );
}

class _EdgesPainter extends CustomPainter {
  const _EdgesPainter(this.image, this.rect);
  final ui.Image image;
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = rect.width / image.width;
    final sigma = (rect.height * .03).clamp(9.0, 26.0);
    final source = Paint()
      ..shader = ui.ImageShader(
        image,
        TileMode.clamp,
        TileMode.mirror,
        (Matrix4.identity()
              ..translateByDouble(rect.left, rect.top, 0, 1)
              ..scaleByDouble(scale, scale, 1, 1))
            .storage,
        filterQuality: FilterQuality.low,
      )
      ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
    void feather(double edge, double fade, double end) {
      final area = Rect.fromLTRB(
        0,
        math.min(fade, end),
        size.width,
        math.max(fade, end),
      );
      canvas.save();
      canvas.clipRect(area);
      canvas.saveLayer(area, Paint());
      canvas.drawRect(area.inflate(sigma * 3), source);
      canvas.drawRect(
        area,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(
            Offset(0, edge),
            Offset(0, fade),
            const [Colors.black, Colors.transparent],
          ),
      );
      canvas.restore();
      canvas.restore();
    }

    if (rect.top > .001) feather(rect.top + 1, rect.top + 3 * sigma, 0);
    if (rect.bottom < size.height - .001) {
      feather(rect.bottom - 1, rect.bottom - 1.7 * sigma, size.height);
    }
  }

  @override
  bool shouldRepaint(_EdgesPainter oldDelegate) =>
      image != oldDelegate.image || rect != oldDelegate.rect;
}
