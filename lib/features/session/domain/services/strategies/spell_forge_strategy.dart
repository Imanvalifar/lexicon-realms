import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

import '../../entities/challenge.dart';
import '../challenge_strategy.dart';

final class SpellForgeStrategy implements ChallengeStrategy {
  const SpellForgeStrategy();

  static const String _commonLetters = 'etaoinshrdlucmfwypvbgkjqxz';

  @override
  List<Challenge> generate(ChallengeRequest request) {
    final config = request.config;
    final rng = request.random;

    // Max length scales gently with level: short words first, longer later.
    final maxLen = config.isSrsReview
        ? 11
        : (config.cefrLevels.any((l) => l == 'B1' || l == 'B2') ? 11 : 9);

    bool fits(WordItem w) => w.word.length >= 3 && w.word.length <= maxLen;

    final baseFiltered = ChallengeSampling.filterWords(
      request.words,
      cefrLevels: config.cefrLevels,
      categories: config.categories,
    ).where(fits).toList();

    final pool = baseFiltered.length >= 6
        ? baseFiltered
        : request.words.where((w) => w.word.length >= 3 && w.word.length <= 11).toList();

    final priorityWords = request.priorityWordIds
        .map((id) => request.words.where((w) => w.id == id && fits(w)).toList())
        .where((list) => list.isNotEmpty)
        .map((list) => list.first)
        .toList();

    final queue = ChallengeSampling.buildTargetQueue<WordItem>(
      pool,
      priorityWords,
      request.count,
      rng,
    );

    final challenges = <Challenge>[];
    for (var i = 0; i < queue.length; i++) {
      final target = queue[i];
      final letters = target.word.toLowerCase().split('');

      // 2-3 decoy letters for challenge, excluding exact duplicate letters
      final decoyCount = target.word.length >= 8 ? 3 : 2;
      final decoys = <String>{};
      var guard = 0;
      while (decoys.length < decoyCount && guard < 40) {
        final c = _commonLetters[rng.nextInt(_commonLetters.length)];
        if (!letters.contains(c) || rng.nextBool()) {
          decoys.add(c);
        }
        guard++;
      }

      final letterPool = ChallengeSampling.shuffleCopyStrings([...letters, ...decoys], rng);

      challenges.add(
        Challenge(
          id: 'sf_${i}_${target.id}',
          kind: ChallengeKind.spelling,
          prompt: target.definitionEn,
          promptFa: target.translationFa,
          emoji: target.emoji,
          options: letterPool,
          correctAnswer: target.word.toLowerCase(),
          spokenText: target.word,
          explanationEn: '${target.word} (${target.pos}) — ${target.definitionEn}',
          explanationFa: target.exampleFa,
          wordId: target.id,
        ),
      );
    }
    return challenges;
  }
}
