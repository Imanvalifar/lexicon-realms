import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';

import '../../domain/entities/vocabulary_models.dart';
import '../../domain/services/openjam_category_mapper.dart';
import '../database/app_database.dart' hide WordSense, ExpressionSense;

/// SQLite-backed vocabulary access. All heavy reads go through a handful of
/// indexed queries and are hydrated in batches (never N+1).
final class LocalVocabularyDataSource {
  LocalVocabularyDataSource(this._db);

  final AppDatabase _db;

  AppDatabase get database => _db;

  // ---------------------------------------------------------------------------
  // Lookup
  // ---------------------------------------------------------------------------

  Future<VocabularyEntry?> lookup(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return null;

    // 1. Exact English lemma.
    final direct = await _wordRows(
      'SELECT * FROM words WHERE english = ? LIMIT 1',
      [q],
    );
    if (direct.isNotEmpty) return (await _hydrate(direct)).first;

    // 2. Curated id / curated word.
    final curated = await _wordRows(
      'SELECT * FROM words WHERE curated_id = ? OR id = ? LIMIT 1',
      [query.trim(), query.trim()],
    );
    if (curated.isNotEmpty) return (await _hydrate(curated)).first;
    final curatedByWord = await _wordRows(
      'SELECT w.* FROM words w JOIN curated_words c ON c.id = w.curated_id '
      'WHERE LOWER(c.word) = ? LIMIT 1',
      [q],
    );
    if (curatedByWord.isNotEmpty) return (await _hydrate(curatedByWord)).first;

    // 3. Inflected form (ran -> run, children -> child).
    final form = await _db
        .customSelect(
          'SELECT word_id FROM word_forms WHERE form = ? LIMIT 1',
          variables: [Variable<String>(q)],
        )
        .getSingleOrNull();
    if (form != null) {
      final rows = await _wordRows('SELECT * FROM words WHERE id = ? LIMIT 1', [
        form.read<String>('word_id'),
      ]);
      if (rows.isNotEmpty) return (await _hydrate(rows)).first;
    }
    return null;
  }

  Future<VocabularyEntry?> getById(String id) async {
    final rows = await _wordRows(
      'SELECT * FROM words WHERE id = ? OR curated_id = ? LIMIT 1',
      [id, id],
    );
    if (rows.isEmpty) return null;
    return (await _hydrate(rows)).first;
  }

  // ---------------------------------------------------------------------------
  // Search
  // ---------------------------------------------------------------------------

  Future<List<VocabularyEntry>> searchEnglish(String query, int limit) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final escaped = _escapeLike(q);
    final orderedIds = <String>[];
    final seen = <String>{};

    Future<void> collect(String sql, List<Object> args) async {
      final rows = await _db
          .customSelect(
            sql,
            variables: [for (final a in args) Variable<Object>(a)],
          )
          .get();
      for (final r in rows) {
        final id = r.read<String>('id');
        if (seen.add(id)) orderedIds.add(id);
        if (orderedIds.length >= limit) return;
      }
    }

