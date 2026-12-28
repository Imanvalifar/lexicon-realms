import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Brand mark, step counter and animated five-step rail shown above every
/// onboarding step.
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({super.key, required this.currentStep, this.onBack});

  final int currentStep;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final labels = [
      l10n.onboardingStepLanguage,
      l10n.onboardingStepWorld,
      l10n.onboardingStepHero,
      l10n.onboardingStepLevel,
      l10n.onboardingStepAccount,
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 28,
            compact ? 10 : 16,
            compact ? 16 : 28,
            4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (onBack != null) ...[
                    _CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: l10n.onboardingBack,
                      onTap: onBack!,
                    ),
                    const SizedBox(width: 10),
                  ],
                  const _RealmMark(),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.appTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: compact ? 19 : 22,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                            height: 1.05,
                          ),
                        ),
                        if (!compact)
                          Text(
                            l10n.appTagline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: palette.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: palette.cardSurface.withValues(
                        alpha: palette.isDark ? 0.7 : 0.9,
                      ),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: palette.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: palette.gold,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.onboardingStepOf(currentStep + 1, labels.length),
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 12 : 18),
              _StepRail(
                currentStep: currentStep,
                labels: labels,
                compact: compact,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RealmMark extends StatelessWidget {
  const _RealmMark();

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [palette.primary, palette.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.32),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.primary.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          PositionedDirectional(
            top: -5,
            end: -5,
            child: Container(
              width: 19,
              height: 19,
              decoration: BoxDecoration(
                color: palette.gold,
                shape: BoxShape.circle,
                border: Border.all(
                  color: palette.bgDeep.withValues(alpha: 0.85),
                  width: 1.6,
                ),
              ),
              child: const Icon(
                Icons.star_rounded,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: palette.cardSurface.withValues(
          alpha: palette.isDark ? 0.72 : 0.92,
        ),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: palette.borderSubtle),
            ),
            child: Icon(icon, size: 20, color: palette.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _StepRail extends StatelessWidget {
  const _StepRail({
    required this.currentStep,
    required this.labels,
    required this.compact,
  });

  final int currentStep;
  final List<String> labels;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      if (i > 0) {
        final reached = i <= currentStep;
        children.add(
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: compact ? 13 : 16),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: reached
                      ? palette.primary.withValues(alpha: 0.85)
                      : palette.borderSubtle,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ),
        );
      }
      final done = i < currentStep;
      final active = i == currentStep;
      final size = active ? (compact ? 29.0 : 34.0) : (compact ? 25.0 : 28.0);
      children.add(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: active || done
                    ? LinearGradient(
                        colors: [palette.primary, palette.accent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: active || done
                    ? null
                    : palette.cardSurface.withValues(
                        alpha: palette.isDark ? 0.72 : 0.9,
                      ),
                border: Border.all(
                  color: active
                      ? Colors.white.withValues(alpha: 0.75)
                      : palette.borderSubtle,
                  width: active ? 2 : 1.2,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: palette.primary.withValues(alpha: 0.5),
                          blurRadius: 14,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              alignment: Alignment.center,
              child: done
                  ? Icon(
                      Icons.check_rounded,
                      size: compact ? 15 : 17,
                      color: Colors.white,
                    )
                  : Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: compact ? 12 : 13.5,
                        fontWeight: FontWeight.w700,
                        color: active ? Colors.white : palette.textMuted,
                      ),
                    ),
            ),
            if (!compact) ...[
              const SizedBox(height: 5),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 260),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 11.5,
                  fontWeight: active ? FontWeight.w900 : FontWeight.w700,
                  color: active
                      ? palette.textPrimary
                      : done
                      ? palette.textSecondary
                      : palette.textMuted,
                ),
                child: Text(labels[i], maxLines: 1),
              ),
            ],
          ],
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
