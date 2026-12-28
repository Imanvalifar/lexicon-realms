import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../database/dataset_meta_keys.dart';

/// Result of ensuring the offline seed database is installed.
class SeedInstallResult {
  const SeedInstallResult({
    required this.databaseFile,
    required this.datasetVersion,
    required this.freshlyExtracted,
    this.upgradedFromVersion,
  });

  final File databaseFile;
  final String datasetVersion;
  final bool freshlyExtracted;
  final String? upgradedFromVersion;
}

/// Installs the bundled, compressed Openjam SQLite seed on first launch and
/// upgrades it on application updates **without touching user progress**.
///
/// No network access is ever required: the seed ships inside the APK/AAB.
final class SeedDatabaseInstaller {
  SeedDatabaseInstaller({
    AssetBundle? bundle,
    Future<Directory> Function()? directoryProvider,
    this.seedAssetPath = 'assets/database/vocabulary_seed.sqlite.gz',
    this.metaAssetPath = 'assets/database/vocabulary_seed.meta.json',
    this.fileName = 'vocabulary.sqlite',
  }) : _bundle = bundle ?? rootBundle,
       _directoryProvider = directoryProvider ?? getApplicationSupportDirectory;

  final AssetBundle _bundle;
  final Future<Directory> Function() _directoryProvider;
  final String seedAssetPath;
  final String metaAssetPath;
  final String fileName;

  Future<SeedInstallResult> ensureInstalled() async {
    final metaJson = json.decode(
      await _bundle.loadString(metaAssetPath),
    ) as Map<String, dynamic>;
    final bundledVersion = metaJson['dataset_version'] as String? ?? '0.0.0';
    final bundledSchema = metaJson['schema_version'] as String? ?? '1.0.0';

    final dir = await _directoryProvider();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final target = File(p.join(dir.path, fileName));

    if (!target.existsSync() ||
        !await Isolate.run(() => _isHealthy(target.path))) {
      await _extractSeed(target, bundledVersion);
      return SeedInstallResult(
        databaseFile: target,
        datasetVersion: bundledVersion,
        freshlyExtracted: true,
      );
    }

    final localVersion = _readLocalDatasetVersion(target.path);
    if (localVersion == null) {
      await _extractSeed(target, bundledVersion);
      return SeedInstallResult(
        databaseFile: target,
        datasetVersion: bundledVersion,
        freshlyExtracted: true,
      );
    }

    if (_compareVersions(bundledVersion, localVersion) > 0) {
      final tempPath = '${target.path}.seed';
      await _extractSeedTo(File(tempPath), bundledVersion);
      try {
        await Isolate.run(
          () => _upgradeFromSeedSync(
            target.path,
            tempPath,
            bundledVersion,
            bundledSchema,
          ),
        );
        return SeedInstallResult(
          databaseFile: target,
          datasetVersion: bundledVersion,
          freshlyExtracted: false,
          upgradedFromVersion: localVersion,
        );
      } finally {
        final temp = File(tempPath);
        if (temp.existsSync()) temp.deleteSync();
      }
    }

    return SeedInstallResult(
      databaseFile: target,
      datasetVersion: localVersion,
      freshlyExtracted: false,
    );
  }

  Future<void> _extractSeed(File target, String expectedVersion) async {
    final temp = File('${target.path}.tmp');
    await _extractSeedTo(temp, expectedVersion);
    if (target.existsSync()) target.deleteSync();
    temp.renameSync(target.path);
  }

  Future<void> _extractSeedTo(File destination, String expectedVersion) async {
    final data = await _bundle.load(seedAssetPath);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final destPath = destination.path;
    if (destination.existsSync()) destination.deleteSync();
    await Isolate.run(
      () => _extractAndValidateSync(bytes, destPath, expectedVersion),
    );
  }

  static bool _isHealthy(String path) {
    try {
      final db = sqlite3.open(path, mode: OpenMode.readOnly);
      try {
        // Lightweight probe on startup: full PRAGMA integrity_check scans all
        // 50 MB of B-tree pages and stalls cold start for seconds on phones.
        // Reading the schema cookie + touching a row catches non-SQLite,
        // truncated-header and wrong-schema files instantly.
        db.select('PRAGMA schema_version');
        final row = db.select('SELECT id FROM words LIMIT 1');
        return row.isNotEmpty;
      } finally {
        db.close();
      }
    } catch (_) {
      return false;
    }
  }

