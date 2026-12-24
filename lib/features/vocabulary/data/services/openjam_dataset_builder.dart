import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

/// Dictionary-only schema used for temporary sync databases. Mirrors the
/// dictionary part of the bundled seed (see tool/build_openjam_database.py).
const String kDictionaryDdl = '''
PRAGMA foreign_keys = ON;
CREATE TABLE dataset_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
CREATE TABLE words (
  id TEXT PRIMARY KEY, english TEXT NOT NULL UNIQUE, frequency_rank INTEGER, level TEXT,
  source_list TEXT, curated_id TEXT, emoji TEXT, primary_category TEXT,
  curated_locked INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE word_senses (
  id TEXT PRIMARY KEY, word_id TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  part_of_speech TEXT NOT NULL, sense_order INTEGER NOT NULL, definition_en TEXT NOT NULL,
  example_en TEXT, source TEXT NOT NULL DEFAULT 'openjam',
  UNIQUE (word_id, part_of_speech, sense_order)
);
CREATE TABLE sense_translations (
  id TEXT PRIMARY KEY, sense_id TEXT NOT NULL REFERENCES word_senses (id) ON DELETE CASCADE,
  language_code TEXT NOT NULL, meaning TEXT NOT NULL, example TEXT,
  source TEXT NOT NULL DEFAULT 'openjam', UNIQUE (sense_id, language_code)
);
CREATE TABLE word_phonetics (
  word_id TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  variant TEXT NOT NULL, ipa TEXT, audio_url TEXT, PRIMARY KEY (word_id, variant)
);
CREATE TABLE word_forms (
  form TEXT NOT NULL, word_id TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  form_type TEXT, PRIMARY KEY (form, word_id)
);
CREATE TABLE categories (
  id TEXT PRIMARY KEY, slug TEXT NOT NULL UNIQUE, name_en TEXT NOT NULL, name_fa TEXT,
  parent_id TEXT REFERENCES categories (id) ON DELETE SET NULL, group_slug TEXT, word_count INTEGER
);
CREATE TABLE word_categories (
  word_id TEXT NOT NULL REFERENCES words (id) ON DELETE CASCADE,
  category_id TEXT NOT NULL REFERENCES categories (id) ON DELETE CASCADE,
  PRIMARY KEY (word_id, category_id)
);
CREATE TABLE expressions (
  id TEXT PRIMARY KEY, english TEXT NOT NULL UNIQUE, head_word_id TEXT, head_english TEXT,
  frequency_rank INTEGER, level TEXT, source_list TEXT, ipa TEXT, audio_url TEXT
);
CREATE TABLE expression_senses (
  id TEXT PRIMARY KEY, expression_id TEXT NOT NULL REFERENCES expressions (id) ON DELETE CASCADE,
  sense_order INTEGER NOT NULL, definition_en TEXT NOT NULL, example_en TEXT
);
CREATE TABLE expression_translations (
  id TEXT PRIMARY KEY,
  expression_sense_id TEXT NOT NULL REFERENCES expression_senses (id) ON DELETE CASCADE,
  language_code TEXT NOT NULL, meaning TEXT NOT NULL, example TEXT
);
CREATE TABLE curated_words (
  id TEXT PRIMARY KEY, word TEXT NOT NULL UNIQUE, phonetic TEXT NOT NULL DEFAULT '',
  pos TEXT NOT NULL DEFAULT '', level TEXT NOT NULL DEFAULT 'A1', category TEXT NOT NULL DEFAULT '',
  emoji TEXT NOT NULL DEFAULT '', definition_en TEXT NOT NULL, translation_fa TEXT NOT NULL,
  example_en TEXT NOT NULL DEFAULT '', example_fa TEXT NOT NULL DEFAULT '',
  synonyms TEXT NOT NULL DEFAULT '[]', antonyms TEXT NOT NULL DEFAULT '[]',
  collocations TEXT NOT NULL DEFAULT '[]', openjam_word_id TEXT
);
''';

