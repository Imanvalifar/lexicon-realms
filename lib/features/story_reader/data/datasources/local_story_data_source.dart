import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import '../../domain/entities/reader_word_status.dart';
import '../../domain/entities/story_models.dart';

/// SQLite persistence for stories, cached tokens and player word knowledge.
///
/// Uses idempotent `CREATE TABLE IF NOT EXISTS` DDL executed once per database
/// instance so it works identically on pre-seeded offline databases, in-memory
/// test databases and after online dictionary table swaps (which never touch
/// these app-owned tables).
final class LocalStoryDataSource {
  LocalStoryDataSource(this._db);

  final AppDatabase _db;
  static final Set<AppDatabase> _initializedDbs = <AppDatabase>{};

  Future<void> ensureTables() async {
    if (_initializedDbs.contains(_db)) return;
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS reader_stories (
        uid TEXT PRIMARY KEY,
        provider TEXT NOT NULL,
        source_id TEXT NOT NULL,
        title TEXT NOT NULL,
        level TEXT NOT NULL DEFAULT '',
        author TEXT NOT NULL DEFAULT '',
        illustrator TEXT NOT NULL DEFAULT '',
        narrator TEXT,
        license_json TEXT NOT NULL,
        source_url TEXT NOT NULL,
        markdown_url TEXT NOT NULL,
        bundled INTEGER NOT NULL DEFAULT 0,
        audio_bundled INTEGER NOT NULL DEFAULT 0,
        audio_downloaded INTEGER NOT NULL DEFAULT 0,
        downloaded_at INTEGER,
        updated_at INTEGER NOT NULL
      )
    ''');
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS reader_sections (
        story_uid TEXT NOT NULL,
        id TEXT NOT NULL,
        idx INTEGER NOT NULL,
        text TEXT NOT NULL,
        tokens_json TEXT NOT NULL,
        bundled_audio TEXT,
        local_audio_path TEXT,
        remote_audio_url TEXT,
        timings_json TEXT,
        PRIMARY KEY (story_uid, id)
      )
    ''');
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_reader_sections_story ON reader_sections(story_uid, idx)',
    );
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS reader_word_knowledge (
        lemma_id TEXT PRIMARY KEY,
        lemma_english TEXT NOT NULL,
        override_status TEXT,
        first_encountered_at INTEGER NOT NULL,
        last_reviewed_at INTEGER,
        encounters INTEGER NOT NULL DEFAULT 0,
        correct_count INTEGER NOT NULL DEFAULT 0,
        incorrect_count INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL
      )
    ''');
    _initializedDbs.add(_db);
  }

  AppDatabase get database => _db;

  /// Saves (upserts) a story's metadata and pre-tokenized sections in one
  /// transaction. Knowledge records in `reader_word_knowledge` are never touched.
  Future<void> saveStory({
    required StorySummary summary,
    required List<TokenizedSection> tokenized,
  }) async {
    await ensureTables();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      await _db.customStatement(
        'INSERT INTO reader_stories (uid, provider, source_id, title, level, author, illustrator, narrator, '
        'license_json, source_url, markdown_url, bundled, audio_bundled, audio_downloaded, downloaded_at, updated_at) '
        'VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?) '
        'ON CONFLICT(uid) DO UPDATE SET title=excluded.title, level=excluded.level, author=excluded.author, '
        'illustrator=excluded.illustrator, narrator=COALESCE(excluded.narrator, reader_stories.narrator), '
        'license_json=excluded.license_json, markdown_url=excluded.markdown_url, bundled=excluded.bundled, '
        'audio_bundled=MAX(reader_stories.audio_bundled, excluded.audio_bundled), updated_at=excluded.updated_at',
        [
          summary.uid,
          summary.provider.wireName,
          summary.sourceId,
          summary.title,
          summary.level,
          summary.author,
          summary.illustrator,
          summary.narrator,
          json.encode(summary.license.toJson()),
          summary.sourceUrl,
          summary.markdownUrl,
          summary.bundled ? 1 : 0,
          summary.sectionAudioBundled ? 1 : 0,
          summary.audioDownloaded ? 1 : 0,
          now,
          now,
        ],
      );
      for (final ts in tokenized) {
        final s = ts.section;
        await _db.customStatement(
          'INSERT INTO reader_sections (story_uid, id, idx, text, tokens_json, bundled_audio, local_audio_path, remote_audio_url, timings_json) '
          'VALUES (?,?,?,?,?,?,?,?,?) '
          'ON CONFLICT(story_uid, id) DO UPDATE SET text=excluded.text, tokens_json=excluded.tokens_json, '
          'bundled_audio=COALESCE(excluded.bundled_audio, reader_sections.bundled_audio), '
          'remote_audio_url=COALESCE(excluded.remote_audio_url, reader_sections.remote_audio_url), '
          'timings_json=COALESCE(excluded.timings_json, reader_sections.timings_json)',
          [
            summary.uid,
            s.id,
            s.index,
            s.text,
            json.encode([for (final t in ts.tokens) t.toJson()]),
            s.bundledAudioAsset,
            s.localAudioPath,
            s.remoteAudioUrl,
            s.timings == null
                ? null
                : json.encode([for (final t in s.timings!) t.toJson()]),
          ],
        );
      }
    });
  }

  static final Set<AppDatabase> _purgedLegacyDbs = <AppDatabase>{};

  /// One-time cleanup of stories auto-imported by earlier bundled builds so
  /// no pre-bundled offline data remains on devices. Keeps vocabulary knowledge.
  Future<void> purgeLegacyBundledStories() async {
    if (_purgedLegacyDbs.contains(_db)) return;
    await ensureTables();
    await _db.customStatement(
      'DELETE FROM reader_sections WHERE story_uid IN (SELECT uid FROM reader_stories WHERE bundled = 1)',
    );
    await _db.customStatement('DELETE FROM reader_stories WHERE bundled = 1');
    _purgedLegacyDbs.add(_db);
  }

  Future<bool> isStorySaved(String uid) async {
    await ensureTables();
    final row = await _db
        .customSelect(
          'SELECT uid FROM reader_stories WHERE uid = ? LIMIT 1',
          variables: [Variable<String>(uid)],
        )
        .getSingleOrNull();
    return row != null;
  }

  Future<List<StorySummary>> listSavedStories() async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT s.*, COUNT(t.id) AS sections, COALESCE(SUM(length(CAST(t.text AS BLOB))),0) AS bytes '
          'FROM reader_stories s LEFT JOIN reader_sections t ON s.uid=t.story_uid '
          'GROUP BY s.uid ORDER BY s.bundled DESC, s.updated_at DESC',
        )
        .get();
    return [for (final r in rows) _summaryFromRow(r)];
  }

  Future<({StoryContent content, List<TokenizedSection> tokenized})?> getStory(
    String uid,
  ) async {
    await ensureTables();
    final row = await _db
        .customSelect(
          'SELECT * FROM reader_stories WHERE uid = ?',
          variables: [Variable<String>(uid)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    final secRows = await _db
        .customSelect(
          'SELECT * FROM reader_sections WHERE story_uid = ? ORDER BY idx ASC',
          variables: [Variable<String>(uid)],
        )
        .get();
    final tokenized = <TokenizedSection>[];
    for (final sr in secRows) {
      final tJson =
          json.decode(sr.read<String>('tokens_json')) as List<dynamic>;
      final tokens = [
        for (final e in tJson) StoryToken.fromJson(e as Map<String, dynamic>),
      ];
      tokenized.add(
        TokenizedSection(section: _sectionFromRow(sr), tokens: tokens),
      );
    }
    final summary = _summaryFromRow(row, sectionCount: tokenized.length);
    return (
      content: StoryContent(
        summary: summary,
        sections: [for (final t in tokenized) t.section],
      ),
      tokenized: tokenized,
    );
  }

  Future<void> updateSectionAudioPath({
    required String storyUid,
    required String sectionId,
    required String localAudioPath,
  }) async {
    await ensureTables();
    await _db.customStatement(
      'UPDATE reader_sections SET local_audio_path = ? WHERE story_uid = ? AND id = ?',
      [localAudioPath, storyUid, sectionId],
    );
  }

  Future<void> markAudioDownloaded(String storyUid, bool downloaded) async {
    await ensureTables();
    await _db.customStatement(
      'UPDATE reader_stories SET audio_downloaded = ?, updated_at = ? WHERE uid = ?',
      [downloaded ? 1 : 0, DateTime.now().millisecondsSinceEpoch, storyUid],
    );
  }

  Future<void> removeDownloadedStory(String uid) async {
    await ensureTables();
    final s = await getStory(uid);
    if (s != null) {
      for (final sec in s.content.sections) {
        final p = sec.localAudioPath;
        if (!kIsWeb && p != null && p.isNotEmpty) {
          try {
            // Delete downloaded MP3 files only (bundled assets are never files).
            final file = File(p);
            if (file.existsSync()) {
              file.deleteSync();
            }
          } catch (_) {}
        }
      }
    }
    await _db.customStatement(
      'DELETE FROM reader_sections WHERE story_uid = ?',
      [uid],
    );
    await _db.customStatement('DELETE FROM reader_stories WHERE uid = ?', [
      uid,
    ]);
  }

  /// Deletes all downloaded story rows, sections and local audio files.
  Future<void> clearAllDownloadedStories() async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT local_audio_path FROM reader_sections WHERE local_audio_path IS NOT NULL',
        )
        .get();
    for (final r in rows) {
      final path = r.readNullable<String>('local_audio_path');
      if (!kIsWeb && path != null && path.isNotEmpty) {
        try {
          final f = File(path);
          if (f.existsSync()) {
            f.deleteSync();
          }
        } catch (_) {}
      }
    }
    await _db.customStatement('DELETE FROM reader_sections');
    await _db.customStatement('DELETE FROM reader_stories');
  }

  StorySummary _summaryFromRow(QueryRow r, {int? sectionCount}) {
    return StorySummary(
      uid: r.read<String>('uid'),
      provider: StoryProvider.fromWireName(r.read<String>('provider')),
      sourceId: r.read<String>('source_id'),
      title: r.read<String>('title'),
      level: r.read<String>('level'),
      author: r.read<String>('author'),
      illustrator: r.read<String>('illustrator'),
      narrator: r.readNullable<String>('narrator'),
      license: StoryLicense.fromJson(
        json.decode(r.read<String>('license_json')) as Map<String, dynamic>,
      ),
      sourceUrl: r.read<String>('source_url'),
      markdownUrl: r.read<String>('markdown_url'),
      bundled: r.read<int>('bundled') == 1,
      sectionCount: sectionCount ?? r.read<int>('sections'),
      textBytes: r.data['bytes'] as int? ?? 0,
      sectionAudioBundled: r.read<int>('audio_bundled') == 1,
      audioDownloaded: r.read<int>('audio_downloaded') == 1,
    );
  }

  StorySection _sectionFromRow(QueryRow r) {
    final tJson = r.readNullable<String>('timings_json');
    return StorySection(
      id: r.read<String>('id'),
      index: r.read<int>('idx'),
      text: r.read<String>('text'),
      bundledAudioAsset: r.readNullable<String>('bundled_audio'),
      localAudioPath: r.readNullable<String>('local_audio_path'),
      remoteAudioUrl: r.readNullable<String>('remote_audio_url'),
      timings: tJson == null
          ? null
          : [
              for (final e in json.decode(tJson) as List<dynamic>)
                WordTiming.fromJson(e as Map<String, dynamic>),
            ],
    );
  }

  // ---------------------------------------------------------------------------
  // Knowledge persistence
  // ---------------------------------------------------------------------------

  static const _chunkSize = 400;

  /// Loads explicit knowledge rows and merges game/SRS `learning_progress`
  /// (matching both `words.id` and `words.curated_id`) for the given lemma IDs.
  /// Only uncached lemma IDs should be passed by callers. Returns one resolved
  /// [ReaderWordKnowledge] per lemma that has persisted data.
  Future<Map<String, ReaderWordKnowledge>> loadKnowledgeForLemmas(
    Iterable<String> lemmaIds,
    Map<String, String> lemmaEnglishById,
  ) async {
    await ensureTables();
    final ids = lemmaIds.toSet().toList();
    final result = <String, ReaderWordKnowledge>{};
    for (var start = 0; start < ids.length; start += _chunkSize) {
      final chunk = ids.sublist(
        start,
        start + _chunkSize > ids.length ? ids.length : start + _chunkSize,
      );
      final placeholders = List.filled(chunk.length, '?').join(',');
      final vars = [for (final id in chunk) Variable<String>(id)];

      final kRows = await _db
          .customSelect(
            'SELECT * FROM reader_word_knowledge WHERE lemma_id IN ($placeholders)',
            variables: vars,
          )
          .get();
      final knowledgeRows = {
        for (final r in kRows) r.read<String>('lemma_id'): r,
      };

      // Merge SRS progress where stored under dictionary UUID or curated ID.
      final progressByLemma =
          <String, ({int attempts, int correct, double mastery})>{};
      final pRows = await _db
          .customSelect(
            'SELECT w.id AS lemma_id, lp.attempts AS attempts, lp.correct_count AS correct, lp.mastery AS mastery '
            'FROM words w JOIN learning_progress lp ON lp.word_id = w.id '
            'OR (w.curated_id IS NOT NULL AND lp.word_id = w.curated_id) '
            'WHERE w.id IN ($placeholders)',
            variables: vars,
          )
          .get();
      for (final pr in pRows) {
        final lid = pr.read<String>('lemma_id');
        final attempts = pr.read<int>('attempts');
        final correct = pr.read<int>('correct');
        final mastery = pr.read<double>('mastery');
        final prev = progressByLemma[lid];
        progressByLemma[lid] = (
          attempts: (prev?.attempts ?? 0) + attempts,
          correct: (prev?.correct ?? 0) + correct,
          mastery: (mastery > (prev?.mastery ?? 0))
              ? mastery
              : (prev?.mastery ?? 0),
        );
      }

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      for (final id in chunk) {
        final kr = knowledgeRows[id];
        final prog = progressByLemma[id];
        if (kr == null && prog == null) {
          continue; // Never encountered -> default unknown.
        }
        final overrideRaw = kr?.readNullable<String>('override_status');
        final explicitStatus = overrideRaw == null
            ? null
            : ReaderWordStatus.fromWireName(overrideRaw);
        final status = ReaderWordKnowledge.deriveStatus(
          explicitStatus: explicitStatus,
          attempts: prog?.attempts ?? 0,
          mastery: prog?.mastery ?? 0,
          correctCount: prog?.correct ?? (kr?.read<int>('correct_count') ?? 0),
        );
        final lemmaEnglish = kr != null
            ? kr.read<String>('lemma_english')
            : (lemmaEnglishById[id] ?? '');
        final firstMs = kr?.read<int>('first_encountered_at') ?? nowMs;
        final lastMs = kr?.readNullable<int>('last_reviewed_at');
        result[id] = ReaderWordKnowledge(
          lemmaId: id,
          lemma: lemmaEnglish,
          status: status,
          explicit: explicitStatus != null,
          firstEncounteredAt: DateTime.fromMillisecondsSinceEpoch(firstMs),
          lastReviewedAt: lastMs == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(lastMs),
          encounters: kr?.read<int>('encounters') ?? 0,
          correctCount: kr?.read<int>('correct_count') ?? 0,
          incorrectCount: kr?.read<int>('incorrect_count') ?? 0,
        );
      }
    }
    return result;
  }

  Future<void> upsertExplicitStatus({
    required String lemmaId,
    required String lemmaEnglish,
    required ReaderWordStatus status,
    int? additionalCorrect,
    int? additionalIncorrect,
    int incrementEncounters = 0,
  }) async {
    await ensureTables();
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await _db
        .customSelect(
          'SELECT * FROM reader_word_knowledge WHERE lemma_id = ?',
          variables: [Variable<String>(lemmaId)],
        )
        .getSingleOrNull();
    final firstMs = existing?.read<int>('first_encountered_at') ?? now;
    final encounters =
        (existing?.read<int>('encounters') ?? 0) + incrementEncounters;
    final correct =
        (existing?.read<int>('correct_count') ?? 0) + (additionalCorrect ?? 0);
    final incorrect =
        (existing?.read<int>('incorrect_count') ?? 0) +
        (additionalIncorrect ?? 0);

    await _db.customStatement(
      'INSERT INTO reader_word_knowledge (lemma_id, lemma_english, override_status, first_encountered_at, '
      'last_reviewed_at, encounters, correct_count, incorrect_count, updated_at) VALUES (?,?,?,?,?,?,?,?,?) '
      'ON CONFLICT(lemma_id) DO UPDATE SET lemma_english=excluded.lemma_english, '
      'override_status=excluded.override_status, last_reviewed_at=excluded.last_reviewed_at, '
      'encounters=excluded.encounters, correct_count=excluded.correct_count, '
      'incorrect_count=excluded.incorrect_count, updated_at=excluded.updated_at',
      [
        lemmaId,
        lemmaEnglish,
        status.wireName,
        firstMs,
        now,
        encounters,
        correct,
        incorrect,
        now,
      ],
    );
  }

  /// Removes an explicit override so derived status applies again.
  Future<void> clearExplicitOverride(String lemmaId) async {
    await ensureTables();
    await _db.customStatement(
      'UPDATE reader_word_knowledge SET override_status = NULL WHERE lemma_id = ?',
      [lemmaId],
    );
  }

  /// Increments encounter counters without changing explicit knowledge status.
  Future<void> recordEncounter({
    required String lemmaId,
    required String lemmaEnglish,
  }) async {
    await ensureTables();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customStatement(
      'INSERT INTO reader_word_knowledge (lemma_id, lemma_english, override_status, first_encountered_at, '
      'last_reviewed_at, encounters, correct_count, incorrect_count, updated_at) VALUES (?,?,NULL,?,NULL,1,0,0,?) '
      'ON CONFLICT(lemma_id) DO UPDATE SET encounters = reader_word_knowledge.encounters + 1, '
      'lemma_english=excluded.lemma_english, updated_at=excluded.updated_at',
      [lemmaId, lemmaEnglish, now, now],
    );
  }
}
