import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/features/onboarding/domain/entities/onboarding_stage.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_backdrop.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_step_viewport.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/placement_step.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:material_ui/material_ui.dart';

import 'placement_exam_page.dart';

/// Settings retakes share the first-launch introduction and A1 fallback.
class PlacementIntroPage extends StatelessWidget {
  const PlacementIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsCubit>();
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: OnboardingBackdrop()),
          SafeArea(
            child: OnboardingStepViewport(
              stage: OnboardingStage.placement,
              child: PlacementStep(
                currentLevel: settings.state.userCefrLevel,
                placementDone: false,
                onStartExam: () {
                  if (ModalRoute.isCurrentOf(context) != true) return;
                  Navigator.of(context).push(
                    MaterialPageRoute<bool>(
                      builder: (_) => const PlacementExamPage(),
                    ),
                  );
                },
                onSkip: () => settings.completePlacement('A1'),
                onContinue: () =>
                    settings.completePlacement(settings.state.userCefrLevel),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
