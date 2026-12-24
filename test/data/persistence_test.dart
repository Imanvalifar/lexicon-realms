import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/progression/data/repositories/progression_repository_impl.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/entities/stage_record.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/data/repositories/srs_repository_impl.dart';
import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';

import '../helpers/test_fixtures.dart';

void main() {
  group('ProgressionRepositoryImpl persistence', () {
    test('returns initial profile when storage is empty and roundtrips saved profile', () async {
      final storage = FakeStorageService();
      final repo = ProgressionRepositoryImpl(storage);

      final initial = await repo.loadProfile();
      expect(initial.dataOrNull, PlayerProfile.initial());

      final custom = PlayerProfile.initial().copyWith(
        name: 'Sara',
        level: 4,
        xp: 75,
        coins: 520,
        unlockedAchievementIds: {'first_words'},
        encounteredWordIds: {'apple', 'brave'},
        stageRecords: const {'s1': StageRecord(stageId: 's1', stars: 3, bestScore: 1200, attempts: 2, completions: 2)},
      );
      await repo.saveProfile(custom);
      final loaded = await repo.loadProfile();

      expect(loaded.isSuccess, true);
      final loadedProfile = loaded.dataOrNull!;
      expect(loadedProfile.name, 'Sara');
      expect(loadedProfile.level, 4);
      expect(loadedProfile.xp, 75);
      expect(loadedProfile.coins, 520);
      expect(loadedProfile.unlockedAchievementIds, unorderedEquals({'first_words'}));
      expect(loadedProfile.encounteredWordIds, unorderedEquals({'apple', 'brave'}));
      expect(loadedProfile.stageRecords['s1']!.stars, 3);
      expect(loadedProfile.stageRecords['s1']!.bestScore, 1200);
      expect(loadedProfile.stageRecords['s1']!.attempts, 2);
    });

    test('returns StorageFailure on corrupted JSON and on write failure', () async {
      final storage = FakeStorageService()..values['player_profile_v1'] = '{not-valid-json';
      final repo = ProgressionRepositoryImpl(storage);
      final loaded = await repo.loadProfile();
      expect(loaded.failureOrNull, isA<StorageFailure>());

      storage.failOnWrite = true;
      final saved = await repo.saveProfile(PlayerProfile.initial());
      expect(saved.failureOrNull, isA<StorageFailure>());
    });
  });

  group('SrsRepositoryImpl persistence', () {
    test('roundtrips cards including DateTime fields and EF doubles', () async {
      final storage = FakeStorageService();
      final repo = SrsRepositoryImpl(storage);
      final now = DateTime(2026, 12, 24, 10, 20);
      final cards = {
        'w1': ReviewCard(
          wordId: 'w1',
          repetitions: 3,
          easeFactor: 2.64,
          intervalDays: 16,
          dueDate: DateTime(2027, 1, 9),
          lastReviewed: now,
          lapses: 1,
          totalReviews: 4,
          totalCorrect: 3,
        ),
      };
      final saveResult = await repo.saveCards(cards);
      expect(saveResult.isSuccess, true);

      final readResult = await repo.getCards();
      final readCard = readResult.dataOrNull!['w1']!;
      expect(readCard.repetitions, 3);
      expect(readCard.easeFactor, 2.64);
      expect(readCard.intervalDays, 16);
      expect(readCard.dueDate, DateTime(2027, 1, 9));
      expect(readCard.lastReviewed, now);
    });
  });

  group('SettingsCubit', () {
    test('persists toggle changes and syncs audio & speech services', () async {
      final storage = FakeStorageService();
      final audio = FakeAudioService();
      final speech = FakeSpeechService();
      final cubit = SettingsCubit(storage: storage, audioService: audio, speechService: speech);

      await cubit.togglePersianHints();
      await cubit.toggleTts();
      await cubit.toggleSfx();

      expect(cubit.state.persianHintsEnabled, false);
      expect(cubit.state.ttsEnabled, false);
      expect(cubit.state.sfxEnabled, false);
      expect(audio.sfxEnabled, false);
      expect(speech.enabled, false);
      expect(storage.containsKey('app_settings_v1'), true);

      // A second cubit instance loads persisted values.
      final reloaded = SettingsCubit(storage: storage, audioService: audio, speechService: speech);
      expect(reloaded.state.persianHintsEnabled, false);
      expect(reloaded.state.ttsEnabled, false);
      await cubit.close();
      await reloaded.close();
    });
  });
}
