import 'app_database.dart';
import 'dataset_meta_keys.dart';

/// No startup hook. The caller owns a separate, immutable database opened
/// from the verified full SQLite bytes and an exclusive web promotion lock.
extension WebStarterPromotion on AppDatabase {
  static const _pageSize = 256;
  static const _seedState = 'web_seed_state';

  /// An advisory check before downloading. The transaction checks again.
  Future<bool> isWebStarterFor(String fullScriptSha256) async {
    final current = await readAllDatasetMeta();
    return await _starterCount(current, fullScriptSha256) != null;
  }

  Future<int?> _starterCount(Map<String, String> current, String digest) async {
    final identity = 'starter:$digest';
    final count = int.tryParse(current['word_count'] ?? '');
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(digest) ||
        current[_seedState] != 'incomplete' ||
        current['dataset_version'] != identity ||
        count == null ||
        count <= 0 ||
        await readAppMeta(DatasetMetaKeys.localVersion) != identity ||
        await _wordCount() != count) {
      return null;
    }
    return count;
  }

  /// Returns false without changing complete, stale, or unmarked profiles.
  /// The script digest is lowercase hex, as used by the starter builder.
  Future<bool> promoteWebStarter({
    required AppDatabase verifiedFull,
    required String fullScriptSha256,
  }) async {
    if (identical(this, verifiedFull)) return false;
    return transaction(() async {
      final current = await readAllDatasetMeta();
      final starterCount = await _starterCount(current, fullScriptSha256);
      if (starterCount == null) return false;
      final full = await verifiedFull.readAllDatasetMeta();
      final version = full['dataset_version'];
      final count = int.tryParse(full['word_count'] ?? '') ?? 0;
      if (full.containsKey(_seedState) ||
          version == null ||
          version.isEmpty ||
          version.startsWith('starter:') ||
          full['schema_version'] == null ||
          full['schema_version'] != current['schema_version'] ||
          count <= starterCount ||
          await verifiedFull._wordCount() != count) {
        throw StateError('Invalid full dictionary metadata');
      }

      for (final table in AppDatabase.tablesInDeleteOrder) {
        await customStatement('DELETE FROM $table');
      }
      for (final table in AppDatabase.tablesInInsertOrder) {
        await _copyTable(verifiedFull, table);
      }

      final integrity = await customSelect('PRAGMA integrity_check').getSingle();
      final violations = await customSelect('PRAGMA foreign_key_check').get();
      if (await _wordCount() != count ||
          integrity.data.values.single != 'ok' ||
          violations.isNotEmpty) {
        throw StateError('Dictionary promotion failed validation');
      }
      await writeAppMeta(DatasetMetaKeys.localVersion, version);
      await writeAppMeta('last_sync_status', 'seeded');
      markTablesUpdated(
        allTables.where(
          (t) => AppDatabase.tablesInInsertOrder.contains(t.actualTableName),
        ),
      );
      return true;
    });
  }

  Future<int> _wordCount() async {
    final row = await customSelect('SELECT COUNT(*) AS n FROM words').getSingle();
    return row.read<int>('n');
  }

  Future<void> _copyTable(AppDatabase source, String table) async {
    // Bind in the destination's physical column order. A missing column
    // must throw and roll back rather than substituting null.
    final columns = await customSelect('PRAGMA table_info($table)').get();
    final names = columns.map((c) => c.read<String>('name')).toList();
    final slots = List.filled(names.length, '?').join(',');
    final insert = 'INSERT INTO $table VALUES ($slots)';
    for (var offset = 0; ; offset += _pageSize) {
      final rows = await source.customSelect(
        'SELECT * FROM $table ORDER BY rowid LIMIT $_pageSize OFFSET $offset',
      ).get();
      if (rows.isEmpty) return;
      await batch((b) {
        for (final row in rows) {
          if (row.data.length != names.length ||
              !names.every(row.data.containsKey)) {
            throw StateError('Incompatible columns in $table');
          }
          b.customStatement(insert, [for (final name in names) row.data[name]]);
        }
      });
      if (rows.length < _pageSize) return;
    }
  }
}
