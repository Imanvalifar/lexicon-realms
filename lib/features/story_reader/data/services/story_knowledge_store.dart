import 'dart:async';

import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';

import '../../domain/entities/reader_word_status.dart';
import '../datasources/local_story_data_source.dart';

/// App-wide, lemma-indexed vocabulary knowledge store.
///
/// Singleton (registered in GetIt): the same canonical lemma has the exact same
/// [ReaderWordStatus] in every story, on every paragraph, and across app
/// restarts. All reads via [statusFor] are O(1) memory lookups (never SQL).
class StoryKnowledgeStore {
  StoryKnowledgeStore({
    required LocalStoryDataSource local,
    PlayerProgressRepository? srsProgress,
  }) : _local = local,
       _srsProgress = srsProgress;

  final LocalStoryDataSource _local;
  final PlayerProgressRepository? _srsProgress;

  final Map<String, ReaderWordStatus> _statuses = <String, ReaderWordStatus>{};
  final Set<String> _loadedIds = <String>{};
  final Map<String, String> _lemmaNames = <String, String>{};

  final StreamController<String> _changes =
      StreamController<String>.broadcast();

  /// Emits the canonical `lemmaId` whenever its effective status changes.
  Stream<String> get changes => _changes.stream;

  ReaderWordStatus statusFor(String? lemmaId) {
    if (lemmaId == null || lemmaId.isEmpty) return ReaderWordStatus.unknown;
    return _statuses[lemmaId] ?? ReaderWordStatus.unknown;
  }

  /// Batch-loads uncached lemma IDs from SQLite in chunked queries and caches
  /// them. Only notifies once after the batch completes.
  Future<void> preload({
    required Iterable<String> lemmaIds,
    required Map<String, String> lemmaEnglishById,
  }) async {
    final missing = lemmaIds
        .where((id) => id.isNotEmpty && !_loadedIds.contains(id))
        .toSet()
        .toList();
    if (missing.isEmpty) return;
    _lemmaNames.addAll(lemmaEnglishById);
    final loaded = await _local.loadKnowledgeForLemmas(missing, _lemmaNames);
    for (final id in missing) {
      _loadedIds.add(id);
      final record = loaded[id];
      _statuses[id] = record?.status ?? ReaderWordStatus.unknown;
    }
    _changes.add('*'); // wildcard batch signal
  }

  Future<void> setExplicitStatus({
    required String lemmaId,
    required String lemmaEnglish,
    required ReaderWordStatus status,
  }) async {
    await _local.upsertExplicitStatus(
      lemmaId: lemmaId,
      lemmaEnglish: lemmaEnglish,
      status: status,
    );
    _statuses[lemmaId] = status;
    _loadedIds.add(lemmaId);
    _lemmaNames[lemmaId] = lemmaEnglish;
    _changes.add(lemmaId);
  }

  /// Clears explicit override so status derives again from SRS/game progress.
  Future<void> clearOverride({
    required String lemmaId,
    required String lemmaEnglish,
  }) async {
    await _local.clearExplicitOverride(lemmaId);
    final refreshed = await _local.loadKnowledgeForLemmas(
      [lemmaId],
      {lemmaId: lemmaEnglish},
    );
    _statuses[lemmaId] = refreshed[lemmaId]?.status ?? ReaderWordStatus.unknown;
    _changes.add(lemmaId);
  }

  Future<void> recordEncounter({
    required String lemmaId,
    required String lemmaEnglish,
  }) async {
    _lemmaNames[lemmaId] = lemmaEnglish;
    await _local.recordEncounter(lemmaId: lemmaId, lemmaEnglish: lemmaEnglish);
  }

  /// Records a self-review answer: updates local knowledge counters and also
  /// feeds the existing SRS/learning_progress store so game reviews and story
  /// reviews stay consistent.
  Future<void> recordReview({
    required String lemmaId,
    required String lemmaEnglish,
    required bool knewIt,
  }) async {
    final newStatus = knewIt
        ? ReaderWordStatus.known
        : ReaderWordStatus.learning;
    await _local.upsertExplicitStatus(
      lemmaId: lemmaId,
      lemmaEnglish: lemmaEnglish,
      status: newStatus,
      additionalCorrect: knewIt ? 1 : 0,
      additionalIncorrect: knewIt ? 0 : 1,
      incrementEncounters: 1,
    );
    final srs = _srsProgress;
    if (srs != null) {
      try {
        await srs.recordAnswer(
          sessionId: 'story_reader_review',
          wordId: lemmaId,
          selectedAnswer: knewIt ? lemmaEnglish : '',
          correctAnswer: lemmaEnglish,
          isCorrect: knewIt,
        );
      } catch (_) {
        // Reader knowledge persistence already succeeded; SRS sync is best-effort.
      }
    }
    _statuses[lemmaId] = newStatus;
    _loadedIds.add(lemmaId);
    _lemmaNames[lemmaId] = lemmaEnglish;
    _changes.add(lemmaId);
  }

  void dispose() {
    unawaited(_changes.close());
  }

  void invalidate() {
    _statuses.clear();
    _loadedIds.clear();
    _lemmaNames.clear();
    _changes.add('*');
  }
}
