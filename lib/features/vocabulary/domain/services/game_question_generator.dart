import 'dart:math' as math;

import '../entities/vocabulary_models.dart';

/// Question archetypes the generator can build from vocabulary entries.
enum QuestionKind {
  /// Show the English word, choose the Persian meaning.
  multipleChoiceEnToFa,

  /// Show a Persian meaning, choose the English word.
  multipleChoiceFaToEn,

  /// Show an English definition, choose the word.
  definitionToWord,

  /// Show the word, choose its definition.
  wordToDefinition,

  /// Show a meaning/definition, type the word from letter crystals.
  spelling,

  /// Example sentence with the target word blanked out.
  sentenceCloze,

  /// Pronunciation prompt (audio/TTS), choose the word.
  listening,

  /// Phrasal verb / multiword expression meaning.
  expressionMeaning,

  /// Which word belongs to the given category?
  categoryRound,

  /// Which option is an inflected form of the word?
  wordForm,
}

class GeneratedQuestion {
  const GeneratedQuestion({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.options,
    required this.correctAnswer,
    required this.spokenText,
    this.promptFa,
    this.emoji,
    this.explanationEn,
    this.explanationFa,
    this.wordId,
    this.senseId,
    this.audioUrl,
  });

  final String id;
  final QuestionKind kind;
  final String prompt;
  final List<String> options;
  final String correctAnswer;
  final String spokenText;
  final String? promptFa;
  final String? emoji;
  final String? explanationEn;
  final String? explanationFa;
  final String? wordId;
  final String? senseId;
  final String? audioUrl;

  bool get isSpelling => kind == QuestionKind.spelling;

  /// True when [options] represent answer choices (not spelling letters).
  bool get isMultipleChoice => !isSpelling;
}

class QuestionRequest {
  const QuestionRequest({
    required this.count,
    this.kinds = const [
      QuestionKind.definitionToWord,
      QuestionKind.multipleChoiceFaToEn,
      QuestionKind.multipleChoiceEnToFa,
      QuestionKind.sentenceCloze,
      QuestionKind.wordToDefinition,
    ],
    this.cefrLevels = const [],
    this.categories = const [],
    this.excludeWordIds = const {},
    this.excludeSenseIds = const {},
    this.priorityWordIds = const [],
    this.optionCount = 4,
    this.seed,
  });

  final int count;
  final List<QuestionKind> kinds;
  final List<String> cefrLevels;
  final List<String> categories;

  /// Words that should not be asked again (e.g. mastered or already seen).
  final Set<String> excludeWordIds;
  final Set<String> excludeSenseIds;

  /// Words that need review; asked first.
  final List<String> priorityWordIds;
  final int optionCount;
  final int? seed;
}

/// Reusable, offline question generator.
///
/// Pure Dart: no database, UI or network dependencies. Callers supply the
/// vocabulary pool (from the local repository) and a [QuestionRequest].
///
/// Safety rules enforced for every generated question:
///  * exactly one correct option, all options unique;
///  * distractors come from other words and never share the correct Persian
///    meaning or English definition (no ambiguous questions);
///  * distractors prefer the same part of speech and CEFR level;
///  * cloze questions only use verified example sentences containing the word;
///  * [validate] re-checks every question before it is returned.
class GameQuestionGenerator {
  const GameQuestionGenerator();