/// Builds a temporary dictionary database from Openjam bulk JSON exports.
///
/// Runs in a background isolate (via [Isolate.run] in the sync service) and
/// never touches the live database. Returns the imported counts.
Map<String, int> buildTemporaryOpenjamDatabase({
  required String outPath,
  required Map<String, dynamic> meta,
  required Map<String, List<int>> files,
  required List<Map<String, Object?>> curatedRows,
  required Map<String, String> existingCategoryFa,
  required Map<String, String> existingCategoryGroups,
  required String builtAt,
}) {
  final words =
      json.decode(utf8.decode(files['words_en.json']!)) as List<dynamic>;
  final categories =
      json.decode(utf8.decode(files['categories.json']!)) as List<dynamic>;
  final translations =
      json.decode(utf8.decode(files['translations_fa.json']!)) as List<dynamic>;
  final phonetics =
      json.decode(utf8.decode(files['phonetics.json']!)) as List<dynamic>;
  final forms =
      json.decode(utf8.decode(files['word_forms.json']!)) as List<dynamic>;
  final wordCategories =
      json.decode(utf8.decode(files['word_categories.json']!)) as List<dynamic>;
  final expressions =
      json.decode(utf8.decode(files['expressions.json']!)) as List<dynamic>;

  final expectedWords = int.tryParse('${meta['word_count'] ?? ''}');
  if (expectedWords != null && expectedWords != words.length) {
    throw StateError('Word count mismatch: ${words.length} != $expectedWords');
  }
  final expectedExpressions = int.tryParse('${meta['expression_count'] ?? ''}');
  if (expectedExpressions != null &&
      expectedExpressions != expressions.length) {
    throw StateError(
      'Expression count mismatch: ${expressions.length} != $expectedExpressions',
    );
  }

  final outFile = File(outPath);
  if (outFile.existsSync()) outFile.deleteSync();

  final db = sqlite3.open(outPath);
  try {
    db.execute('PRAGMA journal_mode = OFF');
    db.execute('PRAGMA synchronous = OFF');
    db.execute(kDictionaryDdl);

    final catById = <String, Map<String, dynamic>>{};
    for (final c in categories) {
      final cm = c as Map<String, dynamic>;
      catById[cm['id'] as String] = cm;
    }

    final firstCatSlug = <String, String>{};
    for (final wc in wordCategories) {
      final m = wc as Map<String, dynamic>;
      final wid = m['word_id'] as String;
      if (!firstCatSlug.containsKey(wid)) {
        firstCatSlug[wid] =
            (catById[m['category_id']]?['slug'] as String?) ?? '';
      }
    }

    final curatedByWord = <String, Map<String, Object?>>{};
    for (final c in curatedRows) {
      curatedByWord[(c['word'] as String).toLowerCase()] = c;
    }
    final matched = <String, String>{};

    // Categories
    final catBatch = db.prepare(
      'INSERT INTO categories (id, slug, name_en, name_fa, parent_id, group_slug, word_count) VALUES (?,?,?,?,?,?,?)',
    );
    for (final c in categories) {
      final m = c as Map<String, dynamic>;
      final slug = m['slug'] as String;
      catBatch.execute([
        m['id'],
        slug,
        m['name_en'],
        existingCategoryFa[slug],
        null,
        existingCategoryGroups[slug],
        m['word_count'],
      ]);
    }
    catBatch.close();

    // Words
    final wordBatch = db.prepare(
      'INSERT INTO words (id, english, frequency_rank, level, source_list, curated_id, emoji, primary_category, curated_locked) '
      'VALUES (?,?,?,?,?,?,?,?,?)',
    );
    for (final w in words) {
      final m = w as Map<String, dynamic>;
      final english = (m['english'] as String).toLowerCase();
      final cur = curatedByWord[english];
      final slug = firstCatSlug[m['id']];
      final primaryCategory = cur != null
          ? cur['category']
          : categoryLabelForSlug(slug);
      if (cur != null) matched[cur['id'] as String] = m['id'] as String;
      wordBatch.execute([
        m['id'],
        english,
        m['frequency_rank'],
        cur != null ? cur['level'] : m['level'],
        m['source_list'],
        cur?['id'],
        cur?['emoji'],
        primaryCategory,
        cur != null ? 1 : 0,
      ]);
    }
    wordBatch.close();

    // Senses
    final senseBatch = db.prepare(
      'INSERT INTO word_senses (id, word_id, part_of_speech, sense_order, definition_en, example_en, source) VALUES (?,?,?,?,?,?,?)',
    );
    for (final w in words) {
      final m = w as Map<String, dynamic>;
      for (final s in (m['senses'] as List<dynamic>)) {
        final sm = s as Map<String, dynamic>;
        senseBatch.execute([
          sm['id'],
          m['id'],
          sm['part_of_speech'],
          sm['sense_order'],
          sm['definition_en'],
          sm['example_en'],
          'openjam',
        ]);
      }
    }
    senseBatch.close();

    // Translations
    final trBatch = db.prepare(
      'INSERT INTO sense_translations (id, sense_id, language_code, meaning, example, source) VALUES (?,?,?,?,?,?)',
    );
    for (final t in translations) {
      final m = t as Map<String, dynamic>;
      trBatch.execute([
        m['id'],
        m['sense_id'],
        m['language_code'],
        m['meaning'],
        m['example'],
        'openjam',
      ]);
    }
    trBatch.close();

    // Phonetics
    final phonBatch = db.prepare(
      'INSERT INTO word_phonetics (word_id, variant, ipa, audio_url) VALUES (?,?,?,?)',
    );
    for (final p in phonetics) {
      final m = p as Map<String, dynamic>;
      phonBatch.execute([m['word_id'], m['variant'], m['ipa'], m['audio_url']]);
    }
    phonBatch.close();

    // Forms (dedupe (form, word_id))
    final formBatch = db.prepare(
      'INSERT INTO word_forms (form, word_id, form_type) VALUES (?,?,?)',
    );
    final seenForms = <String>{};
    for (final f in forms) {
      final m = f as Map<String, dynamic>;
      final key = '${m['form']}|${m['word_id']}';
      if (!seenForms.add(key)) continue;
      formBatch.execute([m['form'], m['word_id'], m['form_type']]);
    }
    formBatch.close();

    // Word categories
    final wcBatch = db.prepare(
      'INSERT INTO word_categories (word_id, category_id) VALUES (?,?)',
    );
    for (final wc in wordCategories) {
      final m = wc as Map<String, dynamic>;
      wcBatch.execute([m['word_id'], m['category_id']]);
    }
    wcBatch.close();

    // Expressions
    final exprBatch = db.prepare(
      'INSERT INTO expressions (id, english, head_word_id, head_english, frequency_rank, level, source_list, ipa, audio_url) '
      'VALUES (?,?,?,?,?,?,?,?,?)',
    );
    final exprSenseBatch = db.prepare(
      'INSERT INTO expression_senses (id, expression_id, sense_order, definition_en, example_en) VALUES (?,?,?,?,?)',
    );
    final exprTrBatch = db.prepare(
      'INSERT INTO expression_translations (id, expression_sense_id, language_code, meaning, example) VALUES (?,?,?,?,?)',
    );
    for (final e in expressions) {
      final m = e as Map<String, dynamic>;
      final phonList = m['phonetics'] as List<dynamic>? ?? const [];
      final phon = phonList.isNotEmpty
          ? phonList.first as Map<String, dynamic>
          : const <String, dynamic>{};
      exprBatch.execute([
        m['id'],
        m['english'],
        m['head_word_id'],
        m['head_english'],
        m['frequency_rank'],
        m['level'],
        m['source_list'],
        phon['ipa'],
        phon['audio_url'],
      ]);
      for (final s in (m['senses'] as List<dynamic>? ?? const [])) {
        final sm = s as Map<String, dynamic>;
        exprSenseBatch.execute([
          sm['id'],
          m['id'],
          sm['sense_order'] ?? 1,
          sm['definition_en'],
          sm['example_en'],
        ]);
        for (final t in (sm['translations'] as List<dynamic>? ?? const [])) {
          final tm = t as Map<String, dynamic>;
          exprTrBatch.execute([
            tm['id'],
            sm['id'],
            tm['language_code'] ?? 'fa',
            tm['meaning'],
            tm['example'],
          ]);
        }
      }
    }
    exprBatch.close();
    exprSenseBatch.close();
    exprTrBatch.close();

    // Curated words (preserved across syncs) + curated senses
    final curBatch = db.prepare(
      'INSERT INTO curated_words (id, word, phonetic, pos, level, category, emoji, definition_en, translation_fa, '
      'example_en, example_fa, synonyms, antonyms, collocations, openjam_word_id) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
    );
    final curSenseBatch = db.prepare(
      "INSERT INTO word_senses (id, word_id, part_of_speech, sense_order, definition_en, example_en, source) VALUES (?,?,?,0,?,?,'curated')",
    );
    final curTrBatch = db.prepare(
      "INSERT INTO sense_translations (id, sense_id, language_code, meaning, example, source) VALUES (?,?,'fa',?,?,'curated')",
    );
    final curWordBatch = db.prepare(
      'INSERT INTO words (id, english, frequency_rank, level, source_list, curated_id, emoji, primary_category, curated_locked) '
      'VALUES (?,?,?,?,?,?,?,?,1)',
    );
    for (final c in curatedRows) {
      final id = c['id'] as String;
      var wid = matched[id];
      if (wid == null) {
        wid = 'curated:$id';
        curWordBatch.execute([
          wid,
          (c['word'] as String).toLowerCase(),
          null,
          c['level'],
          'app_curated',
          id,
          c['emoji'],
          c['category'],
        ]);
      }
      curBatch.execute([
        id,
        c['word'],
        c['phonetic'],
        c['pos'],
        c['level'],
        c['category'],
        c['emoji'],
        c['definition_en'],
        c['translation_fa'],
        c['example_en'],
        c['example_fa'],
        c['synonyms'],
        c['antonyms'],
        c['collocations'],
        matched[id],
      ]);
      final sid = 'curated:$id';
      curSenseBatch.execute([
        sid,
        wid,
        (c['pos'] as String?)?.isNotEmpty == true ? c['pos'] : 'noun',
        c['definition_en'],
        c['example_en'],
      ]);
      curTrBatch.execute([sid, sid, c['translation_fa'], c['example_fa']]);
    }
    curBatch.close();
    curSenseBatch.close();
    curTrBatch.close();
    curWordBatch.close();

    // Metadata
    final metaBatch = db.prepare(
      'INSERT INTO dataset_meta (key, value) VALUES (?,?)',
    );
    final metaRows = <String, String>{
      'schema_version': '${meta['schema_version'] ?? '1.0.0'}',
      'seed_format_version': '1',
      'dataset_version': '${meta['dataset_version']}',
      'license': '${meta['license'] ?? 'MIT'}',
      'homepage': '${meta['homepage'] ?? 'https://github.com/amirj4m/openjam'}',
      'source_attribution': '${meta['source_attribution'] ?? ''}',
      'api_base': 'https://openjam.amirj4m.com',
      'audio_base': 'https://audio.openjam.amirj4m.com',
      'built_at': builtAt,
      'word_count': '${words.length + (curatedRows.length - matched.length)}',
      'openjam_word_count': '${words.length}',
      'sense_count':
          '${words.fold<int>(0, (a, w) => a + ((w as Map<String, dynamic>)['senses'] as List<dynamic>).length)}',
      'translation_count': '${translations.length}',
      'phonetic_count': '${phonetics.length}',
      'form_count': '${seenForms.length}',
      'category_count': '${categories.length}',
      'word_category_count': '${wordCategories.length}',
      'expression_count': '${expressions.length}',
      'curated_word_count': '${curatedRows.length}',
      'curated_matched_count': '${matched.length}',
      'curated_unmatched_count': '${curatedRows.length - matched.length}',
    };
    for (final e in metaRows.entries) {
      metaBatch.execute([e.key, e.value]);
    }
    metaBatch.close();

    final integrity = db.select('PRAGMA integrity_check');
    if (integrity.isEmpty || integrity.first.values.first != 'ok') {
      throw StateError('Temporary dataset failed integrity_check');
    }
    final fk = db.select('PRAGMA foreign_key_check');
    if (fk.isNotEmpty) {
      throw StateError(
        'Temporary dataset failed foreign_key_check (${fk.length} rows)',
      );
    }
    return {
      'words': words.length,
      'senses': int.parse(metaRows['sense_count']!),
      'translations': translations.length,
      'categories': categories.length,
      'expressions': expressions.length,
    };
  } finally {
    db.close();
  }
}

