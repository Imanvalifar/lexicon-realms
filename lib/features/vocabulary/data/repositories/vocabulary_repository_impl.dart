import 'dart:async';

import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

import '../../domain/entities/vocabulary_models.dart';
import '../../domain/repositories/vocabulary_repository.dart';
import '../datasources/local_vocabulary_data_source.dart';
import '../datasources/openjam_parser.dart';
import '../datasources/remote_vocabulary_data_source.dart';

/// Local-first vocabulary repository.
///
/// Reads always hit SQLite first. The Openjam API is consulted only when a
/// requested word is missing locally (and [allowRemote] is true); fetched words
/// are persisted so they keep working offline. Simultaneous lookups of the same
/// missing word share a single in-flight request.
final class VocabularyRepositoryImpl implements VocabularyRepository {
  VocabularyRepositoryImpl({
    required LocalVocabularyDataSource local,
    RemoteVocabularyDataSource? remote,
  }) : _local = local,
       _remote = remote;

  final LocalVocabularyDataSource _local;
  final RemoteVocabularyDataSource? _remote;
  final Map<String, Future<VocabularyEntry?>> _inflight = {};

  LocalVocabularyDataSource get local => _local;

  RemoteVocabularyDataSource? get remote => _remote;

  @override
  Future<DatasetInfo> getDatasetInfo() => _local.getDatasetInfo();

  @override
  Future<VocabularyEntry?> getById(String id) => _local.getById(id);

  @override
  Future<VocabularyEntry?> lookup(
    String query, {
    bool allowRemote = true,
  }) async {
    final localHit = await _local.lookup(query);
    if (localHit != null) return localHit;
    if (!allowRemote || _remote == null) return null;

    final key = query.trim().toLowerCase();
    if (key.isEmpty) return null;
    var future = _inflight[key];
    if (future == null) {
      // Stored for concurrent callers and awaited below in this method.
      // ignore: unawaited_futures
      future = _fetchRemote(key);
      _inflight[key] = future;
    }
    try {
      return await future;
    } finally {
      _inflight.remove(key)?.ignore();
    }
  }

  Future<VocabularyEntry?> _fetchRemote(String query) async {
    try {
      final json = await _remote!.fetchWord(query);
      final entry = OpenjamParser.parseWord(json);
      await _local.cacheEntry(entry);
      // Re-read from SQLite so the returned entry has the canonical app id and
      // the same hydration path as local rows.
      return await _local.lookup(entry.english) ?? entry;
    } on RemoteApiException {
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<List<VocabularyEntry>> search(
    String query, {
    SearchLanguage language = SearchLanguage.english,
    int limit = 30,
  }) async {
    final localHits = language == SearchLanguage.persian
        ? await _local.searchPersian(query, limit)
        : await _local.searchEnglish(query, limit);
    if (localHits.isNotEmpty || _remote == null) return localHits;

    try {
      final json = await _remote.search(
        query: query,
        from: language == SearchLanguage.persian ? 'fa' : 'en',
        mode: language == SearchLanguage.persian ? 'contains' : 'prefix',
        limit: limit,
      );
      return OpenjamParser.parseSearchResults(json);
    } on RemoteApiException {
      return localHits;
    }
  }

  @override
  Future<List<VocabularyEntry>> getByLevels(
    List<String> levels, {
    List<String> categories = const [],
    int limit = 200,
    Set<String> excludeIds = const {},
  }) => _local.getByLevels(
    levels,
    categories: categories,
    limit: limit,
    excludeIds: excludeIds,
  );

  @override
  Future<List<VocabularyEntry>> getRandom({
    String? level,
    String? category,
    int count = 20,
  }) => _local.getRandom(level: level, category: category, count: count);

  @override
  Future<List<VocabularyCategory>> getCategories() => _local.getCategories();

  @override
  Future<List<VocabularyExpression>> getExpressions({
    String? level,
    int limit = 50,
  }) => _local.getExpressions(level: level, limit: limit);

  @override
  Future<List<WordItem>> getGameWords() => _local.getGameWordItems();
}
