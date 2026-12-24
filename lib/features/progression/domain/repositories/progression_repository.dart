import 'package:lexicon_realms/core/result/result.dart';

import '../entities/player_profile.dart';

abstract interface class ProgressionRepository {
  Future<Result<PlayerProfile>> loadProfile();
  Future<Result<void>> saveProfile(PlayerProfile profile);
}
