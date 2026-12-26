import '../entities/cloud_models.dart';

abstract interface class LocalSyncSource {
  Future<Map<String, dynamic>> read(CloudDoc doc);

  Future<void> write(CloudDoc doc, Map<String, dynamic> payload);
}