  List<GeneratedQuestion> generate({
    required List<VocabularyEntry> pool,
    required QuestionRequest request,
  }) {
    if (request.count <= 0 || pool.isEmpty) {
      return const [];
    }
    final rng = math.Random(
      request.seed ?? DateTime.now().microsecondsSinceEpoch,
    );

    final candidates = pool.where((e) {
      if (e.senses.isEmpty) {
        return false;
      }
      if (request.excludeWordIds.contains(e.id)) {
        return false;
      }
      if (request.cefrLevels.isNotEmpty &&
          !request.cefrLevels.contains(e.level)) {
        return false;
      }
      if (request.categories.isNotEmpty &&
          !request.categories.contains(e.primaryCategory)) {
        return false;
      }
      return e.translationFa.trim().isNotEmpty ||
          e.definitionEn.trim().isNotEmpty;
    }).toList();
    if (candidates.isEmpty) {
      return const [];
    }

    final byId = {for (final e in candidates) e.id: e};
    final priority = <VocabularyEntry>[];
    final seenPriority = <String>{};
    for (final id in request.priorityWordIds) {
      final e = byId[id];
      if (e != null && seenPriority.add(id)) {
        priority.add(e);
      }
    }
    final rest = [...candidates]
      ..removeWhere((e) => seenPriority.contains(e.id));
    _shuffle(rest, rng);

    final queue = <VocabularyEntry>[];
    final used = <String>{};
    for (final e in priority) {
      if (queue.length >= request.count) {
        break;
      }
      if (used.add(e.id)) {
        queue.add(e);
      }
    }
    while (queue.length < request.count) {
      final remaining = rest.where((e) => !used.contains(e.id)).toList();
      if (remaining.isEmpty) {
        break;
      }
      for (final e in remaining) {
        if (queue.length >= request.count) {
          break;
        }
        used.add(e.id);
        queue.add(e);
      }
    }

    final kinds = request.kinds.isEmpty
        ? const [QuestionKind.definitionToWord]
        : [...request.kinds];
    final questions = <GeneratedQuestion>[];
    var kindCursor = rng.nextInt(kinds.length);

    for (var i = 0; i < queue.length; i++) {
      final target = queue[i];
      GeneratedQuestion? q;
      // Try up to kinds.length kind variants before giving up on this target.
      for (var attempt = 0; attempt < kinds.length && q == null; attempt++) {
        final kind = kinds[(kindCursor + attempt) % kinds.length];
        q = _build(
          kind: kind,
          index: i,
          target: target,
          candidates: candidates,
          request: request,
          rng: rng,
        );
      }
      kindCursor = (kindCursor + 1) % kinds.length;
      if (q != null && validate(q)) {
        questions.add(q);
      }
    }
    return questions;
  }

  /// Re-validates a generated question. Returns false for ambiguous or
  /// malformed questions so callers can safely drop them.
  bool validate(GeneratedQuestion q) {
    if (q.prompt.trim().isEmpty || q.correctAnswer.trim().isEmpty) {
      return false;
    }
    if (q.isSpelling) {
      final letters = _letters(q.correctAnswer);
      if (letters.length < 3) {
        return false;
      }
      final bag = [...q.options.map((o) => o.toLowerCase())];
      for (final ch in letters) {
        if (!bag.remove(ch)) {
          return false;
        }
      }
      return true;
    }
    if (q.options.length < 2) {
      return false;
    }
    final normalized = q.options.map((o) => _norm(o)).toList();
    if (normalized.toSet().length != normalized.length) {
      return false;
    }
    final matches = normalized.where((o) => o == _norm(q.correctAnswer)).length;
    if (matches != 1) {
      return false;
    }
    if (q.kind == QuestionKind.sentenceCloze && !q.prompt.contains('_____')) {
      return false;
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Builders
  // ---------------------------------------------------------------------------

  GeneratedQuestion? _build({
    required QuestionKind kind,
    required int index,
    required VocabularyEntry target,
    required List<VocabularyEntry> candidates,
    required QuestionRequest request,
    required math.Random rng,
  }) {
    final sense = target.primarySense;
    if (sense == null) {
      return null;
    }
    final word = target.english;
    final idBase = '${kind.name}_${index}_${target.id}';

    switch (kind) {
      case QuestionKind.multipleChoiceEnToFa:
        if (sense.translationFa.trim().isEmpty) {
          return null;
        }
        final options = _persianOptions(
          target,
          sense.translationFa,
          candidates,
          request.optionCount,
          rng,
        );
        if (options == null) {
          return null;
        }
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: word,
          promptFa: sense.translationFa,
          emoji: target.emoji,
          options: options,
          correctAnswer: sense.translationFa,
          spokenText: word,
          explanationEn: '$word: ${sense.definitionEn}',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
          audioUrl: target.audioUrl,
        );

      case QuestionKind.multipleChoiceFaToEn:
        if (sense.translationFa.trim().isEmpty) {
          return null;
        }
        final options = _wordOptions(
          target,
          sense.translationFa,
          candidates,
          request.optionCount,
          rng,
        );
        if (options == null) {
          return null;
        }
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: sense.translationFa,
          promptFa: sense.definitionEn,
          emoji: target.emoji,
          options: options,
          correctAnswer: word,
          spokenText: word,
          explanationEn: '$word — ${sense.definitionEn}',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
          audioUrl: target.audioUrl,
        );

      case QuestionKind.definitionToWord:
        if (sense.definitionEn.trim().isEmpty) {
          return null;
        }
        final options = _wordOptions(
          target,
          sense.translationFa,
          candidates,
          request.optionCount,
          rng,
        );
        if (options == null) {
          return null;
        }
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: sense.definitionEn,
          promptFa: sense.translationFa,
          emoji: target.emoji,
          options: options,
          correctAnswer: word,
          spokenText: word,
          explanationEn: '"$word" — ${sense.definitionEn}',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
          audioUrl: target.audioUrl,
        );

      case QuestionKind.wordToDefinition:
        if (sense.definitionEn.trim().isEmpty) {
          return null;
        }
        final options = _definitionOptions(
          target,
          sense.definitionEn,
          candidates,
          request.optionCount,
          rng,
        );
        if (options == null) {
          return null;
        }
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: word,
          promptFa: sense.translationFa,
          emoji: target.emoji,
          options: options,
          correctAnswer: sense.definitionEn,
          spokenText: word,
          explanationEn: '$word: ${sense.definitionEn}',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
        );

