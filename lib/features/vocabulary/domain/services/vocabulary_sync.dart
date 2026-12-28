import '../entities/vocabulary_models.dart';

abstract interface class VocabularySync {
  Future<SyncStatus> getStatus();
  Future<SyncCheckResult> checkForUpdate({bool force = false});
  Future<SyncOutcome> syncIfNeeded({bool force = false});
}
