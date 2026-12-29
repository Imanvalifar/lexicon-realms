import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/environment/environment_image.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:material_ui/material_ui.dart';

/// The portrait and wide canvases have independent, registered lighting.
/// Static controls and character art never become shader inputs.
class HeroSanctuaryScene extends StatelessWidget {
  const HeroSanctuaryScene({
    super.key,
    required this.accentColor,
    required this.secondaryColor,
    required this.isDark,
    this.worldMode = WorldMode.adult,
    this.mapId,
    this.backdrop,
  });

  final Color accentColor;
  final Color secondaryColor;
  final bool isDark;
  final WorldMode worldMode;
  final String? mapId, backdrop;

  @override
  Widget build(BuildContext context) {
    final base = isDark ? const Color(0xFF0B1028) : const Color(0xFFFFF3DB);
    final follow = backdrop == SanctuaryArt.followJourney;
    final scene =
        SanctuaryArt.forWorld(worldMode)
            .where((e) => e.id == backdrop)
            .firstOrNull ??
        SanctuaryArt.initial(worldMode);
    return ColoredBox(
      color: base,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (follow || RealmArt.islands.containsKey(backdrop))
            RealmScene(
              location: follow ? mapId : backdrop,
              children: worldMode.isChildren,
              shade: Colors.transparent,
            )
          else
            LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= box.maxHeight;
                final art = scene.art(wide);
                return EnvironmentImage(
                  art: art,
                  profile: scene.profile(wide),
                  seed: scene.id.length,
                  fallback: base,
                );
              },
            ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, .21, .60, 1],
                colors: [
                  base.withValues(alpha: .32),
                  accentColor.withValues(alpha: .02),
                  secondaryColor.withValues(alpha: .025),
                  base.withValues(alpha: .42),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
