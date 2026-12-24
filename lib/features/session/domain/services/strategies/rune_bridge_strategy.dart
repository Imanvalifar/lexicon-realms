import 'package:lexicon_realms/features/curriculum/domain/entities/grammar_sentence.dart';

import '../../entities/challenge.dart';
import '../challenge_strategy.dart';

final class RuneBridgeStrategy implements ChallengeStrategy {
  const RuneBridgeStrategy();

  @override
  List<Challenge> generate(ChallengeRequest request) {
    final config = request.config;
    final rng = request.random;

    final maxTokens = config.isSrsReview
        ? 11
        : (config.cefrLevels.contains('B1') || config.cefrLevels.contains('B2') ? 11 : 8);

    bool fits(GrammarSentence s) =>
        s.tokens.length >= 3 && s.tokens.length <= maxTokens;

    final byLevel = request.sentences
        .where((s) => (config.cefrLevels.isEmpty || config.cefrLevels.contains(s.level)) && fits(s))
        .toList();
    final pool = byLevel.length >= 4 ? byLevel : request.sentences.where(fits).toList();

    // Shuffle once and pick unique sentences until exhausted
    final shuffled = ChallengeSampling.sampleList(pool, pool.length, rng);
    final queue = <GrammarSentence>[];
    while (queue.length < request.count && shuffled.isNotEmpty) {
      for (final s in shuffled) {
        if (queue.length >= request.count) break;
        queue.add(s);
      }
    }

    final challenges = <Challenge>[];
    for (var i = 0; i < queue.length; i++) {
      final target = queue[i];
      final tokens = target.tokens;
      var scrambled = ChallengeSampling.shuffleCopyStrings(tokens, rng);
      // Ensure scrambled order differs from target sentence for 3+ word sentences
      var attempts = 0;
      while (scrambled.join(' ') == target.sentence && attempts < 10) {
        scrambled = ChallengeSampling.shuffleCopyStrings(tokens, rng);
        attempts++;
      }

      challenges.add(
        Challenge(
          id: 'rb_${i}_${target.id}',
          kind: ChallengeKind.sentenceOrder,
          prompt: target.topic,
          promptFa: target.translationFa,
          emoji: '🌉',
          options: scrambled,
          correctAnswer: target.sentence,
          spokenText: target.sentence,
          explanationEn: target.tipEn,
          explanationFa: target.tipFa,
        ),
      );
    }
    return challenges;
  }
}
