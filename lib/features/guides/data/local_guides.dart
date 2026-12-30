import 'dart:convert';

import 'package:lexicon_realms/core/services/storage_service.dart';

import '../domain/guide.dart';

/// No progress/profile serialization or cloud-sync paths are shared here.
class LocalGuides implements GuideRepository {
  LocalGuides(this._store);
  final StorageService _store;
  static const _schema = 1;
  String _key(String scope) => 'guided_tours.$scope';

  @override
  Map<GuideId, GuideRecord> read(String scope) {
    try {
      final raw = _store.readString(_key(scope));
      // Saves predating guides intentionally start with no entries.
      if (raw == null || raw.isEmpty) return {};
      final doc = jsonDecode(raw);
      if (doc is! Map || (doc['schema'] != null && doc['schema'] != _schema)) {
        return {};
      }
      final values = doc['guides'] ?? doc;
      final records = <GuideId, GuideRecord>{};
      if (values is Map) {
        for (final id in GuideId.values) {
          final entry = values[id.key];
          if (entry is! Map || (entry['version'] ?? 1) != id.version) continue;
          final status = GuideStatus.values
              .where((s) => s.key == entry['status'])
              .firstOrNull;
          final step = entry['step'];
          if (status != null) {
            records[id] = (
              status: status,
              step: step is int && step >= 0 ? step : 0,
            );
          }
        }
      }
      return records;
    } on TypeError {
      // An incompatible local value should never prevent the app starting.
      return {};
    } on FormatException {
      return {};
    }
  }

  @override
  Future<void> save(String scope, Map<GuideId, GuideRecord> records) =>
      _store.writeString(
        _key(scope),
        jsonEncode({
          'schema': _schema,
          'guides': {
            for (final e in records.entries)
              e.key.key: {
                'version': e.key.version,
                'step': e.value.step,
                'status': e.value.status.key,
              },
          },
        }),
      );

  @override
  Future<void> reset(String scope) => _store.remove(_key(scope));
}
