import 'package:flutter/widgets.dart';

import '../images/avif_asset.dart';
import 'environment_art.dart';
import 'environment_renderer.dart';
import 'living_layer.dart';
import 'scenery.dart';

/// Retain Image's cache, lifecycle and frame ownership. RawImage supplies
/// a borrowed handle until the next frame, never a second decode.
class EnvironmentImage extends StatelessWidget {
  const EnvironmentImage({
    super.key,
    required this.art,
    required this.profile,
    required this.seed,
    required this.fallback,
    this.wide = false,
    this.preview = false,
    this.enabled = true,
    this.opacity = 1,
  });

  final EnvironmentArt art;
  final Scenery profile;
  final int seed;
  final Color fallback;
  final bool wide, preview, enabled;
  final double opacity;

  @override
  Widget build(BuildContext context) => Image(
    image: AvifAsset(
      art.source,
      thumbnailWidth: preview
          ? (View.of(context).devicePixelRatio > 1.5 ? 352 : 176)
          : null,
    ),
    key: ValueKey(art.key),
    excludeFromSemantics: true,
    fit: BoxFit.cover,
    filterQuality: FilterQuality.low,
    opacity: AlwaysStoppedAnimation(opacity),
    errorBuilder: (_, error, _) {
      EnvironmentRenderer.report(art.source, error);
      return ColoredBox(color: fallback);
    },
    frameBuilder: (context, raw, frame, _) {
      if (frame == null || raw is! RawImage || raw.image == null) {
        return raw;
      }
      Widget layer(RawImage? ground) => LivingLayer(
        profile: profile,
        enabled: enabled,
        preview: preview,
        seed: seed,
        textures: (
          art: art,
          image: raw.image!,
          clearing: ground?.image,
          opacity: opacity,
        ),
      );
      // Resolve the one shared clearing while the active route is visible.
      // Keep the same Image subtree across rotations, so a resize never
      // replaces a registered bank with a cover-fitted loading frame.
      if (art.ground == null) return layer(null);
      return Image(
        image: AvifAsset(art.clearing),
        excludeFromSemantics: true,
        frameBuilder: (_, tile, _, _) =>
            layer(wide && tile is RawImage ? tile : null),
        errorBuilder: (_, error, _) {
          EnvironmentRenderer.report(art.clearing, error);
          return layer(null);
        },
      );
    },
  );
}
