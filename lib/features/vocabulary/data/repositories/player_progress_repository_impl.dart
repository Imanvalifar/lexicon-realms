import 'package:drift/drift.dart';

import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';
import 'package:lexicon_realms/features/srs/domain/services/sm2_scheduler.dart';

import '../../domain/repositories/vocabulary_repository.dart';
import '../database/app_database.dart';

/// Records player answers, sessions, favorites and spaced-repetition state in
/// the app-owned tables. The scheduling algorithm is the existing pure-Dart
/// [ReviewScheduler] (SM-2), kept independent from storage and UI.
final class PlayerProgressRepositoryImpl implements PlayerProgressRepository {
  PlayerProgressRepositoryImpl({
    required AppDatabase db,
    ReviewScheduler scheduler = const Sm2ReviewScheduler(),
    DateTime Function()? clock,
  }) : _db = db,
       _scheduler = scheduler,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final ReviewScheduler _scheduler;
  final DateTime Function() _clock;

  @override
  Future<void> ensureSession(
    String sessionId, {
    required String gameType,
    String? stageId,
    DateTime? startedAt,
  }) async {
    final start = (startedAt ?? _clock()).millisecondsSinceEpoch;
    await _db.customStatement(
      'INSERT OR IGNORE INTO game_sessions (id, game_type, stage_id, started_at) VALUES (?,?,?,?)',
      [sessionId, gameType, stageId, start],
    );
  }

