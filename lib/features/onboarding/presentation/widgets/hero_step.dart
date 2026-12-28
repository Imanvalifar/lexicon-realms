import 'package:flutter/services.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

/// Step 3 — name the player and choose one of the eight free characters for
/// the selected world. Gear and outfits are the only paid items in the game.
class HeroStep extends StatelessWidget {
  const HeroStep({
    super.key,
    required this.world,
    required this.nameController,
    required this.name,
    required this.selectedCompanionId,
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
    final companions = CompanionCatalog.companionsFor(world);
    final selected = companions.firstWhere(
      (c) => c.id == selectedCompanionId,
      orElse: () => companions.first,
    );
    final ready = _nameValid && selectedCompanionId != null;

    final preview = _CharacterPreview(
      spec: selected,
      playerName: _nameValid ? name.trim() : null,
      reactionTick: reactionTick,
    );
    final editor = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NameEditor(
          controller: nameController,
          name: name,
          showError: name.isNotEmpty && !_nameValid,
          onChanged: onNameChanged,
          onIdea: onIdea,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.onboardingChooseCharacter,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            OnboardingTag(
              label: '${companions.length} ${l10n.onboardingFree}',
              color: palette.success,
              icon: Icons.redeem_rounded,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _CharacterGrid(
          companions: companions,
          selectedId: selectedCompanionId,
          onSelected: onCharacterSelected,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: palette.success.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: palette.success.withValues(alpha: 0.28)),
          ),
          child: Row(
            children: [
              Icon(
                Icons.card_giftcard_rounded,
                size: 18,
                color: palette.success,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  l10n.onboardingCharacterFreeNote,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    height: 1.35,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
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
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 920;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 330, child: preview),
                  const SizedBox(width: 22),
                  Expanded(child: editor),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [preview, const SizedBox(height: 18), editor],
            );
          },
        ),
        const SizedBox(height: 16),
        OnboardingContinueBar(
          ready: ready,
          hint: l10n.onboardingNameRequiredHint,
          label: _nameValid
              ? l10n.onboardingContinueAs(name.trim())
              : l10n.onboardingContinue,
          buttonKey: const ValueKey('onboarding-continue'),
          onPressed: ready ? onContinue : null,
        ),
      ],
    );
  }
}

class _CharacterPreview extends StatelessWidget {
  const _CharacterPreview({
    required this.spec,
    required this.playerName,
    required this.reactionTick,
  });

  final CompanionSpec spec;
  final String? playerName;
  final int reactionTick;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return OnboardingPanel(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      borderColor: spec.primaryColor.withValues(alpha: 0.5),
      gradient: LinearGradient(
        colors: [
          spec.primaryColor.withValues(alpha: palette.isDark ? 0.30 : 0.20),
          palette.cardSurface.withValues(alpha: palette.isDark ? 0.86 : 0.94),
          palette.cardSurface.withValues(alpha: palette.isDark ? 0.78 : 0.9),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              OnboardingTag(
                label: l10n.onboardingSelectedCharacter,
                color: spec.primaryColor,
                icon: Icons.favorite_rounded,
              ),
              const Spacer(),
              OnboardingTag(
                label: l10n.onboardingFree,
                color: palette.success,
                filled: true,
                icon: Icons.check_rounded,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Center(
            child: Container(
              width: 192,
              height: 192,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    spec.primaryColor.withValues(alpha: 0.30),
                    spec.secondaryColor.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: CompanionFigure(
                  key: ValueKey(spec.id),
                  companionId: spec.id,
                  level: 3,
                  size: 176,
                  animate: true,
                  interactive: true,
                  reactionTrigger: reactionTick,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: Text(
              playerName ?? spec.name,
              key: ValueKey(playerName ?? spec.name),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${spec.name} · ${spec.title}',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: spec.primaryColor,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Text(
              spec.lore,
              key: ValueKey(spec.id),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.45,
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameEditor extends StatelessWidget {
  const _NameEditor({
    required this.controller,
    required this.name,
    required this.showError,
    required this.onChanged,
    required this.onIdea,
  });

  final TextEditingController controller;
  final String name;
  final bool showError;
  final ValueChanged<String> onChanged;
  final VoidCallback onIdea;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.badge_rounded, size: 18, color: palette.accent),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                l10n.onboardingNameLabel,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            Text(
              '${name.length}/20',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: palette.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('onboarding-name-field'),
                controller: controller,
                onChanged: onChanged,
                maxLength: 20,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.words,
                inputFormatters: [LengthLimitingTextInputFormatter(20)],
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: l10n.onboardingNameHint,
                  hintStyle: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textMuted,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: palette.bgElevated.withValues(
                    alpha: palette.isDark ? 0.72 : 0.86,
                  ),
                  prefixIcon: Icon(
                    Icons.edit_rounded,
                    size: 19,
                    color: palette.textMuted,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  errorText: showError ? l10n.onboardingNameError : null,
                  errorStyle: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: palette.danger,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(
                      color: showError
                          ? palette.danger.withValues(alpha: 0.7)
                          : palette.borderSubtle,
                      width: 1.4,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: palette.primary, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: palette.danger, width: 1.5),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(17),
                    borderSide: BorderSide(color: palette.danger, width: 2),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            Tooltip(
              message: l10n.onboardingNameIdea,
              child: Material(
                color: palette.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(17),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('onboarding-name-idea'),
                  onTap: onIdea,
                  child: Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.34),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.casino_rounded,
                          size: 19,
                          color: palette.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.onboardingNameIdea,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CharacterGrid extends StatelessWidget {
  const _CharacterGrid({
    required this.companions,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CompanionSpec> companions;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: companions.length,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 148,
        mainAxisExtent: 156,
        crossAxisSpacing: 9,
        mainAxisSpacing: 9,
      ),
      itemBuilder: (context, index) {
        final spec = companions[index];
        return _CharacterCard(
          spec: spec,
          selected: selectedId == spec.id,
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
    required this.onTap,
  });

  final CompanionSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final radius = BorderRadius.circular(19);
    return Semantics(
      button: true,
      selected: selected,
      label: '${spec.name}, ${spec.title}',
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
              padding: const EdgeInsets.fromLTRB(6, 5, 6, 7),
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
                  width: selected ? 2.4 : 1.1,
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
                              level: 2,
                              size: 78,
                              animate: false,
                              showPedestal: false,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        spec.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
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
                      const SizedBox(height: 4),
                      OnboardingTag(
                        label: l10n.onboardingFree,
                        color: palette.success,
                        icon: Icons.check_rounded,
                        dense: true,
                      ),
                    ],
                  ),
                  if (selected)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: spec.primaryColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: palette.bgSurface,
                            width: 1.6,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 14,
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
