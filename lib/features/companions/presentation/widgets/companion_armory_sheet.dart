import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/wardrobe_sets.g.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'armory/armory_gear_card.dart';
import 'armory/armory_header.dart';
import 'armory/armory_hero_card.dart';
import 'armory/armory_navigation.dart';
import 'armory/armory_stage.dart';
import 'armory/fitting_room.dart';
import 'armory/look_card.dart';

export 'armory/armory_navigation.dart' show ArmoryTab;

Future<void> showCompanionArmorySheet(
  BuildContext context, {
  ArmoryTab initialTab = ArmoryTab.heroes,
}) {
  final progression = context.read<ProgressionBloc>();
  final settings = context.read<SettingsCubit?>();
  final curriculum = context.read<CurriculumCubit?>()?.state.bundle;
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 1152),
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider<ProgressionBloc>.value(
      value: progression,
      child: _CompanionArmorySheet(
        initialTab: initialTab,
        settings: settings,
        curriculum: curriculum,
      ),
    ),
  );
}

class _CompanionArmorySheet extends StatefulWidget {
  const _CompanionArmorySheet({
    required this.initialTab,
    required this.settings,
    required this.curriculum,
  });
  final ArmoryTab initialTab;
  final SettingsCubit? settings;
  final CurriculumBundle? curriculum;

  @override
  State<_CompanionArmorySheet> createState() => _CompanionArmorySheetState();
}

class _CompanionArmorySheetState extends State<_CompanionArmorySheet> {
  late ArmoryTab _tab = widget.initialTab;
  String? _previewHeroId;
  int _reaction = 0;
  bool _ownedOnly = false;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _sfx(SoundEffect effect) {
    if (sl.isRegistered<AudioService>()) sl<AudioService>().playSfx(effect);
  }

  void _top() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _category(ArmoryTab tab) {
    _sfx(SoundEffect.tap);
    _top();
    setState(() {
      _tab = tab;
      _previewHeroId = null;
    });
  }

  void _send(ProgressionEvent event, SoundEffect effect) {
    _sfx(effect);
    context.read<ProgressionBloc>().add(event);
    setState(() => _reaction++);
  }

  void _apply(CompanionShopItem item) {
    final profile = context.read<ProgressionBloc>().state.profile;
    final owned = profile.ownedShopItemIds.contains(item.id);
    if (!owned && profile.coins < item.costCoins) return;
    _send(
      ShopItemPurchasedOrEquipped(
        companionId: profile.activeCompanionIdFor(item.worldMode),
        itemId: item.id,
      ),
      owned ? SoundEffect.forge : SoundEffect.coin,
    );
  }

