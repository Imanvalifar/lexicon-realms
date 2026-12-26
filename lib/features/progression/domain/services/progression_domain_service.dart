import 'package:equatable/equatable.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/extensions/date_extensions.dart';

import '../entities/achievement.dart';
import '../entities/daily_quest.dart';
import '../entities/player_profile.dart';
import '../entities/stage_record.dart';

/// Plain domain input decoupled from any specific game/session feature.
class SessionRewardInput extends Equatable {
  const SessionRewardInput({
    this.stageId,
    required this.isVictory,
    required this.stars,
    required this.score,
    required this.correctCount,
    required this.wrongCount,
    required this.maxCombo,
    required this.baseXp,
    required this.baseCoins,
    this.isBoss = false,
    required this.wordIdsEncountered,
    required this.reviewedWordCount,
  });

  final String? stageId;
  final bool isVictory;
  final int stars;
  final int score;
  final int correctCount;
  final int wrongCount;
  final int maxCombo;
  final int baseXp;
  final int baseCoins;
  final bool isBoss;
  final List<String> wordIdsEncountered;
  final int reviewedWordCount;

  @override
  List<Object?> get props => [
        stageId,
        isVictory,
        stars,
        score,
        correctCount,
        wrongCount,
        maxCombo,
        baseXp,
        baseCoins,
        isBoss,
        wordIdsEncountered,
        reviewedWordCount,
      ];
}

class ProgressionUpdateResult extends Equatable {
  const ProgressionUpdateResult({
    required this.profile,
    required this.xpGained,
    required this.coinsGained,
    required this.levelsGained,
    required this.newAchievements,
    required this.completedQuestTitles,
  });

  final PlayerProfile profile;
  final int xpGained;
  final int coinsGained;
  final int levelsGained;
  final List<Achievement> newAchievements;
  final List<String> completedQuestTitles;

  @override
  List<Object?> get props => [
        profile,
        xpGained,
        coinsGained,
        levelsGained,
        newAchievements,
        completedQuestTitles,
      ];
}

/// Pure domain service implementing progression rules. Zero Flutter or plugin
/// dependencies — deterministic and exhaustively unit-testable.
class ProgressionDomainService {
  const ProgressionDomainService();

  /// All XP sources carry surplus XP forward and award the same level bonus.
  PlayerProfile awardXp(PlayerProfile current, int amount) {
    var xp = current.xp + amount;
    var level = current.level;
    while (xp >= AppConstants.xpRequiredForLevel(level)) {
      xp -= AppConstants.xpRequiredForLevel(level);
      level++;
    }
    return current.copyWith(
      level: level,
      xp: xp,
      totalXp: current.totalXp + amount,
      coins: current.coins + (level - current.level) * 25,
    );
  }

  List<DailyQuest> dailyQuestsFor(PlayerProfile profile, {DateTime? now}) {
    final todayKey = (now ?? DateTime.now()).dayKey;
    final sameDay = profile.questDate == todayKey;
    final dc = sameDay ? profile.dailyCorrect : 0;
    final ds = sameDay ? profile.dailyStages : 0;
    final dr = sameDay ? profile.dailyReviews : 0;

    return [
      DailyQuest(
        id: 'daily_correct_20',
        title: 'Answer 20 challenges correctly',
        emoji: '🎯',
        target: 20,
        progress: dc.clamp(0, 20),
        rewardCoins: 80,
      ),
      DailyQuest(
        id: 'daily_complete_2',
        title: 'Win 2 game sessions (stages or reviews)',
        emoji: '🏆',
        target: 2,
        progress: ds.clamp(0, 2),
        rewardCoins: 100,
      ),
      DailyQuest(
        id: 'daily_review_5',
        title: 'Practice 5 unique words',
        emoji: '🧠',
        target: 5,
        progress: dr.clamp(0, 5),
        rewardCoins: 60,
      ),
    ];
  }

  List<AchievementProgress> achievementsFor(PlayerProfile profile) {
    final snapshot = PlayerStatsSnapshot(
      level: profile.level,
      totalCorrectAnswers: profile.totalCorrectAnswers,
      totalStagesCompleted: profile.totalStagesCompleted,
      bossesDefeated: profile.bossesDefeated,
      perfectStages: profile.perfectStages,
      bestCombo: profile.bestCombo,
      encounteredWordCount: profile.encounteredWordIds.length,
      totalStars: profile.totalStars,
      longestStreak: profile.longestStreak,
    );
    return AchievementCatalog.all.map((a) {
      final value = AchievementCatalog.metricValue(a.id, snapshot);
      return AchievementProgress(
        achievement: a,
        current: value.clamp(0, a.target),
        isUnlocked: profile.unlockedAchievementIds.contains(a.id) || value >= a.target,
      );
    }).toList(growable: false);
  }