      case QuestionKind.spelling:
        if (!_spellingFits(word)) {
          return null;
        }
        final letters = _letters(word.toLowerCase());
        final decoys = _spellingDecoys(letters, word.length >= 8 ? 3 : 2, rng);
        final options = [...letters, ...decoys]..shuffle(rng);
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: sense.definitionEn.isNotEmpty
              ? sense.definitionEn
              : sense.translationFa,
          promptFa: sense.translationFa,
          emoji: target.emoji,
          options: options,
          correctAnswer: word.toLowerCase(),
          spokenText: word,
          explanationEn:
              '$word (${sense.partOfSpeech}) — ${sense.definitionEn}',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
        );

      case QuestionKind.sentenceCloze:
        final cloze = _clozePrompt(target, sense);
        if (cloze == null) {
          return null;
        }
        final options = _wordOptions(
          target,
          sense.translationFa,
          candidates,
          request.optionCount,
          rng,
        );
        if (options == null) {
          return null;
        }
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: cloze,
          promptFa: sense.translationFa,
          emoji: '📜',
          options: options,
          correctAnswer: word,
          spokenText: sense.exampleEn!,
          explanationEn: '"$word" — ${sense.definitionEn}',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
          audioUrl: target.audioUrl,
        );

      case QuestionKind.listening:
        if (target.audioUrl == null || target.audioUrl!.isEmpty) {
          return null;
        }
        final options = _wordOptions(
          target,
          sense.translationFa,
          candidates,
          request.optionCount,
          rng,
        );
        if (options == null) {
          return null;
        }
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: '🔊 ${sense.definitionEn}',
          promptFa: sense.translationFa,
          emoji: '🎧',
          options: options,
          correctAnswer: word,
          spokenText: word,
          explanationEn: '$word — ${sense.definitionEn}',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
          audioUrl: target.audioUrl,
        );

      case QuestionKind.expressionMeaning:
        return null; // built by [generateFromExpressions]

      case QuestionKind.categoryRound:
        final category = target.primaryCategory;
        if (category == null || category.isEmpty) {
          return null;
        }
        final sameCat = candidates
            .where((e) => e.id != target.id && e.primaryCategory == category)
            .toList();
        final otherCat = candidates
            .where(
              (e) => e.primaryCategory != null && e.primaryCategory != category,
            )
            .toList();
        if (sameCat.isEmpty || otherCat.length < request.optionCount - 1) {
          return null;
        }
        final distractors = _sample(
          otherCat,
          request.optionCount - 1,
          rng,
        ).map((e) => e.english).toList();
        final options = [word, ...distractors]..shuffle(rng);
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: 'Which word belongs to "$category"?',
          promptFa: category,
          emoji: target.emoji,
          options: options,
          correctAnswer: word,
          spokenText: word,
          explanationEn: '$word belongs to $category (${sense.definitionEn})',
          explanationFa: sense.translationFa,
          wordId: target.id,
          senseId: sense.id,
        );

      case QuestionKind.wordForm:
        if (target.forms.isEmpty) {
          return null;
        }
        final form = target.forms[rng.nextInt(target.forms.length)];
        final otherForms = <String>[];
        for (final e in candidates) {
          if (e.id == target.id) {
            continue;
          }
          for (final f in e.forms) {
            if (_norm(f) != _norm(form) &&
                _norm(f) != _norm(word) &&
                !otherForms.contains(f)) {
              otherForms.add(f);
            }
            if (otherForms.length >= 8) {
              break;
            }
          }
          if (otherForms.length >= 8) {
            break;
          }
        }
        if (otherForms.length < request.optionCount - 1) {
          return null;
        }
        final distractors = _sample(otherForms, request.optionCount - 1, rng);
        final options = [form, ...distractors]..shuffle(rng);
        return GeneratedQuestion(
          id: idBase,
          kind: kind,
          prompt: 'Which word is a form of "$word"?',
          promptFa: sense.translationFa,
          emoji: '🔤',
          options: options,
          correctAnswer: form,
          spokenText: word,
          explanationEn: '"$form" is a form of "$word" (${sense.definitionEn})',
          explanationFa: sense.exampleFa,
          wordId: target.id,
          senseId: sense.id,
        );
    }
  }

  /// Builds expression (phrasal verb) meaning questions from Openjam's
  /// multiword expressions. Distractors come from other expressions' Persian
  /// meanings and word meanings, never from the same expression.
  List<GeneratedQuestion> generateFromExpressions({
    required List<VocabularyExpression> expressions,
    required List<VocabularyEntry> pool,
    required int count,
    int optionCount = 4,
    int? seed,
  }) {
    if (expressions.isEmpty || count <= 0) {
      return const [];
    }
    final rng = math.Random(seed ?? DateTime.now().microsecondsSinceEpoch);
    final poolMeanings = <String>[];
    for (final e in pool) {
      for (final s in e.senses) {
        final m = s.translationFa.trim();
        if (m.isNotEmpty) {
          poolMeanings.add(m);
        }
      }
    }
    final exprMeanings = [
      for (final e in expressions)
        if (e.translationFa.trim().isNotEmpty) e.translationFa.trim(),
    ];
    final queue = [...expressions]..shuffle(rng);
    final out = <GeneratedQuestion>[];
    var i = 0;
    for (final expr in queue) {
      if (out.length >= count) {
        break;
      }
      final correct = expr.translationFa.trim();
      if (correct.isEmpty) {
        continue;
      }
      final options = <String>[correct];
      final seen = <String>{_norm(correct)};
      final distractorPool = [...exprMeanings, ...poolMeanings]..shuffle(rng);
      for (final m in distractorPool) {
        if (options.length >= optionCount) {
          break;
        }
        if (m.trim().isEmpty) {
          continue;
        }
        if (seen.add(_norm(m))) {
          options.add(m.trim());
        }
      }
      if (options.length < 2) {
        continue;
      }
      options.shuffle(rng);
      final q = GeneratedQuestion(
        id: 'expr_${i}_${expr.id}',
        kind: QuestionKind.expressionMeaning,
        prompt: expr.english,
        promptFa: expr.senses.isEmpty ? null : expr.senses.first.definitionEn,
        emoji: '🧩',
        options: options,
        correctAnswer: correct,
        spokenText: expr.english,
        explanationEn: '${expr.english}: ${expr.definitionEn}',
        explanationFa: expr.senses.isEmpty ? null : expr.senses.first.exampleFa,
        audioUrl: expr.audioUrl,
      );
      if (validate(q)) {
        out.add(q);
      }
      i++;
    }
    return out;
  }

  // ---------------------------------------------------------------------------
  // Option builders with ambiguity guards
  // ---------------------------------------------------------------------------

  List<String>? _wordOptions(
    VocabularyEntry target,
    String targetMeaning,
    List<VocabularyEntry> pool,
    int optionCount,
    math.Random rng,
  ) {
    final targetNormMeaning = _norm(targetMeaning);
    final targetWords = <String>{_norm(target.english), ...target.forms.map(_norm)};
    final chosen = <String>[target.english];
    final chosenNorm = <String>{_norm(target.english)};

    bool acceptable(VocabularyEntry e) {
      if (e.id == target.id) return false;
      final w = e.english.trim();
      if (w.isEmpty) return false;
      final nw = _norm(w);
      if (targetWords.contains(nw) || chosenNorm.contains(nw)) return false;
      // Never offer a word that shares the target's meaning — ambiguous.
      if (e.senses.any((s) => _norm(s.translationFa) == targetNormMeaning)) {
        return false;
      }
      if (target.senses.any(
        (s) => _norm(s.translationFa) == _norm(e.translationFa),
      )) {
        return false;
      }
      if (_norm(e.definitionEn) == _norm(target.definitionEn)) return false;
      return true;
    }

    final shuffled = [...pool]..shuffle(rng);
    // Prefer same part of speech, then fill from the rest of the pool.
    for (final e in shuffled) {
      if (chosen.length >= optionCount) break;
      if (e.pos != target.pos || !acceptable(e)) continue;
      chosen.add(e.english);
      chosenNorm.add(_norm(e.english));
    }
    for (final e in shuffled) {
      if (chosen.length >= optionCount) break;
      if (!acceptable(e)) continue;
      chosen.add(e.english);
      chosenNorm.add(_norm(e.english));
    }
    if (chosen.length < 2) return null;
    return chosen..shuffle(rng);
  }

  List<String>? _persianOptions(
    VocabularyEntry target,
    String correct,
    List<VocabularyEntry> pool,
    int optionCount,
    math.Random rng,
  ) {
    final correctNorm = _norm(correct);
    // Options must not be another valid translation of the target word.
    final targetMeanings = target.senses.map((s) => _norm(s.translationFa)).toSet();
    final chosen = <String>[correct];
    final chosenNorm = <String>{correctNorm};

    void tryAdd(VocabularyEntry e) {
      if (chosen.length >= optionCount) return;
      if (e.id == target.id) return;
      final s = e.primarySense;
      if (s == null) return;
      final m = s.translationFa.trim();
      if (m.isEmpty) return;
      final nm = _norm(m);
      if (chosenNorm.contains(nm) || targetMeanings.contains(nm)) return;
      chosen.add(m);
      chosenNorm.add(nm);
    }

    final shuffled = [...pool]..shuffle(rng);
    for (final e in shuffled) {
      if (chosen.length >= optionCount) break;
      if (e.pos == target.pos) tryAdd(e);
    }
    for (final e in shuffled) {
      if (chosen.length >= optionCount) break;
      tryAdd(e);
    }
    if (chosen.length < 2) return null;
    return chosen..shuffle(rng);
  }

  List<String>? _definitionOptions(
    VocabularyEntry target,
    String correct,
    List<VocabularyEntry> pool,
    int optionCount,
    math.Random rng,
  ) {
    final chosen = <String>[correct];
    final chosenNorm = <String>{_norm(correct)};

    void tryAdd(VocabularyEntry e) {
      if (chosen.length >= optionCount) return;
      if (e.id == target.id) return;
      final d = e.definitionEn.trim();
      if (d.isEmpty) return;
      final nd = _norm(d);
      if (chosenNorm.contains(nd)) return;
      chosen.add(d);
      chosenNorm.add(nd);
    }

    final shuffled = [...pool]..shuffle(rng);
    for (final e in shuffled) {
      if (chosen.length >= optionCount) break;
      if (e.pos == target.pos) tryAdd(e);
    }
    for (final e in shuffled) {
      if (chosen.length >= optionCount) break;
      tryAdd(e);
    }
    if (chosen.length < 2) return null;
    return chosen..shuffle(rng);
  }

  String? _clozePrompt(VocabularyEntry target, WordSense sense) {
    final example = sense.exampleEn?.trim();
    if (example == null || example.isEmpty) {
      return null;
    }
    final pattern = RegExp(
      r'\b' + RegExp.escape(target.english) + r'\b',
      caseSensitive: false,
    );
    if (!pattern.hasMatch(example)) {
      return null;
    }
    final replaced = example.replaceFirst(pattern, '_____');
    return replaced == example ? null : replaced;
  }

  static bool _spellingFits(String word) {
    final lower = word.toLowerCase();
    return lower.length >= 3 &&
        lower.length <= 12 &&
        RegExp(r'^[a-z]+$').hasMatch(lower);
  }

  static List<String> _letters(String word) => word.split('');

  static List<String> _spellingDecoys(
    List<String> letters,
    int count,
    math.Random rng,
  ) {
    const common = 'etaoinshrdlucmfwypvbgkjqxz';
    final decoys = <String>[];
    var guard = 0;
    while (decoys.length < count && guard < 60) {
      final c = common[rng.nextInt(common.length)];
      if (!letters.contains(c) && !decoys.contains(c)) {
        decoys.add(c);
      }
      guard++;
    }
    return decoys;
  }

  static List<T> _sample<T>(List<T> source, int count, math.Random rng) {
    final copy = [...source]..shuffle(rng);
    return copy.take(count).toList();
  }

  static void _shuffle<T>(List<T> list, math.Random rng) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = list[i];
      list[i] = list[j];
      list[j] = tmp;
    }
  }

  /// Normalises text for comparison (case, whitespace, Arabic/Persian variants).
  static String _norm(String s) => s
      .trim()
      .toLowerCase()
      .replaceAll('\u064A', '\u06CC') // Arabic yeh -> Persian yeh
      .replaceAll('\u0643', '\u06A9') // Arabic kaf -> Persian kaf
      .replaceAll(RegExp(r'\s+'), ' ');
}
