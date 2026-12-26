import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SmartReviewCard extends StatelessWidget {
  const SmartReviewCard({
    super.key,
    required this.dueCount,
    required this.mastered,
    required this.totalTracked,
  });

  final int dueCount;
  final int mastered;
  final int totalTracked;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return GlassCard(
      borderColor: palette.primary.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.psychology_rounded, color: palette.primary, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.smartReviewDojo,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: dueCount > 0
                      ? palette.danger.withValues(alpha: 0.18)
                      : palette.success.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  dueCount > 0
                      ? context.l10n.dueCount(dueCount)
                      : context.l10n.allCaughtUp,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    color: dueCount > 0 ? palette.danger : palette.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dueCount > 0
                ? context.l10n.reviewPromptDue(dueCount)
                : context.l10n.reviewPromptNone,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: palette.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                context.l10n.masteredCount(mastered),
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  color: palette.gold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                context.l10n.trackedCount(totalTracked),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  color: palette.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          JuicyButton(
            label: dueCount > 0
                ? context.l10n.startSmartReview
                : context.l10n.openReviewDojo,
            icon: Icons.psychology_rounded,
            width: double.infinity,
            color: palette.primary,
            shadowColor: palette.primaryDark,
            onPressed: () => showSrsModePicker(context),
          ),
        ],
      ),
    );
  }
}
