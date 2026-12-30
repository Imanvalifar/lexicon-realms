import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/environment/environment_image.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:material_ui/material_ui.dart';

/// Both Flutter and Flame use the same scene for a given campaign encounter.
/// Practice sessions without a campaign stage retain their own fallback.
abstract final class RealmArt {
  /// Paired by island, never by biome. The atlas and all ten lessons use
  /// the same identity, including in the six different game boards.
  static const islands = <String, ({String adult, String kid})>{
    'wildpaw_isle': (adult: 'grove', kid: 'meadow'),
    'feast_harbor': (adult: 'banquet', kid: 'shortcake'),
    'emerald_wilds': (adult: 'greenheart', kid: 'rainwood'),
    'prism_reef': (adult: 'prismatic', kid: 'rainreef'),
    'hearthstone_village': (adult: 'village', kid: 'cosyvillage'),
    'tailors_cove': (adult: 'silkshore', kid: 'patchwork'),
    'cobble_cottage_isle': (adult: 'lanternhouse', kid: 'teacottage'),
    'wayfarers_archipelago': (adult: 'harbor', kid: 'airmail'),
    'clockwork_quay': (adult: 'clockport', kid: 'beach'),
    'apothecary_atoll': (adult: 'physic', kid: 'mint'),
    'artisans_dockyard': (adult: 'dockworks', kid: 'toydocks'),
    'scholars_spire': (adult: 'academy', kid: 'storybook'),
    'merchant_guild_isle': (adult: 'exchange', kid: 'penny'),
    'parley_point': (adult: 'echoes', kid: 'seasong'),
    'summit_of_trials': (adult: 'trial', kid: 'peaklet'),
    'crown_of_honor': (adult: 'honor', kid: 'regalia'),
    'isle_of_riddles': (adult: 'labyrinth', kid: 'puzzles'),
    'astral_observatory': (adult: 'observatory', kid: 'moonbear'),
    'frostbound_fjord': (adult: 'frost', kid: 'snow'),
    'hourglass_sands': (adult: 'dunes', kid: 'caramel'),
    'wyrmfire_forge': (adult: 'forge', kid: 'warmwing'),
    'celestial_archive': (adult: 'archive', kid: 'dreamstack'),
    'stormglass_reach': (adult: 'stormglass', kid: 'drizzle'),
    'lantern_opera': (adult: 'footlights', kid: 'puppetshow'),
    'amber_basin': (adult: 'amberhall', kid: 'nestling'),
    'jade_highlands': (adult: 'teahouse', kid: 'picniccup'),
    'moonfen_crossing': (adult: 'mangrove', kid: 'marsh'),
    'kitewind_bluffs': (adult: 'skylark', kid: 'whorl'),
  };

  static String path(
    String? mapOrStage, {
    String fallback = 'grove',
    bool children = false,
  }) {
    final art = children ? GameArt.kid : GameArt.adult;
    final id = resolve(mapOrStage, fallback: fallback, children: children);
    return '${art.root}/realms/$id.avif';
  }

  static String resolve(
    String? mapOrStage, {
    String fallback = 'grove',
    bool children = false,
  }) {
    final map = mapOrStage?.replaceFirst(RegExp(r'_\d+$'), '');
    final island = islands[map];
    if (island != null) return children ? island.kid : island.adult;

    // Practice rounds predate the island catalog. Keep their defaults even
    // when the caller provides an unknown stage from a newer save.
    if (!children) return fallback;
    return switch (fallback) {
      'harbor' || 'dunes' || 'beach' => 'beach',
      'frost' || 'snow' => 'snow',
      'archive' || 'academy' || 'forge' || 'storybook' => 'storybook',
      _ => 'meadow',
    };
  }
}

/// One decoded image per landscape, with a separate small atlas thumbnail.
class RealmScene extends StatelessWidget {
  const RealmScene({
    super.key,
    this.location,
    this.fallback = 'grove',
    this.child,
    this.thumbnail = false,
    this.enabled = true,
    this.children,
    this.opacity = 1,
    this.shade = const Color(0x73100F29),
  });

  final String? location;
  final String fallback;
  final Widget? child;
  final bool thumbnail, enabled;
  final bool? children;
  final double opacity;
  final Color shade;

  @override
  Widget build(BuildContext context) {
    final kids = children ?? context.worldPalette.mode.isChildren;
    final art = kids ? GameArt.kid : GameArt.adult;
    final id = RealmArt.resolve(location, fallback: fallback, children: kids);
    return Stack(
      fit: StackFit.expand,
      children: [
        EnvironmentImage(
          key: ValueKey(art),
          art: environments['${art.name}/realms/$id']!,
          profile: realmProfiles[id]!,
          seed: id.codeUnits.fold<int>(0, (a, b) => a + b),
          enabled: enabled,
          preview: thumbnail,
          opacity: opacity,
          fallback: const Color(0xFF202842),
        ),
        ColoredBox(color: shade),
        ?child,
      ],
    );
  }
}

/// Sized by its content, unlike the full-bleed gameplay scene. Both cards can
/// appear together before the player has selected a world.
class RealmCard extends StatelessWidget {
  const RealmCard({
    super.key,
    required this.children,
    required this.radius,
    required this.opacity,
    required this.padding,
    required this.child,
  });

  final bool children;
  final double radius, opacity;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: IgnorePointer(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: RealmScene(
              children: children,
              location: children ? 'wildpaw_isle' : 'scholars_spire',
              shade: Colors.transparent,
              opacity: opacity,
            ),
          ),
        ),
      ),
      Padding(padding: padding, child: child),
    ],
  );
}
