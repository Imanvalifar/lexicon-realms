/// Visual progression state of one stage marker on a treasure map.
class MapStageState {
  const MapStageState({
    required this.index,
    required this.unlocked,
    required this.completed,
    required this.isNext,
    required this.stars,
  });

  /// 1-based place number along the trail.
  final int index;
  final bool unlocked;
  final bool completed;

  /// True for the single place the player should explore next.
  final bool isNext;
  final int stars;
}
