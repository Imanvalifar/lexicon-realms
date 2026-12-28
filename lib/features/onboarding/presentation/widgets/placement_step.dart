import 'dart:math' as math;

import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/placement/domain/services/placement_exam_builder.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

/// Step 4 — optional placement exam. Taking it reveals the player's CEFR
/// level; skipping starts at A1. Both paths advance to the account step.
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
  final VoidCallback onStartExam;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (placementDone) ...[
              OnboardingHint(
                text: l10n.onboardingPlacementSkipNote,
                icon: Icons.replay_rounded,
                color: palette.textSecondary,
                center: false,
                fontSize: compact ? 10.5 : 12.5,
              ),
            ] else ...[
              for (final bullet in [
                l10n.onboardingPlacementBullet1,
                l10n.onboardingPlacementBullet2,
                l10n.onboardingPlacementBullet3,
              ])
                Padding(
                  padding: EdgeInsets.only(bottom: compact ? 6 : 10),
                  child: Row(
                    children: [
                      Container(
                        width: compact ? 18 : 24,
                        height: compact ? 18 : 24,
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: compact ? 12 : 15,
                          color: palette.primary,
                        ),
                      ),
                      SizedBox(width: compact ? 6 : 10),
                      Expanded(
                        child: Text(
                          bullet,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: compact ? 11.5 : 14,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        );

        final actions = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!placementDone) ...[
              JuicyButton(
                key: const ValueKey('onboarding-placement-start'),
                label: l10n.onboardingPlacementStart,
                icon: Icons.quiz_rounded,
                width: double.infinity,
                height: compact ? 48 : 56,
                fontSize: compact ? 13.5 : 19,
                color: palette.primary,
                shadowColor: palette.primaryDark,
                onPressed: onStartExam,
              ),
              SizedBox(height: compact ? 8 : 12),
              _SkipButton(onTap: onSkip, compact: compact),
              SizedBox(height: compact ? 7 : 12),
              OnboardingHint(
                text: l10n.onboardingPlacementSkipNote,
                icon: Icons.info_outline_rounded,
                color: palette.textMuted,
                fontSize: compact ? 10.5 : 12.5,
              ),
            ] else
              OnboardingContinueBar(
                ready: true,
                hint: '',
                label: l10n.onboardingContinue,
                buttonKey: const ValueKey('onboarding-continue'),
                onPressed: onContinue,
              ),
          ],
        );

        final levelBadge = Row(
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            OnboardingTag(
              label: l10n.onboardingPlacementCurrent,
              color: palette.accent,
              icon: Icons.stairs_rounded,
              dense: compact,
            ),
            SizedBox(width: compact ? 5 : 8),
            Text(
              currentLevel,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: compact ? 23 : 34,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
          ],
        );

        final dial = _LevelDial(
          size: compact ? 136 : 280,
          highlightLevel: placementDone ? currentLevel : null,
        );

        final panelContent = compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      dial,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (placementDone) ...[
                              levelBadge,
                              const SizedBox(height: 6),
                            ],
                            copy,
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  actions,
                ],
              )
            : Row(
                children: [
                  dial,
                  const SizedBox(width: 26),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (placementDone) ...[
                          levelBadge,
                          const SizedBox(height: 12),
                        ],
                        copy,
                        const SizedBox(height: 8),
                        actions,
                      ],
                    ),
                  ),
                ],
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OnboardingStepIntro(
              eyebrow: l10n.onboardingPlacementEyebrow,
              title: placementDone
                  ? l10n.onboardingPlacementDoneTitle
                  : l10n.onboardingPlacementTitle,
              subtitle: placementDone
                  ? l10n.onboardingPlacementDoneSubtitle(currentLevel)
                  : l10n.onboardingPlacementSubtitle,
              icon: Icons.school_rounded,
            ),
            SizedBox(height: compact ? 8 : 22),
            OnboardingPanel(
              padding: compact
                  ? const EdgeInsets.fromLTRB(10, 10, 10, 10)
                  : const EdgeInsets.fromLTRB(20, 20, 20, 22),
              radius: compact ? 20 : 26,
              borderColor: palette.primary.withValues(alpha: 0.32),
              gradient: LinearGradient(
                colors: [
                  palette.primary.withValues(
                    alpha: palette.isDark ? 0.24 : 0.13,
                  ),
                  palette.cardSurface.withValues(
                    alpha: palette.isDark ? 0.82 : 0.94,
                  ),
                  palette.accent.withValues(
                    alpha: palette.isDark ? 0.14 : 0.08,
                  ),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: panelContent,
            ),
          ],
        );
      },
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onTap, this.compact = false});

  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        key: const ValueKey('onboarding-placement-skip'),
        onPressed: onTap,
        icon: Icon(
          Icons.fast_forward_rounded,
          size: compact ? 16 : 19,
          color: palette.textPrimary,
        ),
        label: Text(
          context.l10n.onboardingPlacementSkip,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 14.5,
            fontWeight: FontWeight.w900,
            color: palette.textPrimary,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 14,
            vertical: compact ? 10 : 15,
          ),
          side: BorderSide(color: palette.borderBright, width: 1.4),
          backgroundColor: palette.bgElevated.withValues(
            alpha: palette.isDark ? 0.5 : 0.7,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(compact ? 14 : 18),
          ),
        ),
      ),
    );
  }
}

