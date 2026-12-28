import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/entities/onboarding_stage.dart';

class OnboardingStepViewport extends StatelessWidget {
  const OnboardingStepViewport({
    super.key,
    required this.stage,
    required this.child,
  });

  final OnboardingStage stage;
  final Widget child;

  static const _maxContentWidth = 1120.0;
  static const _scrollBelowHeight = 520.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        final padding = EdgeInsets.fromLTRB(
          compact ? 12 : 32,
          compact ? 10 : 24,
          compact ? 12 : 32,
          compact ? 14 : 36,
        );
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 420),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: _stackSteps,
          transitionBuilder: (child, animation) =>
              _transition(context, child, animation),
          child: KeyedSubtree(
            key: ValueKey<OnboardingStage>(stage),
            child: Padding(
              padding: padding,
              child: _fitStep(constraints, padding),
            ),
          ),
        );
      },
    );
  }

  Widget _fitStep(BoxConstraints constraints, EdgeInsets padding) {
    if (constraints.maxHeight - padding.vertical < _scrollBelowHeight) {
      return SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxContentWidth),
            child: child,
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: math.min(
            constraints.maxWidth - padding.horizontal,
            _maxContentWidth,
          ),
          child: child,
        ),
      ),
    );
  }

  static Widget _stackSteps(Widget? current, List<Widget> previous) =>
      Stack(alignment: Alignment.topCenter, children: [...previous, ?current]);

  Widget _transition(
    BuildContext context,
    Widget child,
    Animation<double> animation,
  ) {
    final incoming = child.key == ValueKey<OnboardingStage>(stage);
    final forwardX = Directionality.of(context) == TextDirection.rtl
        ? -0.055
        : 0.055;
    final begin = Offset(
      incoming ? forwardX : -forwardX,
      incoming ? 0.015 : -0.015,
    );
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: begin, end: Offset.zero).animate(curved),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.985, end: 1).animate(curved),
          child: child,
        ),
      ),
    );
  }
}
