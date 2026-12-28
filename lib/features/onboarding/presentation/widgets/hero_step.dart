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
    final playerName = _nameValid ? name.trim() : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        final preview = _CharacterPreview(
          spec: selected,
          playerName: playerName,
          reactionTick: reactionTick,
          compact: compact,
        );
        final nameEditor = _NameEditor(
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
        final grid = _CharacterGrid(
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

class _CharacterPreview extends StatelessWidget {
  const _CharacterPreview({
    required this.spec,
    required this.playerName,
    required this.reactionTick,
    required this.compact,
  });

  final CompanionSpec spec;
  final String? playerName;
  final int reactionTick;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return OnboardingPanel(
      padding: compact
          ? const EdgeInsets.fromLTRB(8, 8, 8, 9)
          : const EdgeInsets.fromLTRB(16, 14, 16, 14),
      radius: compact ? 18 : 26,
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
              if (compact)
                Expanded(
                  child: Text(
                    l10n.onboardingSelectedCharacter,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: spec.primaryColor,
                    ),
                  ),
                )
              else
                OnboardingTag(
                  label: l10n.onboardingSelectedCharacter,
                  color: spec.primaryColor,
                  icon: Icons.favorite_rounded,
                ),
              if (!compact) const Spacer(),
              OnboardingTag(
                label: l10n.onboardingFree,
                color: palette.success,
                filled: true,
                icon: Icons.check_rounded,
                dense: compact,
              ),
            ],
          ),
          SizedBox(height: compact ? 2 : 6),
          Center(
            child: Container(
              width: compact ? 104 : 192,
              height: compact ? 104 : 192,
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
                  size: compact ? 94 : 176,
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
                fontSize: compact ? 16.5 : 23,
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
          SizedBox(height: compact ? 5 : 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Text(
              spec.lore,
              key: ValueKey(spec.id),
              textAlign: TextAlign.center,
              maxLines: compact ? 4 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: compact ? 9.5 : 12.5,
                fontWeight: FontWeight.w600,
                height: compact ? 1.3 : 1.45,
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
    required this.compact,
  });

  final TextEditingController controller;
  final String name;
  final bool showError;
  final ValueChanged<String> onChanged;
  final VoidCallback onIdea;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              Icons.badge_rounded,
              size: compact ? 13 : 18,
              color: palette.accent,
            ),
            SizedBox(width: compact ? 4 : 7),
            Expanded(
              child: Text(
                l10n.onboardingNameLabel,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: compact ? 12 : 17,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
            Text(
              '${name.length}/20',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: compact ? 9 : 11.5,
                fontWeight: FontWeight.w800,
                color: palette.textMuted,
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 4 : 8),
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
                  fontSize: compact ? 13 : 16,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: l10n.onboardingNameHint,
                  hintStyle: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: compact ? 10.5 : 14.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textMuted,
                  ),
                  counterText: '',
                  filled: true,
                  fillColor: palette.bgElevated.withValues(
                    alpha: palette.isDark ? 0.72 : 0.86,
                  ),
                  prefixIcon: compact
                      ? null
                      : Icon(
                          Icons.edit_rounded,
                          size: 19,
                          color: palette.textMuted,
                        ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: compact ? 8 : 14,
                    vertical: compact ? 11 : 16,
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
            SizedBox(width: compact ? 5 : 9),
            Tooltip(
              message: l10n.onboardingNameIdea,
              child: Material(
                color: palette.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(compact ? 12 : 17),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('onboarding-name-idea'),
                  onTap: onIdea,
                  child: Container(
                    height: compact ? 40 : 54,
                    width: compact ? 38 : null,
                    padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(compact ? 12 : 17),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.34),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.casino_rounded,
                          size: compact ? 17 : 19,
                          color: palette.accent,
                        ),
                        if (!compact) ...[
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
                              level: 2,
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