  ProgressionUpdateResult applySessionReward(
    PlayerProfile current,
    SessionRewardInput input, {
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final today = timestamp.dateOnly;
    final todayKey = today.dayKey;
    final yesterdayKey = today.subtract(const Duration(days: 1)).dayKey;

    // Daily rollover
    final isNewQuestDay = current.questDate != todayKey;
    final beforeDailyCorrect = isNewQuestDay ? 0 : current.dailyCorrect;
    final beforeDailyStages = isNewQuestDay ? 0 : current.dailyStages;
    final beforeDailyReviews = isNewQuestDay ? 0 : current.dailyReviews;

    // Streak tracking (counts a visit once per calendar day)
    int streakDays = current.streakDays;
    if (current.lastActiveDate != todayKey) {
      if (current.lastActiveDate == yesterdayKey) {
        streakDays = current.streakDays + 1;
      } else {
        streakDays = 1;
      }
    }

    // XP & level-ups (partial XP even on a loss so effort is always rewarded)
    final xpGain = input.isVictory ? input.baseXp : (input.baseXp * 0.3).round();
    final gain = awardXp(current, xpGain);
    final levelsGained = gain.level - current.level;
    final levelBonusCoins = gain.coins - current.coins;

    final coinsBeforeBonuses = input.isVictory
        ? input.baseCoins + input.stars * 15 + levelBonusCoins
        : (input.baseCoins * 0.25).round() + levelBonusCoins;

    var next = current.copyWith(
      level: gain.level,
      xp: gain.xp,
      totalXp: gain.totalXp,
      streakDays: streakDays,
      lastActiveDate: todayKey,
      longestStreak: current.longestStreak > streakDays ? current.longestStreak : streakDays,
      totalCorrectAnswers: current.totalCorrectAnswers + input.correctCount,
      totalWrongAnswers: current.totalWrongAnswers + input.wrongCount,
      totalStagesCompleted: current.totalStagesCompleted + (input.isVictory && input.stageId != null ? 1 : 0),
      bossesDefeated: current.bossesDefeated + (input.isVictory && input.isBoss ? 1 : 0),
      bestCombo: input.maxCombo > current.bestCombo ? input.maxCombo : current.bestCombo,
      perfectStages: current.perfectStages +
          (input.isVictory && input.stars == 3 && input.wrongCount == 0 ? 1 : 0),
      encounteredWordIds: {...current.encounteredWordIds, ...input.wordIdsEncountered},
      questDate: todayKey,
      dailyCorrect: beforeDailyCorrect + input.correctCount,
      dailyStages: beforeDailyStages + (input.isVictory ? 1 : 0),
      dailyReviews: beforeDailyReviews + input.reviewedWordCount,
    );

    // Stage record upsert
    final stageId = input.stageId;
    if (stageId != null) {
      final old = next.stageRecords[stageId] ?? StageRecord(stageId: stageId);
      final earnedStars = input.isVictory ? input.stars : 0;
      final updatedRecord = old.copyWith(
        stars: earnedStars > old.stars ? earnedStars : old.stars,
        bestScore: input.score > old.bestScore ? input.score : old.bestScore,
        attempts: old.attempts + 1,
        completions: old.completions + (input.isVictory ? 1 : 0),
      );
      next = next.copyWith(
        stageRecords: {...next.stageRecords, stageId: updatedRecord},
      );
    }

    // Auto-claim daily quests completed on this session
    final questsNow = dailyQuestsFor(next, now: timestamp);
    final questsBefore = [
      DailyQuest(id: 'daily_correct_20', title: 'Answer 20 challenges correctly', emoji: '🎯', target: 20, progress: beforeDailyCorrect.clamp(0, 20), rewardCoins: 80),
      DailyQuest(id: 'daily_complete_2', title: 'Win 2 game sessions (stages or reviews)', emoji: '🏆', target: 2, progress: beforeDailyStages.clamp(0, 2), rewardCoins: 100),
      DailyQuest(id: 'daily_review_5', title: 'Practice 5 unique words', emoji: '🧠', target: 5, progress: beforeDailyReviews.clamp(0, 5), rewardCoins: 60),
    ];
    final completedTitles = <String>[];
    var questBonusCoins = 0;
    for (final q in questsNow) {
      final wasDone = questsBefore.firstWhere((b) => b.id == q.id).isCompleted;
      if (q.isCompleted && !wasDone) {
        completedTitles.add(q.title);
        questBonusCoins += q.rewardCoins;
      }
    }

    // Newly unlocked achievements
    final unlockedIds = Set<String>.from(next.unlockedAchievementIds);
    final newAchievements = <Achievement>[];
    var achievementBonusCoins = 0;
    for (final progress in achievementsFor(next)) {
      if (progress.isUnlocked && !unlockedIds.contains(progress.achievement.id)) {
        unlockedIds.add(progress.achievement.id);
        newAchievements.add(progress.achievement);
        achievementBonusCoins += progress.achievement.rewardCoins;
      }
    }

    final totalCoins = next.coins + coinsBeforeBonuses + questBonusCoins + achievementBonusCoins;
    next = next.copyWith(
      coins: totalCoins,
      unlockedAchievementIds: unlockedIds,
    );

    return ProgressionUpdateResult(
      profile: next,
      xpGained: xpGain,
      coinsGained: coinsBeforeBonuses + questBonusCoins + achievementBonusCoins,
      levelsGained: levelsGained,
      newAchievements: List.unmodifiable(newAchievements),
      completedQuestTitles: List.unmodifiable(completedTitles),
    );
  }

  /// Applies one-time achievement/streak claims without a game session (e.g. on load).
  ProgressionUpdateResult reconcileAchievements(PlayerProfile current) {
    final unlockedIds = Set<String>.from(current.unlockedAchievementIds);
    final newAchievements = <Achievement>[];
    var bonusCoins = 0;
    for (final progress in achievementsFor(current)) {
      if (progress.isUnlocked && !unlockedIds.contains(progress.achievement.id)) {
        unlockedIds.add(progress.achievement.id);
        newAchievements.add(progress.achievement);
        bonusCoins += progress.achievement.rewardCoins;
      }
    }
    if (newAchievements.isEmpty) {
      return ProgressionUpdateResult(
        profile: current,
        xpGained: 0,
        coinsGained: 0,
        levelsGained: 0,
        newAchievements: const [],
        completedQuestTitles: const [],
      );
    }
    return ProgressionUpdateResult(
      profile: current.copyWith(coins: current.coins + bonusCoins, unlockedAchievementIds: unlockedIds),
      xpGained: 0,
      coinsGained: bonusCoins,
      levelsGained: 0,
      newAchievements: List.unmodifiable(newAchievements),
      completedQuestTitles: const [],
    );
  }
}
