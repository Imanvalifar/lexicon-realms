import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_character_grid.dart';
import 'onboarding_character_preview.dart';
import 'onboarding_name_editor.dart';
import 'onboarding_ui.dart';

class HeroStep extends StatelessWidget {
  const HeroStep({
    super.key,
    required this.world,
    required this.nameController,
    required this.selectedCompanionId,
    required this.onNameChanged,
    required this.onIdea,
    required this.onCharacterSelected,
    required this.onContinue,
  });
  final WorldMode world;
  final TextEditingController nameController;
  final String selectedCompanionId;
  final ValueChanged<String> onNameChanged, onCharacterSelected;
  final VoidCallback onIdea;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = nameController.text.trim();
    final valid = OnboardingNameEditor.valid(nameController.text);
    final submit = valid ? onContinue : null;
    return Column(
      children: [
        StepTitle(l.onboardingHeroTitle, l.onboardingHeroSubtitle),
        LayoutBuilder(
          builder: (context, b) {
            final compact = b.maxWidth < 760;
            final preview = OnboardingCharacterPreview(
              spec: CompanionCatalog.byId(selectedCompanionId),
              compact: compact,
            );
            final controls = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OnboardingNameEditor(
                  controller: nameController,
                  onChanged: onNameChanged,
                  onIdea: onIdea,
                  onSubmit: submit,
                ),
                const SizedBox(height: 16),
                OnboardingCharacterGrid(
                  companions: CompanionCatalog.companionsFor(world),
                  selectedId: selectedCompanionId,
                  displayName: valid ? name : null,
                  onSelected: onCharacterSelected,
                ),
              ],
            );
            if (compact) {
              return Column(
                children: [preview, const SizedBox(height: 20), controls],
              );
            }
            return Row(
              children: [
                Expanded(flex: 4, child: preview),
                const SizedBox(width: 32),
                Expanded(flex: 6, child: controls),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        JourneyAction(
          key: const ValueKey('onboarding-continue'),
          label: valid ? l.onboardingContinueAs(name) : l.onboardingContinue,
          onPressed: submit,
        ),
      ],
    );
  }
}
