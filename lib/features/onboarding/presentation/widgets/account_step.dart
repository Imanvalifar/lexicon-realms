import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class AccountStep extends StatelessWidget {
  const AccountStep({
    super.key,
    required this.onCreateAccount,
    required this.onSignIn,
    required this.onSkip,
  });
  final VoidCallback onCreateAccount, onSignIn, onSkip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return JourneyChapter(
      location: 'wayfarers_archipelago',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StepTitle(l.onboardingAccountTitle, l.onboardingAccountSubtitle),
          JourneyAction(
            key: const ValueKey('onboarding-account-skip'),
            label: l.onboardingAccountSkip,
            onPressed: onSkip,
          ),
          const SizedBox(height: 12),
          Text(
            l.onboardingAccountGuestNote,
            textAlign: TextAlign.center,
            style: context.type.bodyMedium,
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            key: const ValueKey('onboarding-account-create'),
            onPressed: onCreateAccount,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(48, 52),
              foregroundColor: context.emphasis,
            ),
            child: Text(
              l.onboardingAccountCreate,
              textAlign: TextAlign.center,
              style: context.type.titleMedium,
            ),
          ),
          JourneyLink(
            key: const ValueKey('onboarding-account-signin'),
            label: l.onboardingAccountSignIn,
            onPressed: onSignIn,
          ),
        ],
      ),
    );
  }
}
