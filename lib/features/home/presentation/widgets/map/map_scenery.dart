import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/environment/environment_image.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:material_ui/material_ui.dart';

import 'map_theme.dart';

/// Each entry runs from the destination down to the starting shore.
extension MapScenery on MapArtStyle {
  List<String> get landmarks => switch (this) {
    MapArtStyle.jungle => const ['guardian', 'canopy', 'brook'],
    MapArtStyle.feast => const ['beacon', 'bakery', 'market'],
    MapArtStyle.wilds => const ['owlgate', 'willow', 'apiary'],
    MapArtStyle.prism => const ['coral', 'sails', 'shipyard'],
    MapArtStyle.village => const ['clock', 'cloth', 'mill'],
    MapArtStyle.tailor => const ['velvet', 'indigo', 'bobbin'],
    MapArtStyle.cottage => const ['kitchen', 'hearth', 'pottery'],
    MapArtStyle.voyage => const ['aerodrome', 'lagoon', 'compass'],
    MapArtStyle.harbor => const ['carillon', 'ferry', 'quayside'],
    MapArtStyle.apothecary => const ['elixir', 'spring', 'herbalist'],
    MapArtStyle.dockyard => const ['drydock', 'sawmill', 'ropes'],
    MapArtStyle.academy => const ['library', 'orrery', 'portal'],
    MapArtStyle.guild => const ['treasury', 'auction', 'caravan'],
    MapArtStyle.parley => const ['semaphore', 'letters', 'echo'],
    MapArtStyle.summit => const ['peak', 'cable', 'basecamp'],
    MapArtStyle.crown => const ['throne', 'joust', 'rose'],
    MapArtStyle.riddle => const ['sphinx', 'bazaar', 'oasis'],
    MapArtStyle.astral => const ['zodiac', 'comet', 'stargazer'],
    MapArtStyle.frost => const ['railway', 'glacier', 'lodge'],
    MapArtStyle.dunes => const ['sundial', 'kites', 'dhow'],
    MapArtStyle.forge => const ['lava', 'foundry', 'citadel'],
    MapArtStyle.archive => const ['cosmos', 'scrolls', 'ink'],
    MapArtStyle.weather => const ['tempest', 'cistern', 'mooring'],
    MapArtStyle.pageant => const ['proscenium', 'carousel', 'costumes'],
    MapArtStyle.strata => const ['frill', 'digsite', 'amberlift'],
    MapArtStyle.tea => const ['verdure', 'millpond', 'teacart'],
    MapArtStyle.fen => const ['moonroot', 'heron', 'goldprow'],
    MapArtStyle.breeze => const ['haycart', 'windrose', 'kestrel'],
  };
}

abstract final class MapAssets {
  static EnvironmentArt panel(String name, GameArt art) =>
      environments['${art.name}/maps/$name']!;
  static String terrain(String name, GameArt art) => panel(name, art).source;

  static String marker({
    required bool children,
    required bool occupied,
    required bool completed,
  }) {
    final collection = children ? 'garden' : 'royal';
    final state = occupied
        ? 'base'
        : completed
        ? 'cleared'
        : 'locked';
    final art = children ? GameArt.kid : GameArt.adult;
    return '${art.root}/maps/${collection}_$state.webp';
  }
}

/// Bottom edges carry the registered contour of the next panel. Composite
/// back to front at the original 160 px overlap without another opacity ramp.
class IllustratedTerrain extends StatelessWidget {
  const IllustratedTerrain({
    super.key,
    required this.theme,
    required this.size,
  });

  final TreasureMapTheme theme;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final art = GameArt.of(context);
    final profiles = art == GameArt.kid ? kidPanels : adultPanels;
    final panels = theme.style.landmarks;
    final step = size.height / panels.length;
    final height = step * PanelSpace.height / PanelSpace.step;
    final wide =
        PanelSpace.widthFor(Size(size.width, height)) > PanelSpace.width;

    Widget panelAt(int i) {
      final image = EnvironmentImage(
        art: MapAssets.panel(panels[i], art),
        wide: wide,
        profile: profiles[panels[i]]!,
        seed: i,
        fallback: theme.land,
      );
      if (i + 1 == panels.length) return image;
      final outline = MapAssets.panel(panels[i + 1], art).foreground;
      if (outline.isEmpty) return image;
      return ClipPath(clipper: _PanelOverlap(outline), child: image);
    }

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
              child: panelAt(i),
            ),
        ],
      ),
    );
  }
}

/// Cut the next panel's foreground out of this panel's translucent fringe.
/// The same clip applies to the shader, textured mesh and still painting.
/// Flutter caches the path between resizes without allocating a new texture.
class _PanelOverlap extends CustomClipper<Path> {
  const _PanelOverlap(this.outline);

  final List<Offset> outline;

  @override
  Path getClip(Size size) {
    final span = PanelSpace.widthFor(size);
    final scale = size.height / PanelSpace.height;
    final left = (size.width - span * scale) / 2;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPolygon([
        for (final p in outline)
          Offset(
            left + PanelSpace.bankX(p.dx / PanelSpace.width, span) * scale,
            (PanelSpace.step + p.dy) * scale,
          ),
      ], true);
  }

  @override
  bool shouldReclip(_PanelOverlap oldClipper) => oldClipper.outline != outline;
}
