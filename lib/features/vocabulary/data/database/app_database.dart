import 'dart:io' show File;

import 'package:drift/drift.dart';

import 'app_database_executor.dart';

part 'app_database.g.dart';

/// ============================================================================
/// Dictionary tables — populated from the bundled Openjam seed and replaced
/// transactionally by dataset sync. Never store user progress here.
/// ============================================================================

class DatasetMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class Words extends Table {
  TextColumn get id => text()();
  TextColumn get english => text().unique()();
  IntColumn get frequencyRank => integer().nullable()();
  TextColumn get level => text().nullable()();
  TextColumn get sourceList => text().nullable()();
  TextColumn get curatedId => text().nullable()();
  TextColumn get emoji => text().nullable()();
  TextColumn get primaryCategory => text().nullable()();
  BoolColumn get curatedLocked =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class WordSenses extends Table {
  TextColumn get id => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get partOfSpeech => text()();
  IntColumn get senseOrder => integer()();
  TextColumn get definitionEn => text()();
  TextColumn get exampleEn => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('openjam'))();

  @override
  Set<Column> get primaryKey => {id};
}

class SenseTranslations extends Table {
  TextColumn get id => text()();
  TextColumn get senseId =>
      text().references(WordSenses, #id, onDelete: KeyAction.cascade)();
  TextColumn get languageCode => text()();
  TextColumn get meaning => text()();
  TextColumn get example => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('openjam'))();

  @override
  Set<Column> get primaryKey => {id};
}

class WordPhonetics extends Table {
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get variant => text()();
  TextColumn get ipa => text().nullable()();
  TextColumn get audioUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {wordId, variant};
}

class WordForms extends Table {
  TextColumn get form => text()();
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get formType => text().nullable()();

