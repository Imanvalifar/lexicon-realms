import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:material_ui/material_ui.dart';

enum BalloonPopState { idle, correct, wrong, hinted }

class SkyBalloonWidget extends StatelessWidget {
  const SkyBalloonWidget({
    super.key,
    required this.label,
    required this.balloonIndex,
    required this.popState,
    required this.onTap,
  });

  final String label;
  final int balloonIndex;
  final BalloonPopState popState;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final balloonSvg =
        GameSvgAssets.balloons[balloonIndex % GameSvgAssets.balloons.length];
    final isPopped = popState == BalloonPopState.correct ||
        popState == BalloonPopState.wrong;
    final isHinted = popState == BalloonPopState.hinted;

    final badgeColor = switch (popState) {
      BalloonPopState.correct => const Color(0xFF065F46),
      BalloonPopState.wrong => const Color(0xFF7F1D1D),
      BalloonPopState.hinted => const Color(0xFF78350F),
      BalloonPopState.idle => const Color(0xE60F172A),
    };
    final borderColor = switch (popState) {
      BalloonPopState.correct => const Color(0xFF34D399),
      BalloonPopState.wrong => const Color(0xFFF87171),
      BalloonPopState.hinted => const Color(0xFFFBBF24),
      BalloonPopState.idle => Colors.white.withValues(alpha: 0.45),
    };

    return GestureDetector(
      onTap: isPopped ? null : onTap,
      child: AnimatedScale(
        scale: popState == BalloonPopState.correct
            ? 1.12
            : popState == BalloonPopState.wrong
                ? 0.84
                : isHinted
                    ? 1.08
                    : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: popState == BalloonPopState.wrong ? 0.45 : 1.0,
          duration: const Duration(milliseconds: 220),
          child: SizedBox(
            width: 146,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    if (isHinted)
                      Container(
                        width: 108,
                        height: 108,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFBBF24).withValues(alpha: 0.55),
                              blurRadius: 24,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    SvgAsset(balloonSvg, width: 92, height: 112),
                    if (popState == BalloonPopState.correct)
                      const Positioned(
                        top: -6,
                        right: 10,
                        child: SvgAsset(GameSvgAssets.star, width: 30, height: 30),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: borderColor,
                      width: isHinted || isPopped ? 2.2 : 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.32),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
