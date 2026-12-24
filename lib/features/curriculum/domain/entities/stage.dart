import 'package:equatable/equatable.dart';

import 'game_mode.dart';

class Stage extends Equatable {
  const Stage({
    required this.id,
    required this.realmId,
    required this.index,
    required this.title,
    required this.mode,
    required this.cefrLevels,
    required this.categories,
    required this.goalCount,
    required this.maxHearts,
    required this.rewardCoins,
    required this.rewardXp,
    this.bossName,
    this.bossTitle,
  });

  final String id;
  final String realmId;
  final int index;
  final String title;
  final GameMode mode;
  final List<String> cefrLevels;
  final List<String> categories;
  final int goalCount;
  final int maxHearts;
  final int rewardCoins;
  final int rewardXp;
  final String? bossName;
  final String? bossTitle;

  bool get isBossStage => bossName != null;

  @override
  List<Object?> get props => [
        id,
        realmId,
        index,
        title,
        mode,
        cefrLevels,
        categories,
        goalCount,
        maxHearts,
        rewardCoins,
        rewardXp,
        bossName,
        bossTitle,
      ];
}
