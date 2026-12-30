import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';
import 'package:lexicon_realms/features/home/domain/services/home_backdrop_access.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Decode a still thumbnail only when its tile is near the viewport.
/// No additional full resolution live scenes run behind the picker.
class BackdropPicker extends StatelessWidget {
  const BackdropPicker({
    super.key,
    required this.world,
    required this.selected,
    required this.curriculum,
  });
  final WorldMode world;
  final String selected;
  final CurriculumBundle? curriculum;

  String _label(SanctuaryArt scene, AppLocalizations l10n) => switch (scene) {
    SanctuaryArt.terrace => l10n.homeTerrace,
    SanctuaryArt.saffron => l10n.homeSaffron,
    SanctuaryArt.skydock => l10n.homeSkydock,
    SanctuaryArt.buttonberry => l10n.homeButtonberry,
    SanctuaryArt.firefly => l10n.homeFirefly,
    SanctuaryArt.snowbell => l10n.homeSnowbell,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = context.watch<ProgressionBloc>().state.profile;
    final access = HomeBackdropAccess(world, profile, curriculum);
    final currentId = access.canUse(selected)
        ? selected
        : SanctuaryBackdrop.initial(world).id;
    final scenes = SanctuaryArt.forWorld(world);
    final islands = const StageUnlockPolicy()
        .orderedMaps(curriculum?.maps ?? const [])
        .where((map) => RealmArt.islands.containsKey(map.id));
    final nextIslandId = islands
        .where((map) => !access.canUse(map.id))
        .firstOrNull
        ?.id;
    final cards =
        <
          ({String id, String label, String image, SanctuaryBackdrop? backdrop})
        >[
          for (final scene in scenes)
            (
              id: scene.id,
              label: _label(scene, l10n),
              image: scene.art(true).source,
              backdrop: scene.backdrop,
            ),
          for (final map in islands)
            (
              id: map.id,
              label: l10n.mapName(map.id, fallback: map.name),
              image: RealmArt.path(map.id, children: world.isChildren),
              backdrop: null,
            ),
        ];
    final palette = context.worldPalette;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeBackdrops,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const GuideButton(GuideId.scenery),
                Flexible(
                  child: Text(
                    l10n.armoryCost(profile.coins),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const CloseButton(),
              ],
            ),
          ),
          Expanded(
            child: GuideTarget(
              GuideId.scenery,
              0,
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 242,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                ),
                itemCount: cards.length,
                itemBuilder: (context, i) {
                  final card = cards[i];
                  final current = currentId == card.id;
                  final available = access.canUse(card.id);
                  final scenery = card.backdrop;
                  final cost = scenery?.costCoins ?? 0;
                  final canBuy = scenery != null && profile.coins >= cost;
                  final status = available
                      ? null
                      : scenery == null
                      ? (card.id == nextIslandId ? l10n.homeReachIsland : null)
                      : canBuy
                      ? l10n.armoryBuy(cost)
                      : '${l10n.armoryCost(cost)} · ${l10n.armoryMissing(cost - profile.coins)}';
                  return GuideTarget.when(
                    !available,
                    GuideId.scenery,
                    1,
                    child: Semantics(
                      selected: current,
                      button: true,
                      child: Material(
                        key: ValueKey('backdrop_${card.id}'),
                        clipBehavior: Clip.antiAlias,
                        color: palette.bgElevated,
                        borderRadius: BorderRadius.circular(18),
                        child: InkWell(
                          onTap: available
                              ? () => Navigator.of(context).pop(card.id)
                              : canBuy
                              ? () => context.read<ProgressionBloc>().add(
                                  SanctuaryBackdropPurchased(scenery),
                                )
                              : null,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image(
                                image: AvifAsset(
                                  card.image,
                                  thumbnailWidth:
                                      View.of(context).devicePixelRatio > 1.5
                                      ? 352
                                      : 176,
                                ),
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                              ),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.transparent,
                                      Color(0xd6090b21),
                                    ],
                                    stops: [.34, 1],
                                  ),
                                ),
                              ),
                              if (current)
                                PositionedDirectional(
                                  top: 6,
                                  end: 6,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: palette.success,
                                    ),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              if (!available)
                                const PositionedDirectional(
                                  top: 6,
                                  end: 6,
                                  child: CircleAvatar(
                                    radius: 13,
                                    backgroundColor: Color(0xd6090b21),
                                    foregroundColor: Colors.white,
                                    child: Icon(Icons.lock_rounded, size: 16),
                                  ),
                                ),
                              Align(
                                alignment: AlignmentDirectional.bottomStart,
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        card.label,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          height: 1.15,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (status != null)
                                        Text(
                                          status,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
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
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
