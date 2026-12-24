import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

import '../entities/vocabulary_models.dart';

/// Public vocabulary access contract. Implementations are local-first: SQLite
/// answers immediately, the network is only consulted for missing words.
abstract interface class VocabularyRepository {
  /// Dataset + provenance information for the installed local database.
  Future<DatasetInfo> getDatasetInfo();

  /// Looks up a word by English lemma, curated id, or inflected form.
  /// Falls back to the Openjam API when [allowRemote] is true and the word is
  /// missing locally; successful remote results are cached for offline reuse.
  Future<VocabularyEntry?> lookup(String query, {bool allowRemote = true});

  Future<VocabularyEntry?> getById(String id);

  Future<List<VocabularyEntry>> search(
    String query, {
    SearchLanguage language = SearchLanguage.english,
    int limit = 30,
  });

  /// Words filtered by CEFR levels and app category labels, ordered by
  /// frequency. Excludes [excludeIds] (e.g. already mastered words).
  Future<List<VocabularyEntry>> getByLevels(
    List<String> levels, {
    List<String> categories = const [],
    int limit = 200,
    Set<String> excludeIds = const {},
  });

  Future<List<VocabularyEntry>> getRandom({
    String? level,
    String? category,
    int count = 20,
  });

  Future<List<VocabularyCategory>> getCategories();

  Future<List<VocabularyExpression>> getExpressions({
    String? level,
    int limit = 50,
  });

  /// All word items used by the game layer (curated + Openjam, one per word).
  Future<List<WordItem>> getGameWords();
}

/// Player-owned learning data. Stored separately from dictionary data so
/// vocabulary syncs never touch progress.
abstract interface class PlayerProgressRepository {
  Future<void> ensureSession(
    String sessionId, {
    required String gameType,
    String? stageId,
    DateTime? startedAt,
  });

  Future<void> recordAnswer({
    required String sessionId,
    String? wordId,
    String? senseId,
    String? selectedAnswer,
    String? correctAnswer,
    required bool isCorrect,
    int? responseTimeMs,
    DateTime? answeredAt,
  });

  Future<void> completeSession({
    required String sessionId,
    required int score,
    required int questionsAnswered,
    required int correctAnswers,
    required int incorrectAnswers,
    required bool victory,
    int? durationMs,
    DateTime? endedAt,
  });

  Future<void> setFavorite(String wordId, bool favorite);

  Future<bool> isFavorite(String wordId);

  Future<void> setSaved(String wordId, bool saved);

  Future<void> setNote(String wordId, String? note);

  Future<LearningProgressSnapshot?> getLearningProgress(String wordId);

  Future<Map<String, LearningProgressSnapshot>> getAllLearningProgress();

  Future<void> reportTranslation({
    required String senseId,
    String? meaning,
    String? comment,
  });
}

class LearningProgressSnapshot {
  const LearningProgressSnapshot({
    required this.wordId,
    required this.encounters,
    required this.attempts,
    required this.correctCount,
    required this.incorrectCount,
    required this.mastery,
    required this.repetitions,
    required this.intervalDays,
    required this.easeFactor,
    this.lastPlayedAt,
    this.lastCorrectAt,
    this.reviewDueAt,
  });

  final String wordId;
  final int encounters;
  final int attempts;
  final int correctCount;
  final int incorrectCount;
  final double mastery;
  final int repetitions;
  final int intervalDays;
  final double easeFactor;
  final DateTime? lastPlayedAt;
  final DateTime? lastCorrectAt;
  final DateTime? reviewDueAt;

  double get accuracy => attempts == 0 ? 0 : correctCount / attempts;
}
