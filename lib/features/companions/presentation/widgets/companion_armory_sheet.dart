import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';

import 'companion_figure.dart';

Future<void> showCompanionArmorySheet(BuildContext context) {
  final progression = context.read<ProgressionBloc>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider<ProgressionBloc>.value(
      value: progression,
      child: const _CompanionArmorySheet(),
    ),
  );
}

class _CompanionArmorySheet extends StatelessWidget {
  const _CompanionArmorySheet();

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final profile = context.watch<ProgressionBloc>().state.profile;
    final companions = CompanionCatalog.companionsFor(palette.mode);
    final items = CompanionCatalog.itemsFor(palette.mode);
    final activeId = profile.activeCompanionIdFor(palette.mode);
    final activeSpec = CompanionCatalog.byId(activeId);
    final activeLevel = profile.companionLevel(activeId);
    final equipped = profile.equippedItemsFor(activeId);

    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: palette.bgSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: palette.borderBright),
          ),
          child: ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: palette.textMuted.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    palette.mode.isAdult ? 'Royal Armory & Knights' : 'Treasure Chest & Friends',
                    style: TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: palette.gold.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${profile.coins} 🪙',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: palette.gold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Live preview of active companion with equipped gear
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: palette.heroCardGradient,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    CompanionFigure(
                      companionId: activeSpec.id,
                      level: activeLevel,
                      equippedItems: equipped,
                      size: 104,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeSpec.name,
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Level $activeLevel • ${CompanionSpec.tierTitle(activeLevel, palette.mode)}',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFFDE68A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            activeSpec.lore,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                palette.mode.isAdult ? 'Select or Unlock Knight' : 'Select or Unlock Animal',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              for (final c in companions)
                _CompanionRow(
                  spec: c,
                  isUnlocked: profile.unlockedCompanionIds.contains(c.id),
                  isActive: activeId == c.id,
                  level: profile.companionLevel(c.id),
                  coins: profile.coins,
                ),
              const SizedBox(height: 18),
              Text(
                palette.mode.isAdult ? 'Armory Gear (Equippable)' : 'Treasure Chest Gear',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              for (final item in items)
                _ShopItemTile(
                  item: item,
                  activeCompanionId: activeId,
                  isOwned: profile.ownedShopItemIds.contains(item.id),
                  isEquipped: equipped[item.slot.storageKey] == item.id,
                  coins: profile.coins,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CompanionRow extends StatelessWidget {
  const _CompanionRow({
    required this.spec,
    required this.isUnlocked,
    required this.isActive,
    required this.level,
    required this.coins,
  });

  final CompanionSpec spec;
  final bool isUnlocked;
  final bool isActive;
  final int level;
  final int coins;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final canBuy = coins >= spec.unlockCostCoins;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.bgElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive ? spec.primaryColor : palette.borderSubtle,
          width: isActive ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          CompanionFigure(
            companionId: spec.id,
            level: level,
            size: 62,
            animate: false,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  spec.name,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  '${spec.title} • +${spec.baseXpBonusPercent}% XP',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isActive)
            Chip(
              label: const Text('Active'),
              backgroundColor: spec.primaryColor.withValues(alpha: 0.2),
            )
          else if (isUnlocked)
            FilledButton(
              onPressed: () => context.read<ProgressionBloc>().add(CompanionSelected(spec.id)),
              child: const Text('Select'),
            )
          else
            FilledButton(
              onPressed: canBuy
                  ? () => context.read<ProgressionBloc>().add(CompanionUnlocked(spec.id))
                  : null,
              child: Text('${spec.unlockCostCoins} 🪙'),
            ),
        ],
      ),
    );
  }
}

class _ShopItemTile extends StatelessWidget {
  const _ShopItemTile({
    required this.item,
    required this.activeCompanionId,
    required this.isOwned,
    required this.isEquipped,
    required this.coins,
  });

  final CompanionShopItem item;
  final String activeCompanionId;
  final bool isOwned;
  final bool isEquipped;
  final int coins;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final canAfford = coins >= item.costCoins;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.bgElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isEquipped ? item.primaryColor : palette.borderSubtle,
          width: isEquipped ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [item.primaryColor, item.accentColor]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              switch (item.slot) {
                CompanionItemSlot.weaponOrToy => Icons.auto_fix_high_rounded,
                CompanionItemSlot.shieldOrBadge => Icons.workspace_premium_rounded,
                CompanionItemSlot.cloakOrAura => Icons.auto_awesome_rounded,
              },
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                Text(
                  '${item.bonusLabel} • ${item.description}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: isEquipped
                  ? palette.success
                  : isOwned
                      ? palette.primary
                      : palette.gold,
            ),
            onPressed: (isOwned || canAfford)
                ? () => context.read<ProgressionBloc>().add(
                      ShopItemPurchasedOrEquipped(
                        companionId: activeCompanionId,
                        itemId: item.id,
                      ),
                    )
                : null,
            child: Text(
              isEquipped
                  ? 'Equipped'
                  : isOwned
                      ? 'Equip'
                      : '${item.costCoins} 🪙',
            ),
          ),
        ],
      ),
    );
  }
}
