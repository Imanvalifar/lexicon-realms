import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_character_grid.dart';
import 'onboarding_character_preview.dart';
import 'onboarding_name_editor.dart';
import 'onboarding_ui.dart';

/// Step 3 — name the player and choose an available character.
class HeroStep extends StatelessWidget {
  const HeroStep({
    super.key,
    required this.world,
    required this.nameController,
    required this.name,
    required this.selectedCompanionId,
    required this.unlockedCompanionIds,
    required this.reactionTick,
    required this.onNameChanged,
    required this.onIdea,
    required this.onCharacterSelected,
    required this.onContinue,
  });

  final WorldMode world;
  final TextEditingController nameController;
  final String name;
  final String? selectedCompanionId;
  final Set<String> unlockedCompanionIds;
  final int reactionTick;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onIdea;
  final ValueChanged<String> onCharacterSelected;
  final VoidCallback? onContinue;

  bool get _nameValid => name.trim().length >= 2;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final companions = CompanionCatalog.companionsFor(world)
        .where((hero) => unlockedCompanionIds.contains(hero.id))
        .toList(growable: false);
    final selected = companions.firstWhere(
      (c) => c.id == selectedCompanionId,
      orElse: () => companions.first,
    );
    final ready = _nameValid && selectedCompanionId != null;
    final playerName = _nameValid ? name.trim() : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final preview = OnboardingCharacterPreview(
          spec: selected,
          playerName: playerName,
          reactionTick: reactionTick,
          compact: compact,
        );
        final nameEditor = OnboardingNameEditor(
          controller: nameController,
          name: name,
          showError: name.isNotEmpty && !_nameValid,
          onChanged: onNameChanged,
          onIdea: onIdea,
          compact: compact,
        );
        final rosterHeader = Row(
          children: [
            Expanded(
              child: Text(
                l10n.onboardingChooseCharacter,
                maxLines: compact ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: compact ? 13 : 18,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: palette.textPrimary,
                ),
              ),
            ),
            if (!compact)
              OnboardingTag(
                label: '${companions.length} ${l10n.onboardingFree}',
                color: palette.success,
                icon: Icons.redeem_rounded,
              ),
          ],
        );
        final grid = OnboardingCharacterGrid(
          companions: companions,
          selectedId: selectedCompanionId,
          displayName: playerName,
          compact: compact,
          onSelected: onCharacterSelected,
        );
        final freeNote = Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 12,
            vertical: compact ? 7 : 10,
          ),
          decoration: BoxDecoration(
            color: palette.success.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(compact ? 12 : 15),
            border: Border.all(color: palette.success.withValues(alpha: 0.28)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.card_giftcard_rounded,
                size: compact ? 14 : 18,
                color: palette.success,
              ),
              SizedBox(width: compact ? 6 : 9),
              Expanded(
                child: Text(
                  l10n.onboardingCharacterFreeNote,
                  maxLines: compact ? 2 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: compact ? 10 : 12,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
        final continueBar = OnboardingContinueBar(
          ready: ready,
          hint: l10n.onboardingNameRequiredHint,
          label: _nameValid
              ? l10n.onboardingContinueAs(name.trim())
              : l10n.onboardingContinue,
          buttonKey: const ValueKey('onboarding-continue'),
          onPressed: ready ? onContinue : null,
        );

        if (compact) {
          // Two columns on phones too: hero preview + name on the left,
          // the free character roster on the right.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OnboardingStepIntro(
                eyebrow: l10n.onboardingHeroEyebrow,
                title: l10n.onboardingHeroTitle,
                subtitle: l10n.onboardingHeroSubtitle,
                icon: Icons.auto_awesome_rounded,
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 45,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        preview,
                        const SizedBox(height: 8),
                        nameEditor,
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 55,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [rosterHeader, const SizedBox(height: 6), grid],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              freeNote,
              const SizedBox(height: 8),
              continueBar,
            ],
          );
        }

        final editor = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            nameEditor,
            const SizedBox(height: 14),
            rosterHeader,
            const SizedBox(height: 10),
            grid,
            const SizedBox(height: 12),
            freeNote,
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingStepIntro(
              eyebrow: l10n.onboardingHeroEyebrow,
              title: l10n.onboardingHeroTitle,
              subtitle: l10n.onboardingHeroSubtitle,
              icon: Icons.auto_awesome_rounded,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 330, child: preview),
                const SizedBox(width: 22),
                Expanded(child: editor),
              ],
            ),
            const SizedBox(height: 16),
            continueBar,
          ],
        );
      },
    );
  }
}
