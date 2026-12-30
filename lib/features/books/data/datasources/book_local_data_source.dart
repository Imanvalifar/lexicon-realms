import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import '../../domain/entities/book_models.dart';

/// SQLite persistence for real book catalog metadata, downloaded text, cached
/// token mappings, chapter audio paths and playback positions.
///
/// Tables are created idempotently (`CREATE TABLE IF NOT EXISTS`) so they work
/// on both pre-seeded offline databases and in-memory test databases without
/// modifying Drift's generated schema classes.
class BookLocalDataSource {
  BookLocalDataSource(this._db);

  final AppDatabase _db;
  static final Set<AppDatabase> _initialized = <AppDatabase>{};

  Future<void> ensureTables() async {
    if (_initialized.contains(_db)) return;
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS book_api_cache (
        cache_key TEXT PRIMARY KEY,
        provider TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        fetched_at INTEGER NOT NULL
      )
    ''');
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS books (
        uid TEXT PRIMARY KEY,
        gutenberg_id TEXT,
        librivox_id TEXT,
        title TEXT NOT NULL,
        authors_json TEXT NOT NULL DEFAULT '[]',
        reader TEXT NOT NULL DEFAULT '',
        recording_url TEXT NOT NULL DEFAULT '',
        source_text_url TEXT NOT NULL DEFAULT '',
        cover_url TEXT NOT NULL DEFAULT '',
        copyright_status TEXT NOT NULL DEFAULT '',
        attribution TEXT NOT NULL DEFAULT '',
        license_status TEXT NOT NULL DEFAULT '',
        match_score REAL NOT NULL DEFAULT 0,
        match_reasons_json TEXT NOT NULL DEFAULT '[]',
        edition_warning TEXT,
        matched_by_text_source INTEGER NOT NULL DEFAULT 0,
        chapter_compatibility REAL,
        source_providers_json TEXT NOT NULL DEFAULT '[]',
        text_downloaded INTEGER NOT NULL DEFAULT 0,
        text_format TEXT,
        downloaded_at INTEGER,
        updated_at INTEGER NOT NULL
      )
    ''');
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_gutenberg ON books(gutenberg_id)',
    );
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_books_librivox ON books(librivox_id)',
    );
    await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS book_chapters (
        book_uid TEXT NOT NULL,
        chapter_uid TEXT NOT NULL,
        chapter_number INTEGER NOT NULL,
        title TEXT NOT NULL DEFAULT '',
        audio_url TEXT NOT NULL DEFAULT '',
        duration_seconds INTEGER,
        readers_json TEXT NOT NULL DEFAULT '[]',
        text_title TEXT,
        text_content TEXT,
        tokens_json TEXT,
        local_audio_path TEXT,
        downloaded_bytes INTEGER NOT NULL DEFAULT 0,
        playback_position_ms INTEGER NOT NULL DEFAULT 0,
        updated_at INTEGER NOT NULL,
        PRIMARY KEY (book_uid, chapter_uid)
      )
    ''');
    await _db.customStatement(
      'CREATE INDEX IF NOT EXISTS idx_book_chapters_order ON book_chapters(book_uid, chapter_number)',
    );
    await _db.customStatement(
      'CREATE TABLE IF NOT EXISTS book_descriptions (uid TEXT PRIMARY KEY, description TEXT, subjects TEXT NOT NULL)',
    );
    _initialized.add(_db);
  }

  // ---------------------------------------------------------------------------
  // API metadata caching (avoid excessive requests)
  // ---------------------------------------------------------------------------

  Future<void> cacheApiResponse(
    String key, {
    required String provider,
    required String payloadJson,
  }) async {
    await ensureTables();
    await _db.customStatement(
      'INSERT INTO book_api_cache (cache_key, provider, payload_json, fetched_at) '
      'VALUES (?,?,?,?) ON CONFLICT(cache_key) DO UPDATE SET '
      'provider=excluded.provider, payload_json=excluded.payload_json, fetched_at=excluded.fetched_at',
      [key, provider, payloadJson, DateTime.now().millisecondsSinceEpoch],
    );
  }

  Future<String?> getCachedApiResponse(
    String key, {
    Duration maxAge = const Duration(hours: 12),
  }) async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT payload_json, fetched_at FROM book_api_cache WHERE cache_key = ?',
          variables: [Variable<String>(key)],
        )
        .get();
    if (rows.isEmpty) return null;
    final age =
        DateTime.now().millisecondsSinceEpoch -
        rows.first.read<int>('fetched_at');
    if (age > maxAge.inMilliseconds) return null;
    return rows.first.read<String>('payload_json');
  }

  Future<void> clearApiCache() async {
    await ensureTables();
    await _db.customStatement('DELETE FROM book_api_cache');
  }

  // ---------------------------------------------------------------------------
  // Books & chapters
  // ---------------------------------------------------------------------------

  String _chapterUid(String bookUid, int chapterNumber) =>
      '$bookUid:c$chapterNumber';

  Future<void> saveMatchedBooks(List<MatchedBook> books) async {
    await ensureTables();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      for (final b in books) {
        if (b.description != null || b.subjects.isNotEmpty) {
          await _db.customStatement(
            'INSERT OR REPLACE INTO book_descriptions VALUES(?,?,?)',
            [b.uid, b.description, jsonEncode(b.subjects)],
          );
        }
        await _db.customStatement(
          'INSERT INTO books (uid, gutenberg_id, librivox_id, title, authors_json, reader, '
          'recording_url, source_text_url, cover_url, copyright_status, attribution, license_status, '
          'match_score, match_reasons_json, edition_warning, matched_by_text_source, '
          'chapter_compatibility, source_providers_json, text_downloaded, text_format, downloaded_at, updated_at) '
          'VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?) '
          'ON CONFLICT(uid) DO UPDATE SET '
          "title=CASE WHEN excluded.title IS NOT NULL AND excluded.title != '' AND excluded.title != 'Untitled' THEN excluded.title ELSE books.title END, "
          "authors_json=CASE WHEN excluded.authors_json != '[]' THEN excluded.authors_json ELSE books.authors_json END, "
          "reader=CASE WHEN excluded.reader != '' THEN excluded.reader ELSE books.reader END, "
          'recording_url=CASE WHEN excluded.recording_url != \'\' THEN excluded.recording_url ELSE books.recording_url END, '
          'source_text_url=CASE WHEN excluded.source_text_url != \'\' THEN excluded.source_text_url ELSE books.source_text_url END, '
          'cover_url=COALESCE(excluded.cover_url, books.cover_url), '
          'copyright_status=excluded.copyright_status, attribution=excluded.attribution, '
          'license_status=excluded.license_status, match_score=excluded.match_score, '
          'match_reasons_json=excluded.match_reasons_json, edition_warning=excluded.edition_warning, '
          'matched_by_text_source=excluded.matched_by_text_source, '
          'chapter_compatibility=excluded.chapter_compatibility, '
          'source_providers_json=excluded.source_providers_json, updated_at=excluded.updated_at',
          [
            b.uid,
            b.gutenbergId,
            b.librivoxId,
            b.title,
            json.encode([
              for (final a
                  in (b.gutenbergBook?.authors ??
                      b.librivoxBook?.authors ??
                      [
                        if (b.legal.author.trim().isNotEmpty)
                          BookAuthor(name: b.legal.author),
                      ]))
                BookAuthorJson(a).toSimpleJson(),
            ]),
            b.librivoxBook?.readerLine ?? '',
            b.legal.recordingUrl,
            b.legal.sourceTextUrl,
            b.coverUrl ?? '',
            b.legal.copyrightStatus,
            b.legal.attribution,
            b.legal.licenseVerificationStatus.name,
            b.score,
            json.encode(b.matchReasons),
            b.editionWarning,
            b.matchedByTextSource ? 1 : 0,
            b.chapterCompatibilityScore,
            json.encode(b.legal.sourceProviders),
            b.textDownloaded ? 1 : 0,
            b.textFormat,
            b.downloadedAt?.millisecondsSinceEpoch,
            now,
          ],
        );
        for (final ch in b.chapters) {
          await _upsertChapterRow(b.uid, ch, now);
        }
      }
    });
  }

  Future<void> _upsertChapterRow(
    String bookUid,
    LibriVoxChapter ch,
    int now,
  ) async {
    final cuid = _chapterUid(bookUid, ch.number);
    await _db.customStatement(
      'INSERT INTO book_chapters (book_uid, chapter_uid, chapter_number, title, audio_url, '
      'duration_seconds, readers_json, updated_at) VALUES (?,?,?,?,?,?,?,?) '
      'ON CONFLICT(book_uid, chapter_uid) DO UPDATE SET '
      "title=CASE WHEN excluded.title != '' THEN excluded.title ELSE book_chapters.title END, "
      'audio_url=COALESCE(NULLIF(excluded.audio_url, \'\'), book_chapters.audio_url), '
      'duration_seconds=COALESCE(excluded.duration_seconds, book_chapters.duration_seconds), '
      "readers_json=CASE WHEN excluded.readers_json != '[]' THEN excluded.readers_json ELSE book_chapters.readers_json END, "
      'updated_at=excluded.updated_at',
      [
        bookUid,
        cuid,
        ch.number,
        ch.title,
        ch.listenUrl,
        ch.durationSeconds,
        json.encode(ch.readers),
        now,
      ],
    );
  }

  /// Upserts chapter tracks ONLY — never overwrites book title/legal metadata.
  Future<void> saveChapters(
    String bookUid,
    List<LibriVoxChapter> chapters,
  ) async {
    await ensureTables();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      for (final ch in chapters) {
        await _upsertChapterRow(bookUid, ch, now);
      }
    });
  }

  /// True if at least one chapter row actually has non-empty downloaded text.
  Future<bool> hasChapterTexts(String bookUid) async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM book_chapters '
          'WHERE book_uid = ? AND text_content IS NOT NULL AND text_content != \'\'',
          variables: [Variable<String>(bookUid)],
        )
        .get();
    return (rows.first.read<int>('c')) > 0;
  }

  List<LibriVoxChapter> _readChapters(QueryRow bookRow, List<QueryRow> rows) {
    return [
      for (final r in rows)
        LibriVoxChapter(
          id: r.read<String>('chapter_uid'),
          number: r.read<int>('chapter_number'),
          title: r.read<String>('title'),
          listenUrl: r.read<String>('audio_url'),
          durationSeconds: r.readNullable<int>('duration_seconds'),
          readers: (json.decode(
            r.read<String>('readers_json'),
          ) as List<dynamic>).map((e) => e.toString()).toList(),
          localAudioPath: r.readNullable<String>('local_audio_path'),
          downloadedBytes: r.read<int>('downloaded_bytes'),
          playbackPositionMs: r.read<int>('playback_position_ms'),
          textTitle: r.readNullable<String>('text_title'),
          textBytes: r.read<int>('text_bytes'),
        ),
    ];
  }

  MatchedBook _readBook(QueryRow r, List<LibriVoxChapter> chapters) {
    final providers = (json.decode(
      r.read<String>('source_providers_json'),
    ) as List<dynamic>).map((e) => e.toString()).toList();
    final authors =
        (json.decode(r.read<String>('authors_json')) as List<dynamic>)
            .whereType<Map<String, dynamic>>()
            .map(BookAuthor.fromJson)
            .toList();
    return MatchedBook(
      uid: r.read<String>('uid'),
      gutenbergId: r.readNullable<String>('gutenberg_id'),
      librivoxId: r.readNullable<String>('librivox_id'),
      score: r.read<double>('match_score'),
      description: r.readNullable<String>('description'),
      subjects: (jsonDecode(r.readNullable<String>('subjects') ?? '[]') as List)
          .cast<String>(),
      matchReasons: (json.decode(
        r.read<String>('match_reasons_json'),
      ) as List<dynamic>).map((e) => e.toString()).toList(),
      editionWarning: r.readNullable<String>('edition_warning'),
      matchedByTextSource: r.read<int>('matched_by_text_source') == 1,
      chapterCompatibilityScore: r.readNullable<double>(
        'chapter_compatibility',
      ),
      chapters: chapters,
      textDownloaded: r.read<int>('text_downloaded') == 1,
      textFormat: r.readNullable<String>('text_format'),
      downloadedAt: r.readNullable<int>('downloaded_at') == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(r.read<int>('downloaded_at')),
      legal: BookLegalMetadata(
        sourceProviders: providers,
        originalTitle: r.read<String>('title'),
        author: authors.map((a) => a.displayName).join(', '),
        reader: r.read<String>('reader'),
        recordingUrl: r.read<String>('recording_url'),
        sourceTextUrl: r.read<String>('source_text_url'),
        copyrightStatus: r.read<String>('copyright_status'),
        attribution: r.read<String>('attribution'),
        licenseVerificationStatus: BookLicenseStatus.values.firstWhere(
          (s) => s.name == r.read<String>('license_status'),
          orElse: () => BookLicenseStatus.unverifiedNeedsCheck,
        ),
        coverUrl: r.read<String>('cover_url'),
      ),
    );
  }

  static const _books =
      'SELECT b.*,d.description,d.subjects FROM books b LEFT JOIN book_descriptions d ON b.uid=d.uid';
  // Do not read text and token blobs to display the shelf.
  static const _chapters =
      'SELECT book_uid,chapter_uid,chapter_number,title,audio_url,duration_seconds,readers_json,'
      'local_audio_path,downloaded_bytes,playback_position_ms,text_title,'
      'COALESCE(length(CAST(text_content AS BLOB)),0) AS text_bytes FROM book_chapters';

  Future<List<MatchedBook>> listBooks({bool downloadedOnly = false}) async {
    await ensureTables();
    final rows = await _db
        .customSelect('$_books ORDER BY b.updated_at DESC')
        .get();
    final chapters = await _db
        .customSelect('$_chapters ORDER BY chapter_number')
        .get();
    final byBook = <String, List<QueryRow>>{};
    for (final row in chapters) {
      (byBook[row.read<String>('book_uid')] ??= []).add(row);
    }
    return rows
        .map(
          (row) => _readBook(
            row,
            _readChapters(row, byBook[row.read<String>('uid')] ?? []),
          ),
        )
        .where((book) => !downloadedOnly || book.downloaded)
        .toList();
  }

  Future<MatchedBook?> getBook(String uid) async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          '$_books WHERE b.uid = ?',
          variables: [Variable<String>(uid)],
        )
        .get();
    if (rows.isEmpty) return null;
    final chRows = await _db
        .customSelect(
          '$_chapters WHERE book_uid = ? ORDER BY chapter_number ASC',
          variables: [Variable<String>(uid)],
        )
        .get();
    return _readBook(rows.first, _readChapters(rows.first, chRows));
  }

  /// Skip chapters that are large, already tokenized or not stored locally.
  Future<bool> needsPreparation(String uid, int number) async {
    await ensureTables();
    final row = await _db
        .customSelect(
          'SELECT 1 FROM book_chapters WHERE book_uid=? AND chapter_number=? '
          'AND tokens_json IS NULL AND length(CAST(text_content AS BLOB)) BETWEEN 1 AND 16384',
          variables: [Variable(uid), Variable(number)],
        )
        .getSingleOrNull();
    return row != null;
  }

  Future<String?> getChapterText(String bookUid, int chapterNumber) async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT text_content FROM book_chapters WHERE book_uid = ? AND chapter_number = ?',
          variables: [Variable<String>(bookUid), Variable<int>(chapterNumber)],
        )
        .get();
    return rows.isEmpty
        ? null
        : rows.first.readNullable<String>('text_content');
  }

  Future<String?> getChapterTitle(String bookUid, int chapterNumber) async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT text_title FROM book_chapters WHERE book_uid = ? AND chapter_number = ?',
          variables: [Variable<String>(bookUid), Variable<int>(chapterNumber)],
        )
        .get();
    return rows.isEmpty ? null : rows.first.readNullable<String>('text_title');
  }

  Future<String?> getChapterTokensJson(
    String bookUid,
    int chapterNumber,
  ) async {
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT tokens_json FROM book_chapters WHERE book_uid = ? AND chapter_number = ?',
          variables: [Variable<String>(bookUid), Variable<int>(chapterNumber)],
        )
        .get();
    return rows.isEmpty ? null : rows.first.readNullable<String>('tokens_json');
  }

  Future<void> updateChapterText({
    required String bookUid,
    required int chapterNumber,
    String? textTitle,
    String? textContent,
  }) async {
    await ensureTables();
    await _db.customStatement(
      'UPDATE book_chapters SET text_title = COALESCE(?, text_title), '
      'text_content = COALESCE(?, text_content), tokens_json = NULL, updated_at = ? '
      'WHERE book_uid = ? AND chapter_number = ?',
      [
        textTitle,
        textContent,
        DateTime.now().millisecondsSinceEpoch,
        bookUid,
        chapterNumber,
      ],
    );
  }

  Future<void> ensureChapterRow(String bookUid, int chapterNumber) async {
    await ensureTables();
    final cuid = _chapterUid(bookUid, chapterNumber);
    await _db.customStatement(
      'INSERT OR IGNORE INTO book_chapters '
      '(book_uid, chapter_uid, chapter_number, title, audio_url, updated_at) '
      'VALUES (?,?,?,?,?,?)',
      [
        bookUid,
        cuid,
        chapterNumber,
        'Chapter $chapterNumber',
        '',
        DateTime.now().millisecondsSinceEpoch,
      ],
    );
  }

  Future<void> updateChapterTokens({
    required String bookUid,
    required int chapterNumber,
    required String tokensJson,
    required String expectedText,
  }) async {
    await ensureTables();
    await _db.customStatement(
      'UPDATE book_chapters SET tokens_json = ?, updated_at = ? WHERE book_uid = ? AND chapter_number = ? AND text_content = ?',
      [
        tokensJson,
        DateTime.now().millisecondsSinceEpoch,
        bookUid,
        chapterNumber,
        expectedText,
      ],
    );
  }

  Future<void> updateChapterAudio({
    required String bookUid,
    required int chapterNumber,
    required String localPath,
    required int downloadedBytes,
  }) async {
    await ensureTables();
    await _db.customStatement(
      'UPDATE book_chapters SET local_audio_path = ?, downloaded_bytes = ?, updated_at = ? '
      'WHERE book_uid = ? AND chapter_number = ?',
      [
        localPath,
        downloadedBytes,
        DateTime.now().millisecondsSinceEpoch,
        bookUid,
        chapterNumber,
      ],
    );
  }

  Future<void> updateChapterPosition({
    required String bookUid,
    required int chapterNumber,
    required int positionMs,
  }) async {
    await ensureTables();
    await _db.customStatement(
      'UPDATE book_chapters SET playback_position_ms = ?, updated_at = ? WHERE book_uid = ? AND chapter_number = ?',
      [
        positionMs,
        DateTime.now().millisecondsSinceEpoch,
        bookUid,
        chapterNumber,
      ],
    );
  }

  Future<void> storeText(
    String uid,
    List<BookTextSection> sections,
    String format, {
    void Function()? check,
  }) async {
    await ensureTables();
    await _db.transaction(() async {
      for (final (index, section) in sections.indexed) {
        check?.call();
        await ensureChapterRow(uid, index + 1);
        await updateChapterText(
          bookUid: uid,
          chapterNumber: index + 1,
          textTitle: section.title,
          textContent: section.text,
        );
      }
      check?.call();
      await markBookTextDownloaded(uid, format);
    });
  }

  Future<void> markBookTextDownloaded(String uid, String format) async {
    await ensureTables();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customStatement(
      'UPDATE books SET text_downloaded = 1, text_format = ?, downloaded_at = ?, updated_at = ? WHERE uid = ?',
      [format, now, now, uid],
    );
  }

  Future<void> deleteBook(String uid) async {
    await ensureTables();
    await _db.customStatement('DELETE FROM book_descriptions WHERE uid=?', [
      uid,
    ]);
    await ensureTables();
    final rows = await _db
        .customSelect(
          'SELECT local_audio_path FROM book_chapters WHERE book_uid = ? AND local_audio_path IS NOT NULL',
          variables: [Variable<String>(uid)],
        )
        .get();
    for (final r in rows) {
      final path = r.readNullable<String>('local_audio_path');
      if (!kIsWeb && path != null && path.isNotEmpty) {
        try {
          final f = File(path);
          if (f.existsSync()) f.deleteSync();
          final part = File('$path.part');
          if (part.existsSync()) part.deleteSync();
        } catch (_) {}
      }
    }
    await _db.customStatement('DELETE FROM book_chapters WHERE book_uid = ?', [
      uid,
    ]);
    await _db.customStatement('DELETE FROM books WHERE uid = ?', [uid]);
  }
}

extension BookAuthorJson on BookAuthor {
  Map<String, dynamic> toSimpleJson() => {
    'name': name,
    if (id != null) 'id': id,
    if (firstName != null) 'first_name': firstName,
    if (lastName != null) 'last_name': lastName,
    if (birthYear != null) 'birth_year': birthYear,
    if (deathYear != null) 'death_year': deathYear,
  };
}