/// Mirrors `CATEGORY_LABEL_MAP` in tool/build_openjam_database.py.
String categoryLabelForSlug(String? slug) {
  const map = {
    'food': 'Food & Drink',
    'drink': 'Food & Drink',
    'body': 'Body & Clothes',
    'clothing': 'Body & Clothes',
    'home': 'Home & Objects',
    'tool': 'Home & Objects',
    'animal': 'Animals',
    'plant': 'Nature',
    'nature': 'Nature',
    'vehicle': 'Travel',
    'family': 'People & Family',
    'person': 'People & Family',
    'relationship': 'People & Family',
    'profession': 'Work & Jobs',
    'emotion': 'Emotions & Mind',
    'society': 'Society',
    'place': 'Places & Travel',
    'country': 'Places & Travel',
    'city': 'Places & Travel',
    'travel': 'Travel',
    'work': 'Work & Business',
    'school': 'Education',
    'sport': 'Sports & Hobbies',
    'arts': 'History & Culture',
    'religion': 'History & Culture',
    'media': 'Communication',
    'health': 'Health & Feelings',
    'science': 'Advanced Concepts',
    'technology': 'Technology',
    'time': 'Time & Plans',
    'money': 'Shopping & Money',
    'quality': 'Colors & Adjectives',
    'action': 'Daily Actions',
    'abstract': 'Thinking',
    'event': 'Society',
  };
  return map[slug] ?? 'General';
}
