import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

/// Step 2 — pick the Adult Knight's Citadel or the Children Animal Kingdom.
/// Both cards keep their own art direction regardless of the active theme.
class WorldStep extends StatelessWidget {
  const WorldStep({
    super.key,
    required this.selectedWorld,
    required this.onSelected,
    required this.onContinue,
  });

  final WorldMode? selectedWorld;
  final ValueChanged<WorldMode> onSelected;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingStepIntro(
          eyebrow: l10n.onboardingWorldEyebrow,
          title: l10n.onboardingWorldTitle,
          subtitle: l10n.onboardingWorldSubtitle,
          icon: Icons.castle_rounded,
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 700;
            final adult = _WorldCard(
              compact: compact,
              key: const ValueKey('onboarding-world-adult'),
              mode: WorldMode.adult,
              title: l10n.onboardingWorldAdultTitle,
              tag: l10n.onboardingWorldAdultTag,
              description: l10n.onboardingWorldAdultDescription,
              features: [
                l10n.onboardingWorldAdultFeature1,
                l10n.onboardingWorldAdultFeature2,
                l10n.onboardingWorldAdultFeature3,
              ],
              companionId: CompanionCatalog.defaultAdultId,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF231F5C),
                  Color(0xFF10162F),
                  Color(0xFF132A4A),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              accent: const Color(0xFFFBBF24),
              secondaryAccent: const Color(0xFF38BDF8),
              textColor: Colors.white,
              mutedColor: const Color(0xFFCBD5E1),
              selected: selectedWorld == WorldMode.adult,
              onTap: () => onSelected(WorldMode.adult),
            );
            final child = _WorldCard(
              key: const ValueKey('onboarding-world-children'),
              compact: compact,
              mode: WorldMode.children,
              title: l10n.onboardingWorldChildTitle,
              tag: l10n.onboardingWorldChildTag,
              description: l10n.onboardingWorldChildDescription,
              features: [
                l10n.onboardingWorldChildFeature1,
                l10n.onboardingWorldChildFeature2,
                l10n.onboardingWorldChildFeature3,
              ],
              companionId: CompanionCatalog.defaultChildId,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFDDF4FF),
                  Color(0xFFDCFCE7),
                  Color(0xFFFEF9C3),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              accent: const Color(0xFF059669),
              secondaryAccent: const Color(0xFF0EA5E9),
              textColor: const Color(0xFF0F172A),
              mutedColor: const Color(0xFF334155),
              selected: selectedWorld == WorldMode.children,
              onTap: () => onSelected(WorldMode.children),
            );
            // Both worlds always sit side by side. Compact cards keep the
            // full description while trimming secondary decoration.
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: adult),
                  SizedBox(width: compact ? 10 : 18),
                  Expanded(child: child),
                ],
              ),
            );
          },
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 700;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!compact) ...[
                  const SizedBox(height: 10),
                  OnboardingHint(
                    text: l10n.onboardingWorldSwitchLater,
                    icon: Icons.swap_horiz_rounded,
                    color: palette.textMuted,
                  ),
                ],
                SizedBox(height: compact ? 8 : 14),
                OnboardingContinueBar(
                  ready: selectedWorld != null,
                  hint: l10n.onboardingSelectWorldHint,
                  label: l10n.onboardingContinue,
                  buttonKey: const ValueKey('onboarding-continue'),
                  onPressed: selectedWorld != null ? onContinue : null,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({
    super.key,
    required this.compact,
    required this.mode,
    required this.title,
    required this.tag,
    required this.description,
    required this.features,
    required this.companionId,
    required this.gradient,
    required this.accent,
    required this.secondaryAccent,
    required this.textColor,
    required this.mutedColor,
    required this.selected,
    required this.onTap,
  });

  final bool compact;
  final WorldMode mode;
  final String title;
  final String tag;
  final String description;
  final List<String> features;
  final String companionId;
  final LinearGradient gradient;
  final Color accent;
  final Color secondaryAccent;
  final Color textColor;
  final Color mutedColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final radius = BorderRadius.circular(compact ? 20 : 28);

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        scale: selected ? 1.0 : 0.985,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: radius,
            border: Border.all(
              color: selected
                  ? accent
                  : accent.withValues(alpha: mode.isChildren ? 0.5 : 0.4),
              width: selected ? (compact ? 2.2 : 3) : (compact ? 1.2 : 1.5),
            ),
            boxShadow: [
              BoxShadow(
                color: selected
                    ? accent.withValues(alpha: 0.38)
                    : const Color(0xFF020617).withValues(alpha: 0.26),
                blurRadius: compact
                    ? (selected ? 14 : 9)
                    : (selected ? 28 : 18),
                offset: Offset(0, compact ? 6 : 12),
                spreadRadius: selected ? (compact ? 0 : 1) : -2,
              ),
              if (!kIsWeb && selected)
                BoxShadow(
                  color: secondaryAccent.withValues(alpha: 0.18),
                  blurRadius: 18,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  // Soft decorative glow behind the character.
                  PositionedDirectional(
                    top: compact ? -36 : -70,
                    end: compact ? -28 : -50,
                    child: Container(
                      width: compact ? 120 : 210,
                      height: compact ? 120 : 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            secondaryAccent.withValues(alpha: 0.28),
                            secondaryAccent.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: compact
                        ? const EdgeInsets.fromLTRB(9, 9, 9, 10)
                        : const EdgeInsets.fromLTRB(22, 16, 22, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 6 : 11,
                                  vertical: compact ? 3 : 6,
                                ),
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(99),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.42),
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: compact ? 8.8 : 11.5,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: compact ? 4 : 8),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 240),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: animation,
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  ),
                              child: selected
                                  ? (compact
                                        ? Container(
                                            key: const ValueKey('selected'),
                                            width: 22,
                                            height: 22,
                                            decoration: BoxDecoration(
                                              color: accent,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: mode.isChildren
                                                  ? Colors.white
                                                  : const Color(0xFF1E1B4B),
                                            ),
                                          )
                                        : OnboardingTag(
                                            key: const ValueKey('selected'),
                                            label: l10n.onboardingWorldSelected,
                                            color: accent,
                                            filled: true,
                                            icon: Icons.check_rounded,
                                            textColor: mode.isChildren
                                                ? Colors.white
                                                : const Color(0xFF1E1B4B),
                                          ))
                                  : Container(
                                      key: const ValueKey('unselected'),
                                      width: compact ? 20 : 24,
                                      height: compact ? 20 : 24,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: accent.withValues(alpha: 0.65),
                                          width: 2,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Center(
                          child: CompanionFigure(
                            companionId: companionId,
                            level: HeroVisualCatalog.starterLevel,
                            size: compact ? 82 : 140,
                            animate: true,
                            interactive: false,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: compact ? 16.5 : 26,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            color: textColor,
                          ),
                        ),
                        SizedBox(height: compact ? 4 : 7),
                        Text(
                          description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: compact ? 10.2 : 12.8,
                            fontWeight: FontWeight.w600,
                            height: compact ? 1.38 : 1.42,
                            color: mutedColor,
                          ),
                        ),
                        if (!compact) ...[
                          const SizedBox(height: 11),
                          for (final feature in features)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.18),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: accent,
                                    ),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      feature,
                                      style: TextStyle(
                                        fontFamily: 'Nunito',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: textColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                        const Spacer(),
                        SizedBox(height: compact ? 8 : 5),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 260),
                          padding: EdgeInsets.symmetric(
                            vertical: compact ? 7 : 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? accent
                                : accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              compact ? 12 : 16,
                            ),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.touch_app_rounded,
                                size: compact ? 13 : 18,
                                color: selected
                                    ? (mode.isChildren
                                          ? Colors.white
                                          : const Color(0xFF1E1B4B))
                                    : accent,
                              ),
                              SizedBox(width: compact ? 4 : 7),
                              Flexible(
                                child: Text(
                                  selected
                                      ? l10n.onboardingWorldSelected
                                      : l10n.onboardingWorldChoose,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: compact ? 10.5 : 14,
                                    fontWeight: FontWeight.w900,
                                    color: selected
                                        ? (mode.isChildren
                                              ? Colors.white
                                              : const Color(0xFF1E1B4B))
                                        : accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
