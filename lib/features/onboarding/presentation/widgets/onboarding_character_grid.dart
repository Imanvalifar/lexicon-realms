import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/armory_labels.dart';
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
    required this.onSelected,
  });
  final List<CompanionSpec> companions;
  final String selectedId;
  final String? displayName;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, b) {
      const gap = 8.0;
      final large = MediaQuery.textScalerOf(context).scale(14) > 18;
      final count = large && b.maxWidth < 500 ? 2 : 4;
      final width = (b.maxWidth - (count - 1) * gap) / count;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final spec in companions)
            SizedBox(
              width: width,
              child: _CharacterCard(
                spec: spec,
                selected: selectedId == spec.id,
                label:
                    (selectedId == spec.id ? displayName : null) ??
                    context.l10n.heroLabel(spec),
                size: width.clamp(60.0, 98.0),
                onTap: () => onSelected(spec.id),
              ),
            ),
        ],
      );
    },
  );
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.spec,
    required this.selected,
    required this.label,
    required this.size,
    required this.onTap,
  });
  final CompanionSpec spec;
  final bool selected;
  final String label;
  final double size;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    final l = context.l10n;
    return Semantics(
      selected: selected,
      button: true,
      label: '${l.heroLabel(spec)}, ${l.heroRole(spec)}',
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? context.emphasis : Colors.transparent,
            width: 2,
          ),
        ),
        color: selected
            ? Color.alphaBlend(
                context.emphasis.withValues(alpha: .14),
                p.bgSurface,
              )
            : p.bgSurface,
        child: InkWell(
          key: ValueKey('onboarding-character-${spec.id}'),
          onTap: onTap,
          child: ExcludeSemantics(
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Column(
                  children: [
                    CompanionFigure(
                      companionId: spec.id,
                      level: HeroVisualCatalog.starterLevel,
                      size: size,
                      animate: false,
                      showPedestal: false,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: context.type.labelLarge,
                      ),
                    ),
                  ],
                ),
                if (selected)
                  PositionedDirectional(
                    top: 3,
                    end: 3,
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: context.emphasis,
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
