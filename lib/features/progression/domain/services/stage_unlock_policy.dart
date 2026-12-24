import 'package:lexicon_realms/features/curriculum/domain/entities/realm.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';

import '../entities/player_profile.dart';

/// Encapsulates stage & realm unlock rules in one testable place.
class StageUnlockPolicy {
  const StageUnlockPolicy();

  bool isRealmUnlocked(Realm realm, PlayerProfile profile) =>
      profile.totalStars >= realm.unlockStars;

  bool isStageUnlocked(Stage stage, Realm realm, List<Stage> allStages, PlayerProfile profile) {
    if (!isRealmUnlocked(realm, profile)) return false;
    if (stage.index <= 1) return true;
    final matches = allStages
        .where((s) => s.realmId == stage.realmId && s.index == stage.index - 1)
        .toList();
    if (matches.isEmpty) return true;
    final previous = matches.first;
    return (profile.stageRecords[previous.id]?.stars ?? 0) > 0;
  }

  /// The recommended next stage to play (first unlocked stage without stars).
  Stage? recommendedNextStage(List<Realm> realms, List<Stage> stages, PlayerProfile profile) {
    final sortedRealms = [...realms]..sort((a, b) => a.unlockStars.compareTo(b.unlockStars));
    for (final realm in sortedRealms) {
      if (!isRealmUnlocked(realm, profile)) continue;
      final realmStages = stages.where((s) => s.realmId == realm.id).toList()
        ..sort((a, b) => a.index.compareTo(b.index));
      for (final stage in realmStages) {
        if (isStageUnlocked(stage, realm, stages, profile)) {
          final stars = profile.stageRecords[stage.id]?.stars ?? 0;
          if (stars == 0) return stage;
        }
      }
    }
    // If all unlocked stages have stars, replay the first unlocked stage
    for (final realm in sortedRealms) {
      if (!isRealmUnlocked(realm, profile)) continue;
      final realmStages = stages.where((s) => s.realmId == realm.id).toList()
        ..sort((a, b) => a.index.compareTo(b.index));
      if (realmStages.isNotEmpty && isStageUnlocked(realmStages.first, realm, stages, profile)) {
        return realmStages.first;
      }
    }
    return null;
  }
}
