import 'package:flutter/material.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';

enum CrateRevealState { idle, correct, wrong }

/// Interactive SVG treasure crate representing one answer option.
class TreasureCrateTile extends StatelessWidget {
  const TreasureCrateTile({
    super.key,
    required this.label,
    required this.index,
    required this.worldMode,
    required this.revealState,
    required this.isHintHighlighted,
    required this.onTap,
  });

  final String label;
  final int index;
  final WorldMode worldMode;
  final CrateRevealState revealState;
  final bool isHintHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gemAsset = GameSvgAssets.gems[index % GameSvgAssets.gems.length];
    final crateAsset = switch (revealState) {
      CrateRevealState.idle =>
        index.isEven ? GameSvgAssets.crateMystery : GameSvgAssets.crateWood,
      CrateRevealState.correct => gemAsset,
      CrateRevealState.wrong => GameSvgAssets.crateDanger,
    };

    final borderColor = switch (revealState) {
      CrateRevealState.correct => const Color(0xFF34D399),
      CrateRevealState.wrong => const Color(0xFFF87171),
      CrateRevealState.idle => isHintHighlighted
          ? const Color(0xFFFBBF24)
          : Colors.white.withValues(alpha: 0.24),
    };

    final bgColor = switch (revealState) {
      CrateRevealState.correct =>
        const Color(0xFF065F46).withValues(alpha: 0.78),
      CrateRevealState.wrong =>
        const Color(0xFF7F1D1D).withValues(alpha: 0.78),
      CrateRevealState.idle =>
        const Color(0xFF0F172A).withValues(alpha: 0.62),
    };

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: borderColor,
            width: isHintHighlighted || revealState != CrateRevealState.idle
                ? 2.5
                : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: borderColor.withValues(alpha: 0.22),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedScale(
                  scale: revealState == CrateRevealState.correct ? 1.18 : 1.0,
                  duration: const Duration(milliseconds: 240),
                  child: SvgAsset(crateAsset, width: 64, height: 64),
                ),
                if (revealState == CrateRevealState.correct)
                  const Positioned(
                    top: -8,
                    right: -14,
                    child: SvgAsset(GameSvgAssets.coin, width: 26, height: 26),
                  ),
                if (revealState == CrateRevealState.wrong)
                  const Positioned(
                    top: -6,
                    right: -12,
                    child: SvgAsset(GameSvgAssets.skull, width: 24, height: 24),
                  ),
                if (revealState == CrateRevealState.idle)
                  Positioned(
                    bottom: -2,
                    right: -12,
                    child: SvgAsset(
                      worldMode.isChildren
                          ? GameSvgAssets.star
                          : GameSvgAssets.sword,
                      width: 24,
                      height: 24,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
