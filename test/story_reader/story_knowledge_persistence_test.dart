import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/local_story_data_source.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_knowledge_store.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/reader_word_status.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/repositories/player_progress_repository_impl.dart';

void main() {
  test('explicit lemma status persists across store instances (app restart) and syncs everywhere', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final local = LocalStoryDataSource(db);

    final store1 = StoryKnowledgeStore(local: local);
    await store1.preload(
      lemmaIds: ['l_go', 'l_run'],
      lemmaEnglishById: {'l_go': 'go', 'l_run': 'run'},
    );
    // Brand-new unassessed words are unknown.
    expect(store1.statusFor('l_go'), ReaderWordStatus.unknown);
    expect(store1.statusFor('l_run'), ReaderWordStatus.unknown);

    // Encounter counter records first_encountered without marking known/learning.
    await store1.recordEncounter(lemmaId: 'l_go', lemmaEnglish: 'go');
    await store1.recordEncounter(lemmaId: 'l_go', lemmaEnglish: 'go');
    expect(store1.statusFor('l_go'), ReaderWordStatus.unknown);

    await store1.setExplicitStatus(
      lemmaId: 'l_go',
      lemmaEnglish: 'go',
      status: ReaderWordStatus.known,
    );
    expect(store1.statusFor('l_go'), ReaderWordStatus.known);

    // Simulate full app restart with a fresh store instance over same DB file.
    final storeAfterRestart = StoryKnowledgeStore(
      local: LocalStoryDataSource(db),
    );
    await storeAfterRestart.preload(
      lemmaIds: ['l_go', 'l_run'],
      lemmaEnglishById: {'l_go': 'go', 'l_run': 'run'},
    );
    expect(storeAfterRestart.statusFor('l_go'), ReaderWordStatus.known);
    expect(storeAfterRestart.statusFor('l_run'), ReaderWordStatus.unknown);

    final knowledgeRows = await db
        .customSelect('SELECT * FROM reader_word_knowledge')
        .get();
    expect(knowledgeRows, isNotEmpty);
    final row = knowledgeRows.firstWhere(
      (r) => r.read<String>('lemma_id') == 'l_go',
    );
    expect(row.read<int>('encounters'), greaterThanOrEqualTo(2));
    expect(row.readNullable<int>('last_reviewed_at'), isNotNull);
  });

  test(
    'review updates correct/incorrect counts and feeds learning_progress',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final local = LocalStoryDataSource(db);
      final srs = PlayerProgressRepositoryImpl(db: db);
      final store = StoryKnowledgeStore(local: local, srsProgress: srs);

      await store.recordReview(
        lemmaId: 'l_child',
        lemmaEnglish: 'child',
        knewIt: false,
      );
      expect(store.statusFor('l_child'), ReaderWordStatus.learning);

      final lp = await db
          .customSelect(
            "SELECT * FROM learning_progress WHERE word_id = 'l_child'",
          )
          .get();
      expect(lp.length, 1);
      expect(lp.first.read<int>('attempts'), 1);
      expect(lp.first.read<int>('incorrect_count'), 1);

      await store.recordReview(
        lemmaId: 'l_child',
        lemmaEnglish: 'child',
        knewIt: true,
      );
      expect(store.statusFor('l_child'), ReaderWordStatus.known);
      final kr = await db
          .customSelect(
            "SELECT * FROM reader_word_knowledge WHERE lemma_id = 'l_child'",
          )
          .getSingle();
      expect(kr.read<int>('correct_count'), 1);
      expect(kr.read<int>('incorrect_count'), 1);
      expect(kr.read<int>('encounters'), 2);
    },
  );

  test('merges game learning_progress stored under curated IDs for shared lemmas', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    // Seed minimal words row with curated_id mapping.
    await db.customStatement(
      "INSERT INTO words (id, english, curated_id, source_list) VALUES ('w_apple', 'apple', 'cur_apple', 'test')",
    );
    await db.customStatement(
      "INSERT INTO learning_progress (word_id, encounters, attempts, correct_count, incorrect_count, mastery, repetitions, interval_days, ease_factor) VALUES ('cur_apple', 6, 6, 5, 1, 0.88, 5, 16, 2.5)",
    );
    final local = LocalStoryDataSource(db);
    final result = await local.loadKnowledgeForLemmas(
      ['w_apple'],
      {'w_apple': 'apple'},
    );
    expect(result['w_apple']?.status, ReaderWordStatus.known);

    // Practiced but low mastery -> learning.
    await db.customStatement(
      "UPDATE learning_progress SET mastery = 0.35 WHERE word_id = 'cur_apple'",
    );
    final result2 = await local.loadKnowledgeForLemmas(
      ['w_apple'],
      {'w_apple': 'apple'},
    );
    expect(result2['w_apple']?.status, ReaderWordStatus.learning);
  });
}
