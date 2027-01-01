import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/dataset_meta_keys.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/web_starter_promotion.dart';
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';

void main() {
  test('a read crossing promotion cannot repopulate the old cache', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final local = LocalVocabularyDataSource(db);
    final inFlight = local.getGameWordItems();
    local.invalidateGameWordCache();
    final previous = await inFlight;
    final refreshed = await local.getGameWordItems();
    expect(refreshed, isNot(same(previous)));
    expect(await local.getGameWordItems(), same(refreshed));
  });

  test('web promotion rolls back late failure and keeps player rows', () async {
    final db = AppDatabase.memory();
    final source = AppDatabase.memory();
    addTearDown(db.close);
    addTearDown(source.close);
    final hash = 'a'.padLeft(64, 'a');
    final identity = 'starter:$hash';
    for (final target in [db, source]) {
      final starter = identical(target, db);
      await target.customStatement(
        "INSERT INTO dataset_meta VALUES ('schema_version','1.0.0'),"
        "('word_count',?),('dataset_version',?)",
        [starter ? '1' : '257', starter ? identity : 'full-v1'],
      );
    }
    await db.writeAppMeta(DatasetMetaKeys.localVersion, identity);
    expect(await db.isWebStarterFor(hash), isFalse);
    await db.customStatement(
      "INSERT INTO dataset_meta VALUES ('web_seed_state','incomplete')",
    );
    await db.customStatement(
      "INSERT INTO words (id, english) VALUES ('1','dog')",
    );
    await db.customStatement(
      "INSERT INTO learning_progress (word_id,attempts) VALUES ('1',7)",
    );
    await source.customStatement(
      'WITH RECURSIVE ids(n) AS (VALUES(1) UNION ALL '
      'SELECT n + 1 FROM ids WHERE n < 257) '
      "INSERT INTO words (id,english) SELECT n,'word'||n FROM ids",
    );

    Future<bool> promote(String digest) => db.promoteWebStarter(
      verifiedFull: source,
      fullScriptSha256: digest,
    );

    expect(await db.isWebStarterFor(hash), isTrue);
    final stale = 'b'.padLeft(64, 'b');
    expect(await db.isWebStarterFor(stale), isFalse);
    expect(await promote(stale), isFalse);
    await db.customStatement(
      'CREATE TRIGGER reject_update BEFORE UPDATE ON app_meta '
      "BEGIN SELECT RAISE(ABORT,'late failure'); END",
    );
    await expectLater(
      promote(hash),
      throwsA(predicate<Object>((e) => e.toString().contains('late failure'))),
    );
    expect(await db.readDatasetMeta('web_seed_state'), 'incomplete');
    expect(await db.isWebStarterFor(hash), isTrue);
    expect(await db.readAppMeta(DatasetMetaKeys.localVersion), identity);
    expect((await db.select(db.words).getSingle()).english, 'dog');

    await db.customStatement('DROP TRIGGER reject_update');
    expect(await promote(hash), isTrue);
    expect(await db.isWebStarterFor(hash), isFalse);
    expect(await promote(hash), isFalse);
    expect(await db.readDatasetMeta('web_seed_state'), isNull);
    expect(await db.readAppMeta(DatasetMetaKeys.localVersion), 'full-v1');
    expect(await db.select(db.words).get(), hasLength(257));
    expect((await db.select(db.learningProgress).getSingle()).attempts, 7);
  });
}
