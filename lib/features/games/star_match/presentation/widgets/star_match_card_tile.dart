import 'dart:math' as math;

import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:material_ui/material_ui.dart';

class StarMatchCardTile extends StatelessWidget {
  const StarMatchCardTile({
    super.key,
    required this.label,
    required this.isRevealed,
    required this.isMatched,
    required this.isError,
    required this.isHinted,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool isRevealed;
  final bool isMatched;
  final bool isError;
  final bool isHinted;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final showFace = isRevealed || isMatched;

    return GestureDetector(
      onTap: isMatched ? null : onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: showFace ? 1.0 : 0.0),
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutBack,
        builder: (context, value, _) {
          final angle = value * math.pi;
          final isBack = angle < math.pi / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..rotateY(angle),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: isBack
                    ? LinearGradient(
                        colors: [accentColor, palette.primary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isBack
                    ? null
                    : isMatched
                        ? palette.success.withValues(alpha: 0.24)
                        : isError
                            ? palette.danger.withValues(alpha: 0.24)
                            : palette.bgSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isMatched
                      ? palette.success
                      : isError
                          ? palette.danger
                          : isHinted
                              ? const Color(0xFFFBBF24)
                              : isBack
                                  ? Colors.white.withValues(alpha: 0.45)
                                  : accentColor,
                  width: isHinted || isMatched || isError ? 2.6 : 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isHinted ? const Color(0xFFFBBF24) : accentColor)
                        .withValues(alpha: isHinted ? 0.48 : 0.22),
                    blurRadius: isHinted ? 18 : 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: isBack
                  ? const SvgAsset(GameSvgAssets.starCardBack, width: 58, height: 58)
                  : Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: label.length > 14 ? 15 : 19,
                            fontWeight: FontWeight.w700,
                            color: isMatched ? palette.success : palette.textPrimary,
                          ),
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
