import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';

import '../../domain/entities/player_profile.dart';
import '../../domain/entities/stage_record.dart';

class StageRecordModel extends StageRecord {
  const StageRecordModel({
    required super.stageId,
    super.stars,
    super.bestScore,
    super.attempts,
    super.completions,
  });

  factory StageRecordModel.fromEntity(StageRecord r) => StageRecordModel(
    stageId: r.stageId,
    stars: r.stars,
    bestScore: r.bestScore,
    attempts: r.attempts,
    completions: r.completions,
  );

  factory StageRecordModel.fromJson(Map<String, dynamic> json) {
    return StageRecordModel(
      stageId: json['stageId'] as String,
      stars: json['stars'] as int? ?? 0,
      bestScore: json['bestScore'] as int? ?? 0,
      attempts: json['attempts'] as int? ?? 0,
      completions: json['completions'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'stageId': stageId,
    'stars': stars,
    'bestScore': bestScore,
    'attempts': attempts,
    'completions': completions,
  };
}

class PlayerProfileModel extends PlayerProfile {
  const PlayerProfileModel({
    required super.name,
    required super.level,
    required super.xp,
    required super.totalXp,
    required super.coins,
    required super.gems,
    required super.streakDays,
    super.lastActiveDate,
    required super.longestStreak,
    required super.totalCorrectAnswers,
    required super.totalWrongAnswers,
    required super.totalStagesCompleted,
    required super.bossesDefeated,
    required super.bestCombo,
    required super.perfectStages,
    required super.encounteredWordIds,
    required super.stageRecords,
    required super.unlockedAchievementIds,
    super.questDate,
    required super.dailyCorrect,
    required super.dailyStages,
    required super.dailyReviews,
    super.activeAdultCompanionId,
    super.activeChildCompanionId,
    super.unlockedCompanionIds,
    super.companionLevels,
    super.ownedShopItemIds,
    super.equippedItemsByCompanion,
    super.claimedDailyWordDate,
  });

  factory PlayerProfileModel.fromEntity(PlayerProfile p) => PlayerProfileModel(
    name: p.name,
    level: p.level,
    xp: p.xp,
    totalXp: p.totalXp,
    coins: p.coins,
    gems: p.gems,
    streakDays: p.streakDays,
    lastActiveDate: p.lastActiveDate,
    longestStreak: p.longestStreak,
    totalCorrectAnswers: p.totalCorrectAnswers,
    totalWrongAnswers: p.totalWrongAnswers,
    totalStagesCompleted: p.totalStagesCompleted,
    bossesDefeated: p.bossesDefeated,
    bestCombo: p.bestCombo,
    perfectStages: p.perfectStages,
    encounteredWordIds: p.encounteredWordIds,
    stageRecords: p.stageRecords,
    unlockedAchievementIds: p.unlockedAchievementIds,
    questDate: p.questDate,
    dailyCorrect: p.dailyCorrect,
    dailyStages: p.dailyStages,
    dailyReviews: p.dailyReviews,
    activeAdultCompanionId: p.activeAdultCompanionId,
    activeChildCompanionId: p.activeChildCompanionId,
    unlockedCompanionIds: p.unlockedCompanionIds,
    companionLevels: p.companionLevels,
    ownedShopItemIds: p.ownedShopItemIds,
    equippedItemsByCompanion: p.equippedItemsByCompanion,
    claimedDailyWordDate: p.claimedDailyWordDate,
  );

  factory PlayerProfileModel.fromJson(Map<String, dynamic> json) {
    final recordsJson = (json['stageRecords'] as Map<String, dynamic>? ?? {});
    final records = <String, StageRecord>{};
    recordsJson.forEach((k, v) {
      records[k] = StageRecordModel.fromJson(v as Map<String, dynamic>);
    });
    final levelsRaw = json['companionLevels'] as Map<String, dynamic>? ?? {};
    final activeStored = CompanionCatalog.resolveId(
      json['activeAdultCompanionId'] as String?,
    );
    final storedLevels = [
      (levelsRaw[CompanionCatalog.progressionKey] as num?)?.toInt(),
      (levelsRaw[activeStored] as num?)?.toInt(),
      (levelsRaw['knight_lyra'] as num?)?.toInt(),
    ].whereType<int>().toList();
    final sharedLevel = storedLevels.isEmpty
        ? 1
        : storedLevels.reduce((a, b) => a > b ? a : b);
    final companionLevels = <String, int>{
      CompanionCatalog.progressionKey: sharedLevel.clamp(1, 10).toInt(),
    };

    final equippedRaw =
        json['equippedItemsByCompanion'] as Map<String, dynamic>? ?? {};
    Map<String, String> parseEquipped(Object? key) {
      final raw = key == null ? null : equippedRaw[key];
      if (raw is! Map<String, dynamic>) return const {};
      return raw.map((sk, sv) => MapEntry(sk, sv.toString()));
    }

    final childStored = CompanionCatalog.resolveId(
      json['activeChildCompanionId'] as String?,
    );
    final unlockedCompanions = {
      ...CompanionCatalog.starters,
      ...(json['unlockedCompanionIds'] as List<dynamic>? ?? []).whereType<String>(),
    };
    final adult = CompanionCatalog.byId(activeStored).worldMode.isAdult &&
            unlockedCompanions.contains(activeStored)
        ? activeStored
        : CompanionCatalog.defaultAdultId;
    final animal = [childStored, activeStored].firstWhere(
      (id) => CompanionCatalog.byId(id).worldMode.isChildren &&
          unlockedCompanions.contains(id),
      orElse: () => CompanionCatalog.defaultChildId,
    );

    // Migrate old per-character saves. Never import adult gear into a play box.
    Map<String, String> wardrobe(String id) {
      final bucket = CompanionCatalog.wardrobeFor(id);
      final raw = {...parseEquipped(id), ...parseEquipped(bucket)};
      final result = <String, String>{};
      for (final entry in raw.entries) {
        if (entry.value == 'none') {
          result[entry.key] = 'none';
          continue;
        }
        final key = CompanionCatalog.currentItemId(entry.value);
        final item = CompanionCatalog.itemById(key);
        if (item != null && item.worldMode == CompanionCatalog.byId(id).worldMode) {
          // Only retired IDs move between slots during migration. Preserve a
          // misplaced current entry as-is so the renderer can reject it.
          final slot = key == entry.value ? entry.key : item.slot.storageKey;
          result[slot] = key;
        }
      }
      return result;
    }

    final equipped = {
      CompanionCatalog.defaultAdultId: wardrobe(adult),
      CompanionCatalog.defaultChildId: wardrobe(animal),
    };

    return PlayerProfileModel(
      name: json['name'] as String? ?? PlayerProfile.defaultName,
      level: ((json['level'] as int?) ?? 1).clamp(1, 1000000).toInt(),
      xp: json['xp'] as int? ?? 0,
      totalXp: json['totalXp'] as int? ?? 0,
      coins: json['coins'] as int? ?? 150,
      gems: json['gems'] as int? ?? 5,
      streakDays: json['streakDays'] as int? ?? 0,
      lastActiveDate: json['lastActiveDate'] as String?,
      longestStreak: json['longestStreak'] as int? ?? 0,
      totalCorrectAnswers: json['totalCorrectAnswers'] as int? ?? 0,
      totalWrongAnswers: json['totalWrongAnswers'] as int? ?? 0,
      totalStagesCompleted: json['totalStagesCompleted'] as int? ?? 0,
      bossesDefeated: json['bossesDefeated'] as int? ?? 0,
      bestCombo: json['bestCombo'] as int? ?? 0,
      perfectStages: json['perfectStages'] as int? ?? 0,
      encounteredWordIds: (json['encounteredWordIds'] as List<dynamic>? ?? [])
          .cast<String>()
          .toSet(),
      stageRecords: records,
      unlockedAchievementIds:
          (json['unlockedAchievementIds'] as List<dynamic>? ?? [])
              .cast<String>()
              .toSet(),
      questDate: json['questDate'] as String?,
      dailyCorrect: json['dailyCorrect'] as int? ?? 0,
      dailyStages: json['dailyStages'] as int? ?? 0,
      dailyReviews: json['dailyReviews'] as int? ?? 0,
      activeAdultCompanionId: adult,
      activeChildCompanionId: animal,
      unlockedCompanionIds: unlockedCompanions,
      companionLevels: companionLevels,
      ownedShopItemIds: (json['ownedShopItemIds'] as List<dynamic>? ?? [])
          .whereType<String>()
          .map(CompanionCatalog.currentItemId)
          .toSet(),
      equippedItemsByCompanion: equipped,
      claimedDailyWordDate: json['claimedDailyWordDate'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'level': level,
    'xp': xp,
    'totalXp': totalXp,
    'coins': coins,
    'gems': gems,
    'streakDays': streakDays,
    'lastActiveDate': lastActiveDate,
    'longestStreak': longestStreak,
    'totalCorrectAnswers': totalCorrectAnswers,
    'totalWrongAnswers': totalWrongAnswers,
    'totalStagesCompleted': totalStagesCompleted,
    'bossesDefeated': bossesDefeated,
    'bestCombo': bestCombo,
    'perfectStages': perfectStages,
    'encounteredWordIds': encounteredWordIds.toList(),
    'stageRecords': stageRecords.map(
      (k, v) => MapEntry(k, StageRecordModel.fromEntity(v).toJson()),
    ),
    'unlockedAchievementIds': unlockedAchievementIds.toList(),
    'questDate': questDate,
    'dailyCorrect': dailyCorrect,
    'dailyStages': dailyStages,
    'dailyReviews': dailyReviews,
    'activeAdultCompanionId': activeAdultCompanionId,
    'activeChildCompanionId': activeChildCompanionId,
    'unlockedCompanionIds': unlockedCompanionIds.toList(),
    'companionLevels': companionLevels,
    'ownedShopItemIds': ownedShopItemIds.toList(),
    'equippedItemsByCompanion': equippedItemsByCompanion,
    'claimedDailyWordDate': claimedDailyWordDate,
  };
}