  @override
  Set<Column> get primaryKey => {form, wordId};
}

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text().unique()();
  TextColumn get nameEn => text()();
  TextColumn get nameFa => text().nullable()();
  TextColumn get parentId => text().nullable().references(
    Categories,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get groupSlug => text().nullable()();
  IntColumn get wordCount => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class WordCategories extends Table {
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();
  TextColumn get categoryId =>
      text().references(Categories, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {wordId, categoryId};
}

@DataClassName('ExpressionRow')
class Expressions extends Table {
  TextColumn get id => text()();
  TextColumn get english => text().unique()();
  TextColumn get headWordId => text().nullable()();
  TextColumn get headEnglish => text().nullable()();
  IntColumn get frequencyRank => integer().nullable()();
  TextColumn get level => text().nullable()();
  TextColumn get sourceList => text().nullable()();
  TextColumn get ipa => text().nullable()();
  TextColumn get audioUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ExpressionSenses extends Table {
  TextColumn get id => text()();
  TextColumn get expressionId =>
      text().references(Expressions, #id, onDelete: KeyAction.cascade)();
  IntColumn get senseOrder => integer()();
  TextColumn get definitionEn => text()();
  TextColumn get exampleEn => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class ExpressionTranslations extends Table {
  TextColumn get id => text()();
  TextColumn get expressionSenseId =>
      text().references(ExpressionSenses, #id, onDelete: KeyAction.cascade)();
  TextColumn get languageCode => text()();
  TextColumn get meaning => text()();
  TextColumn get example => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// App-curated vocabulary migrated from assets/data/vocabulary.json.
/// Curated translations/definitions are preserved across dataset syncs.
class CuratedWords extends Table {
  TextColumn get id => text()();
  TextColumn get word => text().unique()();
  TextColumn get phonetic => text().withDefault(const Constant(''))();
  TextColumn get pos => text().withDefault(const Constant(''))();
  TextColumn get level => text().withDefault(const Constant('A1'))();
  TextColumn get category => text().withDefault(const Constant(''))();
  TextColumn get emoji => text().withDefault(const Constant(''))();
  TextColumn get definitionEn => text()();
  TextColumn get translationFa => text()();
  TextColumn get exampleEn => text().withDefault(const Constant(''))();
  TextColumn get exampleFa => text().withDefault(const Constant(''))();
  TextColumn get synonyms => text().withDefault(const Constant('[]'))();
  TextColumn get antonyms => text().withDefault(const Constant('[]'))();
  TextColumn get collocations => text().withDefault(const Constant('[]'))();
  TextColumn get openjamWordId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// ============================================================================
/// App-owned state — survives dataset updates.
/// ============================================================================

class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class PlayerVocabulary extends Table {
  TextColumn get wordId => text()();
  BoolColumn get saved => boolean().withDefault(const Constant(false))();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {wordId};
}

class LearningProgress extends Table {
  TextColumn get wordId => text()();
  IntColumn get encounters => integer().withDefault(const Constant(0))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get correctCount => integer().withDefault(const Constant(0))();
  IntColumn get incorrectCount => integer().withDefault(const Constant(0))();
  RealColumn get mastery => real().withDefault(const Constant(0))();
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get lastPlayedAt => integer().nullable()();
  IntColumn get lastCorrectAt => integer().nullable()();
  IntColumn get reviewDueAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {wordId};
}

class GameSessions extends Table {
  TextColumn get id => text()();
  TextColumn get gameType => text()();
  TextColumn get stageId => text().nullable()();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  IntColumn get durationMs => integer().nullable()();
  IntColumn get score => integer().withDefault(const Constant(0))();
  IntColumn get questionsAnswered => integer().withDefault(const Constant(0))();
  IntColumn get correctAnswers => integer().withDefault(const Constant(0))();
  IntColumn get incorrectAnswers => integer().withDefault(const Constant(0))();
  BoolColumn get victory => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class AnswerHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sessionId =>
      text().references(GameSessions, #id, onDelete: KeyAction.cascade)();
  TextColumn get wordId => text().nullable()();
  TextColumn get senseId => text().nullable()();
  TextColumn get selectedAnswer => text().nullable()();
  TextColumn get correctAnswer => text().nullable()();
  BoolColumn get isCorrect => boolean()();
  IntColumn get responseTimeMs => integer().nullable()();
  IntColumn get answeredAt => integer()();
}

class TranslationReports extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get senseId => text()();
  TextColumn get meaning => text().nullable()();
  TextColumn get comment => text().nullable()();
  IntColumn get createdAt => integer()();
}

/// ============================================================================
/// Database
/// ============================================================================

@DriftDatabase(
  tables: [
    DatasetMeta,
    Words,
    WordSenses,
    SenseTranslations,
    WordPhonetics,
    WordForms,
    Categories,
    WordCategories,
    Expressions,
    ExpressionSenses,
    ExpressionTranslations,
    CuratedWords,
    AppMeta,
    PlayerVocabulary,
    LearningProgress,
    GameSessions,
    AnswerHistory,
    TranslationReports,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens a database backed by [file], running SQLite on a background isolate
  /// so bulk imports and heavy queries never block the UI.
  factory AppDatabase.openFile(File file) =>
      AppDatabase(openNativeFileExecutor(file));

  /// In-memory database for tests.
  factory AppDatabase.memory() => AppDatabase(openNativeMemoryExecutor());

  @override
  int get schemaVersion => 1;

  Future<String?> readAppMeta(String key) async {
    final row = await (select(
      appMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeAppMeta(String key, String value) async {
    await into(
      appMeta,
    ).insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));
  }

  Future<String?> readDatasetMeta(String key) async {
    final row = await (select(
      datasetMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<Map<String, String>> readAllDatasetMeta() async {
    final rows = await select(datasetMeta).get();
    return {for (final r in rows) r.key: r.value};
  }

  // Shared by attached-file sync and isolated web starter promotion.
  static const tablesInDeleteOrder = [
    'expression_translations',
    'expression_senses',
    'expressions',
    'word_categories',
    'word_forms',
    'word_phonetics',
    'sense_translations',
    'word_senses',
    'words',
    'categories',
    'curated_words',
    'dataset_meta',
  ];
  static const tablesInInsertOrder = [
    'words',
    'word_senses',
    'sense_translations',
    'word_phonetics',
    'word_forms',
    'categories',
    'word_categories',
    'expressions',
    'expression_senses',
    'expression_translations',
    'curated_words',
    'dataset_meta',
  ];

  /// Replaces every dictionary table inside a single transaction using rows
  /// copied from an attached, validated seed database ([seedAlias]).
  /// App-owned tables (progress, sessions, favorites...) are untouched.
  Future<void> replaceDictionaryFrom(String seedAlias) async {
    await transaction(() async {
      for (final table in tablesInDeleteOrder) {
        await customStatement('DELETE FROM $table');
      }
      for (final table in tablesInInsertOrder) {
        await customStatement(
          'INSERT INTO $table SELECT * FROM $seedAlias.$table',
        );
      }
    });
  }
}
