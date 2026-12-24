import 'package:equatable/equatable.dart';

import 'package:lexicon_realms/core/constants/app_constants.dart';

import 'stage_record.dart';

class PlayerProfile extends Equatable {
  const PlayerProfile({
    required this.name,
    required this.level,
    required this.xp,
    required this.totalXp,
    required this.coins,
    required this.gems,
    required this.streakDays,
    this.lastActiveDate,
    required this.longestStreak,
    required this.totalCorrectAnswers,
    required this.totalWrongAnswers,
    required this.totalStagesCompleted,
    required this.bossesDefeated,
    required this.bestCombo,
    required this.perfectStages,
    required this.encounteredWordIds,
    required this.stageRecords,
    required this.unlockedAchievementIds,
    this.questDate,
    required this.dailyCorrect,
    required this.dailyStages,
    required this.dailyReviews,
  });

  factory PlayerProfile.initial() {
    return const PlayerProfile(
      name: 'Explorer',
      level: 1,
      xp: 0,
      totalXp: 0,
      coins: 150,
      gems: 5,
      streakDays: 0,
      longestStreak: 0,
      totalCorrectAnswers: 0,
      totalWrongAnswers: 0,
      totalStagesCompleted: 0,
      bossesDefeated: 0,
      bestCombo: 0,
      perfectStages: 0,
      encounteredWordIds: {},
      stageRecords: {},
      unlockedAchievementIds: {},
      questDate: null,
      dailyCorrect: 0,
      dailyStages: 0,
      dailyReviews: 0,
    );
  }

  final String name;
  final int level;
  final int xp;
  final int totalXp;
  final int coins;
  final int gems;
  final int streakDays;
  final String? lastActiveDate;
  final int longestStreak;
  final int totalCorrectAnswers;
  final int totalWrongAnswers;
  final int totalStagesCompleted;
  final int bossesDefeated;
  final int bestCombo;
  final int perfectStages;
  final Set<String> encounteredWordIds;
  final Map<String, StageRecord> stageRecords;
  final Set<String> unlockedAchievementIds;
  final String? questDate;
  final int dailyCorrect;
  final int dailyStages;
  final int dailyReviews;

  int get totalStars => stageRecords.values.fold(0, (sum, r) => sum + r.stars);

  double get levelProgress {
    final req = AppConstants.xpRequiredForLevel(level);
    return req <= 0 ? 0 : (xp / req).clamp(0.0, 1.0);
  }

  int get xpToNextLevel => AppConstants.xpRequiredForLevel(level) - xp;

  String get rankTitle => AppConstants.rankTitleForLevel(level);

  double get accuracy {
    final total = totalCorrectAnswers + totalWrongAnswers;
    if (total == 0) return 0;
    return totalCorrectAnswers / total;
  }

  PlayerProfile copyWith({
    String? name,
    int? level,
    int? xp,
    int? totalXp,
    int? coins,
    int? gems,
    int? streakDays,
    String? lastActiveDate,
    int? longestStreak,
    int? totalCorrectAnswers,
    int? totalWrongAnswers,
    int? totalStagesCompleted,
    int? bossesDefeated,
    int? bestCombo,
    int? perfectStages,
    Set<String>? encounteredWordIds,
    Map<String, StageRecord>? stageRecords,
    Set<String>? unlockedAchievementIds,
    String? questDate,
    int? dailyCorrect,
    int? dailyStages,
    int? dailyReviews,
  }) {
    return PlayerProfile(
      name: name ?? this.name,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      totalXp: totalXp ?? this.totalXp,
      coins: coins ?? this.coins,
      gems: gems ?? this.gems,
      streakDays: streakDays ?? this.streakDays,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      longestStreak: longestStreak ?? this.longestStreak,
      totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
      totalWrongAnswers: totalWrongAnswers ?? this.totalWrongAnswers,
      totalStagesCompleted: totalStagesCompleted ?? this.totalStagesCompleted,
      bossesDefeated: bossesDefeated ?? this.bossesDefeated,
      bestCombo: bestCombo ?? this.bestCombo,
      perfectStages: perfectStages ?? this.perfectStages,
      encounteredWordIds: encounteredWordIds ?? this.encounteredWordIds,
      stageRecords: stageRecords ?? this.stageRecords,
      unlockedAchievementIds: unlockedAchievementIds ?? this.unlockedAchievementIds,
      questDate: questDate ?? this.questDate,
      dailyCorrect: dailyCorrect ?? this.dailyCorrect,
      dailyStages: dailyStages ?? this.dailyStages,
      dailyReviews: dailyReviews ?? this.dailyReviews,
    );
  }

  @override
  List<Object?> get props => [
        name,
        level,
        xp,
        totalXp,
        coins,
        gems,
        streakDays,
        lastActiveDate,
        longestStreak,
        totalCorrectAnswers,
        totalWrongAnswers,
        totalStagesCompleted,
        bossesDefeated,
        bestCombo,
        perfectStages,
        encounteredWordIds,
        stageRecords,
        unlockedAchievementIds,
        questDate,
        dailyCorrect,
        dailyStages,
        dailyReviews,
      ];
}
