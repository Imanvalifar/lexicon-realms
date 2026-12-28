import 'dart:math' as math;

import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/living_layer.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:material_ui/material_ui.dart';

import 'map_theme.dart';

/// Each entry runs from the destination down to the starting shore.
/// Share individual paintings without repeating an entire island.
extension MapScenery on MapArtStyle {
  List<String> get landmarks => switch (this) {
    MapArtStyle.jungle => const ['guardian', 'canopy', 'brook'],
    MapArtStyle.feast => const ['beacon', 'bakery', 'market'],
    MapArtStyle.wilds => const ['canopy', 'brook', 'guardian'],
    MapArtStyle.prism => const ['coral', 'sails', 'shipyard'],
    MapArtStyle.village => const ['clock', 'cloth', 'mill'],
    MapArtStyle.tailor => const ['cloth', 'clock', 'market'],
    MapArtStyle.cottage => const ['mill', 'canopy', 'cloth'],
    MapArtStyle.voyage => const ['beacon', 'coral', 'sails'],
    MapArtStyle.harbor => const ['clock', 'bakery', 'beacon'],
    MapArtStyle.apothecary => const ['brook', 'canopy', 'mill'],
    MapArtStyle.dockyard => const ['shipyard', 'sails', 'beacon'],
    MapArtStyle.academy => const ['library', 'orrery', 'citadel'],
    MapArtStyle.guild => const ['citadel', 'clock', 'market'],
    MapArtStyle.parley => const ['sails', 'shipyard', 'coral'],
    MapArtStyle.summit => const ['glacier', 'lodge', 'railway'],
    MapArtStyle.crown => const ['citadel', 'library', 'portal'],
    MapArtStyle.riddle => const ['sphinx', 'bazaar', 'oasis'],
    MapArtStyle.astral => const ['orrery', 'portal', 'library'],
    MapArtStyle.frost => const ['railway', 'glacier', 'lodge'],
    MapArtStyle.dunes => const ['bazaar', 'oasis', 'sphinx'],
    MapArtStyle.forge => const ['lava', 'foundry', 'citadel'],
    MapArtStyle.archive => const ['portal', 'library', 'orrery'],
  };
}

abstract final class MapAssets {
  static String terrain(String name, GameArt art) =>
      '${art.root}/maps/$name.avif';

  static String marker({
    required bool children,
    required bool occupied,
    required bool completed,
  }) {
    final collection = children ? 'garden' : 'royal';
    final state = occupied ? 'base' : completed ? 'cleared' : 'locked';
    final art = children ? GameArt.kid : GameArt.adult;
    return '${art.root}/maps/${collection}_$state.webp';
  }
}

/// Bottom edges have baked-in, irregular transparency. Overlap the three
/// images back to front without a runtime shader, blur or offscreen layer.
class IllustratedTerrain extends StatelessWidget {
  const IllustratedTerrain({super.key, required this.theme, required this.size});

  final TreasureMapTheme theme;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final art = GameArt.of(context);
    final profiles = art == GameArt.kid ? kidPanels : adultPanels;
    final panels = theme.style.landmarks;
    final step = size.height / panels.length;
    final height = step * 1024 / 864;
    // Keep landmarks at the sides in proportion. On wide screens only
    // expand the quiet ground at the center of the original 492×1024 art.
    final naturalWidth = size.width * 1024 / height;
    final width = math.max(492.0, naturalWidth);
    return ColoredBox(
      color: theme.land,
      child: Stack(
        children: [
          for (var i = panels.length - 1; i >= 0; i--)
            Positioned(
              top: i * step,
              left: 0,
              right: 0,
              height: height,
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: width,
                  height: 1024,
                  child: Image(
                    image: AvifAsset(MapAssets.terrain(panels[i], art)),
                    frameBuilder: (context, image, frame, sync) => Stack(
                      fit: StackFit.expand,
                      children: [
                        RepaintBoundary(child: image),
                        if (frame != null)
                          LivingLayer(profile: profiles[panels[i]]!, seed: i),
                      ],
                    ),
                    errorBuilder: (_, _, _) => ColoredBox(color: theme.land),
                    excludeFromSemantics: true,
                    fit: BoxFit.fill,
                    centerSlice: width > 492
                        ? const Rect.fromLTRB(190, 200, 302, 824)
                        : null,
                    filterQuality: FilterQuality.low,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
