import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

import '../../entities/challenge.dart';
import '../challenge_strategy.dart';

final class WordCatcherStrategy implements ChallengeStrategy {
  const WordCatcherStrategy();

  @override
  List<Challenge> generate(ChallengeRequest request) {
    final config = request.config;
    final rng = request.random;

    final filtered = ChallengeSampling.filterWords(
      request.words,
      cefrLevels: config.cefrLevels,
      categories: config.categories,
    );

    final priorityWords = request.priorityWordIds
        .map((id) => request.words.where((w) => w.id == id).toList())
        .where((list) => list.isNotEmpty)
        .map((list) => list.first)
        .toList();

    final queue = ChallengeSampling.buildTargetQueue<WordItem>(
      filtered,
      priorityWords,
      request.count,
      rng,
    );

    final isHarder = config.cefrLevels.contains('B1') || config.cefrLevels.contains('B2');
    final optionCount = isHarder ? 4 : 3;
    final challenges = <Challenge>[];

    for (var i = 0; i < queue.length; i++) {
      final target = queue[i];
      final distractors = ChallengeSampling.distinctDistractorWords(
        pool: filtered,
        target: target,
        excluded: const {},
        count: optionCount - 1,
        rng: rng,
      );

      final options = ChallengeSampling.shuffleCopyStrings([target.word, ...distractors], rng);
      final showPersian = config.usePersianPrompts &&
          target.translationFa.isNotEmpty &&
          rng.nextInt(100) < 38;
      final showEmoji = !isHarder || rng.nextBool();

      challenges.add(
        Challenge(
          id: 'wc_${config.mode.dbValue}_${i}_${target.id}',
          kind: ChallengeKind.meaningToWord,
          prompt: showPersian ? target.translationFa : target.definitionEn,
          promptFa: showPersian ? target.definitionEn : target.translationFa,
          emoji: showEmoji ? target.emoji : null,
          options: options,
          correctAnswer: target.word,
          spokenText: target.word,
          explanationEn: '"${target.word}" — ${target.definitionEn}\nExample: ${target.exampleEn}',
          explanationFa: target.exampleFa,
          wordId: target.id,
        ),
      );
    }
    return challenges;
  }
}