  static String? _readLocalDatasetVersion(String path) {
    try {
      final db = sqlite3.open(path, mode: OpenMode.readOnly);
      try {
        final rows = db.select(
          "SELECT value FROM app_meta WHERE key = '${DatasetMetaKeys.localVersion}'",
        );
        if (rows.isEmpty) return null;
        return rows.first['value'] as String?;
      } finally {
        db.close();
      }
    } catch (_) {
      return null;
    }
  }

  static Future<void> _extractAndValidateSync(
    List<int> gzBytes,
    String destPath,
    String expectedVersion,
  ) async {
    final raw = gzip.decode(gzBytes);
    final tmp = File('$destPath.extracting');
    tmp.writeAsBytesSync(raw, flush: true);
    try {
      final db = sqlite3.open(tmp.path, mode: OpenMode.readOnly);
      try {
        final integrity = db.select('PRAGMA integrity_check');
        if (integrity.isEmpty || integrity.first.values.first != 'ok') {
          throw StateError('Bundled vocabulary seed failed integrity_check');
        }
        final rows = db.select(
          "SELECT value FROM dataset_meta WHERE key = 'dataset_version'",
        );
        final version = rows.isEmpty ? null : rows.first['value'] as String?;
        if (version != expectedVersion) {
          throw StateError(
            'Seed dataset version mismatch: seed=$version expected=$expectedVersion',
          );
        }
        final words = db.select('SELECT COUNT(*) AS c FROM words');
        if (words.isEmpty || (words.first['c'] as int) < 1) {
          throw StateError('Bundled vocabulary seed is empty');
        }
      } finally {
        db.close();
      }
      final dest = File(destPath);
      if (dest.existsSync()) dest.deleteSync();
      tmp.renameSync(destPath);
    } catch (_) {
      if (tmp.existsSync()) tmp.deleteSync();
      rethrow;
    }
  }

  static void _upgradeFromSeedSync(
    String targetPath,
    String seedPath,
    String version,
    String schema,
  ) {
    final db = sqlite3.open(targetPath);
    try {
      db.execute('PRAGMA foreign_keys = ON');
      db.execute("ATTACH DATABASE '${seedPath.replaceAll("'", "''")}' AS seed");
      try {
        const deleteOrder = [
          'expression_translations',
          'expression_senses',
          'expressions',
          'word_categories',
          'word_forms',
          'word_phonetics',
          'sense_translations',
          'word_senses',
          'words',
          'categories',
          'curated_words',
          'dataset_meta',
        ];
        const insertOrder = [
          'words',
          'word_senses',
          'sense_translations',
          'word_phonetics',
          'word_forms',
          'categories',
          'word_categories',
          'expressions',
          'expression_senses',
          'expression_translations',
          'curated_words',
          'dataset_meta',
        ];
        db.execute('BEGIN IMMEDIATE');
        try {
          for (final table in deleteOrder) {
            db.execute('DELETE FROM $table');
          }
          for (final table in insertOrder) {
            db.execute('INSERT INTO $table SELECT * FROM seed.$table');
          }
          db.execute(
            "INSERT OR REPLACE INTO app_meta (key, value) VALUES ('${DatasetMetaKeys.localVersion}', ?), ('${DatasetMetaKeys.localSchemaVersion}', ?)",
            [version, schema],
          );
          db.execute('COMMIT');
        } catch (_) {
          db.execute('ROLLBACK');
          rethrow;
        }
      } finally {
        db.execute('DETACH DATABASE seed');
      }
    } finally {
      db.close();
    }
  }

  /// Compares dotted numeric versions; non-numeric suffixes are ignored.
  static int _compareVersions(String a, String b) {
    List<int> parts(String v) => v
        .split('-')
        .first
        .split('.')
        .map((s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    final pa = parts(a);
    final pb = parts(b);
    final len = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < len; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }
}
