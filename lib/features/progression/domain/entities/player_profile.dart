import 'package:equatable/equatable.dart';

import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';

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
    this.activeAdultCompanionId = CompanionCatalog.defaultAdultId,
    this.activeChildCompanionId = CompanionCatalog.defaultChildId,
    this.unlockedCompanionIds = CompanionCatalog.starters,
    this.companionLevels = const {
      CompanionCatalog.defaultAdultId: 1,
      CompanionCatalog.defaultChildId: 1,
    },
    this.ownedShopItemIds = const {},
    this.equippedItemsByCompanion = const {},
    this.claimedDailyWordDate,
  });

  static const defaultName = 'Explorer';

  factory PlayerProfile.initial() {
    return const PlayerProfile(
      name: defaultName,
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
      activeAdultCompanionId: CompanionCatalog.defaultAdultId,
      activeChildCompanionId: CompanionCatalog.defaultChildId,
      unlockedCompanionIds: CompanionCatalog.starters,
      companionLevels: {
        CompanionCatalog.defaultAdultId: 1,
        CompanionCatalog.defaultChildId: 1,
      },
      ownedShopItemIds: {},
      equippedItemsByCompanion: {},
      claimedDailyWordDate: null,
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
  final String activeAdultCompanionId;
  final String activeChildCompanionId;
  final Set<String> unlockedCompanionIds;
  final Map<String, int> companionLevels;
  final Set<String> ownedShopItemIds;
  final Map<String, Map<String, String>> equippedItemsByCompanion;
  final String? claimedDailyWordDate;

  /// Keep the active friend and wardrobe independent in each world.
  String activeCompanionIdFor(WorldMode mode) {
    final id = CompanionCatalog.resolveId(
      mode.isChildren ? activeChildCompanionId : activeAdultCompanionId,
    );
    if (CompanionCatalog.byId(id).worldMode == mode &&
        unlockedCompanionIds.contains(id)) {
      return id;
    }
    return mode.isChildren
        ? CompanionCatalog.defaultChildId
        : CompanionCatalog.defaultAdultId;
  }

  /// Learning progress and upgrade levels remain shared across worlds.
  int companionLevel(String companionId) =>
      companionLevels[CompanionCatalog.progressionKey] ?? 1;

  Map<String, String> equippedItemsFor(String companionId) =>
      equippedItemsByCompanion[CompanionCatalog.wardrobeFor(companionId)] ?? const {};

  /// Only render owned items in their proper slot. The original map stays
  /// intact for legacy saves, sync and progression. "none" is an explicit
  /// empty slot, distinct from resetting it to the starter default.
  Map<String, String> visibleEquipmentFor(String companionId) {
    final world = CompanionCatalog.byId(companionId).worldMode;
    final equipped = equippedItemsFor(companionId);
    final visible = <String, String>{};
    for (final slot in CompanionItemSlot.values) {
      final id = equipped[slot.storageKey];
      if (id == null) continue;
      final item = CompanionCatalog.itemById(id);
      if (id == 'none' ||
          (ownedShopItemIds.contains(id) &&
              item?.worldMode == world &&
              item?.slot == slot)) {
        visible[slot.storageKey] = id;
      }
    }
    return visible;
  }

  int totalXpBonusPercent(WorldMode mode) {
    final spec = CompanionCatalog.byId(activeCompanionIdFor(mode));
    var total = CompanionSpec.xpBonusPercent(
      spec,
      companionLevel(CompanionCatalog.progressionKey),
    );
    for (final itemId in equippedItemsFor(spec.id).values) {
      if (CompanionCatalog.itemById(itemId)?.worldMode != mode) continue;
      total += CompanionCatalog.itemById(itemId)?.xpBonusPercent ?? 0;
    }
    return total;
  }

  int totalCoinBonusPercent(WorldMode mode) {
    final spec = CompanionCatalog.byId(activeCompanionIdFor(mode));
    var total = CompanionSpec.coinBonusPercent(
      spec,
      companionLevel(CompanionCatalog.progressionKey),
    );
    for (final itemId in equippedItemsFor(spec.id).values) {
      if (CompanionCatalog.itemById(itemId)?.worldMode != mode) continue;
      total += CompanionCatalog.itemById(itemId)?.coinBonusPercent ?? 0;
    }
    return total;
  }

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
    String? activeAdultCompanionId,
    String? activeChildCompanionId,
    Set<String>? unlockedCompanionIds,
    Map<String, int>? companionLevels,
    Set<String>? ownedShopItemIds,
    Map<String, Map<String, String>>? equippedItemsByCompanion,
    String? claimedDailyWordDate,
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
      unlockedAchievementIds:
          unlockedAchievementIds ?? this.unlockedAchievementIds,
      questDate: questDate ?? this.questDate,
      dailyCorrect: dailyCorrect ?? this.dailyCorrect,
      dailyStages: dailyStages ?? this.dailyStages,
      dailyReviews: dailyReviews ?? this.dailyReviews,
      activeAdultCompanionId:
          activeAdultCompanionId ?? this.activeAdultCompanionId,
      activeChildCompanionId:
          activeChildCompanionId ?? this.activeChildCompanionId,
      unlockedCompanionIds: unlockedCompanionIds ?? this.unlockedCompanionIds,
      companionLevels: companionLevels ?? this.companionLevels,
      ownedShopItemIds: ownedShopItemIds ?? this.ownedShopItemIds,
      equippedItemsByCompanion:
          equippedItemsByCompanion ?? this.equippedItemsByCompanion,
      claimedDailyWordDate: claimedDailyWordDate ?? this.claimedDailyWordDate,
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
    activeAdultCompanionId,
    activeChildCompanionId,
    unlockedCompanionIds,
    companionLevels,
    ownedShopItemIds,
    equippedItemsByCompanion,
    claimedDailyWordDate,
  ];
}