  void _try(CompanionShopItem item, {bool full = false}) {
    final bloc = context.read<ProgressionBloc>();
    _sfx(SoundEffect.tap);
    showDialog<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: FittingRoom(
          initialItem: item,
          full: full,
          onApply: _apply,
          settings: widget.settings,
          curriculum: widget.curriculum,
        ),
      ),
    );
  }

  void _select(CompanionSpec hero, PlayerProfile profile) {
    final unlocked = profile.unlockedCompanionIds.contains(hero.id);
    if (!unlocked && profile.coins < hero.unlockCostCoins) return;
    _previewHeroId = null;
    _send(
      unlocked ? CompanionSelected(hero.id) : CompanionUnlocked(hero.id),
      unlocked ? SoundEffect.tap : SoundEffect.coin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    final profile = context.watch<ProgressionBloc>().state.profile;
    final active = profile.activeCompanionIdFor(p.mode);
    final hero = CompanionCatalog.byId(_previewHeroId ?? active);
    final l = context.l10n;

    return FractionallySizedBox(
      heightFactor: .96,
      child: Material(
        color: p.bgSurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          side: BorderSide(color: p.borderBright),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 5, 9, 0),
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.borderBright,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                ArmoryHeader(
                  title: p.mode.isChildren ? l.armoryBox : l.armoryTitle,
                  guide: _tab.slot == null ? GuideId.armory : GuideId.gear,
                  coins: profile.coins,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, b) {
                      final split =
                          b.maxWidth >= 738 ||
                          (b.maxWidth >= 496 && b.maxHeight < 480);
                      final stage = GuideTarget(
                        GuideId.armory,
                        0,
                        child: ArmoryStage(
                          hero: hero,
                          profile: profile,
                          onChoose: () => _select(hero, profile),
                          reaction: _reaction,
                          vertical: split,
                          onUpgrade: () => _send(
                            CompanionUpgraded(active),
                            SoundEffect.levelUp,
                          ),
                          onReact: () => _sfx(SoundEffect.pop),
                        ),
                      );
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (split) ...[
                            SizedBox(
                              width: (b.maxWidth * .32).clamp(175.0, 330.0),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: stage,
                              ),
                            ),
                            const SizedBox(width: 9),
                          ],
                          Expanded(
                            child: Column(
                              children: [
                                GuideTarget(
                                  GuideId.armory,
                                  1,
                                  child: ArmoryNavigation(
                                    current: _tab,
                                    onChange: _category,
                                    short: b.maxHeight < 425,
                                  ),
                                ),
                                Expanded(
                                  child: CustomScrollView(
                                    controller: _scroll,
                                    slivers: [
                                      if (!split)
                                        SliverToBoxAdapter(
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 9,
                                            ),
                                            child: stage,
                                          ),
                                        ),
                                      ..._catalog(profile, active, hero),
                                      const SliverToBoxAdapter(
                                        child: SizedBox(height: 22),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _catalog(
    PlayerProfile profile,
    String active,
    CompanionSpec hero,
  ) {
    final palette = context.worldPalette;
    final mode = palette.mode;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final extra = (scale - 1).clamp(0.0, 2.0) * 70;
    Widget grid(int count, double height, IndexedWidgetBuilder builder) {
      return SliverLayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.crossAxisExtent;
          final columns = math.max(
            1,
            ((width + 9) / (154 + extra * .6)).floor(),
          );
          final n = width >= 280 && scale < 1.3
              ? math.max(columns, 2)
              : columns;
          return SliverGrid.builder(
            itemCount: count,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: n,
              crossAxisSpacing: 9,
              mainAxisSpacing: 10,
              mainAxisExtent: height + extra,
            ),
            itemBuilder: builder,
          );
        },
      );
    }

    if (_tab == ArmoryTab.heroes) {
      final roster = CompanionCatalog.companionsFor(mode);
      return [
        grid(roster.length, 228, (context, index) {
          final spec = roster[index];
          return ArmoryHeroCard(
            spec: spec,
            isActive: spec.id == active,
            isUnlocked: profile.unlockedCompanionIds.contains(spec.id),
            isPreviewing: spec.id == hero.id,
            previewingBorder: hero.primaryColor,
            palette: palette,
            level: profile.companionLevel(spec.id),
            profile: profile,
            canBuy: profile.coins >= spec.unlockCostCoins,
            onPreview: () {
              _top();
              setState(() => _previewHeroId = spec.id);
            },
            onAction: () => _select(spec, profile),
          );
        }),
      ];
    }

    if (_tab == ArmoryTab.looks) {
      final sets = wardrobeSets
          .where((s) => s.world == mode)
          .toList(growable: false);
      return [
        grid(sets.length, 262, (context, index) {
          final look = sets[index];
          return LookCard(
            key: ValueKey('look-${look.key}'),
            look: look,
            hero: active,
            level: profile.companionLevel(active),
            owned: look.equipment.values
                .where(profile.ownedShopItemIds.contains)
                .length,
            onTry: () => _try(
              CompanionCatalog.itemById(look.idFor(CompanionItemSlot.outfit))!,
              full: true,
            ),
          );
        }),
      ];
    }

    final slot = _tab.slot!;
    final items = CompanionCatalog.itemsFor(mode)
        .where(
          (item) =>
              item.slot == slot &&
              (!_ownedOnly || profile.ownedShopItemIds.contains(item.id)),
        )
        .toList(growable: false);
    final current = profile.visibleEquipmentFor(active)[slot.storageKey];
    final l = context.l10n;
    final hide = mode.isChildren
        ? null
        : switch (slot) {
            CompanionItemSlot.headgear => l.armoryNoHat,
            CompanionItemSlot.shieldOrBadge => l.armoryNoShield,
            CompanionItemSlot.cloakOrAura => l.armoryNoCloak,
            _ => null,
          };

    Widget reset(String label, String? value) => ChoiceChip(
      label: Text(label),
      selected: current == value,
      onSelected: (_) => _send(
        CompanionSlotOverridden(
          companionId: active,
          slotKey: slot.storageKey,
          itemId: value,
        ),
        SoundEffect.tap,
      ),
    );
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: GuideTarget(
            GuideId.gear,
            0,
            child: Wrap(
              spacing: 6,
              children: [
                reset(
                  mode.isChildren ? l.armoryTakeOff : l.armoryDefault,
                  null,
                ),
                if (hide != null) reset(hide, 'none'),
                FilterChip(
                  selected: _ownedOnly,
                  label: Text(_ownedOnly ? l.armoryShowAll : l.armoryOwnedOnly),
                  onSelected: (value) => setState(() => _ownedOnly = value),
                ),
              ],
            ),
          ),
        ),
      ),
      if (items.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              l.armoryEmpty,
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textSecondary),
            ),
          ),
        )
      else
        grid(items.length, 244, (context, index) {
          final item = items[index];
          return GuideTarget.when(
            index == 0,
            GuideId.gear,
            1,
            child: ArmoryGearCard(
              key: ValueKey(item.id),
              item: item,
              isOwned: profile.ownedShopItemIds.contains(item.id),
              isEquipped: current == item.id,
              canAfford: profile.coins >= item.costCoins,
              activeCompanionId: active,
              companionLevel: profile.companionLevel(active),
              onTry: () => _try(item),
              onAction: () => _apply(item),
            ),
          );
        }),
    ];
  }
}
