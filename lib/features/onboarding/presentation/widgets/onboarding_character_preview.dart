import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'onboarding_ui.dart';

class OnboardingCharacterPreview extends StatelessWidget {
  const OnboardingCharacterPreview({
    super.key,
    required this.spec,
    required this.playerName,
    required this.reactionTick,
    required this.compact,
  });

  final CompanionSpec spec;
  final String? playerName;
  final int reactionTick;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    return OnboardingPanel(
      padding: compact
          ? const EdgeInsets.fromLTRB(8, 8, 8, 9)
          : const EdgeInsets.fromLTRB(16, 14, 16, 14),
      radius: compact ? 18 : 26,
      borderColor: spec.primaryColor.withValues(alpha: 0.5),
      gradient: LinearGradient(
        colors: [
          spec.primaryColor.withValues(alpha: palette.isDark ? 0.30 : 0.20),
          palette.cardSurface.withValues(alpha: palette.isDark ? 0.86 : 0.94),
          palette.cardSurface.withValues(alpha: palette.isDark ? 0.78 : 0.9),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (compact)
                Expanded(
                  child: Text(
                    l10n.onboardingSelectedCharacter,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      color: spec.primaryColor,
                    ),
                  ),
                )
              else
                OnboardingTag(
                  label: l10n.onboardingSelectedCharacter,
                  color: spec.primaryColor,
                  icon: Icons.favorite_rounded,
                ),
              if (!compact) const Spacer(),
              OnboardingTag(
                label: l10n.onboardingFree,
                color: palette.success,
                filled: true,
                icon: Icons.check_rounded,
                dense: compact,
              ),
            ],
          ),
          SizedBox(height: compact ? 2 : 6),
          Center(
            child: Container(
              width: compact ? 104 : 192,
              height: compact ? 104 : 192,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    spec.primaryColor.withValues(alpha: 0.30),
                    spec.secondaryColor.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 360),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: CompanionFigure(
                  key: ValueKey(spec.id),
                  companionId: spec.id,
                  level: HeroVisualCatalog.starterLevel,
                  size: compact ? 94 : 176,
                  animate: true,
                  interactive: true,
                  reactionTrigger: reactionTick,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            child: Text(
              playerName ?? spec.name,
              key: ValueKey(playerName ?? spec.name),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: compact ? 16.5 : 23,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${spec.name} · ${spec.title}',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: spec.primaryColor,
            ),
          ),
          SizedBox(height: compact ? 5 : 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: Text(
              spec.lore,
              key: ValueKey(spec.id),
              textAlign: TextAlign.center,
              maxLines: compact ? 4 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: compact ? 9.5 : 12.5,
                fontWeight: FontWeight.w600,
                height: compact ? 1.3 : 1.45,
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
