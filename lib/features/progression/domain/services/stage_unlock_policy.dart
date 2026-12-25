import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';

import '../entities/player_profile.dart';

/// Pure progression rules for the category treasure maps.
///
/// * Places on a map unlock strictly in order: place N needs place N-1.
/// * Maps unlock strictly in order: a map opens only when every place on the
///   previous map has been completed (at least one star).
/// * The active map is the first map that is not yet completed, so finishing a
///   category automatically advances the active map to the next category.
class StageUnlockPolicy {
  const StageUnlockPolicy();

  List<TreasureMap> orderedMaps(List<TreasureMap> maps) =>
      [...maps]..sort((a, b) => a.order.compareTo(b.order));

  List<Stage> stagesForMap(TreasureMap map, List<Stage> allStages) =>
      allStages.where((s) => s.mapId == map.id).toList()
        ..sort((a, b) => a.index.compareTo(b.index));

  int starsForStage(Stage stage, PlayerProfile profile) =>
      profile.stageRecords[stage.id]?.stars ?? 0;

  bool isStageCompleted(Stage stage, PlayerProfile profile) =>
      starsForStage(stage, profile) > 0;

  /// True when every place on [map] has been completed at least once.
  bool isMapCompleted(
    TreasureMap map,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    final list = stagesForMap(map, allStages);
    return list.isNotEmpty && list.every((s) => isStageCompleted(s, profile));
  }

  /// A map is unlocked when it is first in order or the previous map is
  /// completely finished.
  bool isMapUnlocked(
    TreasureMap map,
    List<TreasureMap> maps,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    final ordered = orderedMaps(maps);
    final index = ordered.indexWhere((m) => m.id == map.id);
    if (index <= 0) return true;
    return isMapCompleted(ordered[index - 1], allStages, profile);
  }

  /// The category map the player is currently exploring: the first map in
  /// order that still has an unfinished place. When every map is mastered the
  /// final map is returned for replay.
  TreasureMap? activeMap(
    List<TreasureMap> maps,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    final ordered = orderedMaps(maps);
    TreasureMap? last;
    for (final map in ordered) {
      if (stagesForMap(map, allStages).isEmpty) continue;
      last = map;
      if (!isMapCompleted(map, allStages, profile)) return map;
    }
    return last;
  }

  bool isStageUnlocked(
    Stage stage,
    TreasureMap map,
    List<TreasureMap> maps,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    if (!isMapUnlocked(map, maps, allStages, profile)) return false;
    if (stage.index <= 1) return true;
    final previous = stagesForMap(
      map,
      allStages,
    ).where((s) => s.index == stage.index - 1);
    if (previous.isEmpty) return true;
    return isStageCompleted(previous.first, profile);
  }

  int starsForMap(
    TreasureMap map,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    return stagesForMap(map, allStages).fold<int>(
      0,
      (sum, s) => sum + starsForStage(s, profile),
    );
  }

  int completedStagesForMap(
    TreasureMap map,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    return stagesForMap(
      map,
      allStages,
    ).where((s) => isStageCompleted(s, profile)).length;
  }

  /// The place that follows [stage] on the trail: the next place on the same
  /// map, or the first place of the next map once this category is mastered.
  Stage? nextStageAfter(
    Stage stage,
    List<TreasureMap> maps,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    final ordered = orderedMaps(maps);
    final mapIndex = ordered.indexWhere((m) => m.id == stage.mapId);
    if (mapIndex < 0) return null;
    final map = ordered[mapIndex];
    for (final candidate in stagesForMap(map, allStages)) {
      if (candidate.index == stage.index + 1 &&
          isStageUnlocked(candidate, map, maps, allStages, profile)) {
        return candidate;
      }
    }
    if (mapIndex + 1 < ordered.length) {
      final nextMap = ordered[mapIndex + 1];
      if (isMapUnlocked(nextMap, maps, allStages, profile)) {
        final nextStages = stagesForMap(nextMap, allStages);
        if (nextStages.isNotEmpty &&
            isStageUnlocked(
              nextStages.first,
              nextMap,
              maps,
              allStages,
              profile,
            )) {
          return nextStages.first;
        }
      }
    }
    return null;
  }

  /// The next place the player should explore on the active category map.
  /// When every place is already complete, the first place of the final map
  /// is returned so "Continue" always has somewhere to go.
  Stage? recommendedNextStage(
    List<TreasureMap> maps,
    List<Stage> allStages,
    PlayerProfile profile,
  ) {
    for (final map in orderedMaps(maps)) {
      if (!isMapUnlocked(map, maps, allStages, profile)) continue;
      for (final stage in stagesForMap(map, allStages)) {
        if (isStageUnlocked(stage, map, maps, allStages, profile) &&
            !isStageCompleted(stage, profile)) {
          return stage;
        }
      }
    }
    final last = activeMap(maps, allStages, profile);
    if (last == null) return null;
    final list = stagesForMap(last, allStages);
    return list.isEmpty ? null : list.first;
  }
}
