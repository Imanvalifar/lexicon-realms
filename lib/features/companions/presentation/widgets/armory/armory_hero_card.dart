import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:material_ui/material_ui.dart';

import '../companion_figure.dart';

class ArmoryHeroCard extends StatelessWidget {
  const ArmoryHeroCard({
    super.key,
    required this.spec,
    required this.isActive,
    required this.isUnlocked,
    required this.isPreviewing,
    required this.previewingBorder,
    required this.palette,
    required this.level,
    required this.equipped,
    required this.canBuy,
    required this.onPreview,
    required this.onAction,
  });

  final CompanionSpec spec;
  final bool isActive;
  final bool isUnlocked;
  final bool isPreviewing;
  final Color previewingBorder;
  final WorldPalette palette;
  final int level;
  final Map<String, String> equipped;
  final bool canBuy;
  final VoidCallback onPreview;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.bgElevated,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onPreview,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isActive
                  ? const Color(0xFFFDE047)
                  : isPreviewing
                  ? previewingBorder
                  : spec.primaryColor.withValues(alpha: 0.22),
              width: isActive || isPreviewing ? 2.2 : 1,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CompanionFigure(
                      companionId: spec.id,
                      level: level,
                      equippedItems: equipped,
                      size: 118,
                      animate: false,
                    ),
                  ),
                ),
              ),
              Text(
                spec.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '+${spec.baseXpBonusPercent}% XP · +${spec.baseCoinBonusPercent}% Coins',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 7),
              SizedBox(
                width: double.infinity,
                height: 34,
                child: FilledButton(
                  onPressed: isActive
                      ? null
                      : isUnlocked || canBuy
                      ? onAction
                      : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    backgroundColor: isActive
                        ? palette.success
                        : isUnlocked
                        ? spec.primaryColor
                        : palette.gold,
                    disabledBackgroundColor: isActive
                        ? palette.success
                        : palette.textMuted.withValues(alpha: 0.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Text(
                    isActive
                        ? 'Active'
                        : isUnlocked
                        ? 'Select'
                        : '${spec.unlockCostCoins} coins',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: isActive || isUnlocked
                          ? Colors.white
                          : canBuy
                          ? const Color(0xFF451A03)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
