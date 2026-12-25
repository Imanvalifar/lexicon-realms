import 'package:flutter/material.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';

/// Animated SVG landscape backdrop for Treasure Quest, adapting between
/// Knight's Citadel (twilight fortress) and Animal Kingdom (sunny meadow).
class TreasureSceneryLayer extends StatelessWidget {
  const TreasureSceneryLayer({
    super.key,
    required this.worldMode,
    required this.cloudAnimation,
  });

  final WorldMode worldMode;
  final Animation<double> cloudAnimation;

  @override
  Widget build(BuildContext context) {
    final isChildren = worldMode.isChildren;
    final skyColors = isChildren
        ? const [Color(0xFF0EA5E9), Color(0xFF38BDF8), Color(0xFF1E3A5F)]
        : const [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF312E81)];

    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: skyColors,
            ),
          ),
        ),
        // Moon / Sun emblem
        Positioned(
          top: 90,
          right: 28,
          child: Opacity(
            opacity: isChildren ? 0.92 : 0.85,
            child: SvgAsset(
              isChildren ? GameSvgAssets.moonFull : GameSvgAssets.moonCrescent,
              width: 68,
              height: 68,
            ),
          ),
        ),
        // Drifting SVG clouds
        AnimatedBuilder(
          animation: cloudAnimation,
          builder: (context, _) {
            final t = cloudAnimation.value;
            return Stack(
              children: [
                Positioned(
                  top: 115,
                  left: -40 + t * 180,
                  child: const Opacity(
                    opacity: 0.72,
                    child: SvgAsset(GameSvgAssets.cloud1, width: 92, height: 52),
                  ),
                ),
                Positioned(
                  top: 165,
                  right: 10 + (1 - t) * 140,
                  child: const Opacity(
                    opacity: 0.58,
                    child: SvgAsset(GameSvgAssets.cloud3, width: 116, height: 48),
                  ),
                ),
              ],
            );
          },
        ),
        // Horizon terrain props (trees, rocks, signpost)
        Positioned(
          left: -12,
          bottom: 0,
          child: Opacity(
            opacity: 0.85,
            child: SvgAsset(
              isChildren ? GameSvgAssets.tree2 : GameSvgAssets.tree1,
              width: 110,
              height: 120,
            ),
          ),
        ),
        const Positioned(
          left: 82,
          bottom: 0,
          child: Opacity(
            opacity: 0.78,
            child: SvgAsset(GameSvgAssets.rockLow, width: 86, height: 38),
          ),
        ),
        Positioned(
          right: -8,
          bottom: 0,
          child: Opacity(
            opacity: 0.88,
            child: SvgAsset(
              isChildren ? GameSvgAssets.tree3 : GameSvgAssets.rockPeak,
              width: 126,
              height: 104,
            ),
          ),
        ),
        const Positioned(
          right: 108,
          bottom: 4,
          child: Opacity(
            opacity: 0.82,
            child: SvgAsset(GameSvgAssets.signArrow, width: 52, height: 60),
          ),
        ),
      ],
    );
  }
}
