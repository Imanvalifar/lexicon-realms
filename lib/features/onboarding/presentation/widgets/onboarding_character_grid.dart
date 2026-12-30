import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class OnboardingCharacterGrid extends StatelessWidget {
  const OnboardingCharacterGrid({
    super.key,
    required this.companions,
    required this.selectedId,
    required this.displayName,
    required this.compact,
    required this.onSelected,
  });

  final List<CompanionSpec> companions;
  final String? selectedId;
  final String? displayName;
  final bool compact;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: companions.length,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: compact ? 120 : 148,
        mainAxisExtent: compact ? 98 : 156,
        crossAxisSpacing: compact ? 6 : 9,
        mainAxisSpacing: compact ? 6 : 9,
      ),
      itemBuilder: (context, index) {
        final spec = companions[index];
        final selected = selectedId == spec.id;
        return _CharacterCard(
          spec: spec,
          selected: selected,
          // The active hero's name stays in sync with the name field.
          displayName: selected ? displayName : null,
          compact: compact,
          onTap: () => onSelected(spec.id),
        );
      },
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.spec,
    required this.selected,
    required this.displayName,
    required this.compact,
    required this.onTap,
  });

  final CompanionSpec spec;
  final bool selected;
  final String? displayName;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final radius = BorderRadius.circular(compact ? 13 : 19);
    return Semantics(
      button: true,
      selected: selected,
      label: '${displayName ?? spec.name}, ${spec.title}',
      child: AnimatedScale(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        scale: selected ? 1.03 : 1,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('onboarding-character-${spec.id}'),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: compact
                  ? const EdgeInsets.fromLTRB(4, 4, 4, 5)
                  : const EdgeInsets.fromLTRB(6, 5, 6, 7),
              decoration: BoxDecoration(
                color: selected
                    ? spec.primaryColor.withValues(
                        alpha: palette.isDark ? 0.24 : 0.16,
                      )
                    : palette.bgElevated.withValues(
                        alpha: palette.isDark ? 0.52 : 0.72,
                      ),
                borderRadius: radius,
                border: Border.all(
                  color: selected
                      ? spec.primaryColor
                      : spec.primaryColor.withValues(alpha: 0.24),
                  width: selected ? (compact ? 2 : 2.4) : 1.1,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: spec.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: CompanionFigure(
                              companionId: spec.id,
                              level: HeroVisualCatalog.starterLevel,
                              size: compact ? 52 : 78,
                              animate: false,
                              showPedestal: false,
                            ),
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          displayName ?? spec.name,
                          key: ValueKey(displayName ?? spec.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: compact ? 10.5 : 12.5,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(height: 1),
                        Text(
                          spec.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: palette.textMuted,
                          ),
                        ),
                      ],
                      SizedBox(height: compact ? 2 : 4),
                      OnboardingTag(
                        label: l10n.onboardingFree,
                        color: palette.success,
                        icon: compact ? null : Icons.check_rounded,
                        dense: true,
                      ),
                    ],
                  ),
                  if (selected)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Container(
                        width: compact ? 16 : 22,
                        height: compact ? 16 : 22,
                        decoration: BoxDecoration(
                          color: spec.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.bgSurface,
                            width: 1.4,
                          ),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: compact ? 10 : 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
