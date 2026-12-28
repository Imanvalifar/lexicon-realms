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

    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (placementDone) ...[
          OnboardingHint(
            text: l10n.onboardingPlacementSkipNote,
            icon: Icons.replay_rounded,
            color: palette.textSecondary,
            center: false,
          ),
        ] else ...[
          for (final bullet in [
            l10n.onboardingPlacementBullet1,
            l10n.onboardingPlacementBullet2,
            l10n.onboardingPlacementBullet3,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: palette.primary.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: palette.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      bullet,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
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
        const SizedBox(height: 22),
        OnboardingPanel(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
          borderColor: palette.primary.withValues(alpha: 0.32),
          gradient: LinearGradient(
            colors: [
              palette.primary.withValues(alpha: palette.isDark ? 0.24 : 0.13),
              palette.cardSurface.withValues(
                alpha: palette.isDark ? 0.82 : 0.94,
              ),
              palette.accent.withValues(alpha: palette.isDark ? 0.14 : 0.08),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 760;
              final dial = _LevelDial(
                size: wide ? 280 : 244,
                highlightLevel: placementDone ? currentLevel : null,
              );
              if (wide) {
                return Row(
                  children: [
                    dial,
                    const SizedBox(width: 26),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (placementDone) ...[
                            Row(
                              children: [
                                OnboardingTag(
                                  label: l10n.onboardingPlacementCurrent,
                                  color: palette.accent,
                                  icon: Icons.stairs_rounded,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  currentLevel,
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 34,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          copy,
                          const SizedBox(height: 8),
                          if (!placementDone) ...[
                            JuicyButton(
                              key: const ValueKey('onboarding-placement-start'),
                              label: l10n.onboardingPlacementStart,
                              icon: Icons.quiz_rounded,
                              width: double.infinity,
                              height: 56,
                              color: palette.primary,
                              shadowColor: palette.primaryDark,
                              onPressed: onStartExam,
                            ),
                            const SizedBox(height: 12),
                            _SkipButton(onTap: onSkip),
                            const SizedBox(height: 12),
                            OnboardingHint(
                              text: l10n.onboardingPlacementSkipNote,
                              icon: Icons.info_outline_rounded,
                              color: palette.textMuted,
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
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: dial),
                  const SizedBox(height: 16),
                  if (placementDone) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OnboardingTag(
                          label: l10n.onboardingPlacementCurrent,
                          color: palette.accent,
                          icon: Icons.stairs_rounded,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          currentLevel,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  copy,
                  const SizedBox(height: 8),
                  if (!placementDone) ...[
                    JuicyButton(
                      key: const ValueKey('onboarding-placement-start'),
                      label: l10n.onboardingPlacementStart,
                      icon: Icons.quiz_rounded,
                      width: double.infinity,
                      height: 56,
                      color: palette.primary,
                      shadowColor: palette.primaryDark,
                      onPressed: onStartExam,
                    ),
                    const SizedBox(height: 12),
                    _SkipButton(onTap: onSkip),
                    const SizedBox(height: 12),
                    OnboardingHint(
                      text: l10n.onboardingPlacementSkipNote,
                      icon: Icons.info_outline_rounded,
                      color: palette.textMuted,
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
            },
          ),
        ),
      ],
    );
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onTap});

  final VoidCallback onTap;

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
          size: 19,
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          side: BorderSide(color: palette.borderBright, width: 1.4),
          backgroundColor: palette.bgElevated.withValues(
            alpha: palette.isDark ? 0.5 : 0.7,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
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
                    const Icon(
                      Icons.translate_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'A1 → C1',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: size * 0.075,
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
  });

  final String label;
  final bool highlighted;
  final WorldPalette palette;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final w = compact ? 38.0 : 44.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      width: w,
      height: compact ? 27 : 31,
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
          fontSize: compact ? 11 : 12.5,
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
