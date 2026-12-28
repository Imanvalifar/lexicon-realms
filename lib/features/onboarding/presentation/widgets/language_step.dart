import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/onboarding_language_catalog.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'flag_badge.dart';
import 'onboarding_ui.dart';

/// Step 1 — mother tongue and learning language, with honest "coming soon"
/// flags for languages whose full course is not ready yet.
///
/// The two language panels always sit side by side. On phones each panel
/// becomes a single compact column so both choices fit without scrolling.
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

  bool get _ready => OnboardingLanguageCatalog.supports(nativeCode, learningCode);

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        final gap = compact ? 10.0 : 18.0;
        final nativeLanguage = OnboardingLanguageCatalog.byCode(
          OnboardingLanguageCatalog.nativeLanguages,
          nativeCode,
        );
        final learningLanguage = OnboardingLanguageCatalog.byCode(
          OnboardingLanguageCatalog.learningLanguages,
          learningCode,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingStepIntro(
              eyebrow: l10n.onboardingLanguageEyebrow,
              title: l10n.onboardingLanguageTitle,
              subtitle: l10n.onboardingLanguageSubtitle,
              icon: Icons.translate_rounded,
            ),
            SizedBox(height: compact ? 10 : 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _LanguagePanel(
                    role: 'native',
                    title: l10n.onboardingNativeLabel,
                    hint: l10n.onboardingNativeHint,
                    icon: Icons.record_voice_over_rounded,
                    languages: OnboardingLanguageCatalog.nativeLanguages,
                    selectedCode: nativeCode,
                    onSelected: onNativeSelected,
                    accent: palette.primary,
                    compact: compact,
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: _LanguagePanel(
                    role: 'learning',
                    title: l10n.onboardingLearningLabel,
                    hint: l10n.onboardingLearningHint,
                    icon: Icons.explore_rounded,
                    languages: OnboardingLanguageCatalog.learningLanguages,
                    selectedCode: learningCode,
                    onSelected: onLearningSelected,
                    accent: palette.accent,
                    compact: compact,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 8 : 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child:
                  _ready && nativeLanguage != null && learningLanguage != null
                  ? _PathSummary(
                      key: const ValueKey('path-ready'),
                      nativeLanguage: nativeLanguage,
                      learningLanguage: learningLanguage,
                      compact: compact,
                    )
                  : const SizedBox.shrink(key: ValueKey('path-hint')),
            ),
            if (!compact) ...[
              const SizedBox(height: 10),
              OnboardingHint(
                text: l10n.onboardingLanguageMoreSoon,
                icon: Icons.public_rounded,
                color: palette.textMuted,
              ),
            ],
            SizedBox(height: compact ? 8 : 18),
            OnboardingContinueBar(
              ready: _ready,
              hint: l10n.onboardingSelectBothHint,
              label: l10n.onboardingContinue,
              buttonKey: const ValueKey('onboarding-continue'),
              onPressed: _ready ? onContinue : null,
            ),
          ],
        );
      },
    );
  }
}

class _PathSummary extends StatelessWidget {
  const _PathSummary({
    super.key,
    required this.nativeLanguage,
    required this.learningLanguage,
    required this.compact,
  });

  final OnboardingLanguage nativeLanguage;
  final OnboardingLanguage learningLanguage;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final flagSize = compact ? 20.0 : 26.0;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 16,
        vertical: compact ? 8 : 13,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.primary.withValues(alpha: palette.isDark ? 0.22 : 0.13),
            palette.accent.withValues(alpha: palette.isDark ? 0.16 : 0.10),
          ],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: palette.primary.withValues(alpha: 0.36)),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: compact ? 6 : 9,
            runSpacing: 4,
            children: [
              FlagBadge(flag: nativeLanguage.flag, size: flagSize),
              Text(
                nativeLanguage.nativeName,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: compact ? 11.5 : 14,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
              Icon(
                onboardingForwardIcon(context),
                size: compact ? 14 : 17,
                color: palette.accent,
              ),
              FlagBadge(flag: learningLanguage.flag, size: flagSize),
              Text(
                learningLanguage.nativeName,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: compact ? 11.5 : 14,
                  fontWeight: FontWeight.w900,
                  color: palette.textPrimary,
                ),
              ),
              Icon(
                Icons.verified_rounded,
                size: compact ? 15 : 18,
                color: palette.success,
              ),
            ],
          ),
          SizedBox(height: compact ? 4 : 7),
          Text(
            l10n.onboardingLanguageReady,
            textAlign: TextAlign.center,
            maxLines: compact ? 2 : 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: compact ? 10.5 : 12.5,
              fontWeight: FontWeight.w700,
              height: 1.3,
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
    required this.compact,
  });

  final String role;
  final String title;
  final String hint;
  final IconData icon;
  final List<OnboardingLanguage> languages;
  final String? selectedCode;
  final ValueChanged<String> onSelected;
  final Color accent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return OnboardingPanel(
      padding: compact
          ? const EdgeInsets.fromLTRB(7, 8, 7, 9)
          : const EdgeInsets.fromLTRB(16, 16, 16, 18),
      radius: compact ? 20 : 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: compact ? 28 : 42,
                height: compact ? 28 : 42,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(compact ? 10 : 14),
                  border: Border.all(color: accent.withValues(alpha: 0.3)),
                ),
                child: Icon(icon, color: accent, size: compact ? 16 : 22),
              ),
              SizedBox(width: compact ? 6 : 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: compact ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: compact ? 13.5 : 19,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                        color: palette.textPrimary,
                      ),
                    ),
                    if (!compact)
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
          SizedBox(height: compact ? 8 : 14),
          if (compact)
            Column(
              children: [
                for (var i = 0; i < languages.length; i++)
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: i == languages.length - 1 ? 0 : 5,
                    ),
                    child: _LanguageCard(
                      key: ValueKey('onboarding-$role-${languages[i].code}'),
                      language: languages[i],
                      selected: selectedCode == languages[i].code,
                      accent: accent,
                      compact: true,
                      onTap: languages[i].isAvailable
                          ? () => onSelected(languages[i].code)
                          : null,
                    ),
                  ),
              ],
            )
          else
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
                          compact: false,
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
    required this.compact,
    required this.onTap,
  });

  final OnboardingLanguage language;
  final bool selected;
  final Color accent;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final available = language.isAvailable;
    final radius = BorderRadius.circular(compact ? 13 : 17);

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 4 : 7,
      ),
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
                  blurRadius: compact ? 8 : 14,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          FlagBadge(
            flag: language.flag,
            size: compact ? 25 : 32,
            dimmed: !available,
            borderColor: selected
                ? Colors.white.withValues(alpha: 0.8)
                : Colors.white.withValues(alpha: 0.28),
          ),
          SizedBox(width: compact ? 5 : 8),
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
                    fontSize: compact ? 11.5 : 13.5,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    color: available ? palette.textPrimary : palette.textMuted,
                  ),
                ),
                if (!compact)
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
                SizedBox(height: compact ? 2 : 4),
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
            SizedBox(width: compact ? 2 : 4),
            Container(
              width: compact ? 17 : 22,
              height: compact ? 17 : 22,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              child: Icon(
                Icons.check_rounded,
                size: compact ? 12 : 15,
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
