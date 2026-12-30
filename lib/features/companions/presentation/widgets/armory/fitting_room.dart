import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';
import 'package:lexicon_realms/features/home/domain/services/home_backdrop_access.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../../domain/entities/companion.dart';
import '../../../domain/entities/wardrobe_set.dart';
import '../../../domain/services/companion_catalog.dart';
import '../../catalog/armory_labels.dart';
import '../../catalog/wardrobe_artwork.g.dart';
import '../companion_figure.dart';
import '../hero_part_views.dart';
import 'armory_gear_card.dart';
import 'armory_header.dart';
import 'look_card.dart';

/// Comparing layers never changes inventory. Individual actions go through
/// the shop queue, including when the complete design is being previewed.
class FittingRoom extends StatefulWidget {
  const FittingRoom({
    super.key,
    required this.initialItem,
    required this.full,
    required this.onApply,
    required this.settings,
    required this.curriculum,
  });

  final CompanionShopItem initialItem;
  final bool full;
  final ValueChanged<CompanionShopItem> onApply;
  final SettingsCubit? settings;
  final CurriculumBundle? curriculum;

  @override
  State<FittingRoom> createState() => _FittingRoomState();
}

class _FittingRoomState extends State<FittingRoom> {
  late CompanionShopItem _item = widget.initialItem;
  late final WardrobeSet? _look = CompanionCatalog.setsByItem[_item.id];
  late final _items = _look?.pieces.toList() ?? [_item];
  late bool _full = _look != null && widget.full;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l = context.l10n;
    final profile = context.watch<ProgressionBloc>().state.profile;
    final hero = profile.activeCompanionIdFor(palette.mode);
    final look = _look;
    final canUseScenery =
        look != null &&
        HomeBackdropAccess(
          palette.mode,
          profile,
          widget.curriculum,
        ).canUse(look.setting);
    final isSanctuary =
        look != null &&
        SanctuaryBackdrop.values.any((scene) => scene.id == look.setting);
    final equipment = profile.visibleEquipmentFor(hero);
    final fitting = _full
        ? look!.equipment
        : {...equipment, _item.slot.storageKey: _item.id};
    final preview = Stack(
      fit: StackFit.expand,
      children: [
        if (look != null)
          LookBackdrop(look: look, live: true)
        else
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  _item.primaryColor.withValues(alpha: .43),
                  palette.bgElevated,
                ],
              ),
            ),
          ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: .85,
              colors: [Color(0x00081a28), Color(0x72051532)],
            ),
          ),
        ),
        Center(
          child: LayoutBuilder(
            builder: (context, box) {
              return CompanionFigure.preview(
                key: const Key('live-fitting'),
                companionId: hero,
                level: profile.companionLevel(hero),
                size: math.min(box.maxWidth, box.maxHeight),
                interactive: true,
                equippedItems: fitting,
              );
            },
          ),
        ),
        if (look != null && widget.settings != null)
          PositionedDirectional(
            end: 6,
            bottom: 6,
            child: BlocBuilder<SettingsCubit, AppSettings>(
              bloc: widget.settings,
              builder: (context, settings) {
                final selected =
                    canUseScenery &&
                    settings.backdropFor(palette.mode) == look.setting;
                return IconButton.filled(
                  key: const Key('apply-scenery'),
                  tooltip: !canUseScenery
                      ? (isSanctuary
                            ? l.armoryUnlockHomeScene
                            : l.homeReachIsland)
                      : selected
                      ? l.armoryCurrentScene
                      : l.armoryUseScene,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xe31d213b),
                    foregroundColor: selected
                        ? const Color(0xffffdb78)
                        : Colors.white,
                    fixedSize: const Size.square(48),
                  ),
                  icon: Icon(
                    !canUseScenery
                        ? Icons.lock_rounded
                        : selected
                        ? Icons.home_rounded
                        : Icons.add_home_outlined,
                  ),
                  onPressed: !canUseScenery
                      ? null
                      : () => widget.settings!.setBackdrop(
                          palette.mode,
                          look.setting,
                        ),
                );
              },
            ),
          ),
      ],
    );
    final details = _details(context, hero, profile);
    return Dialog(
      constraints: const BoxConstraints(maxWidth: 850, maxHeight: 740),
      insetPadding: const EdgeInsets.all(10),
      backgroundColor: palette.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ArmoryHeader(
            guide: GuideId.fitting,
            title: look == null
                ? l.armoryPreview
                : wardrobeName(l, look.key) ?? look.name,
            coins: profile.coins,
            icon: palette.mode.isChildren ? GameIcon.star : GameIcon.crown,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, b) {
                final side =
                    b.maxWidth >= 630 ||
                    (b.maxWidth >= 482 && b.maxHeight < 440);
                if (side) {
                  final width = math.min(b.maxWidth * .48, b.maxWidth - 286);
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(width: width, child: preview),
                      Expanded(child: details),
                    ],
                  );
                }
                return Column(
                  children: [
                    SizedBox(
                      height: math.min(b.maxWidth * .88, b.maxHeight * .46),
                      child: preview,
                    ),
                    Expanded(child: details),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context, String hero, PlayerProfile profile) {
    final l = context.l10n;
    final p = context.worldPalette;
    final look = _look;
    final current = profile.visibleEquipmentFor(hero);
    final owned = profile.ownedShopItemIds;
    final ownedCount = _items.where((e) => owned.contains(e.id)).length;
    final equipped = current[_item.slot.storageKey] == _item.id;
    final allEquipped = _items.every((e) => current[e.slot.storageKey] == e.id);
    final affordable = profile.coins >= _item.costCoins;
    final has = owned.contains(_item.id);
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (look != null) ...[
                  GuideTarget(
                    GuideId.fitting,
                    0,
                    child: Row(
                      children: [
                        for (final full in [false, true])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Semantics(
                                selected: _full == full,
                                child: TextButton(
                                  key: Key(
                                    full ? 'compare-all' : 'compare-one',
                                  ),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 48),
                                    foregroundColor: p.textPrimary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    backgroundColor: _full == full
                                        ? p.primary.withValues(alpha: .24)
                                        : p.bgElevated,
                                  ),
                                  onPressed: () => setState(() => _full = full),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      full ? l.armoryWhole : l.armoryPiece,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 9),
                  GuideTarget(
                    GuideId.fitting,
                    1,
                    child: Row(
                      children: [
                        for (final item in _items)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: Semantics(
                                button: true,
                                label: l.pieceLabel(item),
                                selected: item.id == _item.id,
                                child: Material(
                                  color: p.bgElevated,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    key: ValueKey('pick-${item.id}'),
                                    onTap: () => setState(() => _item = item),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      height: 57,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: item.id == _item.id
                                              ? p.primary
                                              : p.borderSubtle,
                                          width: item.id == _item.id ? 2.5 : 1,
                                        ),
                                      ),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.all(5),
                                            child: HeroGearIcon(
                                              itemId: item.id,
                                            ),
                                          ),
                                          if (owned.contains(item.id))
                                            PositionedDirectional(
                                              end: 0,
                                              bottom: 0,
                                              child: Icon(
                                                Icons.check_circle,
                                                size: 17,
                                                color: p.success,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.armoryOwned(ownedCount),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: p.textSecondary,
                    ),
                  ),
                ] else
                  HeroGearIcon(itemId: _item.id, size: 72),
                const SizedBox(height: 8),
                Text(
                  l.pieceLabel(_item),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l.armoryBonus(_item.xpBonusPercent, _item.coinBonusPercent),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: p.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                GearAction(
                  item: _item,
                  isOwned: has,
                  isEquipped: equipped,
                  canAfford: affordable,
                  onAction: () => widget.onApply(_item),
                ),
                if (!affordable && !has)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      l.armoryMissing(_item.costCoins - profile.coins),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.textSecondary),
                    ),
                  ),
                if (look != null && ownedCount == _items.length)
                  TextButton(
                    key: const Key('equip-look'),
                    style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                    onPressed: allEquipped
                        ? null
                        : () => context.read<ProgressionBloc>().add(
                            WardrobeSetEquipped(
                              companionId: hero,
                              setKey: look.key,
                            ),
                          ),
                    child: Text(
                      allEquipped ? l.armoryEquipped : l.armoryEquipSet,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
