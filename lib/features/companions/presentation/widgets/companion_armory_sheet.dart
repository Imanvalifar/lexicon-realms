import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:material_ui/material_ui.dart';

import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import '../catalog/hero_visual_catalog.dart';
import 'companion_figure.dart';
import 'hero_part_views.dart';

enum ArmoryTab { heroes, weapons, outfits, headgear, offhand, cloaks }

Future<void> showCompanionArmorySheet(
  BuildContext context, {
  ArmoryTab initialTab = ArmoryTab.heroes,
}) {
  final progression = context.read<ProgressionBloc>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider<ProgressionBloc>.value(
      value: progression,
      child: _CompanionArmorySheet(initialTab: initialTab),
    ),
  );
}

class _CompanionArmorySheet extends StatefulWidget {
  const _CompanionArmorySheet({required this.initialTab});

  final ArmoryTab initialTab;

  @override
  State<_CompanionArmorySheet> createState() => _CompanionArmorySheetState();
}

class _CompanionArmorySheetState extends State<_CompanionArmorySheet> {
  late ArmoryTab _tab = widget.initialTab;
  String? _previewHeroId;
  int _reactionTick = 0;

  void _sfx(SoundEffect effect) {
    if (sl.isRegistered<AudioService>()) {
      sl<AudioService>().playSfx(effect);
    }
  }

  List<ArmoryTab> _tabsFor(WorldPalette palette) => const [
    ArmoryTab.heroes,
    ArmoryTab.weapons,
    ArmoryTab.outfits,
    ArmoryTab.headgear,
    ArmoryTab.offhand,
    ArmoryTab.cloaks,
  ];

  String _tabLabel(ArmoryTab tab, WorldPalette palette) =>
      palette.mode.isChildren ? switch (tab) {
        ArmoryTab.heroes => 'Buddies',
        ArmoryTab.weapons => 'Toys',
        ArmoryTab.outfits => 'Outfits',
        ArmoryTab.headgear => 'Hats',
        ArmoryTab.offhand => 'Treasures',
        ArmoryTab.cloaks => 'Wings',
      } : switch (tab) {
    ArmoryTab.heroes => 'Heroes',
    ArmoryTab.weapons => 'Weapons',
    ArmoryTab.outfits => 'Outfits',
    ArmoryTab.headgear => 'Headgear',
    ArmoryTab.offhand => 'Shields',
    ArmoryTab.cloaks => 'Cloaks',
  };

  String _tabIcon(ArmoryTab tab, WorldPalette palette) =>
      palette.mode.isChildren ? GameArt.of(context).icon(switch (tab) {
        ArmoryTab.heroes => 'heart',
        ArmoryTab.weapons => 'star',
        ArmoryTab.outfits => 'cape',
        ArmoryTab.headgear => 'crown',
        ArmoryTab.offhand => 'chest',
        ArmoryTab.cloaks => 'gem',
      }) : switch (tab) {
    ArmoryTab.heroes => GameArt.of(context).icon('helmet'),
    ArmoryTab.weapons => GameArt.of(context).icon('sword'),
    ArmoryTab.outfits => GameArt.of(context).icon('armor'),
    ArmoryTab.headgear => GameArt.of(context).icon('crown'),
    ArmoryTab.offhand => GameArt.of(context).icon('shield'),
    ArmoryTab.cloaks => GameArt.of(context).icon('cape'),
  };

