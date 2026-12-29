import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';

import '../entities/sanctuary_backdrop.dart';

class HomeBackdropAccess {
  HomeBackdropAccess(this.world, this.profile, CurriculumBundle? curriculum)
    : reachedIslands = _reachedIslands(curriculum, profile);

  final WorldMode world;
  final PlayerProfile profile;
  final List<String> reachedIslands;

  bool canUse(String id) {
    if (id == SanctuaryBackdrop.followJourney) return reachedIslands.isNotEmpty;
    final scenery = SanctuaryBackdrop.values
        .where((scene) => scene.world == world && scene.id == id)
        .firstOrNull;
    if (scenery != null) {
      return scenery.costCoins == 0 ||
          profile.ownedShopItemIds.contains(scenery.ownershipKey);
    }
    return reachedIslands.contains(id);
  }

  static List<String> _reachedIslands(
    CurriculumBundle? curriculum,
    PlayerProfile profile,
  ) {
    if (curriculum == null) return const [];
    const policy = StageUnlockPolicy();
    final maps = policy.orderedMaps(curriculum.maps);
    if (maps.isEmpty) return const [];
    final playedFirstIsland = policy
        .stagesForMap(maps.first, curriculum.stages)
        .any((stage) {
          final record = profile.stageRecords[stage.id];
          return record != null && (record.attempts > 0 || record.isCompleted);
        });
    return [
      if (playedFirstIsland) maps.first.id,
      for (final map in maps.skip(1))
        if (policy.isMapUnlocked(map, maps, curriculum.stages, profile)) map.id,
    ];
  }
}
