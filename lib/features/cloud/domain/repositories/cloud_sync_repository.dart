import 'package:lexicon_realms/core/result/result.dart';

import '../entities/cloud_models.dart';

abstract interface class CloudSyncRepository {
  Future<Result<bool>> hasLocalProgress();

  Future<Result<bool>> hasRemoteProgress(CloudSession session);

  Future<Result<SyncReport>> sync(
    CloudSession session, {
    FirstSyncPolicy policy = FirstSyncPolicy.merge,
  });
}
