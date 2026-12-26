import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart' hide WordSense, ExpressionSense;
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/data/datasources/remote_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/data/repositories/player_progress_repository_impl.dart';
import 'package:lexicon_realms/features/vocabulary/data/repositories/vocabulary_repository_impl.dart';
import 'package:lexicon_realms/features/vocabulary/data/seed/seed_database_installer.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/audio_cache_service.dart';
import 'package:lexicon_realms/features/vocabulary/data/services/vocabulary_sync_service.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/services/game_question_generator.dart';
import 'package:sqlite3/sqlite3.dart';


VocabularyEntry makeEntry({
  required String id,
  required String word,
  required String fa,
  String def = 'a test definition',
  String example = '',
  String pos = 'noun',
  String level = 'A1',
  String category = 'Animals',
  String? audioUrl,
  List<String> forms = const [],
  List<String> synonyms = const [],
  String? ipa,
}) {
  return VocabularyEntry(
    id: id,
    dictionaryId: id,
    english: word,
    level: level,
    ipa: ipa,
    audioUrl: audioUrl,
    emoji: '✨',
    primaryCategory: category,
    senses: [
      WordSense(
        id: '$id:s1',
        wordId: id,
        partOfSpeech: pos,
        senseOrder: 1,
        definitionEn: def,
        exampleEn: example.isEmpty ? null : example,
        translationFa: fa,
        exampleFa: 'ترجمه مثال',
      ),
    ],
    forms: forms,
    synonyms: synonyms,
  );
}

