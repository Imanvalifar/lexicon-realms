import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart' hide WordSense, ExpressionSense;
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';

void main() {
  group('Bundled Openjam seed database (v0.8.9)', () {
    late Directory tmp;
    late AppDatabase db;
    late LocalVocabularyDataSource local;

    setUpAll(() async {
      tmp = Directory.systemTemp.createTempSync('lexicon_seed_test');
      final gz = File('assets/database/vocabulary_seed.sqlite.gz').readAsBytesSync();
      final dbFile = File('${tmp.path}${Platform.pathSeparator}vocabulary.sqlite')
        ..writeAsBytesSync(gzip.decode(gz));
      db = AppDatabase.openFile(dbFile);
      local = LocalVocabularyDataSource(db);
    });

    tearDownAll(() async {
      await db.close();
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    test('contains the full dataset with Persian category names and expressions', () async {
      final info = await local.getDatasetInfo();
      expect(info.datasetVersion, '0.8.9');
      expect(info.wordCount, 20962); // 20,950 Openjam + 12 curated-only
      expect(info.senseCount, 36085);
      expect(info.translationCount, 36085);
      expect(info.categoryCount, 35);
      expect(info.expressionCount, 151);
      expect(info.curatedWordCount, 482);

      final categories = await local.getCategories();
      expect(categories.length, 35);
      expect(categories.every((c) => (c.nameFa ?? '').isNotEmpty), isTrue);
      expect(categories.every((c) => (c.wordCount ?? 0) > 0), isTrue);

      final expressions = await local.getExpressions(level: 'B1', limit: 100);
      expect(expressions, isNotEmpty);
      expect(expressions.first.english, isNotEmpty);
      expect(expressions.first.translationFa, isNotEmpty);
    });

    test('polysemy is preserved: bank has separate senses and translations', () async {
      final bank = await local.lookup('bank');
      expect(bank, isNotNull);
      final openjamSenses = bank!.senses.where((s) => !s.isCurated).toList();
      expect(openjamSenses.length, greaterThanOrEqualTo(2));
      final meanings = openjamSenses.map((s) => s.translationFa).toSet();
      expect(meanings.length, greaterThanOrEqualTo(2));
      expect(openjamSenses.every((s) => s.definitionEn.isNotEmpty), isTrue);
      expect(openjamSenses.every((s) => s.exampleEn != null && s.exampleEn!.isNotEmpty), isTrue);
    });

    test('curated vocabulary is merged without losing ids, translations or synonyms', () async {
      final apple = await local.lookup('apple');
      expect(apple, isNotNull);
      expect(apple!.id, 'a1_apple');
      expect(apple.isCurated, isTrue);
      expect(apple.translationFa, 'سیب');
      expect(apple.senses.any((s) => s.isCurated), isTrue);

      // Curated synonyms survive alongside Openjam senses.
      final happy = await local.lookup('happy');
      expect(happy, isNotNull);
      expect(happy!.isCurated, isTrue);
      expect(happy.synonyms, isNotEmpty);
      expect(happy.senses.any((s) => s.isCurated), isTrue);

      final pants = await local.lookup('pants');
      expect(pants, isNotNull);
      expect(pants!.isCurated, isTrue);
      expect(pants.translationFa, isNotEmpty);
      expect(pants.senses, isNotEmpty);
    });

    test('search works for English, Persian and inflected forms', () async {
      final english = await local.searchEnglish('run', 20);
      expect(english.map((e) => e.english), contains('run'));

      final persian = await local.searchPersian('سیب', 20);
      expect(persian.any((e) => e.english == 'apple'), isTrue);

      final inflected = await local.lookup('ran');
      expect(inflected, isNotNull);
      expect(inflected!.english, 'run');

      final missing = await local.lookup('zzzznotaword');
      expect(missing, isNull);
    });

    test('CEFR levels and category filters are indexed and accurate', () async {
      final a1 = await local.getByLevels(['A1'], limit: 500);
      expect(a1, isNotEmpty);
      expect(a1.every((e) => e.level == 'A1'), isTrue);

      final a1Animals = await local.getByLevels(['A1'], categories: ['Animals'], limit: 200);
      expect(a1Animals, isNotEmpty);
      expect(a1Animals.every((e) => e.primaryCategory == 'Animals'), isTrue);

      // All six CEFR bands are represented offline.
      for (final level in const ['A1', 'A2', 'B1', 'B2', 'C1', 'C2']) {
        final words = await local.getByLevels([level], limit: 5);
        expect(words, isNotEmpty, reason: level);
      }
    });

    test('game words expose curated ids and Openjam primary senses', () async {
      final words = await local.getGameWordItems();
      expect(words.length, greaterThanOrEqualTo(20950));
      final apple = words.firstWhere((w) => w.word == 'apple');
      expect(apple.id, 'a1_apple');
      expect(apple.translationFa, 'سیب');
      final happy = words.firstWhere((w) => w.word == 'happy');
      expect(happy.synonyms, isNotEmpty);

      final openjamOnly = words.firstWhere((w) => w.word == 'abandon');
      expect(openjamOnly.id, isNot(startsWith('a1_')));
      expect(openjamOnly.translationFa, isNotEmpty);
      expect(openjamOnly.definitionEn, isNotEmpty);
      expect(openjamOnly.phonetic, startsWith('/'));
    });

    test('remote-fetched words can be cached and read back offline', () async {
      const entry = VocabularyEntry(
        id: 'remote-test-word',
        dictionaryId: 'remote-test-word',
        english: 'zorbleflax',
        level: 'B2',
        ipa: 'zɔːrbləflæks',
        audioUrl: 'https://audio.openjam.amirj4m.com/us/zorbleflax.mp3',
        primaryCategory: 'Technology',
        senses: [
          WordSense(
            id: 'remote-test-sense',
            wordId: 'remote-test-word',
            partOfSpeech: 'noun',
            senseOrder: 1,
            definitionEn: 'a hypothetical test word',
            exampleEn: 'This is a zorbleflax.',
            translationFa: 'واژهٔ آزمایشی',
            exampleFa: 'این یک واژهٔ آزمایشی است.',
          ),
        ],
        categories: [VocabularyCategory(id: 'remote-cat:technology', slug: 'technology', nameEn: 'Technology')],
      );
      await local.cacheEntry(entry);
      final cached = await local.lookup('zorbleflax');
      expect(cached, isNotNull);
      expect(cached!.translationFa, 'واژهٔ آزمایشی');
      expect(cached.ipa, 'zɔːrbləflæks');
      expect(cached.audioUrl, contains('zorbleflax.mp3'));
    });
  });
}
