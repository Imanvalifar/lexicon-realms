import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';
import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';
import 'package:material_ui/material_ui.dart';

class LexiconWordCard extends StatelessWidget {
  const LexiconWordCard({
    super.key,
    required this.word,
    required this.card,
    required this.persianEnabled,
  });

  final WordItem word;
  final ReviewCard? card;
  final bool persianEnabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final label = card?.masteryLabel ?? 'To Learn';
    final statusColor = switch (label) {
      'Mastered' => palette.success,
      'Strong' => palette.accent,
      'Familiar' => const Color(0xFF60A5FA),
      'Learning' => palette.gold,
      _ => palette.textMuted,
    };

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderColor: card != null
          ? statusColor.withValues(alpha: 0.35)
          : palette.borderSubtle,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      word.word,
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: statusColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      word.level,
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: palette.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  word.definitionEn,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13,
                    color: palette.textSecondary,
                  ),
                ),
                if (persianEnabled && word.translationFa.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    word.translationFa,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: palette.accent,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            tooltip: 'Pronounce',
            onPressed: () => sl<SpeechService>().speak(word.word),
            icon: Icon(Icons.volume_up_rounded, color: palette.accent),
          ),
        ],
      ),
    );
  }
}