  @override
  Future<void> recordAnswer({
    required String sessionId,
    String? wordId,
    String? senseId,
    String? selectedAnswer,
    String? correctAnswer,
    required bool isCorrect,
    int? responseTimeMs,
    DateTime? answeredAt,
  }) async {
    final now = answeredAt ?? _clock();
    final ts = now.millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db.customStatement(
        'INSERT OR IGNORE INTO game_sessions (id, game_type, started_at) VALUES (?,?,?)',
        [sessionId, 'unknown', ts],
      );
      await _db.customStatement(
        'INSERT INTO answer_history (session_id, word_id, sense_id, selected_answer, correct_answer, is_correct, response_time_ms, answered_at) '
        'VALUES (?,?,?,?,?,?,?,?)',
        [
          sessionId,
          wordId,
          senseId,
          selectedAnswer,
          correctAnswer,
          isCorrect ? 1 : 0,
          responseTimeMs,
          ts,
        ],
      );
      if (wordId != null && wordId.isNotEmpty) {
        await _updateLearningProgress(wordId, isCorrect: isCorrect, now: now);
      }
    });
  }

  Future<void> _updateLearningProgress(
    String wordId, {
    required bool isCorrect,
    required DateTime now,
  }) async {
    final row = await _db
        .customSelect(
          'SELECT * FROM learning_progress WHERE word_id = ?',
          variables: [Variable<String>(wordId)],
        )
        .getSingleOrNull();

    final existing = row == null
        ? null
        : LearningProgressSnapshot(
            wordId: wordId,
            encounters: row.read<int>('encounters'),
            attempts: row.read<int>('attempts'),
            correctCount: row.read<int>('correct_count'),
            incorrectCount: row.read<int>('incorrect_count'),
            mastery: row.read<double>('mastery'),
            repetitions: row.read<int>('repetitions'),
            intervalDays: row.read<int>('interval_days'),
            easeFactor: row.read<double>('ease_factor'),
            lastPlayedAt: _fromMs(row.readNullable<int>('last_played_at')),
            lastCorrectAt: _fromMs(row.readNullable<int>('last_correct_at')),
            reviewDueAt: _fromMs(row.readNullable<int>('review_due_at')),
          );

    final card = existing == null
        ? ReviewCard.initial(wordId, now: now)
        : ReviewCard(
            wordId: wordId,
            repetitions: existing.repetitions,
            easeFactor: existing.easeFactor,
            intervalDays: existing.intervalDays,
            dueDate: existing.reviewDueAt ?? now,
            lastReviewed: existing.lastPlayedAt,
            totalReviews: existing.attempts,
            totalCorrect: existing.correctCount,
          );
    final quality = isCorrect ? 4 : 1;
    final reviewed = _scheduler.review(card, quality: quality, now: now);

    final attempts = (existing?.attempts ?? 0) + 1;
    final correct = (existing?.correctCount ?? 0) + (isCorrect ? 1 : 0);
    final incorrect = (existing?.incorrectCount ?? 0) + (isCorrect ? 0 : 1);
    final ts = now.millisecondsSinceEpoch;

    await _db.customStatement(
      'INSERT INTO learning_progress (word_id, encounters, attempts, correct_count, incorrect_count, mastery, repetitions, '
      'interval_days, ease_factor, last_played_at, last_correct_at, review_due_at) VALUES (?,?,?,?,?,?,?,?,?,?,?,?) '
      'ON CONFLICT(word_id) DO UPDATE SET encounters=excluded.encounters, attempts=excluded.attempts, '
      'correct_count=excluded.correct_count, incorrect_count=excluded.incorrect_count, mastery=excluded.mastery, '
      'repetitions=excluded.repetitions, interval_days=excluded.interval_days, ease_factor=excluded.ease_factor, '
      'last_played_at=excluded.last_played_at, last_correct_at=COALESCE(excluded.last_correct_at, learning_progress.last_correct_at), '
      'review_due_at=excluded.review_due_at',
      [
        wordId,
        (existing?.encounters ?? 0) + 1,
        attempts,
        correct,
        incorrect,
        reviewed.mastery,
        reviewed.repetitions,
        reviewed.intervalDays,
        reviewed.easeFactor,
        ts,
        isCorrect ? ts : existing?.lastCorrectAt?.millisecondsSinceEpoch,
        reviewed.dueDate.millisecondsSinceEpoch,
      ],
    );
  }

  @override
  Future<void> completeSession({
    required String sessionId,
    required int score,
    required int questionsAnswered,
    required int correctAnswers,
    required int incorrectAnswers,
    required bool victory,
    int? durationMs,
    DateTime? endedAt,
  }) async {
    final end = (endedAt ?? _clock()).millisecondsSinceEpoch;
    await _db.customStatement(
      'INSERT INTO game_sessions (id, game_type, started_at, ended_at, duration_ms, score, questions_answered, correct_answers, incorrect_answers, victory) '
      'VALUES (?,?,?,?,?,?,?,?,?,?) ON CONFLICT(id) DO UPDATE SET ended_at=excluded.ended_at, duration_ms=excluded.duration_ms, '
      'score=excluded.score, questions_answered=excluded.questions_answered, correct_answers=excluded.correct_answers, '
      'incorrect_answers=excluded.incorrect_answers, victory=excluded.victory',
      [
        sessionId,
        'session',
        end - (durationMs ?? 0),
        end,
        durationMs,
        score,
        questionsAnswered,
        correctAnswers,
        incorrectAnswers,
        victory ? 1 : 0,
      ],
    );
  }

  @override
  Future<void> setFavorite(String wordId, bool favorite) async {
    final now = _clock().millisecondsSinceEpoch;
    await _db.customStatement(
      'INSERT INTO player_vocabulary (word_id, saved, favorite, created_at, updated_at) VALUES (?,?,?,?,?) '
      'ON CONFLICT(word_id) DO UPDATE SET favorite=excluded.favorite, updated_at=excluded.updated_at',
      [wordId, favorite ? 1 : 0, favorite ? 1 : 0, now, now],
    );
  }

  @override
  Future<bool> isFavorite(String wordId) async {
    final row = await _db
        .customSelect(
          'SELECT favorite FROM player_vocabulary WHERE word_id = ?',
          variables: [Variable<String>(wordId)],
        )
        .getSingleOrNull();
    return (row?.read<int>('favorite') ?? 0) == 1;
  }

  @override
  Future<void> setSaved(String wordId, bool saved) async {
    final now = _clock().millisecondsSinceEpoch;
    await _db.customStatement(
      'INSERT INTO player_vocabulary (word_id, saved, favorite, created_at, updated_at) VALUES (?,?,0,?,?) '
      'ON CONFLICT(word_id) DO UPDATE SET saved=excluded.saved, updated_at=excluded.updated_at',
      [wordId, saved ? 1 : 0, now, now],
    );
  }

  @override
  Future<void> setNote(String wordId, String? note) async {
    final now = _clock().millisecondsSinceEpoch;
    await _db.customStatement(
      'INSERT INTO player_vocabulary (word_id, saved, favorite, note, created_at, updated_at) VALUES (?,0,0,?,?,?) '
      'ON CONFLICT(word_id) DO UPDATE SET note=excluded.note, updated_at=excluded.updated_at',
      [wordId, note, now, now],
    );
  }

  @override
  Future<LearningProgressSnapshot?> getLearningProgress(String wordId) async {
    final row = await _db
        .customSelect(
          'SELECT * FROM learning_progress WHERE word_id = ?',
          variables: [Variable<String>(wordId)],
        )
        .getSingleOrNull();
    return row == null ? null : _mapProgress(row);
  }

  @override
  Future<Map<String, LearningProgressSnapshot>> getAllLearningProgress() async {
    final rows = await _db
        .customSelect('SELECT * FROM learning_progress')
        .get();
    return {for (final r in rows) r.read<String>('word_id'): _mapProgress(r)};
  }

  @override
  Future<void> reportTranslation({
    required String senseId,
    String? meaning,
    String? comment,
  }) async {
    await _db.customStatement(
      'INSERT INTO translation_reports (sense_id, meaning, comment, created_at) VALUES (?,?,?,?)',
      [senseId, meaning, comment, _clock().millisecondsSinceEpoch],
    );
  }

  LearningProgressSnapshot _mapProgress(QueryRow row) =>
      LearningProgressSnapshot(
        wordId: row.read<String>('word_id'),
        encounters: row.read<int>('encounters'),
        attempts: row.read<int>('attempts'),
        correctCount: row.read<int>('correct_count'),
        incorrectCount: row.read<int>('incorrect_count'),
        mastery: row.read<double>('mastery'),
        repetitions: row.read<int>('repetitions'),
        intervalDays: row.read<int>('interval_days'),
        easeFactor: row.read<double>('ease_factor'),
        lastPlayedAt: _fromMs(row.readNullable<int>('last_played_at')),
        lastCorrectAt: _fromMs(row.readNullable<int>('last_correct_at')),
        reviewDueAt: _fromMs(row.readNullable<int>('review_due_at')),
      );

  static DateTime? _fromMs(int? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
}
