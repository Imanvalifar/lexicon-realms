import 'dart:math' as math;

import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/companion.dart';
import '../../catalog/armory_labels.dart';
import '../companion_figure.dart';
import 'armory_tag.dart';

class ArmoryStage extends StatelessWidget {
  const ArmoryStage({
    super.key,
    required this.hero,
    required this.profile,
    required this.onChoose,
    required this.onUpgrade,
    required this.onReact,
    required this.reaction,
    required this.vertical,
  });
  final CompanionSpec hero;
  final PlayerProfile profile;
  final VoidCallback onChoose, onUpgrade, onReact;
  final int reaction;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    final l = context.l10n;
    final active = profile.activeCompanionIdFor(p.mode) == hero.id;
    final owned = profile.unlockedCompanionIds.contains(hero.id);
    final level = profile.companionLevel(hero.id);
    final cost = CompanionSpec.upgradeCostCoins(level);
    final canUpgrade = level < 10 && profile.coins >= cost;
    final buttonText = !owned
        ? l.armoryBuy(hero.unlockCostCoins)
        : !active
        ? (p.mode.isChildren ? l.armoryPick : l.armorySelect)
        : level < 10
        ? l.armoryUpgrade(cost)
        : l.armoryMax;
    final info = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l.heroLabel(hero),
            maxLines: 1,
            style: TextStyle(
              color: p.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 20,
            ),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l.heroRole(hero),
            maxLines: 1,
            style: TextStyle(
              color: p.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: ArmoryTag(
            text:
                '${l.armoryLevel(level)} · ${l.heroTier(CompanionSpec.tierTitle(level, p.mode))}',
            color: p.primary,
            textColor: p.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            l.armoryBonus(
              profile.totalXpBonusPercent(p.mode),
              profile.totalCoinBonusPercent(p.mode),
            ),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: p.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          width: double.infinity,
          child: FilledButton(
            onPressed: !active
                ? (owned || profile.coins >= hero.unlockCostCoins
                      ? onChoose
                      : null)
                : canUpgrade
                ? onUpgrade
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: p.gold,
              foregroundColor: const Color(0xff301919),
              disabledBackgroundColor: p.bgElevated,
              disabledForegroundColor: p.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                buttonText,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
    final actor = CompanionFigure(
      companionId: hero.id,
      level: level,
      equippedItems: profile.equippedItemsFor(hero.id),
      interactive: true,
      reactionTrigger: reaction,
      onCharacterTap: (_, _) => onReact,
      size: 260,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: p.bgElevated,
        border: Border.all(color: p.borderBright),
      ),
      child: RealmCard(
        children: p.mode.isChildren,
        radius: 22,
        opacity: p.isDark ? .2 : .14,
        padding: const EdgeInsets.all(10),
        child: vertical
            ? LayoutBuilder(
                builder: (context, b) {
                  final size = math.min(
                    b.maxWidth,
                    math.max(108.0, b.maxHeight - 185),
                  );
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox.square(
                          dimension: size,
                          child: FittedBox(child: actor),
                        ),
                        const SizedBox(height: 6),
                        info,
                      ],
                    ),
                  );
                },
              )
            : Row(
                children: [
                  Expanded(flex: 9, child: FittedBox(child: actor)),
                  const SizedBox(width: 10),
                  Expanded(flex: 11, child: info),
                ],
              ),
      ),
    );
  }
}
