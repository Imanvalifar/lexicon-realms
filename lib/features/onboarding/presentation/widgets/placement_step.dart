import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class PlacementStep extends StatelessWidget {
  const PlacementStep({
    super.key,
    required this.currentLevel,
    required this.placementDone,
    required this.onStartExam,
    required this.onSkip,
    required this.onContinue,
  });
  final String currentLevel;
  final bool placementDone;
  final VoidCallback onStartExam, onSkip, onContinue;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return JourneyChapter(
      location: 'astral_observatory',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepTitle(
            placementDone
                ? l.onboardingPlacementDoneTitle
                : l.onboardingPlacementTitle,
            placementDone
                ? l.onboardingPlacementDoneSubtitle(currentLevel)
                : l.onboardingPlacementSubtitle,
          ),
          if (placementDone)
            JourneyAction(
              key: const ValueKey('onboarding-continue'),
              label: l.onboardingContinue,
              onPressed: onContinue,
            )
          else ...[
            JourneyAction(
              key: const ValueKey('onboarding-placement-start'),
              label: l.onboardingPlacementStart,
              onPressed: onStartExam,
            ),
            JourneyLink(
              key: const ValueKey('onboarding-placement-skip'),
              label: l.onboardingPlacementSkip,
              onPressed: onSkip,
            ),
          ],
          const SizedBox(height: 12),
          Text(
            l.onboardingPlacementSkipNote,
            textAlign: TextAlign.center,
            style: context.type.bodyMedium,
          ),
        ],
      ),
    );
  }
}
