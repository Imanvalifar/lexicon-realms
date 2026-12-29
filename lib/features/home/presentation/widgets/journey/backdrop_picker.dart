import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Decode a still thumbnail only when its tile is near the viewport.
/// No additional full resolution live scenes run behind the picker.
class BackdropPicker extends StatelessWidget {
  const BackdropPicker({
    super.key,
    required this.world,
    required this.selected,
    required this.maps,
    required this.recommended,
  });
  final WorldMode world;
  final String selected;
  final String? recommended;
  final List<TreasureMap> maps;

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
    final scenes = SanctuaryArt.forWorld(world);
    final cards = <({String id, String label, String image})>[
      for (final scene in scenes)
        (
          id: scene.id,
          label: _label(scene, l10n),
          image: scene.art(true).source,
        ),
      (
        id: SanctuaryArt.followJourney,
        label: l10n.homeFollow,
        image: RealmArt.path(recommended, children: world.isChildren),
      ),
      for (final map in maps)
        if (RealmArt.islands.containsKey(map.id))
          (
            id: map.id,
            label: l10n.mapName(map.id, fallback: map.name),
            image: RealmArt.path(map.id, children: world.isChildren),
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
                const CloseButton(),
              ],
            ),
          ),
          Expanded(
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
                final current = selected == card.id;
                return Semantics(
                  selected: current,
                  button: true,
                  child: Material(
                    key: ValueKey('backdrop_${card.id}'),
                    clipBehavior: Clip.antiAlias,
                    color: palette.bgElevated,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: () => Navigator.of(context).pop(card.id),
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
                                colors: [Colors.transparent, Color(0xd6090b21)],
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
                          Align(
                            alignment: AlignmentDirectional.bottomStart,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Text(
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
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
