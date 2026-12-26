import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/cloud/data/services/sync_merger.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

Map<String, dynamic> profile({
  String name = 'Explorer',
  int level = 1,
  int totalXp = 0,
  int coins = 150,
  int gems = 5,
  Map<String, Map<String, int>> stages = const {},
  List<String> words = const [],
  List<String> achievements = const [],
  int totalCorrect = 0,
  int totalStages = 0,
  List<String> companions = const ['knight_aldric', 'animal_bear'],
  Map<String, int> companionLevels = const {'knight_aldric': 1},
}) {
  return {
    'name': name,
    'level': level,
    'xp': 0,
    'totalXp': totalXp,
    'coins': coins,
    'gems': gems,
    'streakDays': 0,
    'lastActiveDate': null,
    'longestStreak': 0,
    'totalCorrectAnswers': totalCorrect,
    'totalWrongAnswers': 0,
    'totalStagesCompleted': totalStages,
    'bossesDefeated': 0,
    'bestCombo': 0,
    'perfectStages': 0,
    'encounteredWordIds': words,
    'stageRecords': {
      for (final entry in stages.entries)
        entry.key: {
          'stageId': entry.key,
          'stars': entry.value['stars'] ?? 0,
          'bestScore': entry.value['bestScore'] ?? 0,
          'attempts': entry.value['attempts'] ?? 0,
          'completions': entry.value['completions'] ?? 0,
        },
    },
    'unlockedAchievementIds': achievements,
    'questDate': null,
    'dailyCorrect': 0,
    'dailyStages': 0,
    'dailyReviews': 0,
    'activeAdultCompanionId': 'knight_aldric',
    'activeChildCompanionId': 'animal_bear',
    'unlockedCompanionIds': companions,
    'companionLevels': companionLevels,
    'ownedShopItemIds': <String>[],
    'equippedItemsByCompanion': <String, dynamic>{},
    'claimedDailyWordDate': null,
  };
}

