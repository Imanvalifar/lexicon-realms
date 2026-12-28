import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/living_layer.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:material_ui/material_ui.dart';

/// Both Flutter and Flame use the same scene for a given campaign encounter.
/// Practice sessions without a campaign stage retain their own fallback.
abstract final class RealmArt {
  static String path(String? mapOrStage, {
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
    final scene = switch (map) {
      'wildpaw_isle' || 'emerald_wilds' || 'apothecary_atoll' => 'grove',
      'feast_harbor' || 'prism_reef' || 'wayfarers_archipelago' ||
      'clockwork_quay' || 'artisans_dockyard' || 'parley_point' => 'harbor',
      'hearthstone_village' || 'tailors_cove' || 'cobble_cottage_isle' ||
      'merchant_guild_isle' => 'village',
      'scholars_spire' || 'crown_of_honor' || 'isle_of_riddles' => 'academy',
      'summit_of_trials' || 'frostbound_fjord' => 'frost',
      'astral_observatory' || 'celestial_archive' => 'archive',
      'hourglass_sands' => 'dunes',
      'wyrmfire_forge' => 'forge',
      _ => fallback,
    };
    if (children) {
      final soft = switch (scene) {
        'harbor' || 'dunes' || 'beach' => 'beach',
        'frost' || 'snow' => 'snow',
        'archive' || 'academy' || 'forge' || 'storybook' => 'storybook',
        _ => 'meadow',
      };
      return soft;
    }
    return scene;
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
        Image(
          key: ValueKey(art),
          image: AvifAsset(
            '${art.root}/realms/$id.avif',
            thumbnailWidth: thumbnail ? 176 : null,
          ),
          gaplessPlayback: true,
          opacity: AlwaysStoppedAnimation(opacity),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.low,
          excludeFromSemantics: true,
          frameBuilder: (context, image, frame, sync) => Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(child: image),
              if (frame != null)
                LivingLayer(
                  profile: realmProfiles[id]!,
                  enabled: enabled,
                  preview: thumbnail,
                  seed: id.codeUnits.fold<int>(0, (a, b) => a + b),
                ),
            ],
          ),
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF202842)),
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
