import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';
import 'package:lexicon_realms/features/placement/domain/services/placement_exam_builder.dart';
import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Shown in the Lexicon tab when the user's CEFR level is above A1.
/// Displays how many previous-level words remain unlearned and lets the user
/// either review them or mark them all as Learned ("I know these words").
class PreviousLevelsBanner extends StatelessWidget {
  const PreviousLevelsBanner({
    super.key,
    required this.userLevel,
    required this.allWords,
    required this.cards,
    required this.onFilterLevel,
  });

  final String userLevel;
  final List<WordItem> allWords;
  final Map<String, ReviewCard> cards;
  final ValueChanged<String> onFilterLevel;

  @override
  Widget build(BuildContext context) {
    final prevLevels = PlacementExamBuilder.previousLevelsFor(userLevel);
    if (prevLevels.isEmpty) return const SizedBox.shrink();

    final unlearnedPrev = allWords.where((w) {
      if (!prevLevels.contains(w.level)) return false;
      final c = cards[w.id];
      return c == null || (c.masteryLabel != 'Mastered' && c.masteryLabel != 'Strong');
    }).toList();

    if (unlearnedPrev.isEmpty) return const SizedBox.shrink();

    final palette = context.worldPalette;
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      borderColor: palette.accent.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded, color: palette.accent, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your Level: $userLevel • ${unlearnedPrev.length} earlier (${prevLevels.join('/')}) words left',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.success,
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () => context
                    .read<SrsCubit>()
                    .markWordsMastered(unlearnedPrev.map((w) => w.id).toList()),
                icon: const Icon(Icons.done_all_rounded, size: 16),
                label: const Text('I Know These Words'),
              ),
              for (final lv in prevLevels)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(visualDensity: VisualDensity.compact),
                  onPressed: () => onFilterLevel(lv),
                  child: Text('Review $lv'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