class _LevelDial extends StatelessWidget {
  const _LevelDial({required this.size, this.highlightLevel});

  final double size;
  final String? highlightLevel;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    const levels = PlacementExamBuilder.orderedLevels;
    final center = size / 2;
    final orbit = size * 0.39;
    final highlightIndex = highlightLevel == null
        ? -1
        : levels.indexOf(highlightLevel!);

    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, progress, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _DialPainter(
                  palette: palette,
                  progress: progress,
                  highlightIndex: highlightIndex,
                ),
              ),
              Container(
                width: size * 0.44,
                height: size * 0.44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [palette.primary, palette.accent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.4),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.translate_rounded,
                      color: Colors.white,
                      size: size < 200 ? 15 : 26,
                    ),
                    SizedBox(height: size < 200 ? 1 : 3),
                    Text(
                      'A1 → C1',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: size < 200 ? 8.5 : size * 0.075,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              for (var i = 0; i < levels.length; i++)
                Align(
                  alignment: Alignment(
                    math.cos(-math.pi / 2 + i * 2 * math.pi / levels.length) *
                        (orbit / center),
                    math.sin(-math.pi / 2 + i * 2 * math.pi / levels.length) *
                        (orbit / center),
                  ),
                  child: _LevelChip(
                    label: levels[i],
                    highlighted: highlightIndex == i,
                    palette: palette,
                    compact: size < 260,
                    tiny: size < 200,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({
    required this.label,
    required this.highlighted,
    required this.palette,
    required this.compact,
    this.tiny = false,
  });

  final String label;
  final bool highlighted;
  final WorldPalette palette;
  final bool compact;
  final bool tiny;

  @override
  Widget build(BuildContext context) {
    final w = tiny ? 28.0 : (compact ? 38.0 : 44.0);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      width: w,
      height: tiny ? 20 : (compact ? 27 : 31),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted
            ? palette.gold
            : palette.bgSurface.withValues(alpha: palette.isDark ? 0.92 : 0.96),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: highlighted ? palette.gold : palette.borderBright,
          width: highlighted ? 2 : 1.2,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: palette.gold.withValues(alpha: 0.45),
                  blurRadius: 14,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Fredoka',
          fontSize: tiny ? 8.5 : (compact ? 11 : 12.5),
          fontWeight: FontWeight.w700,
          color: highlighted ? const Color(0xFF451A03) : palette.textPrimary,
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.palette,
    required this.progress,
    required this.highlightIndex,
  });

  final WorldPalette palette;
  final double progress;
  final int highlightIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.39;

    // Dashed orbit.
    final dashPaint = Paint()
      ..color = palette.borderBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    const dashes = 54;
    for (var i = 0; i < dashes; i++) {
      final start = i * 2 * math.pi / dashes;
      const sweep = (2 * math.pi / dashes) * 0.45;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        dashPaint,
      );
    }

    // Inner progress ring.
    final rect = Rect.fromCircle(center: center, radius: radius * 0.72);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = palette.primary.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      Paint()
        ..shader = SweepGradient(
          colors: [
            palette.primary,
            palette.accent,
            palette.gold,
            palette.primary,
          ],
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7,
    );

    // Decorative tick marks around the ring.
    for (var i = 0; i < 24; i++) {
      final angle = i * math.pi * 2 / 24;
      final inner = radius * 0.86;
      final outer = radius * 0.92;
      final p1 = center + Offset(math.cos(angle), math.sin(angle)) * inner;
      final p2 = center + Offset(math.cos(angle), math.sin(angle)) * outer;
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = palette.textMuted.withValues(alpha: 0.35)
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DialPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.palette != palette ||
      oldDelegate.highlightIndex != highlightIndex;
}
