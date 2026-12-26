import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:material_ui/material_ui.dart';

/// Displays the 4 elemental SVG gems that ignite sequentially as the player
/// builds a streak, unlocking bonus coin multipliers.
class GemComboBar extends StatelessWidget {
  const GemComboBar({
    super.key,
    required this.combo,
  });

  final int combo;

  @override
  Widget build(BuildContext context) {
    final activeGems = combo.clamp(0, GameSvgAssets.gems.length);
    // Match GameSessionBloc multiplier formula: 1 + combo ~/ 3
    final multiplier = 1 + combo ~/ 3;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.34),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: multiplier > 1
              ? const Color(0xFFFBBF24).withValues(alpha: 0.65)
              : Colors.white.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < GameSvgAssets.gems.length; i++) ...[
            AnimatedScale(
              scale: i < activeGems ? 1.15 : 0.88,
              duration: const Duration(milliseconds: 220),
              child: Opacity(
                opacity: i < activeGems ? 1.0 : 0.28,
                child: SvgAsset(
                  GameSvgAssets.gems[i],
                  width: 26,
                  height: 28,
                ),
              ),
            ),
            if (i < GameSvgAssets.gems.length - 1) const SizedBox(width: 6),
          ],
          const SizedBox(width: 10),
          const SvgAsset(GameSvgAssets.coinBag, width: 24, height: 26),
          const SizedBox(width: 4),
          Text(
            'x$multiplier',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: multiplier > 1
                  ? const Color(0xFFFDE047)
                  : Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