Map<String, dynamic> remoteWordJson({
  String id = 'remote-word-1',
  String english = 'zorbleflax',
  String fa = 'واژهٔ آزمایشی',
}) {
  return {
    'id': id,
    'english': english,
    'frequency_rank': 5000,
    'level': 'B2',
    'senses': [
      {
        'part_of_speech': 'noun',
        'sense_order': 1,
        'definition_en': 'a made up test word',
        'example_en': 'The $english is here.',
        'translations': [
          {'language_code': 'fa', 'meaning': fa, 'example': 'این یک واژهٔ آزمایشی است.'},
        ],
      },
    ],
    'phonetics': [
      {'variant': 'us', 'ipa': 'zɔːrbləflæks', 'audio_url': 'https://audio.openjam.amirj4m.com/us/$english.mp3'},
    ],
    'categories': [
      {'slug': 'technology', 'name_en': 'Technology'},
    ],
    'resolved_from': null,
  };
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VocabularyRepository local-first behaviour', () {
    late AppDatabase db;
    late LocalVocabularyDataSource local;
    late int requests;
    late VocabularyRepositoryImpl repo;

    setUp(() {
      db = AppDatabase.memory();
      local = LocalVocabularyDataSource(db);
      requests = 0;
      final client = MockClient((request) async {
        requests++;
        final path = request.url.path;
        if (path == '/v1/words/zorbleflax') {
          return http.Response.bytes(utf8.encode(json.encode(remoteWordJson())), 200, headers: const {'content-type': 'application/json; charset=utf-8'});
        }
        if (path == '/v1/words/broken') {
          return http.Response('not json', 200);
        }
        if (path == '/v1/words/offlineword') {
          throw const SocketException('offline');
        }
        return http.Response('{"error":"not found"}', 404);
      });
      repo = VocabularyRepositoryImpl(
        local: local,
        remote: RemoteVocabularyDataSource(
          client: client,
          timeout: const Duration(seconds: 2),
          rateLimiter: RequestRateLimiter(maxRequests: 1000),
        ),
      );
    });

    tearDown(() async => db.close());

    test('missing word is fetched remotely, cached, and then served offline', () async {
      final fetched = await repo.lookup('zorbleflax');
      expect(fetched, isNotNull);
      expect(fetched!.english, 'zorbleflax');
      expect(fetched.translationFa, 'واژهٔ آزمایشی');
      expect(fetched.ipa, 'zɔːrbləflæks');
      expect(requests, 1);

      // Subsequent lookups never hit the network again, even with remote off.
      final offline = await repo.lookup('zorbleflax', allowRemote: false);
      expect(offline, isNotNull);
      expect(offline!.translationFa, 'واژهٔ آزمایشی');
      expect(requests, 1);
    });

    test('simultaneous lookups of the same missing word share one request', () async {
      final results = await Future.wait([
        repo.lookup('zorbleflax'),
        repo.lookup('zorbleflax'),
        repo.lookup('zorbleflax'),
        repo.lookup('ZORBLEFLAX'),
      ]);
      expect(results.every((e) => e != null), isTrue);
      expect(requests, 1);
    });

    test('offline / invalid responses return null without crashing or caching', () async {
      final offline = await repo.lookup('offlineword');
      expect(offline, isNull);
      final broken = await repo.lookup('broken');
      expect(broken, isNull);
      final missing = await repo.lookup('nothinghere');
      expect(missing, isNull);
      // Nothing was cached for failed lookups.
      expect(await repo.lookup('offlineword', allowRemote: false), isNull);
    });
  });

  group('GameQuestionGenerator', () {
    const generator = GameQuestionGenerator();
    late List<VocabularyEntry> pool;

    setUp(() {
      pool = [
        makeEntry(id: 'w1', word: 'apple', fa: 'سیب', def: 'a round red or green fruit', example: 'I ate an apple today.', pos: 'noun', level: 'A1', category: 'Food & Drink', audioUrl: 'https://audio/a.mp3', forms: ['apples']),
        makeEntry(id: 'w2', word: 'banana', fa: 'موز', def: 'a long yellow fruit', example: 'The banana is yellow.', pos: 'noun', level: 'A1', category: 'Food & Drink', audioUrl: 'https://audio/b.mp3', forms: ['bananas']),
        makeEntry(id: 'w3', word: 'big', fa: 'بزرگ', def: 'large in size', example: 'A big house.', pos: 'adjective', level: 'A1', category: 'Colors & Adjectives'),
        makeEntry(id: 'w4', word: 'large', fa: 'بزرگ', def: 'big in size or amount', example: 'A large room.', pos: 'adjective', level: 'A1', category: 'Colors & Adjectives'),
        makeEntry(id: 'w5', word: 'run', fa: 'دویدن', def: 'move fast on foot', example: 'They run every morning.', pos: 'verb', level: 'A2', category: 'Daily Actions', audioUrl: 'https://audio/r.mp3', forms: ['running', 'ran']),
        makeEntry(id: 'w6', word: 'cat', fa: 'گربه', def: 'a small furry pet animal', example: 'The cat sleeps.', pos: 'noun', level: 'A1', category: 'Animals'),
        makeEntry(id: 'w7', word: 'dog', fa: 'سگ', def: 'a loyal domestic animal', example: 'The dog barks.', pos: 'noun', level: 'A1', category: 'Animals'),
        makeEntry(id: 'w8', word: 'bird', fa: 'پرنده', def: 'an animal that can fly', example: 'The bird sings.', pos: 'noun', level: 'A1', category: 'Animals'),
      ];
    });

    test('multiple-choice questions have exactly one unique correct option', () {
      final questions = generator.generate(
        pool: pool,
        request: const QuestionRequest(
          count: 6,
          kinds: [
            QuestionKind.multipleChoiceEnToFa,
            QuestionKind.multipleChoiceFaToEn,
            QuestionKind.definitionToWord,
            QuestionKind.wordToDefinition,
          ],
          cefrLevels: ['A1'],
          seed: 7,
        ),
      );
      expect(questions.length, 6);
      for (final q in questions) {
        expect(q.options.length, 4, reason: '${q.kind} ${q.prompt}');
        expect(q.options.toSet().length, q.options.length);
        expect(q.options.where((o) => o == q.correctAnswer).length, 1);
        expect(generator.validate(q), isTrue);
      }
    });

    test('distractors never reuse the correct translation of a synonymous word', () {
      final big = pool.firstWhere((e) => e.id == 'w3');
      // For "big" -> Persian, "large" shares the same Persian meaning, so it must
      // not appear as an English option, and the Persian option list stays unique.
      final questions = generator.generate(
        pool: pool,
        request: const QuestionRequest(
          count: 20,
          kinds: [QuestionKind.multipleChoiceFaToEn, QuestionKind.multipleChoiceEnToFa],
          cefrLevels: ['A1'],
          priorityWordIds: ['w3', 'w4'],
          seed: 3,
        ),
      );
      for (final q in questions) {
        if (q.wordId == 'w3' && q.kind == QuestionKind.multipleChoiceEnToFa) {
          expect(q.options, isNot(contains('large')));
        }
        expect(q.options.where((o) => o == q.correctAnswer).length, 1);
      }
      // The pool still contains "large"; the guard only applies to distractors.
      expect(big.translationFa, 'بزرگ');
    });

    test('respects CEFR filter, exclusions and priority order', () {
      final onlyA2 = generator.generate(
        pool: pool,
        request: const QuestionRequest(count: 5, cefrLevels: ['A2'], seed: 1),
      );
      expect(onlyA2.every((q) => q.wordId == 'w5'), isTrue);

      final excluded = generator.generate(
        pool: pool,
        request: const QuestionRequest(
          count: 10,
          cefrLevels: ['A1'],
          excludeWordIds: {'w1', 'w2'},
          seed: 2,
        ),
      );
      expect(excluded.any((q) => q.wordId == 'w1' || q.wordId == 'w2'), isFalse);

      final prioritized = generator.generate(
        pool: pool,
        request: const QuestionRequest(
          count: 3,
          cefrLevels: ['A1'],
          priorityWordIds: ['w7', 'w6'],
          seed: 5,
        ),
      );
      expect(prioritized.take(2).map((q) => q.wordId).toSet(), {'w6', 'w7'});
    });

    test('sentence cloze uses verified examples and never repeats a word', () {
      final questions = generator.generate(
        pool: pool,
        request: const QuestionRequest(
          count: 6,
          kinds: [QuestionKind.sentenceCloze],
          cefrLevels: ['A1'],
          seed: 11,
        ),
      );
      expect(questions, isNotEmpty);
      for (final q in questions) {
        expect(q.prompt, contains('_____'));
        expect(q.spokenText, isNot(contains('_____')));
        expect(q.options, contains(q.correctAnswer));
      }
      expect(questions.map((q) => q.wordId).toSet().length, questions.length);
    });

    test('spelling questions provide every letter plus decoys', () {
      final questions = generator.generate(
        pool: pool,
        request: const QuestionRequest(
          count: 5,
          kinds: [QuestionKind.spelling],
          cefrLevels: ['A1'],
          seed: 4,
        ),
      );
      expect(questions, isNotEmpty);
      for (final q in questions) {
        expect(q.options.length, greaterThan(q.correctAnswer.length));
        final bag = [...q.options];
        for (final ch in q.correctAnswer.split('')) {
          expect(bag.remove(ch), isTrue, reason: 'missing $ch for ${q.correctAnswer}');
        }
        expect(generator.validate(q), isTrue);
      }
    });

    test('listening requires audio metadata and expression questions are valid', () {
      final listening = generator.generate(
        pool: pool,
        request: const QuestionRequest(
          count: 5,
          kinds: [QuestionKind.listening],
          cefrLevels: ['A1'],
          seed: 9,
        ),
      );
      expect(listening, isNotEmpty);
      expect(listening.every((q) => q.audioUrl != null), isTrue);

      const expressions = [
        VocabularyExpression(
          id: 'e1',
          english: 'call back',
          level: 'A2',
          audioUrl: 'https://audio/call-back.mp3',
          senses: [
            ExpressionSense(id: 'e1s1', senseOrder: 1, definitionEn: 'to phone someone again', translationFa: 'دوباره زنگ زدن'),
          ],
        ),
        VocabularyExpression(
          id: 'e2',
          english: 'give up',
          level: 'A2',
          senses: [
            ExpressionSense(id: 'e2s1', senseOrder: 1, definitionEn: 'to stop trying', translationFa: 'تسلیم شدن'),
          ],
        ),
      ];
      final exprQuestions = generator.generateFromExpressions(
        expressions: expressions,
        pool: pool,
        count: 2,
        seed: 3,
      );
      expect(exprQuestions, isNotEmpty);
      for (final q in exprQuestions) {
        expect(q.kind, QuestionKind.expressionMeaning);
        expect(q.options, contains(q.correctAnswer));
        expect(q.options.toSet().length, q.options.length);
        expect(generator.validate(q), isTrue);
      }
    });

    test('validate rejects ambiguous or malformed questions', () {
      const bad = GeneratedQuestion(
        id: 'x',
        kind: QuestionKind.multipleChoiceFaToEn,
        prompt: 'سیب',
        options: ['apple', 'apple', 'cat'],
        correctAnswer: 'apple',
        spokenText: 'apple',
      );
      expect(generator.validate(bad), isFalse);
      const missingAnswer = GeneratedQuestion(
        id: 'y',
        kind: QuestionKind.multipleChoiceFaToEn,
        prompt: 'سیب',
        options: ['cat', 'dog'],
        correctAnswer: 'apple',
        spokenText: 'apple',
      );
      expect(generator.validate(missingAnswer), isFalse);
    });
  });

  group('PlayerProgressRepository', () {
    late AppDatabase db;
    late PlayerProgressRepositoryImpl repo;

    setUp(() {
      db = AppDatabase.memory();
      repo = PlayerProgressRepositoryImpl(db: db, clock: () => DateTime(2026, 1, 1, 12));
    });

    tearDown(() async => db.close());

    test('answers update mastery, SM-2 schedule and answer history', () async {
      await repo.ensureSession('s1', gameType: 'orchardRush');
      await repo.recordAnswer(
        sessionId: 's1',
        wordId: 'a1_apple',
        correctAnswer: 'apple',
        isCorrect: true,
      );
      var p = await repo.getLearningProgress('a1_apple');
      expect(p, isNotNull);
      expect(p!.attempts, 1);
      expect(p.correctCount, 1);
      expect(p.repetitions, 1);
      expect(p.intervalDays, 1);
      expect(p.mastery, greaterThan(0));
      expect(p.reviewDueAt, isNotNull);

      await repo.recordAnswer(
        sessionId: 's1',
        wordId: 'a1_apple',
        correctAnswer: 'apple',
        isCorrect: false,
      );
      p = await repo.getLearningProgress('a1_apple');
      expect(p!.attempts, 2);
      expect(p.incorrectCount, 1);
      expect(p.repetitions, 0);
      expect(p.easeFactor, lessThan(2.5));

      await repo.completeSession(
        sessionId: 's1',
        score: 300,
        questionsAnswered: 2,
        correctAnswers: 1,
        incorrectAnswers: 1,
        victory: false,
        durationMs: 12000,
      );
      final session = await db
          .customSelect("SELECT * FROM game_sessions WHERE id = 's1'")
          .getSingle();
      expect(session.read<int>('score'), 300);
      expect(session.read<int>('victory'), 0);
      final history = await db.customSelect('SELECT * FROM answer_history').get();
      expect(history.length, 2);
    });

    test('favorites, notes and translation reports are stored separately', () async {
      await repo.setFavorite('a1_apple', true);
      expect(await repo.isFavorite('a1_apple'), isTrue);
      await repo.setNote('a1_apple', 'my note');
      await repo.reportTranslation(senseId: 'curated:a1_apple', meaning: 'سیب', comment: 'ok');
      final row = await db
          .customSelect("SELECT * FROM player_vocabulary WHERE word_id = 'a1_apple'")
          .getSingle();
      expect(row.read<int>('favorite'), 1);
      expect(row.readNullable<String>('note'), 'my note');
      final reports = await db.customSelect('SELECT * FROM translation_reports').get();
      expect(reports.length, 1);
    });
  });

  group('AudioCacheService', () {
    late Directory tmp;
    late AudioCacheService cache;
    late Map<String, int> downloads;
    late bool failNext;

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('lexicon_audio_test');
      downloads = {};
      failNext = false;
      cache = AudioCacheService(
        maxBytes: 100,
        directoryProvider: () async => tmp,
        download: (url) async {
          if (failNext) throw const SocketException('offline');
          downloads[url] = (downloads[url] ?? 0) + 1;
          return List<int>.filled(60, 1);
        },
      );
    });

    tearDown(() {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    test('downloads once, reuses cache, evicts LRU and keeps pinned files', () async {
      final a = await cache.resolve('https://audio/a.mp3');
      expect(a, isNotNull);
      expect(await cache.totalBytes(), 60);

      // Cache hit does not re-download.
      await cache.resolve('https://audio/a.mp3');
      expect(downloads['https://audio/a.mp3'], 1);

      // Second file exceeds the 100 byte limit -> least recently used (a) evicted.
      final b = await cache.resolve('https://audio/b.mp3');
      expect(b, isNotNull);
      expect(await cache.totalBytes(), 60);
      expect(await cache.getCachedFile('https://audio/a.mp3'), isNull);

      // Pin b, then fetch a again: a is evicted because b is pinned.
      await cache.pin('https://audio/b.mp3');
      await cache.resolve('https://audio/a.mp3');
      expect(await cache.getCachedFile('https://audio/b.mp3'), isNotNull);
      expect(await cache.getCachedFile('https://audio/a.mp3'), isNull);
      expect(await cache.isPinned('https://audio/b.mp3'), isTrue);

      // Failed downloads return null and leave no file.
      failNext = true;
      expect(await cache.resolve('https://audio/c.mp3'), isNull);
      expect(await cache.getCachedFile('https://audio/c.mp3'), isNull);
    });
  });

  group('VocabularySyncService', () {
    late Directory tmp;
    late File dbFile;
    late AppDatabase db;
    late LocalVocabularyDataSource local;
    late PlayerProgressRepositoryImpl progress;

    const fixtureWords = [
      {
        'id': 'w-apple',
        'english': 'apple',
        'frequency_rank': 100,
        'level': 'A1',
        'source_list': 'test',
        'senses': [
          {
            'id': 's-apple-1',
            'part_of_speech': 'noun',
            'sense_order': 1,
            'definition_en': 'a round fruit',
            'example_en': 'An apple a day.',
          },
        ],
      },
      {
        'id': 'w-newword',
        'english': 'newword',
        'frequency_rank': 200,
        'level': 'A2',
        'source_list': 'test',
        'senses': [
          {
            'id': 's-new-1',
            'part_of_speech': 'noun',
            'sense_order': 1,
            'definition_en': 'a word from the new dataset',
            'example_en': 'This is a newword.',
          },
        ],
      },
    ];
    const fixtureCategories = [
      {'id': 'c1', 'slug': 'food', 'name_en': 'Food', 'word_count': 2},
    ];
    const fixtureTranslations = [
      {'id': 't1', 'sense_id': 's-apple-1', 'language_code': 'fa', 'meaning': 'سیب', 'example': 'یک سیب در روز.'},
      {'id': 't2', 'sense_id': 's-new-1', 'language_code': 'fa', 'meaning': 'واژهٔ نو', 'example': 'این یک واژهٔ نو است.'},
    ];
    const fixturePhonetics = [
      {'word_id': 'w-apple', 'variant': 'us', 'ipa': 'ˈæpəl', 'audio_url': 'https://audio/apple.mp3'},
      {'word_id': 'w-newword', 'variant': 'us', 'ipa': 'njuːwɜːd', 'audio_url': 'https://audio/newword.mp3'},
    ];
    const fixtureForms = [
      {'form': 'apples', 'word_id': 'w-apple', 'form_type': 'plural'},
    ];
    const fixtureWordCategories = [
      {'word_id': 'w-apple', 'category_id': 'c1'},
      {'word_id': 'w-newword', 'category_id': 'c1'},
    ];
    const fixtureExpressions = [
      {
        'id': 'e1',
        'english': 'call back',
        'head_word_id': 'w-apple',
        'head_english': 'call',
        'frequency_rank': 1,
        'level': 'A2',
        'source_list': 'test',
        'phonetics': [
          {'variant': 'us', 'ipa': 'kɔl bæk', 'audio_url': 'https://audio/call-back.mp3'},
        ],
        'senses': [
          {
            'id': 'es1',
            'sense_order': 1,
            'definition_en': 'phone again',
            'example_en': 'Call me back.',
            'translations': [
              {'id': 'et1', 'language_code': 'fa', 'meaning': 'دوباره زنگ زدن', 'example': 'بعداً زنگ بزن.'},
            ],
          },
        ],
      },
    ];

    MockClient syncClient({String remoteVersion = '0.9.0', int wordCount = 2, bool manifestDown = false}) {
      const base = 'https://example.test/data/json';
      final files = {
        'words_en.json': fixtureWords,
        'categories.json': fixtureCategories,
        'word_categories.json': fixtureWordCategories,
        'translations_fa.json': fixtureTranslations,
        'expressions.json': fixtureExpressions,
        'phonetics.json': fixturePhonetics,
        'word_forms.json': fixtureForms,
      };
      return MockClient((request) async {
        final url = request.url.toString();
        if (request.url.path == '/v1/meta') {
          return http.Response(
            json.encode({
              'dataset_version': remoteVersion,
              'word_count': '$wordCount',
              'expression_count': '1',
              'license': 'MIT',
              'homepage': 'https://github.com/amirj4m/openjam',
              'source_attribution': 'test',
            }),
            200,
          );
        }
        if (request.url.path == '/v1/bulk/manifest') {
          if (manifestDown) return http.Response('{"error":"down"}', 500);
          return http.Response(
            json.encode({
              'dataset_version': remoteVersion,
              'files': {
                'words': '$base/words_en.json',
                'categories': '$base/categories.json',
                'word_categories': '$base/word_categories.json',
                'translations': {'fa': '$base/translations_fa.json'},
                'expressions': '$base/expressions.json',
              },
            }),
            200,
          );
        }
        for (final e in files.entries) {
          if (url.endsWith('/${e.key}')) {
            return http.Response.bytes(utf8.encode(json.encode(e.value)), 200);
          }
        }
        return http.Response('{"error":"not found"}', 404);
      });
    }

    setUp(() async {
      tmp = Directory.systemTemp.createTempSync('lexicon_sync_test');
      dbFile = File('${tmp.path}${Platform.pathSeparator}vocabulary.sqlite');
      db = AppDatabase.openFile(dbFile);
      local = LocalVocabularyDataSource(db);
      progress = PlayerProgressRepositoryImpl(db: db);
      // Seed initial state: dataset v0.8.9, one old word, user progress and a favorite.
      await db.writeAppMeta('local_dataset_version', '0.8.9');
      await db.writeAppMeta('local_schema_version', '1.0.0');
      await db.customStatement(
        "INSERT INTO words (id, english, level, source_list, primary_category) VALUES ('w-old', 'oldword', 'A1', 'seed', 'Animals')",
      );
      await db.customStatement(
        "INSERT INTO word_senses (id, word_id, part_of_speech, sense_order, definition_en) VALUES ('s-old', 'w-old', 'noun', 1, 'old word')",
      );
      await db.customStatement(
        "INSERT INTO sense_translations (id, sense_id, language_code, meaning) VALUES ('t-old', 's-old', 'fa', 'واژهٔ قدیمی')",
      );
      await db.customStatement(
        "INSERT INTO curated_words (id, word, definition_en, translation_fa) VALUES ('a1_apple', 'apple', 'A curated round fruit', 'سیب')",
      );
      await progress.setFavorite('a1_apple', true);
      await progress.recordAnswer(
        sessionId: 'sess-1',
        wordId: 'a1_apple',
        correctAnswer: 'apple',
        isCorrect: true,
      );
    });

    tearDown(() async {
      await db.close();
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
    });

    test('downloads manifest files, imports transactionally and preserves user data', () async {
      final sync = VocabularySyncService(
        db: db,
        local: local,
        remote: RemoteVocabularyDataSource(client: syncClient(), rateLimiter: RequestRateLimiter(maxRequests: 1000)),
        databaseFile: dbFile,
        clock: () => DateTime(2026, 1, 2),
      );

      final outcome = await sync.syncIfNeeded(force: true);
      expect(outcome.success, isTrue, reason: outcome.message);
      expect(outcome.status, 'updated');
      expect(outcome.toVersion, '0.9.0');
      expect(outcome.wordsImported, 2);

      // New dataset is live and the old word is gone.
      final newWord = await local.lookup('newword');
      expect(newWord, isNotNull);
      expect(newWord!.translationFa, 'واژهٔ نو');
      expect(await local.lookup('oldword'), isNull);

      // Curated content survived the sync (curated translation kept).
      final apple = await local.lookup('apple');
      expect(apple, isNotNull);
      expect(apple!.id, 'a1_apple');
      expect(apple.translationFa, 'سیب');
      expect(apple.senses.any((s) => s.isCurated && s.definitionEn == 'A curated round fruit'), isTrue);

      // User data survived untouched.
      expect(await progress.isFavorite('a1_apple'), isTrue);
      final p = await progress.getLearningProgress('a1_apple');
      expect(p, isNotNull);
      expect(p!.attempts, 1);
      expect(await db.readAppMeta('local_dataset_version'), '0.9.0');
      expect(await db.readAppMeta('last_sync_status'), 'success');
    });

    test('failed sync keeps the previous dataset and user data intact', () async {
      final sync = VocabularySyncService(
        db: db,
        local: local,
        remote: RemoteVocabularyDataSource(
          client: syncClient(wordCount: 99), // count mismatch -> validation failure
          rateLimiter: RequestRateLimiter(maxRequests: 1000),
        ),
        databaseFile: dbFile,
        clock: () => DateTime(2026, 1, 2),
      );

      final outcome = await sync.syncIfNeeded(force: true);
      expect(outcome.success, isFalse);
      expect(outcome.status, 'error');
      expect(await db.readAppMeta('local_dataset_version'), '0.8.9');
      expect((await local.lookup('oldword'))?.translationFa, 'واژهٔ قدیمی');
      expect(await progress.isFavorite('a1_apple'), isTrue);
      expect((await progress.getLearningProgress('a1_apple'))?.attempts, 1);
    });

    test('manifest failure and offline meta keep local data and report status', () async {
      final sync = VocabularySyncService(
        db: db,
        local: local,
        remote: RemoteVocabularyDataSource(
          client: syncClient(manifestDown: true),
          rateLimiter: RequestRateLimiter(maxRequests: 1000),
        ),
        databaseFile: dbFile,
        clock: () => DateTime(2026, 1, 2),
      );
      final outcome = await sync.syncIfNeeded(force: true);
      expect(outcome.success, isFalse);
      expect(outcome.status, 'error');
      expect(await db.readAppMeta('local_dataset_version'), '0.8.9');
      expect(await local.lookup('oldword'), isNotNull);

      // Offline client: no crash, status reports offline.
      final offlineSync = VocabularySyncService(
        db: db,
        local: local,
        remote: RemoteVocabularyDataSource(
          client: MockClient((_) async => throw const SocketException('no network')),
          rateLimiter: RequestRateLimiter(maxRequests: 1000),
        ),
        databaseFile: dbFile,
        clock: () => DateTime(2026, 1, 3),
      );
      final offlineOutcome = await offlineSync.syncIfNeeded(force: true);
      expect(offlineOutcome.success, isFalse);
      expect(offlineOutcome.status, 'offline');
      expect(await db.readAppMeta('last_sync_status'), 'offline');
    });

    test('checkForUpdate is throttled and reports up-to-date correctly', () async {
      var now = DateTime(2026, 2, 1, 10);
      final sync = VocabularySyncService(
        db: db,
        local: local,
        remote: RemoteVocabularyDataSource(
          client: syncClient(remoteVersion: '0.8.9'),
          rateLimiter: RequestRateLimiter(maxRequests: 1000),
        ),
        databaseFile: dbFile,
        clock: () => now,
      );
      final first = await sync.checkForUpdate();
      expect(first.checked, isTrue);
      expect(first.updateAvailable, isFalse);

      now = now.add(const Duration(minutes: 5));
      final throttled = await sync.checkForUpdate();
      expect(throttled.checked, isFalse);
      expect(throttled.message, 'throttled');
    });
  });

  group('SeedDatabaseInstaller', () {
    test(
      'extracts bundled seed, reuses it, and upgrades without losing user data',
      () async {
      final tmp = Directory.systemTemp.createTempSync('lexicon_installer_test');
      addTearDown(() async {
        for (var attempt = 0; attempt < 10; attempt++) {
          if (!tmp.existsSync()) return;
          try {
            tmp.deleteSync(recursive: true);
            return;
          } on PathAccessException {
            await Future<void>.delayed(const Duration(milliseconds: 100));
          }
        }
      });
      final installer = SeedDatabaseInstaller(directoryProvider: () async => tmp);

      final first = await installer.ensureInstalled();
      expect(first.freshlyExtracted, isTrue);
      expect(first.datasetVersion, '0.8.9');
      expect(first.databaseFile.existsSync(), isTrue);

      // Second call must not re-extract.
      final second = await installer.ensureInstalled();
      expect(second.freshlyExtracted, isFalse);
      expect(second.datasetVersion, '0.8.9');

      // Simulate an app update from an older dataset with existing user data.
      final raw = sqlite3.open(first.databaseFile.path);
      raw.execute("UPDATE app_meta SET value = '0.8.8' WHERE key = 'local_dataset_version'");
      raw.execute(
        "INSERT INTO player_vocabulary (word_id, saved, favorite, created_at, updated_at) VALUES ('a1_apple', 1, 1, 1, 1)",
      );
      raw.execute(
        "INSERT INTO learning_progress (word_id, encounters, attempts, correct_count, mastery) VALUES ('a1_apple', 1, 1, 1, 0.5)",
      );
      raw.close();

      final upgraded = await installer.ensureInstalled();
      expect(upgraded.freshlyExtracted, isFalse);
      expect(upgraded.upgradedFromVersion, '0.8.8');
      expect(upgraded.datasetVersion, '0.8.9');

      final check = sqlite3.open(first.databaseFile.path, mode: OpenMode.readOnly);
      try {
        expect(
          check.select("SELECT value FROM app_meta WHERE key = 'local_dataset_version'").first['value'],
          '0.8.9',
        );
        expect(check.select("SELECT COUNT(*) AS c FROM player_vocabulary").first['c'], 1);
        expect(check.select("SELECT COUNT(*) AS c FROM learning_progress").first['c'], 1);
        expect((check.select("SELECT COUNT(*) AS c FROM words").first['c'] as int), greaterThan(20950));
        expect(check.select('PRAGMA integrity_check').first.values.first, 'ok');
      } finally {
        check.close();
      }
    }, timeout: const Timeout(Duration(minutes: 2)));
  });
}

/// Keeps `Uint8List` import used for platforms where http returns typed bytes.
Uint8List bytesOf(String s) => Uint8List.fromList(utf8.encode(s));
