import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/extensions/date_extensions.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/realm.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/entities/stage_record.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';

void main() {
  const service = ProgressionDomainService();

  SessionRewardInput input({
    bool victory = true,
    int stars = 3,
    int xp = 120,
    int coins = 50,
    int correct = 7,
    int wrong = 0,
    int combo = 4,
    String? stageId = 's1',
    bool boss = false,
    List<String> words = const ['w1', 'w2'],
    int reviewed = 5,
  }) {
    return SessionRewardInput(
      stageId: stageId,
      isVictory: victory,
      stars: stars,
      score: correct * 100,
      correctCount: correct,
      wrongCount: wrong,
      maxCombo: combo,
      baseXp: xp,
      baseCoins: coins,
      isBoss: boss,
      wordIdsEncountered: words,
      reviewedWordCount: reviewed,
    );
  }

  group('ProgressionDomainService', () {
    test('level-up loop converts XP thresholds and awards +25 coins per level', () {
      final profile = PlayerProfile.initial(); // level 1 requires 100 XP, level 2 requires 150 XP
      final result = service.applySessionReward(profile, input(xp: 260), now: DateTime(2026, 12, 24));

      expect(result.levelsGained, 2);
      expect(result.profile.level, 3);
      expect(result.profile.xp, 10);
      expect(result.profile.totalXp, 260);
      expect(result.coinsGained, greaterThanOrEqualTo(50 + 45 + 50)); // base + stars*15 + level bonus
    });

    test('daily streak increments on consecutive days and resets after a gap', () {
      final base = PlayerProfile.initial().copyWith(streakDays: 2, lastActiveDate: '2026-12-23');
      final nextDay = service.applySessionReward(base, input(), now: DateTime(2026, 12, 24));
      expect(nextDay.profile.streakDays, 3);
      expect(nextDay.profile.longestStreak, 3);

      final sameDay = service.applySessionReward(nextDay.profile, input(), now: DateTime(2026, 12, 24, 20));
      expect(sameDay.profile.streakDays, 3);

      final afterGap = service.applySessionReward(sameDay.profile, input(), now: DateTime(2026, 12, 28));
      expect(afterGap.profile.streakDays, 1);
    });

    test('daily quests roll over on a new date and auto-claim completed quests once', () {
      final yesterday = DateTime(2026, 12, 23).dayKey;
      final stale = PlayerProfile.initial().copyWith(
        questDate: yesterday,
        dailyCorrect: 18,
        dailyStages: 1,
        dailyReviews: 4,
      );

      final r = service.applySessionReward(stale, input(correct: 20, reviewed: 6), now: DateTime(2026, 12, 24));
      expect(r.profile.dailyCorrect, 20); // reset from 18 to 0 then +20
      expect(r.profile.dailyReviews, 6);
      expect(r.completedQuestTitles, contains('Answer 20 challenges correctly'));
      expect(r.completedQuestTitles, contains('Practice 5 unique words'));
    });

    test('stage record preserves best stars and best score across attempts', () {
      final day = DateTime(2026, 12, 24);
      final r1 = service.applySessionReward(PlayerProfile.initial(), input(stars: 3, correct: 8, xp: 100), now: day);
      final r2 = service.applySessionReward(r1.profile, input(stars: 1, correct: 3, wrong: 4, xp: 100), now: day);

      expect(r2.profile.stageRecords['s1']!.stars, 3);
      expect(r2.profile.stageRecords['s1']!.attempts, 2);
      expect(r2.profile.stageRecords['s1']!.completions, 2);
      expect(r2.profile.perfectStages, 1);
    });

    test('losing awards consolation XP/coins without stars or stage completion count', () {
      final r = service.applySessionReward(
        PlayerProfile.initial(),
        input(victory: false, stars: 0, correct: 1, wrong: 4, xp: 100, coins: 40),
        now: DateTime(2026, 12, 24),
      );
      expect(r.xpGained, 30);
      expect(r.profile.totalStagesCompleted, 0);
      expect(r.profile.stageRecords['s1']!.stars, 0);
      expect(r.profile.stageRecords['s1']!.attempts, 1);
    });

    test('achievements unlock once and are not double-awarded on later sessions', () {
      final day = DateTime(2026, 12, 24);
      final r1 = service.applySessionReward(PlayerProfile.initial(), input(correct: 10), now: day);
      final ids = r1.newAchievements.map((a) => a.id).toList();
      expect(ids, contains('first_words'));

      final coinsBefore = r1.profile.coins;
      final r2 = service.applySessionReward(r1.profile, input(correct: 10), now: day);
      expect(r2.newAchievements.map((a) => a.id), isNot(contains('first_words')));
      // Coins still increase from base rewards, not from first_words again.
      expect(r2.profile.coins, greaterThan(coinsBefore));
    });

    test('achievement catalog exposes 12 unique achievements', () {
      final all = service.achievementsFor(PlayerProfile.initial());
      expect(all.length, 12);
      expect(all.map((a) => a.achievement.id).toSet().length, 12);
    });
  });

  group('StageUnlockPolicy', () {
    const policy = StageUnlockPolicy();
    const realm1 = Realm(
      id: 'r1',
      name: 'Woods',
      subtitle: '',
      mode: GameMode.wordCatcher,
      unlockStars: 0,
      primaryColor: 0xFF00FF00,
      secondaryColor: 0xFF00AA00,
      emoji: '🌲',
    );
    const realm2 = Realm(
      id: 'r2',
      name: 'Caves',
      subtitle: '',
      mode: GameMode.spellForge,
      unlockStars: 3,
      primaryColor: 0xFFAA00FF,
      secondaryColor: 0xFF5500FF,
      emoji: '💎',
    );
    final s1 = _stage('s1', 'r1', 1);
    final s2 = _stage('s2', 'r1', 2);
    final s3 = _stage('s3', 'r2', 1);
    final stages = [s1, s2, s3];

    test('sequential unlock requires previous stage stars and realm unlock stars', () {
      final p = PlayerProfile.initial();
      expect(policy.isStageUnlocked(s1, realm1, stages, p), true);
      expect(policy.isStageUnlocked(s2, realm1, stages, p), false);
      expect(policy.isStageUnlocked(s3, realm2, stages, p), false);

      var profile = p.copyWith(
        stageRecords: {s1.id: const StageRecord(stageId: 's1', stars: 3)},
      );
      expect(policy.isStageUnlocked(s2, realm1, stages, profile), true);
      expect(policy.isRealmUnlocked(realm2, profile), true); // 3 stars
      expect(policy.isStageUnlocked(s3, realm2, stages, profile), true);

      profile = profile.copyWith(
        stageRecords: {
          ...profile.stageRecords,
          s2.id: const StageRecord(stageId: 's2', stars: 2),
        },
      );
      expect(policy.recommendedNextStage([realm1, realm2], stages, profile)?.id, 's3');
    });
  });
}

Stage _stage(String id, String realmId, int index) => Stage(
      id: id,
      realmId: realmId,
      index: index,
      title: id,
      mode: GameMode.wordCatcher,
      cefrLevels: const ['A1'],
      categories: const [],
      goalCount: 5,
      maxHearts: 3,
      rewardCoins: 50,
      rewardXp: 100,
    );

