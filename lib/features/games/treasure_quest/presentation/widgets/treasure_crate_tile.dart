import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:material_ui/material_ui.dart';

enum CrateRevealState { idle, correct, wrong }

/// Interactive SVG treasure crate representing one answer option.
class TreasureCrateTile extends StatelessWidget {
  const TreasureCrateTile({
    super.key,
    required this.label,
    required this.worldMode,
    required this.revealState,
    required this.isHintHighlighted,
    required this.onTap,
    required this.horizontal,
  });

  final bool horizontal;
  final String label;
  final WorldMode worldMode;
  final CrateRevealState revealState;
  final bool isHintHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final crateAsset = switch (revealState) {
      CrateRevealState.idle => GameSvgAssets.chestClosed,
      CrateRevealState.correct => GameSvgAssets.chestOpen,
      CrateRevealState.wrong => worldMode.isChildren
          ? GameSvgAssets.chestClosed : GameSvgAssets.crateDanger,
    };

    final borderColor = switch (revealState) {
      CrateRevealState.correct => const Color(0xFF34D399),
      CrateRevealState.wrong => const Color(0xFFF87171),
      CrateRevealState.idle => isHintHighlighted
          ? const Color(0xFFFBBF24)
          : Colors.white.withValues(alpha: 0.24),
    };

    final chest = SvgAsset(crateAsset, width: horizontal ? 44 : 68);
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(label, maxLines: 1, style: const TextStyle(
        color: Colors.white, fontWeight: FontWeight.w700,
        fontFamily: 'Fredoka', fontSize: 17,
      )),
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 170),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: worldMode.isChildren ? const Color(0xED485681) : const Color(0xED201932),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: isHintHighlighted ? 3 : 1.5),
          ),
          child: horizontal
              ? Row(children: [chest, Expanded(child: Center(child: text))])
              : Column(children: [
                  Expanded(child: Center(child: chest)),
                  SizedBox(height: 22, child: text),
                ]),
        ),
      ),
    );
  }
}
