import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:material_ui/material_ui.dart';

/// Animated SVG landscape backdrop for Treasure Quest, adapting between
/// Knight's Citadel (twilight fortress) and Animal Kingdom (sunny meadow).
class TreasureSceneryLayer extends StatelessWidget {
  const TreasureSceneryLayer({
    super.key,
    this.stageId,
    required this.worldMode,
    required this.cloudAnimation,
  });

  final String? stageId;
  final WorldMode worldMode;
  final Animation<double> cloudAnimation;

  @override
  Widget build(BuildContext context) {
    final isChildren = worldMode.isChildren;
    return Stack(
      fit: StackFit.expand,
      children: [
        RealmScene(
          location: stageId,
          fallback: isChildren ? 'village' : 'harbor',
          shade: const Color(0x550F122D),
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
