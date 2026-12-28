import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/environment/living_layer.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:material_ui/material_ui.dart';

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({
    super.key,
    required this.child,
    this.accentColor,
    this.enabled = true,
  });

  final Widget child;
  final Color? accentColor;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final accent = accentColor ?? palette.primary;

    return DecoratedBox(
      decoration: BoxDecoration(gradient: palette.backgroundGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.7, -0.8),
                  radius: 1.35,
                  colors: [
                    accent.withValues(alpha: palette.isDark ? 0.22 : 0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: LivingLayer(
              profile: palette.mode.isChildren ? daySky : nightSky,
              enabled: enabled,
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}
