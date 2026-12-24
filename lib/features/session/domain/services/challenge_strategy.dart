import 'dart:math' as math;

import 'package:lexicon_realms/features/curriculum/domain/entities/cloze_item.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/grammar_sentence.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

import '../entities/challenge.dart';
import '../entities/session_config.dart';

class ChallengeRequest {
  const ChallengeRequest({
    required this.config,
    required this.count,
    required this.words,
    required this.sentences,
    required this.clozeItems,
    required this.random,
    this.priorityWordIds = const [],
  });

  final SessionConfig config;
  final int count;
  final List<WordItem> words;
  final List<GrammarSentence> sentences;
  final List<ClozeItem> clozeItems;
  final math.Random random;

  /// Word IDs from the learner's SRS queue to be asked first (e.g. due cards).
  final List<String> priorityWordIds;
}

/// Strategy interface: each game mode owns an algorithm for crafting challenges.
abstract interface class ChallengeStrategy {
  List<Challenge> generate(ChallengeRequest request);
}

/// Shared sampling and pool-filtering helpers for strategies.
abstract final class ChallengeSampling {
  static List<WordItem> filterWords(
    List<WordItem> allWords, {
    required List<String> cefrLevels,
    required List<String> categories,
  }) {
    final byBoth = allWords.where((w) {
      final levelOk = cefrLevels.isEmpty || cefrLevels.contains(w.level);
      final catOk = categories.isEmpty || categories.contains(w.category);
      return levelOk && catOk;
    }).toList();
    if (byBoth.length >= 10) return byBoth;

    final byLevel = allWords.where((w) => cefrLevels.isEmpty || cefrLevels.contains(w.level)).toList();
    if (byLevel.length >= 8) return byLevel;
    return allWords;
  }

  static List<String> distinctDistractorWords({
    required List<WordItem> pool,
    required WordItem target,
    required Set<String> excluded,
    required int count,
    required math.Random rng,
  }) {
    final excludedLower = excluded.map((e) => e.toLowerCase()).toSet()
      ..add(target.word.toLowerCase())
      ..addAll(target.synonyms.map((s) => s.toLowerCase()));

    // Prefer distractors with the same part of speech and similar length for plausibility.
    final plausible = pool
        .where((w) =>
            !excludedLower.contains(w.word.toLowerCase()) &&
            w.pos == target.pos &&
            (w.word.length - target.word.length).abs() <= 5)
        .toList();

    final chosen = <String>[];
    final seen = <String>{target.word.toLowerCase(), ...excludedLower};

    List<WordItem> source = plausible.isEmpty ? pool : plausible;
    for (var tries = 0; chosen.length < count && tries < 20 && source.isNotEmpty; tries++) {
      final pick = source[rng.nextInt(source.length)];
      if (!seen.contains(pick.word.toLowerCase())) {
        seen.add(pick.word.toLowerCase());
        chosen.add(pick.word);
      }
      if (tries == 9 && chosen.length < count) {
        source = pool;
      }
    }

    // Final fallback over all pool words to guarantee requested count.
    if (chosen.length < count) {
      for (final w in pool) {
        if (chosen.length >= count) break;
        if (!seen.contains(w.word.toLowerCase())) {
          seen.add(w.word.toLowerCase());
          chosen.add(w.word);
        }
      }
    }
    return chosen;
  }

  static List<String> shuffleCopyStrings(List<String> items, math.Random rng) {
    final copy = [...items];
    shuffleInPlace(copy, rng);
    return copy;
  }

  static void shuffleInPlace<T>(List<T> items, math.Random rng) {
    for (var i = items.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = items[i];
      items[i] = items[j];
      items[j] = tmp;
    }
  }

  static List<T> sampleList<T>(List<T> source, int count, math.Random rng) {
    final pool = [...source];
    shuffleInPlace(pool, rng);
    return pool.take(count).toList();
  }

  /// Builds a priority-then-shuffled queue of target items that refills cleanly
  /// when exhausted without back-to-back duplicates.
  static List<T> buildTargetQueue<T>(
    List<T> pool,
    List<T> priority,
    int count,
    math.Random rng,
  ) {
    if (pool.isEmpty || count <= 0) return [];
    final result = <T>[];
    final seenIds = <int>{};

    for (final p in priority) {
      if (result.length >= count) break;
      if (pool.contains(p) && !seenIds.contains(identityHashCode(p))) {
        result.add(p);
        seenIds.add(identityHashCode(p));
      }
    }

    while (result.length < count) {
      final last = result.isNotEmpty ? result.last : null;
      final candidates = pool.where((e) => e != last).toList();
      final batch = sampleList(candidates.isEmpty ? pool : candidates, pool.length, rng);
      for (final item in batch) {
        if (result.length >= count) break;
        result.add(item);
      }
    }
    return result;
  }
}
