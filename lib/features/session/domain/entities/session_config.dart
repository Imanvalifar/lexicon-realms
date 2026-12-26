import 'package:equatable/equatable.dart';

import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';

class SessionConfig extends Equatable {
  const SessionConfig({
    required this.mode,
    required this.title,
    required this.goalCount,
    required this.maxHearts,
    required this.cefrLevels,
    required this.categories,
    required this.rewardXp,
    required this.rewardCoins,
    this.stageId,
    this.bossName,
    this.bossTitle,
    this.isSrsReview = false,
    this.usePersianPrompts = true,
    this.seed,
  });

  factory SessionConfig.fromStage(Stage stage, {bool usePersianPrompts = true}) {
    return SessionConfig(
      stageId: stage.id,
      mode: stage.mode,
      title: stage.title,
      goalCount: stage.goalCount,
      maxHearts: stage.maxHearts,
      cefrLevels: stage.cefrLevels,
      categories: stage.categories,
      rewardXp: stage.rewardXp,
      rewardCoins: stage.rewardCoins,
      bossName: stage.bossName,
      bossTitle: stage.bossTitle,
      usePersianPrompts: usePersianPrompts,
    );
  }

  factory SessionConfig.srsReview({
    GameMode mode = GameMode.orchardRush,
    int goalCount = 10,
    bool usePersianPrompts = true,
  }) {
    return SessionConfig(
      mode: mode,
      title: 'Smart SRS Review',
      goalCount: goalCount,
      maxHearts: 5,
      cefrLevels: const ['A1', 'A2', 'B1', 'B2'],
      categories: const [],
      rewardXp: 220,
      rewardCoins: 120,
      isSrsReview: true,
      usePersianPrompts: usePersianPrompts,
    );
  }

  final String? stageId;
  final GameMode mode;
  final String title;
  final int goalCount;
  final int maxHearts;
  final List<String> cefrLevels;
  final List<String> categories;
  final int rewardXp;
  final int rewardCoins;
  final String? bossName;
  final String? bossTitle;
  final bool isSrsReview;
  final bool usePersianPrompts;
  final int? seed;

  SessionConfig withPersianPrompts(bool value) {
    return SessionConfig(
      stageId: stageId,
      mode: mode,
      title: title,
      goalCount: goalCount,
      maxHearts: maxHearts,
      cefrLevels: cefrLevels,
      categories: categories,
      rewardXp: rewardXp,
      rewardCoins: rewardCoins,
      bossName: bossName,
      bossTitle: bossTitle,
      isSrsReview: isSrsReview,
      usePersianPrompts: value,
      seed: seed,
    );
  }

  SessionConfig withSeed(int? seed) {
    return SessionConfig(
      stageId: stageId,
      mode: mode,
      title: title,
      goalCount: goalCount,
      maxHearts: maxHearts,
      cefrLevels: cefrLevels,
      categories: categories,
      rewardXp: rewardXp,
      rewardCoins: rewardCoins,
      bossName: bossName,
      bossTitle: bossTitle,
      isSrsReview: isSrsReview,
      usePersianPrompts: usePersianPrompts,
      seed: seed,
    );
  }

  @override
  List<Object?> get props => [
        stageId,
        mode,
        title,
        goalCount,
        maxHearts,
        cefrLevels,
        categories,
        rewardXp,
        rewardCoins,
        bossName,
        bossTitle,
        isSrsReview,
        usePersianPrompts,
        seed,
      ];
}
