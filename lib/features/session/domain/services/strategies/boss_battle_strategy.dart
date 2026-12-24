import 'dart:math' as math;

import 'package:lexicon_realms/features/curriculum/domain/entities/cloze_item.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

import '../../entities/challenge.dart';
import '../challenge_strategy.dart';

final class BossBattleStrategy implements ChallengeStrategy {
  const BossBattleStrategy();

  @override
  List<Challenge> generate(ChallengeRequest request) {
    final config = request.config;
    final rng = request.random;

    final filteredWords = ChallengeSampling.filterWords(
      request.words,
      cefrLevels: config.cefrLevels,
      categories: config.categories,
    );

    final synonymWords = filteredWords.where((w) => w.synonyms.isNotEmpty).toList();
    final antonymWords = filteredWords.where((w) => w.antonyms.isNotEmpty).toList();

    final levelCloze = request.clozeItems
        .where((c) => config.cefrLevels.isEmpty || config.cefrLevels.contains(c.level))
        .toList();
    final clozePool = levelCloze.length >= 6 ? levelCloze : request.clozeItems;

    final usedCloze = <String>{};
    final usedTargets = <String>{};
    final challenges = <Challenge>[];

    for (var i = 0; i < request.count; i++) {
      final roll = rng.nextInt(100);
      if (roll < 30 && clozePool.isNotEmpty) {
        challenges.add(_makeCloze(clozePool, usedCloze, rng, i));
      } else if (roll < 52 && synonymWords.isNotEmpty) {
        challenges.add(_makeSynonym(synonymWords, filteredWords, usedTargets, rng, i));
      } else if (roll < 74 && antonymWords.isNotEmpty) {
        challenges.add(_makeAntonym(antonymWords, filteredWords, usedTargets, rng, i));
      } else {
        challenges.add(_makeMeaning(filteredWords, request.words, usedTargets, rng, i));
      }
    }

    return challenges;
  }

  Challenge _makeCloze(
    List<ClozeItem> pool,
    Set<String> usedIds,
    math.Random rng,
    int index,
  ) {
    final available = pool.where((c) => !usedIds.contains(c.id)).toList();
    final source = available.isEmpty ? pool : available;
    final pick = source[rng.nextInt(source.length)];
    usedIds.add(pick.id);

    final options = ChallengeSampling.shuffleCopyStrings([pick.answer, ...pick.distractors], rng);
    return Challenge(
      id: 'bb_cloze_${index}_${pick.id}',
      kind: ChallengeKind.cloze,
      prompt: pick.promptEn,
      promptFa: pick.translationFa,
      emoji: '📜',
      options: options,
      correctAnswer: pick.answer,
      spokenText: pick.completedSentence,
      explanationEn: '${pick.topic}: ${pick.tipEn}',
      explanationFa: pick.tipFa,
    );
  }

  Challenge _makeSynonym(
    List<WordItem> synPool,
    List<WordItem> wordPool,
    Set<String> used,
    math.Random rng,
    int index,
  ) {
    final target = _pickWord(synPool, used, rng);
    final correct = target.synonyms[rng.nextInt(target.synonyms.length)];
    final distractors = ChallengeSampling.distinctDistractorWords(
      pool: wordPool,
      target: target,
      excluded: {...target.synonyms, correct},
      count: 3,
      rng: rng,
    );
    final options = ChallengeSampling.shuffleCopyStrings([correct, ...distractors], rng);
    return Challenge(
      id: 'bb_syn_${index}_${target.id}',
      kind: ChallengeKind.synonymMatch,
      prompt: 'SYNONYM of "${target.word}"',
      promptFa: 'یک هم‌معنی از «${target.word}» انتخاب کن',
      emoji: '🔗',
      options: options,
      correctAnswer: correct,
      spokenText: target.word,
      explanationEn: '${target.word} (${target.translationFa}) → ${target.synonyms.join(', ')}',
      explanationFa: 'معنی: ${target.translationFa}',
      wordId: target.id,
    );
  }

  Challenge _makeAntonym(
    List<WordItem> antPool,
    List<WordItem> wordPool,
    Set<String> used,
    math.Random rng,
    int index,
  ) {
    final target = _pickWord(antPool, used, rng);
    final correct = target.antonyms[rng.nextInt(target.antonyms.length)];
    final distractors = ChallengeSampling.distinctDistractorWords(
      pool: wordPool,
      target: target,
      excluded: {...target.antonyms, ...target.synonyms, correct},
      count: 3,
      rng: rng,
    );
    final options = ChallengeSampling.shuffleCopyStrings([correct, ...distractors], rng);
    return Challenge(
      id: 'bb_ant_${index}_${target.id}',
      kind: ChallengeKind.antonymMatch,
      prompt: 'OPPOSITE of "${target.word}"',
      promptFa: 'متضاد «${target.word}» را انتخاب کن',
      emoji: '⇅',
      options: options,
      correctAnswer: correct,
      spokenText: target.word,
      explanationEn: 'Opposite of ${target.word}: ${target.antonyms.join(', ')}',
      explanationFa: 'معنی کلمه: ${target.translationFa}',
      wordId: target.id,
    );
  }

  Challenge _makeMeaning(
    List<WordItem> pool,
    List<WordItem> allWords,
    Set<String> used,
    math.Random rng,
    int index,
  ) {
    final target = _pickWord(pool, used, rng);
    final translations = <String>[target.translationFa];
    final candidates = ChallengeSampling.sampleList(allWords, allWords.length, rng);
    for (final w in candidates) {
      if (translations.length >= 4) break;
      if (w.translationFa.isEmpty || w.word == target.word) continue;
      final exists = translations.any((t) => t == w.translationFa);
      if (!exists) {
        translations.add(w.translationFa);
      }
    }
    final options = ChallengeSampling.shuffleCopyStrings(translations, rng);
    return Challenge(
      id: 'bb_mean_${index}_${target.id}',
      kind: ChallengeKind.wordToMeaning,
      prompt: target.word,
      promptFa: '«${target.word}» یعنی چه؟',
      emoji: target.emoji,
      options: options,
      correctAnswer: target.translationFa,
      spokenText: target.word,
      explanationEn: '${target.word}: ${target.definitionEn}',
      explanationFa: target.exampleFa,
      wordId: target.id,
    );
  }

  WordItem _pickWord(List<WordItem> pool, Set<String> used, math.Random rng) {
    final available = pool.where((w) => !used.contains(w.word)).toList();
    final source = available.isEmpty ? pool : available;
    final pick = source[rng.nextInt(source.length)];
    used.add(pick.word);
    return pick;
  }
}
