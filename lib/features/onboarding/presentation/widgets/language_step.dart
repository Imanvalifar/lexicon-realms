import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/onboarding_language_catalog.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'flag_badge.dart';
import 'onboarding_ui.dart';

/// Step 1 — mother tongue and learning language, with honest "coming soon"
/// flags for languages whose full course is not ready yet.
class LanguageStep extends StatelessWidget {
  const LanguageStep({
    super.key,
    required this.nativeCode,
    required this.learningCode,
    required this.onNativeSelected,
    required this.onLearningSelected,
    required this.onContinue,
  });

  final String? nativeCode;
  final String? learningCode;
  final ValueChanged<String> onNativeSelected;
  final ValueChanged<String> onLearningSelected;
  final VoidCallback? onContinue;

  bool get _ready => nativeCode == 'fa' && learningCode == 'en';

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingStepIntro(
          eyebrow: l10n.onboardingLanguageEyebrow,
          title: l10n.onboardingLanguageTitle,
          subtitle: l10n.onboardingLanguageSubtitle,
          icon: Icons.translate_rounded,
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 880;
            final nativePanel = _LanguagePanel(
              role: 'native',
              title: l10n.onboardingNativeLabel,
              hint: l10n.onboardingNativeHint,
              icon: Icons.record_voice_over_rounded,
              languages: OnboardingLanguageCatalog.nativeLanguages,
              selectedCode: nativeCode,
              onSelected: onNativeSelected,
              accent: palette.primary,
            );
            final learningPanel = _LanguagePanel(
              role: 'learning',
              title: l10n.onboardingLearningLabel,
              hint: l10n.onboardingLearningHint,
              icon: Icons.explore_rounded,
              languages: OnboardingLanguageCatalog.learningLanguages,
              selectedCode: learningCode,
              onSelected: onLearningSelected,
              accent: palette.accent,
            );
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: nativePanel),
                  const SizedBox(width: 18),
                  Expanded(child: learningPanel),
                ],
              );
            }
            return Column(
              children: [
                nativePanel,
                const SizedBox(height: 16),
                learningPanel,
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _ready
              ? _PathSummary(
                  key: const ValueKey('path-ready'),
                  nativeLanguage: OnboardingLanguageCatalog.byCode(
                    OnboardingLanguageCatalog.nativeLanguages,
                    nativeCode,
                  )!,
                  learningLanguage: OnboardingLanguageCatalog.byCode(
                    OnboardingLanguageCatalog.learningLanguages,
                    learningCode,
                  )!,
                )
              : const SizedBox.shrink(key: ValueKey('path-hint')),
        ),
        const SizedBox(height: 10),
        OnboardingHint(
          text: l10n.onboardingLanguageMoreSoon,
          icon: Icons.public_rounded,
          color: palette.textMuted,
        ),
        const SizedBox(height: 18),
        OnboardingContinueBar(
          ready: _ready,
          hint: l10n.onboardingSelectBothHint,
          label: l10n.onboardingContinue,
          buttonKey: const ValueKey('onboarding-continue'),
          onPressed: _ready ? onContinue : null,
        ),
      ],
    );
  }
}

class _PathSummary extends StatelessWidget {
  const _PathSummary({
    super.key,
    required this.nativeLanguage,
    required this.learningLanguage,
  });

  final OnboardingLanguage nativeLanguage;
  final OnboardingLanguage learningLanguage;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.primary.withValues(alpha: palette.isDark ? 0.22 : 0.13),
            palette.accent.withValues(alpha: palette.isDark ? 0.16 : 0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.primary.withValues(alpha: 0.36)),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 9,
            runSpacing: 6,
            children: [
              FlagBadge(flag: nativeLanguage.flag, size: 26),
              Text(
                nativeLanguage.nativeName,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
              Icon(
                onboardingForwardIcon(context),
                size: 17,
                color: palette.accent,
              ),
              FlagBadge(flag: learningLanguage.flag, size: 26),
              Text(
                learningLanguage.nativeName,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
              Icon(Icons.verified_rounded, size: 18, color: palette.success),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            l10n.onboardingLanguageReady,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguagePanel extends StatelessWidget {
  const _LanguagePanel({
    required this.role,
    required this.title,
    required this.hint,
    required this.icon,
    required this.languages,
    required this.selectedCode,
    required this.onSelected,
    required this.accent,
  });

  final String role;
  final String title;
  final String hint;
  final IconData icon;
  final List<OnboardingLanguage> languages;
  final String? selectedCode;
  final ValueChanged<String> onSelected;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return OnboardingPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Icon(icon, color: accent, size: 22),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 500 ? 3 : 2;
              const spacing = 9.0;
              final cardWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final language in languages)
                    SizedBox(
                      width: cardWidth,
                      child: _LanguageCard(
                        key: ValueKey('onboarding-$role-${language.code}'),
                        language: language,
                        selected: selectedCode == language.code,
                        accent: accent,
                        onTap: language.isAvailable
                            ? () => onSelected(language.code)
                            : null,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    super.key,
    required this.language,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final OnboardingLanguage language;
  final bool selected;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final available = language.isAvailable;
    final radius = BorderRadius.circular(17);

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: selected
            ? accent.withValues(alpha: palette.isDark ? 0.2 : 0.13)
            : palette.bgElevated.withValues(
                alpha: palette.isDark ? 0.55 : 0.72,
              ),
        borderRadius: radius,
        border: Border.all(
          color: selected
              ? accent
              : available
              ? accent.withValues(alpha: 0.34)
              : palette.borderSubtle,
          width: selected ? 2 : 1.1,
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.26),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          FlagBadge(
            flag: language.flag,
            size: 32,
            dimmed: !available,
            borderColor: selected
                ? Colors.white.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.28),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  language.nativeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: available ? palette.textPrimary : palette.textMuted,
                  ),
                ),
                Text(
                  language.englishName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                OnboardingTag(
                  label: available
                      ? l10n.onboardingReady
                      : l10n.onboardingComingSoon,
                  color: available ? palette.success : palette.textMuted,
                  // Keep "Coming soon" fully readable on narrow phone cards;
                  // the muted colour already communicates unavailability.
                  icon: available ? Icons.bolt_rounded : null,
                  dense: true,
                ),
              ],
            ),
          ),
          if (selected) ...[
            const SizedBox(width: 4),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              child: const Icon(
                Icons.check_rounded,
                size: 15,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return Semantics(button: false, enabled: false, child: content);
    }
    return Semantics(
      button: true,
      selected: selected,
      label: '${language.nativeName} (${language.englishName})',
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
