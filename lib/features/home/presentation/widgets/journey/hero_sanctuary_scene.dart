import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:material_ui/material_ui.dart';

/// The sanctuary follows the next unlocked lesson. The brightest part of the
/// background sits behind the figure, away from the top and bottom controls.
class HeroSanctuaryScene extends StatelessWidget {
  const HeroSanctuaryScene({
    super.key,
    required this.accentColor,
    required this.secondaryColor,
    required this.isDark,
    this.worldMode = WorldMode.adult,
    this.mapId,
  });

  final Color accentColor;
  final Color secondaryColor;
  final bool isDark;
  final WorldMode worldMode;
  final String? mapId;

  @override
  Widget build(BuildContext context) {
    final base = isDark ? const Color(0xFF0B1028) : const Color(0xFFFFF3DB);
    return RealmScene(
      location: mapId,
      children: worldMode.isChildren,
      fallback: worldMode.isChildren ? 'grove' : 'academy',
      shade: accentColor.withValues(alpha: 0.08),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.24, 0.5, 0.78, 1],
            colors: [
              base.withValues(alpha: 0.94),
              base.withValues(alpha: 0.12),
              secondaryColor.withValues(alpha: 0.04),
              base.withValues(alpha: 0.88),
              base,
            ],
          ),
        ),
      ),
    );
  }
}