    // Exact match first, then prefix, then inflected forms, then substring.
    await collect(
      'SELECT id FROM words WHERE english = ? ORDER BY (frequency_rank IS NULL), frequency_rank LIMIT ?',
      [q, limit],
    );
    await collect(
      "SELECT id FROM words WHERE english LIKE ? ESCAPE '\\' "
      'ORDER BY (frequency_rank IS NULL), frequency_rank LIMIT ?',
      ['$escaped%', limit],
    );
    await collect(
      "SELECT w.id AS id FROM word_forms f JOIN words w ON w.id = f.word_id "
      "WHERE f.form LIKE ? ESCAPE '\\' ORDER BY (w.frequency_rank IS NULL), w.frequency_rank LIMIT ?",
      ['$escaped%', limit],
    );
    if (orderedIds.length < limit) {
      await collect(
        "SELECT id FROM words WHERE english LIKE ? ESCAPE '\\' "
        'ORDER BY (frequency_rank IS NULL), frequency_rank LIMIT ?',
        ['%$escaped%', limit],
      );
    }
    return _hydrateByIds(orderedIds.take(limit).toList());
  }

  Future<List<VocabularyEntry>> searchPersian(String query, int limit) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final escaped = _escapeLike(q);
    final rows = await _db
        .customSelect(
          "SELECT w.id AS id, MIN(COALESCE(w.frequency_rank, 1000000)) AS rank "
          'FROM sense_translations t '
          'JOIN word_senses s ON s.id = t.sense_id '
          'JOIN words w ON w.id = s.word_id '
          "WHERE t.language_code = 'fa' AND t.meaning LIKE ? ESCAPE '\\' "
          'GROUP BY w.id ORDER BY rank ASC, w.english ASC LIMIT ?',
          variables: [Variable<String>('%$escaped%'), Variable<int>(limit)],
        )
        .get();
    return _hydrateByIds(rows.map((r) => r.read<String>('id')).toList());
  }

  // ---------------------------------------------------------------------------
  // Game pools
  // ---------------------------------------------------------------------------

  Future<List<VocabularyEntry>> getByLevels(
    List<String> levels, {
    List<String> categories = const [],
    int limit = 200,
    Set<String> excludeIds = const {},
  }) async {
    final where = <String>[];
    final args = <Object>[];
    if (levels.isNotEmpty) {
      where.add('level IN (${_placeholders(levels.length)})');
      args.addAll(levels);
    }
    if (categories.isNotEmpty) {
      where.add('primary_category IN (${_placeholders(categories.length)})');
      args.addAll(categories);
    }
    if (excludeIds.isNotEmpty) {
      final ids = excludeIds.toList();
      where.add('id NOT IN (${_placeholders(ids.length)})');
      args.addAll(ids);
      where.add(
        "COALESCE(curated_id, '') NOT IN (${_placeholders(ids.length)})",
      );
      args.addAll(ids);
    }
    final sql =
        'SELECT * FROM words ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
        'ORDER BY (frequency_rank IS NULL), frequency_rank ASC LIMIT ?';
    args.add(limit);
    final rows = await _wordRows(sql, args);
    return _hydrate(rows);
  }

  Future<List<VocabularyEntry>> getRandom({
    String? level,
    String? category,
    int count = 20,
  }) async {
    final where = <String>[];
    final args = <Object>[];
    if (level != null && level.isNotEmpty) {
      where.add('level = ?');
      args.add(level);
    }
    if (category != null && category.isNotEmpty) {
      where.add('primary_category = ?');
      args.add(category);
    }
    args.add(count);
    final rows = await _wordRows(
      'SELECT * FROM words ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
      'ORDER BY RANDOM() LIMIT ?',
      args,
    );
    return _hydrate(rows);
  }

  Future<List<VocabularyCategory>> getCategories() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM categories ORDER BY (word_count IS NULL), word_count DESC, name_en ASC',
        )
        .get();
    return [
      for (final r in rows)
        VocabularyCategory(
          id: r.read<String>('id'),
          slug: r.read<String>('slug'),
          nameEn: r.read<String>('name_en'),
          nameFa: r.readNullable<String>('name_fa'),
          groupSlug: r.readNullable<String>('group_slug'),
          wordCount: r.readNullable<int>('word_count'),
        ),
    ];
  }

  Future<List<VocabularyExpression>> getExpressions({
    String? level,
    int limit = 50,
  }) async {
    final args = <Object?>[];
    var where = '';
    if (level != null && level.isNotEmpty) {
      where = 'WHERE level = ?';
      args.add(level);
    }
    args.add(limit);
    final rows = await _db
        .customSelect(
          'SELECT * FROM expressions $where ORDER BY (frequency_rank IS NULL), frequency_rank ASC LIMIT ?',
          variables: [for (final a in args) Variable<Object>(a)],
        )
        .get();
    if (rows.isEmpty) return const [];

    final ids = rows.map((r) => r.read<String>('id')).toList();
    final senses = await _db
        .customSelect(
          'SELECT * FROM expression_senses WHERE expression_id IN (${_placeholders(ids.length)}) '
          'ORDER BY sense_order ASC',
          variables: [for (final id in ids) Variable<String>(id)],
        )
        .get();
    final senseIds = senses.map((s) => s.read<String>('id')).toList();
    final translations = senseIds.isEmpty
        ? const <QueryRow>[]
        : await _db
              .customSelect(
                "SELECT * FROM expression_translations WHERE expression_sense_id IN (${_placeholders(senseIds.length)}) "
                "AND language_code = 'fa'",
                variables: [for (final id in senseIds) Variable<String>(id)],
              )
              .get();
    final trBySense = {
      for (final t in translations) t.read<String>('expression_sense_id'): t,
    };
    final sensesByExpr = <String, List<ExpressionSense>>{};
    for (final s in senses) {
      final tr = trBySense[s.read<String>('id')];
      sensesByExpr
          .putIfAbsent(s.read<String>('expression_id'), () => [])
          .add(
            ExpressionSense(
              id: s.read<String>('id'),
              senseOrder: s.read<int>('sense_order'),
              definitionEn: s.read<String>('definition_en'),
              exampleEn: s.readNullable<String>('example_en'),
              translationFa: tr?.readNullable<String>('meaning') ?? '',
              exampleFa: tr?.readNullable<String>('example'),
            ),
          );
    }
    return [
      for (final r in rows)
        VocabularyExpression(
          id: r.read<String>('id'),
          english: r.read<String>('english'),
          headEnglish: r.readNullable<String>('head_english'),
          level: r.readNullable<String>('level'),
          frequencyRank: r.readNullable<int>('frequency_rank'),
          ipa: r.readNullable<String>('ipa'),
          audioUrl: r.readNullable<String>('audio_url'),
          senses: sensesByExpr[r.read<String>('id')] ?? const [],
        ),
    ];
  }

  /// One [WordItem] per dictionary word: curated rows keep their existing ids
  /// and curated content; Openjam words use their primary sense.
  /// Cached in memory because every home load and game start needs the full
  /// catalog; invalidated after an online dataset table swap.
  List<WordItem>? _gameWordsCache;

  int _catalogGeneration = 0;

  void invalidateGameWordCache() {
    _catalogGeneration++;
    _gameWordsCache = null;
  }

  Future<List<WordItem>> getGameWordItems() async {
    final generation = _catalogGeneration;
    final cached = _gameWordsCache;
    if (cached != null) return cached;

    final rawWords = await _db
        .customSelect(
          'SELECT w.id AS w_id, w.english, w.level AS w_level, w.frequency_rank AS w_freq, '
          'w.curated_id, w.primary_category, c.id AS c_id, c.word AS c_word, c.phonetic AS c_phonetic, c.pos AS c_pos, '
          'c.level AS c_level, c.category AS c_category, c.emoji AS c_emoji, c.definition_en AS c_def, '
          'c.translation_fa AS c_trans, c.example_en AS c_ex, c.example_fa AS c_exfa, '
          'c.synonyms AS c_syn, c.antonyms AS c_ant, c.collocations AS c_col '
          'FROM words w LEFT JOIN curated_words c ON c.id = w.curated_id',
        )
        .get();

    // Sort row indices in Dart by frequency rank instead of forcing SQLite to
    // build a temporary B-tree over 20k rows of wide text columns.
    final order = List<int>.generate(rawWords.length, (i) => i);
    final ranks = [
      for (final r in rawWords) r.readNullable<int>('w_freq') ?? 0x7fffffff,
    ];
    order.sort((a, b) => ranks[a].compareTo(ranks[b]));

    // Narrow inner window picks the primary sense id per word without sorting
    // definitions/examples in SQLite; only winning rows fetch text payloads.
    final senses = await _db
        .customSelect(
          'SELECT s.word_id, s.part_of_speech, s.definition_en, s.example_en, t.meaning, t.example '
          'FROM ('
          '  SELECT id, ROW_NUMBER() OVER ('
          '    PARTITION BY word_id ORDER BY sense_order ASC, part_of_speech ASC'
          '  ) AS rn FROM word_senses WHERE source = \'openjam\''
          ') ranked '
          'JOIN word_senses s ON s.id = ranked.id '
          'JOIN sense_translations t ON t.sense_id = s.id AND t.language_code = \'fa\' '
          'WHERE ranked.rn = 1',
        )
        .get();
    final primarySense = <String, QueryRow>{
      for (final s in senses) s.read<String>('word_id'): s,
    };

    final phonetics = await _db
        .customSelect(
          "SELECT word_id, ipa FROM word_phonetics WHERE variant = 'us' OR variant = 'general'",
        )
        .get();
    final ipaByWord = {
      for (final p in phonetics)
        p.read<String>('word_id'): p.readNullable<String>('ipa'),
    };

    final items = <WordItem>[];
    for (var i = 0; i < order.length; i++) {
      final w = rawWords[order[i]];
      final wordId = w.read<String>('w_id');
      final curatedId = w.readNullable<String>('c_id');
      if (curatedId != null) {
        items.add(
          WordItem(
            id: curatedId,
            word: w.read<String>('c_word'),
            phonetic: w.read<String>('c_phonetic'),
            pos: w.read<String>('c_pos'),
            level: w.read<String>('c_level'),
            category: w.read<String>('c_category'),
            emoji: w.read<String>('c_emoji'),
            definitionEn: w.read<String>('c_def'),
            translationFa: w.read<String>('c_trans'),
            exampleEn: w.read<String>('c_ex'),
            exampleFa: w.read<String>('c_exfa'),
            synonyms: _decodeList(w.read<String>('c_syn')),
            antonyms: _decodeList(w.read<String>('c_ant')),
            collocations: _decodeList(w.read<String>('c_col')),
          ),
        );
      } else {
        final sense = primarySense[wordId];
        if (sense != null) {
          final category =
              w.readNullable<String>('primary_category') ?? 'General';
          final ipa = ipaByWord[wordId];
          items.add(
            WordItem(
              id: wordId,
              word: w.read<String>('english'),
              phonetic: (ipa == null || ipa.isEmpty) ? '' : '/$ipa/',
              pos: sense.read<String>('part_of_speech'),
              level: w.readNullable<String>('w_level') ?? 'A1',
              category: category,
              emoji: OpenjamCategoryMapper.emojiForLabel(category),
              definitionEn: sense.read<String>('definition_en'),
              translationFa: sense.readNullable<String>('meaning') ?? '',
              exampleEn: sense.readNullable<String>('example_en') ?? '',
              exampleFa: sense.readNullable<String>('example') ?? '',
              synonyms: const [],
              antonyms: const [],
              collocations: const [],
            ),
          );
        }
      }
      // Yield to the event loop periodically so animations/frames never stall.
      if (i % 3000 == 2999) {
        await Future<void>.delayed(Duration.zero);
      }
    }
    // A read begun before promotion can finish after the full catalog loads.
    if (generation == _catalogGeneration) _gameWordsCache = items;
    return items;
  }

  Future<DatasetInfo> getDatasetInfo() async {
    final meta = await _db.readAllDatasetMeta();
    int asInt(String key) => int.tryParse(meta[key] ?? '') ?? 0;
    return DatasetInfo(
      datasetVersion: meta['dataset_version'] ?? 'unknown',
      schemaVersion: meta['schema_version'] ?? 'unknown',
      wordCount: asInt('word_count'),
      senseCount: asInt('sense_count'),
      translationCount: asInt('translation_count'),
      categoryCount: asInt('category_count'),
      expressionCount: asInt('expression_count'),
      curatedWordCount: asInt('curated_word_count'),
      license: meta['license'] ?? 'MIT',
      sourceAttribution: meta['source_attribution'] ?? '',
      builtAt: meta['built_at'] ?? '',
    );
  }

  // ---------------------------------------------------------------------------
  // Remote-word caching
  // ---------------------------------------------------------------------------

  /// Persists a word fetched from the live API so subsequent lookups work
  /// offline. Existing rows are upserted; curated content is never touched.
  Future<void> cacheEntry(VocabularyEntry entry) async {
    await _db.transaction(() async {
      await _db
          .into(_db.words)
          .insertOnConflictUpdate(
            WordsCompanion(
              id: Value(entry.dictionaryId),
              english: Value(entry.english.toLowerCase()),
              frequencyRank: Value(entry.frequencyRank),
              level: Value(entry.level),
              sourceList: const Value('remote_cache'),
              curatedId: const Value(null),
              emoji: Value(entry.emoji),
              primaryCategory: Value(entry.primaryCategory),
              curatedLocked: const Value(false),
            ),
          );

      for (final s in entry.senses) {
        await _db
            .into(_db.wordSenses)
            .insertOnConflictUpdate(
              WordSensesCompanion(
                id: Value(s.id),
                wordId: Value(entry.dictionaryId),
                partOfSpeech: Value(s.partOfSpeech),
                senseOrder: Value(s.senseOrder),
                definitionEn: Value(s.definitionEn),
                exampleEn: Value(s.exampleEn),
                source: Value(s.source),
              ),
            );
        await _db
            .into(_db.senseTranslations)
            .insertOnConflictUpdate(
              SenseTranslationsCompanion(
                id: Value('${s.id}:fa'),
                senseId: Value(s.id),
                languageCode: const Value('fa'),
                meaning: Value(s.translationFa),
                example: Value(s.exampleFa),
                source: Value(s.source),
              ),
            );
      }

      if (entry.ipa != null || entry.audioUrl != null) {
        await _db
            .into(_db.wordPhonetics)
            .insertOnConflictUpdate(
              WordPhoneticsCompanion(
                wordId: Value(entry.dictionaryId),
                variant: const Value('us'),
                ipa: Value(entry.ipa),
                audioUrl: Value(entry.audioUrl),
              ),
            );
      }

      for (final cat in entry.categories) {
        final existing = await (_db.select(
          _db.categories,
        )..where((t) => t.slug.equals(cat.slug))).getSingleOrNull();
        final categoryId = existing?.id ?? 'remote-cat:${cat.slug}';
        if (existing == null) {
          await _db
              .into(_db.categories)
              .insertOnConflictUpdate(
                CategoriesCompanion(
                  id: Value(categoryId),
                  slug: Value(cat.slug),
                  nameEn: Value(cat.nameEn),
                  nameFa: Value(cat.nameFa),
                  parentId: const Value(null),
                  groupSlug: Value(cat.groupSlug),
                  wordCount: Value(cat.wordCount),
                ),
              );
        }
        await _db
            .into(_db.wordCategories)
            .insertOnConflictUpdate(
              WordCategoriesCompanion(
                wordId: Value(entry.dictionaryId),
                categoryId: Value(categoryId),
              ),
            );
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Hydration helpers
  // ---------------------------------------------------------------------------

  Future<List<Map<String, Object?>>> _wordRows(
    String sql,
    List<Object> args,
  ) async {
    final rows = await _db
        .customSelect(
          sql,
          variables: [for (final a in args) Variable<Object>(a)],
        )
        .get();
    return [for (final r in rows) r.data];
  }

  Future<List<VocabularyEntry>> _hydrateByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final rows = await _wordRows(
      'SELECT * FROM words WHERE id IN (${_placeholders(ids.length)})',
      ids,
    );
    final byId = {for (final r in rows) r['id'] as String: r};
    final ordered = [
      for (final id in ids)
        if (byId.containsKey(id)) byId[id]!,
    ];
    return _hydrate(ordered);
  }

  Future<List<VocabularyEntry>> _hydrate(
    List<Map<String, Object?>> wordRows,
  ) async {
    if (wordRows.isEmpty) return const [];
    final ids = [for (final r in wordRows) r['id'] as String];

    final sensesByWord = <String, List<WordSense>>{};
    final translations = <String, QueryRow>{};
    final phoneticsByWord = <String, QueryRow>{};
    final categoriesByWord = <String, List<VocabularyCategory>>{};
    final formsByWord = <String, List<String>>{};
    final curatedById = <String, QueryRow>{};

    for (final chunk in _chunks(ids, 400)) {
      final ph = _placeholders(chunk.length);
      final vars = [for (final id in chunk) Variable<String>(id)];

      final senseRows = await _db
          .customSelect(
            'SELECT * FROM word_senses WHERE word_id IN ($ph) ORDER BY sense_order ASC, part_of_speech ASC',
            variables: vars,
          )
          .get();
      final senseIds = senseRows.map((s) => s.read<String>('id')).toList();
      translations.clear();
      for (final tchunk in _chunks(senseIds, 400)) {
        final tr = await _db
            .customSelect(
              "SELECT * FROM sense_translations WHERE sense_id IN (${_placeholders(tchunk.length)}) AND language_code = 'fa'",
              variables: [for (final id in tchunk) Variable<String>(id)],
            )
            .get();
        for (final t in tr) {
          translations[t.read<String>('sense_id')] = t;
        }
      }
      for (final s in senseRows) {
        final tr = translations[s.read<String>('id')];
        sensesByWord
            .putIfAbsent(s.read<String>('word_id'), () => [])
            .add(
              WordSense(
                id: s.read<String>('id'),
                wordId: s.read<String>('word_id'),
                partOfSpeech: s.read<String>('part_of_speech'),
                senseOrder: s.read<int>('sense_order'),
                definitionEn: s.read<String>('definition_en'),
                exampleEn: s.readNullable<String>('example_en'),
                translationFa: tr?.readNullable<String>('meaning') ?? '',
                exampleFa: tr?.readNullable<String>('example'),
                source: s.read<String>('source'),
              ),
            );
      }

      final phon = await _db
          .customSelect(
            'SELECT * FROM word_phonetics WHERE word_id IN ($ph)',
            variables: vars,
          )
          .get();
      for (final p in phon) {
        phoneticsByWord.putIfAbsent(p.read<String>('word_id'), () => p);
      }

      final cats = await _db
          .customSelect(
            'SELECT wc.word_id AS word_id, c.id, c.slug, c.name_en, c.name_fa, c.group_slug, c.word_count '
            'FROM word_categories wc JOIN categories c ON c.id = wc.category_id '
            'WHERE wc.word_id IN ($ph)',
            variables: vars,
          )
          .get();
      for (final c in cats) {
        categoriesByWord
            .putIfAbsent(c.read<String>('word_id'), () => [])
            .add(
              VocabularyCategory(
                id: c.read<String>('id'),
                slug: c.read<String>('slug'),
                nameEn: c.read<String>('name_en'),
                nameFa: c.readNullable<String>('name_fa'),
                groupSlug: c.readNullable<String>('group_slug'),
                wordCount: c.readNullable<int>('word_count'),
              ),
            );
      }

      final forms = await _db
          .customSelect(
            'SELECT word_id, form FROM word_forms WHERE word_id IN ($ph)',
            variables: vars,
          )
          .get();
      for (final f in forms) {
        formsByWord
            .putIfAbsent(f.read<String>('word_id'), () => [])
            .add(f.read<String>('form'));
      }
    }

    final curatedIds = [
      for (final r in wordRows)
        if (r['curated_id'] != null) r['curated_id'] as String,
    ];
    for (final chunk in _chunks(curatedIds, 400)) {
      final rows = await _db
          .customSelect(
            'SELECT * FROM curated_words WHERE id IN (${_placeholders(chunk.length)})',
            variables: [for (final id in chunk) Variable<String>(id)],
          )
          .get();
      for (final r in rows) {
        curatedById[r.read<String>('id')] = r;
      }
    }

    final out = <VocabularyEntry>[];
    for (final r in wordRows) {
      final wordId = r['id'] as String;
      final curatedId = r['curated_id'] as String?;
      final curated = curatedId == null ? null : curatedById[curatedId];
      final phon = phoneticsByWord[wordId];
      out.add(
        VocabularyEntry(
          id: curatedId ?? wordId,
          dictionaryId: wordId,
          english: (curated?.read<String>('word') ?? r['english'] as String),
          level: curated?.read<String>('level') ?? r['level'] as String?,
          frequencyRank: r['frequency_rank'] as int?,
          ipa:
              curated?.read<String>('phonetic') ??
              phon?.readNullable<String>('ipa'),
          audioUrl: phon?.readNullable<String>('audio_url'),
          emoji: curated?.read<String>('emoji') ?? r['emoji'] as String?,
          primaryCategory:
              curated?.read<String>('category') ??
              r['primary_category'] as String?,
          curatedId: curatedId,
          senses: sensesByWord[wordId] ?? const [],
          categories: categoriesByWord[wordId] ?? const [],
          forms: formsByWord[wordId] ?? const [],
          synonyms: curated == null
              ? const []
              : _decodeList(curated.read<String>('synonyms')),
          antonyms: curated == null
              ? const []
              : _decodeList(curated.read<String>('antonyms')),
          collocations: curated == null
              ? const []
              : _decodeList(curated.read<String>('collocations')),
        ),
      );
    }
    return out;
  }

  static List<String> _decodeList(String raw) {
    try {
      final decoded = json.decode(raw);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } catch (_) {
      // Malformed curated metadata is treated as empty.
    }
    return const [];
  }

  static String _escapeLike(String input) => input
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');

  static String _placeholders(int count) => List.filled(count, '?').join(',');

  static Iterable<List<T>> _chunks<T>(List<T> source, int size) sync* {
    for (var i = 0; i < source.length; i += size) {
      yield source.sublist(
        i,
        i + size > source.length ? source.length : i + size,
      );
    }
  }
}