  CompanionItemSlot? _slotForTab(ArmoryTab tab) => switch (tab) {
    ArmoryTab.heroes => null,
    ArmoryTab.weapons => CompanionItemSlot.weaponOrToy,
    ArmoryTab.outfits => CompanionItemSlot.outfit,
    ArmoryTab.headgear => CompanionItemSlot.headgear,
    ArmoryTab.offhand => CompanionItemSlot.shieldOrBadge,
    ArmoryTab.cloaks => CompanionItemSlot.cloakOrAura,
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final profile = context.watch<ProgressionBloc>().state.profile;
    final activeId = profile.activeCompanionIdFor(palette.mode);
    final tabs = _tabsFor(palette);
    if (!tabs.contains(_tab)) _tab = tabs.first;

    final previewId = (_tab == ArmoryTab.heroes && _previewHeroId != null)
        ? CompanionCatalog.resolveId(_previewHeroId)
        : activeId;
    final previewSpec = CompanionCatalog.byId(previewId);
    final isPreviewUnlocked = profile.unlockedCompanionIds.contains(previewId);
    final previewLevel = profile.companionLevel(previewId);
    final previewEquipped = profile.equippedItemsFor(previewId);
    final isMax = previewLevel >= 10;
    final upgradeCost = CompanionSpec.upgradeCostCoins(previewLevel);

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.58,
      maxChildSize: 0.97,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: palette.bgSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border.all(color: palette.borderBright),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 30,
                offset: Offset(0, -8),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: palette.textMuted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SvgAsset(
                      GameArt.of(context).icon('chest'),
                      width: 28,
                      height: 28,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        palette.mode.isChildren ? 'Play Box' : 'Hero Armory',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    _CoinBadge(coins: profile.coins, gold: palette.gold),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Live rigged character preview stage
                Container(
                  padding: const EdgeInsets.fromLTRB(8, 8, 14, 10),
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AvifAsset(RealmArt.path(
                        null,
                        children: palette.mode.isChildren,
                        fallback: palette.mode.isChildren ? 'meadow' : 'academy',
                      )),
                      opacity: palette.isDark ? 0.21 : 0.14,
                      fit: BoxFit.cover,
                    ),
                    gradient: LinearGradient(
                      colors: [
                        previewSpec.primaryColor.withValues(
                          alpha: palette.isDark ? 0.32 : 0.24,
                        ),
                        palette.bgElevated,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: previewSpec.primaryColor.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.sizeOf(context).width < 380 ? 108 : 150,
                        height: 168,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.contain,
                            child: CompanionFigure(
                              companionId: previewSpec.id,
                              level: previewLevel,
                              equippedItems: previewEquipped,
                              size: 168,
                              animate: true,
                              interactive: true,
                              reactionTrigger: _reactionTick,
                              onCharacterTap: (_, _) => _sfx(SoundEffect.pop),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _tab == ArmoryTab.heroes ? previewSpec.name : profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                            Text(
                              previewSpec.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _Tag(
                                  text:
                                      'Lv.$previewLevel · ${CompanionSpec.tierTitle(previewLevel, palette.mode)}',
                                  color: previewSpec.primaryColor,
                                  textColor: palette.isDark
                                      ? Colors.white
                                      : palette.textPrimary,
                                ),
                                _Tag(
                                  text:
                                      '+${profile.totalXpBonusPercent(palette.mode)}% XP',
                                  color: palette.accent,
                                  textColor: palette.isDark
                                      ? Colors.white
                                      : palette.textPrimary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (_tab == ArmoryTab.heroes)
                              _HeroPreviewAction(
                                spec: previewSpec,
                                profile: profile,
                                isPreviewUnlocked: isPreviewUnlocked,
                                isActive: activeId == previewId,
                                onPreviewReset: () =>
                                    setState(() => _previewHeroId = null),
                                onSelect: () {
                                  _sfx(SoundEffect.tap);
                                  context.read<ProgressionBloc>().add(
                                    CompanionSelected(previewId),
                                  );
                                  setState(() {
                                    _previewHeroId = null;
                                    _reactionTick++;
                                  });
                                },
                                onUnlock:
                                    profile.coins >= previewSpec.unlockCostCoins
                                    ? () {
                                        _sfx(SoundEffect.coin);
                                        context.read<ProgressionBloc>().add(
                                          CompanionUnlocked(previewId),
                                        );
                                        setState(() {
                                          _previewHeroId = null;
                                          _reactionTick++;
                                        });
                                      }
                                    : null,
                              )
                            else
                              JuicyButton(
                                label: isMax
                                    ? 'Max Level'
                                    : 'Upgrade · $upgradeCost',
                                icon: isMax ? null : Icons.upgrade_rounded,
                                height: 40,
                                fontSize: 13,
                                color: !isMax && profile.coins >= upgradeCost
                                    ? palette.gold
                                    : palette.textMuted,
                                shadowColor: const Color(0xFFB45309),
                                enabled:
                                    !isMax &&
                                    profile.coins >= upgradeCost &&
                                    previewId == activeId,
                                onPressed: () {
                                  _sfx(SoundEffect.levelUp);
                                  context.read<ProgressionBloc>().add(
                                    CompanionUpgraded(activeId),
                                  );
                                  setState(() => _reactionTick++);
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Category grid with vector gear icons — every category visible
                LayoutBuilder(
                  builder: (context, c) {
                    final pillW = ((c.maxWidth - 16) / 3).floorToDouble();
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in tabs)
                          SizedBox(
                            width: pillW,
                            child: _CategoryPill(
                              label: _tabLabel(t, palette),
                              svgIcon: _tabIcon(t, palette),
                              selected: _tab == t,
                              accent: previewSpec.primaryColor,
                              textColor: palette.textPrimary,
                              onTap: () {
                                setState(() {
                                  _tab = t;
                                  if (t != ArmoryTab.heroes) {
                                    _previewHeroId = null;
                                  }
                                });
                                _sfx(SoundEffect.tap);
                              },
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),

                if (_tab == ArmoryTab.heroes) ...[
                  Text(
                    previewSpec.lore,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: palette.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: CompanionCatalog.companionsFor(palette.mode)
                        .length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisExtent: 232,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemBuilder: (context, index) {
                      final c = CompanionCatalog.companionsFor(
                        palette.mode,
                      )[index];
                      final isActive = activeId == c.id;
                      final unlocked = profile.unlockedCompanionIds.contains(
                        c.id,
                      );
                      final selectedForPreview = previewId == c.id;
                      final canBuy = profile.coins >= c.unlockCostCoins;
                      return _HeroCard(
                        spec: c,
                        isActive: isActive,
                        isUnlocked: unlocked,
                        isPreviewing: selectedForPreview,
                        previewingBorder: previewSpec.primaryColor,
                        palette: palette,
                        level: profile.companionLevel(c.id),
                        equipped: profile.equippedItemsFor(c.id),
                        canBuy: canBuy,
                        onPreview: () => setState(() => _previewHeroId = c.id),
                        onAction: () {
                          if (isActive) return;
                          if (unlocked) {
                            _sfx(SoundEffect.tap);
                            context.read<ProgressionBloc>().add(
                              CompanionSelected(c.id),
                            );
                          } else if (canBuy) {
                            _sfx(SoundEffect.coin);
                            context.read<ProgressionBloc>().add(
                              CompanionUnlocked(c.id),
                            );
                          } else {
                            return;
                          }
                          setState(() {
                            _previewHeroId = null;
                            _reactionTick++;
                          });
                        },
                      );
                    },
                  ),
                ] else ...[
                  Builder(
                    builder: (context) {
                      final slot = _slotForTab(_tab)!;
                      final items = CompanionCatalog.itemsFor(palette.mode)
                          .where((i) => i.slot == slot)
                          .toList(growable: false);
                      final currentValue = profile.equippedItemsFor(
                        activeId,
                      )[slot.storageKey];
                      final allowNone = palette.mode.isAdult &&
                          (slot == CompanionItemSlot.headgear ||
                              slot == CompanionItemSlot.shieldOrBadge ||
                              slot == CompanionItemSlot.cloakOrAura);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _SlotResetChip(
                                label: palette.mode.isChildren ? 'Put away' : 'Default',
                                selected: currentValue == null,
                                onTap: () {
                                  _sfx(SoundEffect.tap);
                                  context.read<ProgressionBloc>().add(
                                    CompanionSlotOverridden(
                                      companionId: activeId,
                                      slotKey: slot.storageKey,
                                      itemId: null,
                                    ),
                                  );
                                  setState(() => _reactionTick++);
                                },
                              ),
                              if (allowNone)
                                _SlotResetChip(
                                  label: switch (slot) {
                                    CompanionItemSlot.headgear => 'No Headgear',
                                    CompanionItemSlot.shieldOrBadge =>
                                      'Empty Hand',
                                    _ => 'No Cape',
                                  },
                                  selected: currentValue == 'none',
                                  onTap: () {
                                    _sfx(SoundEffect.tap);
                                    context.read<ProgressionBloc>().add(
                                      CompanionSlotOverridden(
                                        companionId: activeId,
                                        slotKey: slot.storageKey,
                                        itemId: 'none',
                                      ),
                                    );
                                    setState(() => _reactionTick++);
                                  },
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 220,
                                  childAspectRatio: 0.78,
                                  crossAxisSpacing: 10,
                                  mainAxisSpacing: 10,
                                ),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              final owned = profile.ownedShopItemIds.contains(
                                item.id,
                              );
                              final equippedNow = currentValue == item.id;
                              final canAfford = profile.coins >= item.costCoins;
                              return _GearCard(
                                item: item,
                                palette: palette,
                                isOwned: owned,
                                isEquipped: equippedNow,
                                canAfford: canAfford,
                                activeCompanionId: activeId,
                                companionLevel: profile.companionLevel(
                                  activeId,
                                ),
                                onTap: () {
                                  if (!owned && !canAfford) return;
                                  _sfx(
                                    owned
                                        ? SoundEffect.forge
                                        : SoundEffect.coin,
                                  );
                                  context.read<ProgressionBloc>().add(
                                    ShopItemPurchasedOrEquipped(
                                      companionId: activeId,
                                      itemId: item.id,
                                    ),
                                  );
                                  setState(() => _reactionTick++);
                                },
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CoinBadge extends StatelessWidget {
  const _CoinBadge({required this.coins, required this.gold});

  final int coins;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgAsset(GameArt.of(context).icon('coin'), width: 20, height: 20),
          const SizedBox(width: 5),
          Text(
            '$coins',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.text,
    required this.color,
    required this.textColor,
  });

  final String text;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          color: textColor,
        ),
      ),
    );
  }
}

class _HeroPreviewAction extends StatelessWidget {
  const _HeroPreviewAction({
    required this.spec,
    required this.profile,
    required this.isPreviewUnlocked,
    required this.isActive,
    required this.onPreviewReset,
    required this.onSelect,
    required this.onUnlock,
  });

  final CompanionSpec spec;
  final PlayerProfile profile;
  final bool isPreviewUnlocked;
  final bool isActive;
  final VoidCallback onPreviewReset;
  final VoidCallback onSelect;
  final VoidCallback? onUnlock;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    if (isActive) {
      return Text(
        'Currently adventuring with you',
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: palette.success,
        ),
      );
    }
    if (isPreviewUnlocked) {
      return JuicyButton(
        label: palette.mode.isChildren ? 'Pick buddy' : 'Select Hero',
        height: 40,
        fontSize: 14,
        color: spec.primaryColor,
        shadowColor: Color.lerp(spec.primaryColor, Colors.black, 0.35)!,
        onPressed: onSelect,
      );
    }
    final affordable = profile.coins >= spec.unlockCostCoins;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        JuicyButton(
          label: 'Unlock · ${spec.unlockCostCoins}',
          icon: Icons.lock_open_rounded,
          height: 40,
          fontSize: 13,
          color: palette.gold,
          shadowColor: const Color(0xFFB45309),
          enabled: affordable,
          onPressed: onUnlock,
        ),
        TextButton(
          onPressed: onPreviewReset,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 26),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            palette.mode.isChildren ? 'My buddy' : 'Back to active hero',
            style: TextStyle(fontSize: 11, color: palette.textMuted),
          ),
        ),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.svgIcon,
    required this.selected,
    required this.accent,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final String svgIcon;
  final bool selected;
  final Color accent;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? accent.withValues(alpha: 0.24) : Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? accent : Colors.white.withValues(alpha: 0.12),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgAsset(svgIcon, width: 20, height: 20),
              const SizedBox(width: 5),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: selected ? accent : textColor,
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

class _SlotResetChip extends StatelessWidget {
  const _SlotResetChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: selected ? Colors.white : palette.textSecondary,
      ),
      selectedColor: palette.primary,
      backgroundColor: palette.bgElevated,
      side: BorderSide(
        color: selected ? palette.primary : palette.borderSubtle,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}

class _GearCard extends StatelessWidget {
  const _GearCard({
    required this.item,
    required this.palette,
    required this.isOwned,
    required this.isEquipped,
    required this.canAfford,
    required this.activeCompanionId,
    required this.companionLevel,
    required this.onTap,
  });

  final CompanionShopItem item;
  final WorldPalette palette;
  final bool isOwned;
  final bool isEquipped;
  final bool canAfford;
  final String activeCompanionId;
  final int companionLevel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final svgPath = HeroVisualCatalog.itemAssetPath(item.id);
    final showsOnHero =
        item.slot == CompanionItemSlot.outfit ||
        item.slot == CompanionItemSlot.headgear ||
        svgPath == null;

    return Material(
      color: palette.bgElevated,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: isOwned || canAfford ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                item.primaryColor.withValues(alpha: isEquipped ? 0.22 : 0.10),
                palette.bgElevated,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            border: Border.all(
              color: isEquipped
                  ? item.primaryColor
                  : item.primaryColor.withValues(alpha: 0.22),
              width: isEquipped ? 2.2 : 1,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: showsOnHero
                        ? CompanionFigure(
                            companionId: activeCompanionId,
                            level: companionLevel,
                            equippedItems: {item.slot.storageKey: item.id},
                            size: 118,
                            animate: false,
                          )
                        : HeroGearIcon(
                            itemId: item.id,
                            size: 104,
                            width: 118,
                            height: 102,
                          ),
                  ),
                ),
              ),
              Text(
                item.name,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                item.bonusLabel.replaceAll(' • ', ' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: item.accentColor == const Color(0xFF450A0A)
                      ? palette.gold
                      : (palette.isDark
                            ? item.primaryColor
                            : Color.lerp(
                                item.primaryColor,
                                Colors.black,
                                0.25,
                              )),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 34,
                child: FilledButton(
                  onPressed: (isOwned || canAfford) ? onTap : null,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    backgroundColor: isEquipped
                        ? palette.success
                        : isOwned
                        ? item.primaryColor
                        : palette.gold,
                    disabledBackgroundColor: palette.textMuted.withValues(
                      alpha: 0.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: isEquipped
                      ? const Text(
                          'Equipped',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : isOwned
                      ? const Text(
                          'Equip',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.monetization_on_rounded,
                              size: 14,
                              color: Color(0xFF451A03),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item.costCoins}',
                              style: const TextStyle(
                                fontFamily: 'Fredoka',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF451A03),
                              ),
                            ),
                          ],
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

class _HeroCard extends StatelessWidget {
  const _HeroCard({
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
