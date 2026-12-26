import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:material_ui/material_ui.dart';

class LexiconProgressHeader extends StatelessWidget {
  const LexiconProgressHeader({
    super.key,
    required this.totalWords,
    required this.masteredCount,
    required this.learningCount,
    required this.dueCount,
    required this.onReviewDue,
  });

  final int totalWords;
  final int masteredCount;
  final int learningCount;
  final int dueCount;
  final VoidCallback onReviewDue;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final leftCount = (totalWords - masteredCount - learningCount).clamp(0, totalWords);
    final masteredRatio = totalWords == 0 ? 0.0 : masteredCount / totalWords;
    final learningRatio = totalWords == 0 ? 0.0 : learningCount / totalWords;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderColor: palette.primary.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Vocabulary Mastery',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const Spacer(),
              if (dueCount > 0)
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: onReviewDue,
                  icon: const Icon(Icons.bolt_rounded, size: 16),
                  label: Text('Review $dueCount'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          // Segmented progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  if (masteredRatio > 0)
                    Expanded(
                      flex: (masteredRatio * 1000).round().clamp(1, 1000),
                      child: Container(color: palette.success),
                    ),
                  if (learningRatio > 0)
                    Expanded(
                      flex: (learningRatio * 1000).round().clamp(1, 1000),
                      child: Container(color: palette.gold),
                    ),
                  Expanded(
                    flex: ((1.0 - masteredRatio - learningRatio) * 1000).round().clamp(1, 1000),
                    child: Container(color: palette.textMuted.withValues(alpha: 0.22)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _LegendDot(color: palette.success, label: '$masteredCount Mastered'),
              _LegendDot(color: palette.gold, label: '$learningCount Learning'),
              _LegendDot(color: palette.textMuted, label: '$leftCount Left'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}
