import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class WorldStep extends StatelessWidget {
  const WorldStep({
    super.key,
    required this.selectedWorld,
    required this.onSelected,
    required this.onContinue,
  });
  final WorldMode? selectedWorld;
  final ValueChanged<WorldMode> onSelected;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        StepTitle(l.onboardingWorldTitle, l.onboardingWorldSubtitle),
        LayoutBuilder(
          builder: (context, b) {
            final wide = b.maxWidth >= 680;
            Widget choice(WorldMode mode) => _WorldChoice(
              key: ValueKey(
                mode.isAdult
                    ? 'onboarding-world-adult'
                    : 'onboarding-world-children',
              ),
              mode: mode,
              selected: selectedWorld == mode,
              wide: wide,
              onTap: () => onSelected(mode),
            );
            final adult = choice(WorldMode.adult),
                child = choice(WorldMode.children);
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: adult),
                  const SizedBox(width: 20),
                  Expanded(child: child),
                ],
              );
            }
            return Column(children: [adult, const SizedBox(height: 14), child]);
          },
        ),
        const SizedBox(height: 22),
        JourneyAction(
          key: const ValueKey('onboarding-continue'),
          label: l.onboardingContinue,
          onPressed: selectedWorld == null ? null : onContinue,
        ),
      ],
    );
  }
}

class _WorldChoice extends StatelessWidget {
  const _WorldChoice({
    super.key,
    required this.mode,
    required this.selected,
    required this.wide,
    required this.onTap,
  });
  final WorldMode mode;
  final bool selected, wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    final l = context.l10n;
    final adult = mode.isAdult;
    final title = adult
        ? l.onboardingWorldAdultTitle
        : l.onboardingWorldChildTitle;
    final tag = adult ? l.onboardingWorldAdultTag : l.onboardingWorldChildTag;
    final description = adult
        ? l.onboardingWorldAdultDescription
        : l.onboardingWorldChildDescription;
    final picture = JourneyScene(
      location: adult ? 'crown_of_honor' : 'wildpaw_isle',
      children: !adult,
      height: wide ? 236 : 126,
      child: Center(
        child: CompanionFigure(
          companionId: adult
              ? CompanionCatalog.defaultAdultId
              : CompanionCatalog.defaultChildId,
          level: HeroVisualCatalog.starterLevel,
          size: wide ? 224 : 128,
          showPedestal: false,
          animate: false,
        ),
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: p.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: selected ? context.emphasis : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              children: [
                Stack(
                  children: [
                    picture,
                    PositionedDirectional(
                      top: 10,
                      end: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.bgSurface,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            selected
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: selected
                                ? context.emphasis
                                : p.textSecondary,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.all(wide ? 18 : 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tag,
                        style: context.type.labelLarge?.copyWith(
                          color: context.emphasis,
                        ),
                      ),
                      Text(title, style: context.type.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: context.type.bodyLarge?.copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