void main() {
  const merger = SyncMerger();

  group('profile merge', () {
    test('uses the further-progressed side as base and unions/maxes the rest',
        () {
      final local = profile(
        name: 'Local Hero',
        level: 4,
        totalXp: 500,
        coins: 900,
        stages: {
          's1': {'stars': 3, 'bestScore': 100, 'attempts': 4, 'completions': 2},
        },
        words: ['a', 'b'],
        achievements: ['first_words'],
        totalCorrect: 10,
        totalStages: 3,
        companionLevels: {'knight_aldric': 2},
      );
      final remote = profile(
        name: 'Remote Hero',
        level: 2,
        totalXp: 200,
        coins: 50,
        stages: {
          's1': {'stars': 1, 'bestScore': 250, 'attempts': 9, 'completions': 1},
          's2': {'stars': 3, 'bestScore': 80, 'attempts': 2, 'completions': 2},
        },
        words: ['b', 'c'],
        achievements: ['streak_3'],
        totalCorrect: 25,
        totalStages: 1,
        companionLevels: {'knight_aldric': 5},
      );

      final merged = merger.merge(CloudDoc.profile, local, remote);

      expect(merged['name'], 'Local Hero');
      expect(merged['totalXp'], 500);
      expect(merged['level'], 4);
      expect(merged['coins'], 900);
      expect(merged['totalCorrectAnswers'], 25);
      expect(merged['totalStagesCompleted'], 3);
      expect((merged['encounteredWordIds'] as List).toSet(), {'a', 'b', 'c'});
      expect(
        (merged['unlockedAchievementIds'] as List).toSet(),
        {'first_words', 'streak_3'},
      );
      final stages = merged['stageRecords'] as Map<String, dynamic>;
      expect(stages.keys.toSet(), {'s1', 's2'});
      expect((stages['s1'] as Map)['stars'], 3);
      expect((stages['s1'] as Map)['bestScore'], 250);
      expect((stages['s1'] as Map)['attempts'], 9);
      expect((stages['s1'] as Map)['completions'], 2);
      expect((stages['s2'] as Map)['stars'], 3);
      expect(
        (merged['companionLevels'] as Map)['knight_aldric'],
        5,
      );
    });

    test('keeps a custom name when the base side still has the default', () {
      final local = profile(totalXp: 900);
      final remote = profile(name: 'Aria', totalXp: 100);
      final merged = merger.merge(CloudDoc.profile, local, remote);
      expect(merged['name'], 'Aria');
      expect(merged['totalXp'], 900);
    });
  });

  group('srs merge', () {
    test('keeps the most recently reviewed card per word', () {
      final local = {
        'w1': {
          'wordId': 'w1',
          'repetitions': 2,
          'easeFactor': 2.5,
          'intervalDays': 6,
          'dueDate': '2026-12-30T00:00:00.000',
          'lastReviewed': '2026-12-20T00:00:00.000',
          'lapses': 0,
          'totalReviews': 4,
          'totalCorrect': 3,
        },
        'w2': {
          'wordId': 'w2',
          'repetitions': 1,
          'easeFactor': 2.5,
          'intervalDays': 1,
          'dueDate': '2026-12-27T00:00:00.000',
          'lastReviewed': '2026-12-24T00:00:00.000',
          'lapses': 0,
          'totalReviews': 1,
          'totalCorrect': 1,
        },
      };
      final remote = {
        'w1': {
          'wordId': 'w1',
          'repetitions': 4,
          'easeFactor': 2.7,
          'intervalDays': 15,
          'dueDate': '2027-01-10T00:00:00.000',
          'lastReviewed': '2026-12-25T00:00:00.000',
          'lapses': 0,
          'totalReviews': 9,
          'totalCorrect': 8,
        },
        'w3': {
          'wordId': 'w3',
          'repetitions': 0,
          'easeFactor': 2.5,
          'intervalDays': 0,
          'dueDate': '2026-12-26T00:00:00.000',
          'lastReviewed': null,
          'lapses': 0,
          'totalReviews': 0,
          'totalCorrect': 0,
        },
      };

      final merged = merger.merge(CloudDoc.srs, local, remote);

      expect(merged.keys.toSet(), {'w1', 'w2', 'w3'});
      expect((merged['w1'] as Map)['totalReviews'], 9);
      expect((merged['w1'] as Map)['intervalDays'], 15);
      expect((merged['w2'] as Map)['totalReviews'], 1);
    });
  });

  group('vocabulary merge', () {
    test('unions flags, maxes counters and keeps the newest note/srs state',
        () {
      final local = {
        'words': {
          'w1': {
            'saved': true,
            'favorite': false,
            'note': 'old note',
            'createdAt': 100,
            'updatedAt': 200,
            'encounters': 3,
            'attempts': 5,
            'correct': 3,
            'incorrect': 2,
            'mastery': 0.4,
            'repetitions': 1,
            'intervalDays': 1,
            'easeFactor': 2.5,
            'lastPlayedAt': 150,
            'lastCorrectAt': 140,
            'reviewDueAt': 500,
          },
        },
      };
      final remote = {
        'words': {
          'w1': {
            'saved': false,
            'favorite': true,
            'note': 'new note',
            'createdAt': 90,
            'updatedAt': 300,
            'encounters': 1,
            'attempts': 8,
            'correct': 7,
            'incorrect': 1,
            'mastery': 0.8,
            'repetitions': 3,
            'intervalDays': 6,
            'easeFactor': 2.6,
            'lastPlayedAt': 280,
            'lastCorrectAt': 270,
            'reviewDueAt': 900,
          },
          'w2': {
            'saved': true,
            'favorite': false,
            'note': null,
            'createdAt': 10,
            'updatedAt': 10,
            'encounters': 0,
            'attempts': 0,
            'correct': 0,
            'incorrect': 0,
            'mastery': 0,
            'repetitions': 0,
            'intervalDays': 0,
            'easeFactor': 2.5,
            'lastPlayedAt': null,
            'lastCorrectAt': null,
            'reviewDueAt': null,
          },
        },
      };

      final merged = merger.merge(CloudDoc.vocabulary, local, remote);
      final words = merged['words'] as Map<String, dynamic>;
      expect(words.keys.toSet(), {'w1', 'w2'});
      final w1 = words['w1'] as Map<String, dynamic>;
      expect(w1['saved'], isTrue);
      expect(w1['favorite'], isTrue);
      expect(w1['note'], 'new note');
      expect(w1['createdAt'], 90);
      expect(w1['updatedAt'], 300);
      expect(w1['encounters'], 3);
      expect(w1['attempts'], 8);
      expect(w1['correct'], 7);
      expect(w1['mastery'], 0.8);
      expect(w1['repetitions'], 3);
      expect(w1['intervalDays'], 6);
      expect(w1['lastPlayedAt'], 280);
      expect(w1['reviewDueAt'], 900);
    });
  });

  group('reader merge', () {
    test('maxes counters and takes override state from the newest row', () {
      final local = {
        'words': {
          'l1': {
            'lemma': 'go',
            'overrideStatus': 'known',
            'firstEncounteredAt': 100,
            'lastReviewedAt': 400,
            'encounters': 5,
            'correct': 3,
            'incorrect': 2,
            'updatedAt': 400,
          },
        },
      };
      final remote = {
        'words': {
          'l1': {
            'lemma': 'go',
            'overrideStatus': null,
            'firstEncounteredAt': 50,
            'lastReviewedAt': 300,
            'encounters': 9,
            'correct': 8,
            'incorrect': 1,
            'updatedAt': 300,
          },
          'l2': {
            'lemma': 'run',
            'overrideStatus': 'learning',
            'firstEncounteredAt': 20,
            'lastReviewedAt': null,
            'encounters': 1,
            'correct': 0,
            'incorrect': 1,
            'updatedAt': 20,
          },
        },
      };

      final merged = merger.merge(CloudDoc.reader, local, remote);
      final words = merged['words'] as Map<String, dynamic>;
      expect(words.keys.toSet(), {'l1', 'l2'});
      final l1 = words['l1'] as Map<String, dynamic>;
      expect(l1['overrideStatus'], 'known');
      expect(l1['firstEncounteredAt'], 50);
      expect(l1['lastReviewedAt'], 400);
      expect(l1['encounters'], 9);
      expect(l1['correct'], 8);
      expect(l1['incorrect'], 2);
      expect(l1['updatedAt'], 400);
    });
  });

  group('settings merge', () {
    Map<String, dynamic> settings({
      required bool selected,
      required bool placed,
      String level = 'A1',
      String locale = 'en',
      bool dark = true,
    }) {
      return {
        'sfxEnabled': true,
        'musicEnabled': true,
        'ttsEnabled': true,
        'persianHintsEnabled': true,
        'localeCode': locale,
        'worldMode': 'adult',
        'darkMode': dark,
        'hasSelectedWorld': selected,
        'hasCompletedPlacement': placed,
        'userCefrLevel': level,
      };
    }

    test('fresh local device adopts remote preferences and progress flags',
        () {
      final merged = merger.merge(
        CloudDoc.settings,
        settings(selected: false, placed: false),
        settings(selected: true, placed: true, level: 'B1', locale: 'fa', dark: false),
      );
      expect(merged['hasSelectedWorld'], isTrue);
      expect(merged['hasCompletedPlacement'], isTrue);
      expect(merged['userCefrLevel'], 'B1');
      expect(merged['localeCode'], 'fa');
      expect(merged['darkMode'], isFalse);
    });

    test('existing local device keeps its preferences and ORs progress flags',
        () {
      final merged = merger.merge(
        CloudDoc.settings,
        settings(selected: true, placed: false, level: 'A2', locale: 'en', dark: true),
        settings(selected: true, placed: true, level: 'B2', locale: 'fa', dark: false),
      );
      expect(merged['hasSelectedWorld'], isTrue);
      expect(merged['hasCompletedPlacement'], isTrue);
      expect(merged['userCefrLevel'], 'A2');
      expect(merged['localeCode'], 'en');
      expect(merged['darkMode'], isTrue);
    });
  });
}
