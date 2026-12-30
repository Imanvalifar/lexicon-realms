import 'package:material_ui/material_ui.dart';

import '../../domain/entities/onboarding_stage.dart';
import 'onboarding_ui.dart';

class OnboardingStepViewport extends StatelessWidget {
  const OnboardingStepViewport({
    super.key,
    required this.stage,
    required this.child,
  });
  final OnboardingStage stage;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Replace the outgoing step immediately so stale controls cannot be tapped.
    return TweenAnimationBuilder<double>(
      key: ValueKey(stage),
      tween: Tween(begin: 0, end: 1),
      duration: context.reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      builder: (_, value, content) => Opacity(opacity: value, child: content),
      child: LayoutBuilder(
        builder: (context, b) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: b.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: journeyWidth),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
