import 'dart:math' as math;

import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

class PlacementQuestion {
  const PlacementQuestion({
    required this.word,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.cefrLevel,
  });

  final WordItem word;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String cefrLevel;
}

class PlacementExamBuilder {
  const PlacementExamBuilder();

  static const List<String> orderedLevels = ['A1', 'A2', 'B1', 'B2', 'C1'];

  /// Returns all CEFR levels strictly below [placedLevel].
  /// For example, 'B1' returns ['A1', 'A2'].
  static List<String> previousLevelsFor(String placedLevel) {
    final idx = orderedLevels.indexOf(placedLevel);
    if (idx <= 0) return const [];
    return orderedLevels.sublist(0, idx);
  }

  /// Generates a balanced 10-question placement exam (2 per level A1..C1)
  /// from [words].
  List<PlacementQuestion> buildExam(List<WordItem> words, {int seed = 42}) {
    if (words.length < 4) return const [];
    final rng = math.Random(seed);
    final questions = <PlacementQuestion>[];

    for (final level in orderedLevels) {
      final pool = words.where((w) => w.level == level).toList()..shuffle(rng);
      final chosen = pool.take(2).toList();
      for (final target in chosen) {
        final distractors = words
            .where((w) => w.id != target.id && w.definitionEn != target.definitionEn)
            .toList()
          ..shuffle(rng);
        final opts = [
          target.definitionEn,
          ...distractors.take(3).map((d) => d.definitionEn),
        ]..shuffle(rng);
        questions.add(
          PlacementQuestion(
            word: target,
            prompt: target.word,
            options: opts,
            correctIndex: opts.indexOf(target.definitionEn),
            cefrLevel: level,
          ),
        );
      }
    }

    if (questions.isEmpty) {
      final fallback = [...words]..shuffle(rng);
      for (final target in fallback.take(6)) {
        final distractors = words.where((w) => w.id != target.id).toList()..shuffle(rng);
        final opts = [
          target.definitionEn,
          ...distractors.take(3).map((d) => d.definitionEn),
        ]..shuffle(rng);
        questions.add(
          PlacementQuestion(
            word: target,
            prompt: target.word,
            options: opts,
            correctIndex: opts.indexOf(target.definitionEn),
            cefrLevel: target.level,
          ),
        );
      }
    }
    return questions;
  }

  /// Evaluates the highest CEFR level where the user answered accurately.
  String evaluateLevel(List<PlacementQuestion> questions, List<bool> results) {
    if (questions.isEmpty || results.isEmpty) return 'A1';
    var totalCorrect = 0;
    final perLevelCorrect = <String, int>{};
    final perLevelTotal = <String, int>{};

    for (var i = 0; i < questions.length && i < results.length; i++) {
      final lv = questions[i].cefrLevel;
      perLevelTotal[lv] = (perLevelTotal[lv] ?? 0) + 1;
      if (results[i]) {
        totalCorrect++;
        perLevelCorrect[lv] = (perLevelCorrect[lv] ?? 0) + 1;
      }
    }

    if (totalCorrect >= 9 && (perLevelCorrect['C1'] ?? 0) >= 1) return 'C1';
    if (totalCorrect >= 7 && (perLevelCorrect['B2'] ?? 0) >= 1) return 'B2';
    if (totalCorrect >= 5 && (perLevelCorrect['B1'] ?? 0) >= 1) return 'B1';
    if (totalCorrect >= 3 && (perLevelCorrect['A2'] ?? 0) >= 1) return 'A2';
    return 'A1';
  }
}
