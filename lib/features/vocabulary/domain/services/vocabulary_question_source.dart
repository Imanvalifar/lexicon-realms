import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/session_question_source.dart';

import '../../domain/entities/vocabulary_models.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../../domain/services/game_question_generator.dart';

/// Production [SessionQuestionSource] powered by the local vocabulary database
/// and the reusable [GameQuestionGenerator].
///
/// Orchard Rush and Spell Forge draw their challenges from the full offline
/// dictionary (curated + Openjam). Rune Bridge (grammar sentences) and Boss
/// Battle (grammar cloze + curated synonyms/antonyms) keep their classic
/// strategies, so `generate` returns null for those modes.
final class VocabularyQuestionSource implements SessionQuestionSource {
  VocabularyQuestionSource({
    required VocabularyRepository repository,
    PlayerProgressRepository? progressRepository,
    GameQuestionGenerator generator = const GameQuestionGenerator(),
    DateTime Function()? clock,
  }) : _repository = repository,
       _progress = progressRepository,
       _generator = generator,
       _clock = clock ?? DateTime.now;

  final VocabularyRepository _repository;
  final PlayerProgressRepository? _progress;
  final GameQuestionGenerator _generator;
  final DateTime Function() _clock;

  @override
  Future<List<Challenge>?> generate(
    SessionConfig config, {
    List<String> priorityWordIds = const [],
  }) async {
    if (config.mode == GameMode.runeBridge ||
        config.mode == GameMode.bossBattle) {
      return null;
    }
    final count = config.goalCount + 14;

    var pool = await _repository.getByLevels(
      config.cefrLevels,
      categories: config.categories,
      limit: 400,
    );
    if (pool.length < 12) {
      // Category mapping may be too narrow for a level; widen to the level.
      pool = await _repository.getByLevels(config.cefrLevels, limit: 400);
    }
    if (pool.isEmpty) return null;

    // Exclude mastered words from new challenges unless they are due/priority.
    final dueIds = <String>[];
    final exclude = <String>{};
    if (_progress != null) {
      final progress = await _progress.getAllLearningProgress();
      final now = _clock();
      for (final p in progress.values) {
        final due = p.reviewDueAt != null && !p.reviewDueAt!.isAfter(now);
        if (due) dueIds.add(p.wordId);
        if (!due && p.mastery >= 0.9 && p.repetitions >= 5) {
          exclude.add(p.wordId);
        }
      }
    }

    final priority = <String>[
      ...priorityWordIds,
      ...dueIds.where((id) => !priorityWordIds.contains(id)),
    ];

    final kinds = config.mode == GameMode.spellForge
        ? const [QuestionKind.spelling]
        : const [
            QuestionKind.definitionToWord,
            QuestionKind.multipleChoiceFaToEn,
            QuestionKind.sentenceCloze,
            QuestionKind.listening,
            QuestionKind.wordForm,
            QuestionKind.categoryRound,
          ];

    final generated = _generator.generate(
      pool: pool,
      request: QuestionRequest(
        count: count,
        kinds: kinds,
        cefrLevels: config.cefrLevels,
        categories: config.categories,
        excludeWordIds: exclude,
        priorityWordIds: priority,
        optionCount: config.cefrLevels.every((level) => level == 'A1') ? 3 : 4,
        seed: config.seed,
      ),
    );
    if (generated.isEmpty) return null;
    return [for (final q in generated) _toChallenge(q)];
  }

  Challenge _toChallenge(GeneratedQuestion q) {
    final kind = switch (q.kind) {
      QuestionKind.spelling => ChallengeKind.spelling,
      QuestionKind.sentenceCloze => ChallengeKind.cloze,
      QuestionKind.multipleChoiceEnToFa ||
      QuestionKind.wordToDefinition ||
      QuestionKind.expressionMeaning => ChallengeKind.wordToMeaning,
      _ => ChallengeKind.meaningToWord,
    };
    return Challenge(
      id: q.id,
      kind: kind,
      prompt: q.prompt,
      promptFa: q.promptFa,
      emoji: q.emoji,
      options: q.options,
      correctAnswer: q.correctAnswer,
      spokenText: q.spokenText,
      explanationEn: q.explanationEn,
      explanationFa: q.explanationFa,
      wordId: q.wordId,
    );
  }
}

/// Convenience for callers that already have entries in memory.
List<VocabularyEntry> filterEntriesForGame(
  List<VocabularyEntry> entries, {
  required List<String> levels,
  List<String> categories = const [],
}) {
  return entries.where((e) {
    if (levels.isNotEmpty && !levels.contains(e.level)) return false;
    if (categories.isNotEmpty && !categories.contains(e.primaryCategory)) {
      return false;
    }
    return e.primaryCategory != null || categories.isEmpty;
  }).toList();
}
