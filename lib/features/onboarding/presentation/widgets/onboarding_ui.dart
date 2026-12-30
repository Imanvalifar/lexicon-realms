import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:material_ui/material_ui.dart';

const journeyWidth = 940.0;

extension JourneyTheme on BuildContext {
  bool get reduceMotion =>
      MediaQuery.disableAnimationsOf(this) ||
      MediaQuery.accessibleNavigationOf(this);
  Color get emphasis => worldPalette.isDark ? worldPalette.accent : actionColor;
  Color get actionColor => worldPalette.mode.isChildren
      ? const Color(0xff066c60)
      : worldPalette.primaryDark;
  TextTheme get type => Theme.of(this).textTheme;
}

class StepTitle extends StatelessWidget {
  const StepTitle(this.title, this.subtitle, {super.key});
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 700;
    return Column(
      children: [
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: wide
                ? context.type.headlineLarge
                : context.type.headlineMedium,
          ),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: context.type.bodyLarge?.copyWith(
              color: context.worldPalette.textSecondary,
            ),
          ),
        ),
        SizedBox(height: wide ? 26 : 18),
      ],
    );
  }
}

/// Let long translations and text scaling grow the action vertically.
class JourneyAction extends StatelessWidget {
  const JourneyAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            backgroundColor: context.actionColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: p.bgElevated,
            disabledForegroundColor: p.textMuted,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(p.mode.isChildren ? 28 : 16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Icon(icon, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class JourneyLink extends StatelessWidget {
  const JourneyLink({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(48, 50),
      foregroundColor: context.emphasis,
      textStyle: context.type.titleMedium,
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// A single still of the real world, with the same cached image as the map.
class JourneyScene extends StatelessWidget {
  const JourneyScene({
    super.key,
    required this.location,
    this.children,
    this.height = 180,
    this.child,
  });
  final String location;
  final bool? children;
  final double height;
  final Widget? child;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: RealmScene(
          location: location,
          children: children,
          enabled: false,
          shade: child == null ? Colors.transparent : const Color(0x26130d32),
          child: child,
        ),
      ),
    ),
  );
}

/// The story illustration sits beside the copy on wide screens.
class JourneyChapter extends StatelessWidget {
  const JourneyChapter({
    super.key,
    required this.location,
    required this.content,
  });
  final String location;
  final Widget content;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, b) {
      final wide = b.maxWidth >= 740;
      final scene = JourneyScene(
        location: location,
        height: wide ? 420 : b.maxWidth.clamp(250, 460) * .44,
      );
      if (wide) {
        return Row(
          children: [
            Expanded(child: scene),
            const SizedBox(width: 44),
            Expanded(child: content),
          ],
        );
      }
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(children: [scene, const SizedBox(height: 22), content]),
        ),
      );
    },
  );
}
