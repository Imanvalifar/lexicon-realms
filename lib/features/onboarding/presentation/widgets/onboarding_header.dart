import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({
    super.key,
    required this.currentStep,
    required this.onLocale,
    this.onBack,
  });
  final int currentStep;
  final VoidCallback? onBack;
  final VoidCallback onLocale;

  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    final l = context.l10n;
    final labels = [
      l.onboardingStepLanguage,
      l.onboardingStepWorld,
      l.onboardingStepHero,
      l.onboardingStepLevel,
      l.onboardingStepAccount,
    ];
    final count = l.onboardingStepOf(currentStep + 1, labels.length);
    final localeLabel = l.isPersian ? l.languageEnglish : l.languagePersian;
    final compact =
        MediaQuery.sizeOf(context).width < 720 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    final tiny =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: journeyWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (onBack != null)
                  IconButton(
                    key: const ValueKey('onboarding-back'),
                    tooltip: l.onboardingBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: onBack,
                  )
                else
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: Icon(
                      Icons.auto_stories_rounded,
                      color: context.emphasis,
                    ),
                  ),
                Expanded(
                  child: Text(
                    tiny && onBack != null ? labels[currentStep] : l.appTitle,
                    style: context.type.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!tiny) Text(count, style: context.type.bodyMedium),
                const SizedBox(width: 8),
                TextButton(
                  key: const ValueKey('onboarding-locale'),
                  onPressed: onLocale,
                  style: TextButton.styleFrom(
                    foregroundColor: context.emphasis,
                    minimumSize: const Size(48, 48),
                  ),
                  child: Text(
                    localeLabel,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            Semantics(
              label: '$count · ${labels[currentStep]}',
              excludeSemantics: true,
              child: Row(
                children: [
                  for (var i = 0; i < labels.length; i++) ...[
                    if (i != 0) const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        children: [
                          if (!compact)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                labels[i],
                                style: context.type.titleMedium?.copyWith(
                                  color: i == currentStep
                                      ? context.emphasis
                                      : p.textSecondary,
                                ),
                              ),
                            ),
                          Container(
                            height: 5,
                            decoration: BoxDecoration(
                              color: i < currentStep
                                  ? p.success
                                  : i == currentStep
                                  ? context.emphasis
                                  : p.borderBright,
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
