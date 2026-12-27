import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:material_ui/material_ui.dart';

/// Both Flutter and Flame use the same scene for a given campaign encounter.
/// Practice sessions without a campaign stage retain their own fallback.
abstract final class RealmArt {
  static const String _adultRealms = 'assets/images/adult/realms';
  static const String _kidRealms = 'assets/images/kid/realms';

  static String path(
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
      return '$_kidRealms/$soft.avif';
    }
    return '$_adultRealms/$scene.avif';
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
    this.shade = const Color(0x73100F29),
  });

  final String? location;
  final String fallback;
  final Widget? child;
  final bool thumbnail;
  final Color shade;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: Image(
          image: AvifAsset(
            RealmArt.path(
              location,
              fallback: fallback,
              children: context.worldPalette.mode.isChildren,
            ),
            thumbnailWidth: thumbnail ? 176 : null,
          ),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.low,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFF202842)),
        ),
      ),
      ColoredBox(color: shade),
      ?child,
    ],
  );
}
