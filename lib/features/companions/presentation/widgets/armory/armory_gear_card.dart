import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog/armory_labels.dart';
import '../companion_figure.dart';
import '../hero_part_views.dart';

class ArmoryGearCard extends StatelessWidget {
  const ArmoryGearCard({
    super.key,
    required this.item,
    required this.isOwned,
    required this.isEquipped,
    required this.canAfford,
    required this.activeCompanionId,
    required this.companionLevel,
    required this.onTry,
    required this.onAction,
  });

  final CompanionShopItem item;
  final bool isOwned, isEquipped, canAfford;
  final String activeCompanionId;
  final int companionLevel;
  final VoidCallback onTry, onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l = context.l10n;
    final onHero =
        item.slot == CompanionItemSlot.outfit ||
        item.slot == CompanionItemSlot.headgear;
    return Material(
      color: palette.bgElevated,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(19),
        side: BorderSide(
          color: isEquipped ? palette.success : palette.borderBright,
          width: isEquipped ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTry,
              key: ValueKey('try-${item.id}'),
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              radius: .85,
                              colors: [
                                item.primaryColor.withValues(alpha: .3),
                                palette.bgElevated,
                              ],
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: onHero
                                ? CompanionFigure.preview(
                                    companionId: activeCompanionId,
                                    level: companionLevel,
                                    equippedItems: {
                                      item.slot.storageKey: item.id,
                                    },
                                    size: 124,
                                    animate: false,
                                  )
                                : HeroGearIcon(itemId: item.id, size: 130),
                          ),
                        ),
                        PositionedDirectional(
                          end: 6,
                          top: 6,
                          child: Icon(
                            Icons.visibility_outlined,
                            size: 19,
                            color: palette.textSecondary,
                            semanticLabel: l.armoryTry,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      l.pieceLabel(item),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        height: 1.14,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        l.armoryBonus(
                          item.xpBonusPercent,
                          item.coinBonusPercent,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: GearAction(
              item: item,
              isOwned: isOwned,
              isEquipped: isEquipped,
              canAfford: canAfford,
              onAction: onAction,
            ),
          ),
        ],
      ),
    );
  }
}

/// Only this button commits a change. Taps on the artwork always preview.
class GearAction extends StatelessWidget {
  const GearAction({
    super.key,
    required this.item,
    required this.isOwned,
    required this.isEquipped,
    required this.canAfford,
    required this.onAction,
  });
  final CompanionShopItem item;
  final bool isOwned, isEquipped, canAfford;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.worldPalette;
    final enabled = isOwned || canAfford;
    final color = isEquipped
        ? p.success
        : isOwned
        ? p.primary
        : p.gold;
    final label = isEquipped
        ? l.armoryTakeOff
        : isOwned
        ? l.armoryWear
        : l.armoryBuy(item.costCoins);
    return SizedBox(
      height: 48,
      width: double.infinity,
      child: FilledButton(
        key: ValueKey('apply-${item.id}'),
        onPressed: enabled ? onAction : null,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          backgroundColor: color,
          foregroundColor: color.computeLuminance() > .38
              ? const Color(0xff21162f)
              : Colors.white,
          disabledBackgroundColor: p.textMuted.withValues(alpha: .16),
          disabledForegroundColor: p.textSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isEquipped
                    ? Icons.check_circle_rounded
                    : isOwned
                    ? Icons.checkroom
                    : Icons.monetization_on_rounded,
                size: 17,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
