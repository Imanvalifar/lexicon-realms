import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:material_ui/material_ui.dart';

/// Motivational "Word of the Day" card that encourages active learning
/// with pronunciation, meaning, example sentence, and a daily XP/Coin reward.
class WordOfDayCard extends StatelessWidget {
  const WordOfDayCard({
    super.key,
    required this.words,
    required this.profile,
  });

  final List<WordItem> words;
  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) return const SizedBox.shrink();

    final palette = context.worldPalette;
    final persianEnabled = context.watch<SettingsCubit>().state.persianHintsEnabled;
    final now = DateTime.now();
    final dateKey = '${now.year}-${now.month}-${now.day}';
    final idx = (now.year * 372 + now.month * 31 + now.day) % words.length;
    final word = words[idx];
    final claimedToday = profile.claimedDailyWordDate == dateKey;

    return GlassCard(
      borderColor: palette.gold.withValues(alpha: 0.45),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_stories_rounded, size: 15, color: palette.gold),
                    const SizedBox(width: 6),
                    Text(
                      'WORD OF THE DAY',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: palette.gold,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Listen',
                onPressed: () => sl<SpeechService>().speak(word.word),
                icon: Icon(Icons.volume_up_rounded, color: palette.accent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                word.word,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                word.level,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: palette.primary,
                ),
              ),
            ],
          ),
          if (word.phonetic.isNotEmpty)
            Text(
              word.phonetic,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 13,
                color: palette.textMuted,
              ),
            ),
          const SizedBox(height: 6),
          Text(
            word.definitionEn,
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: palette.textSecondary,
            ),
          ),
          if (persianEnabled && word.translationFa.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              word.translationFa,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: palette.accent,
              ),
            ),
          ],
          if (word.exampleEn.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.bgElevated,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '"${word.exampleEn}"',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: claimedToday ? palette.success : palette.primary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: claimedToday
                  ? null
                  : () {
                      sl<SpeechService>().speak(word.word);
                      context.read<ProgressionBloc>().add(
                            DailyWordStudied(wordId: word.id, dateKey: dateKey),
                          );
                    },
              icon: Icon(claimedToday ? Icons.check_circle_rounded : Icons.school_rounded),
              label: Text(
                claimedToday ? 'Learned Today ✓' : 'Learn & Claim +20 XP • +15 🪙',
                style: const TextStyle(fontFamily: 'Fredoka', fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
