import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

import '../../domain/entities/vocabulary_models.dart';
import '../../domain/services/vocabulary_sync.dart';
import '../database/app_database.dart';
import '../database/dataset_meta_keys.dart';
import '../datasources/local_vocabulary_data_source.dart';
import '../datasources/remote_vocabulary_data_source.dart';
import 'openjam_dataset_builder_stub.dart'
    if (dart.library.io) 'openjam_dataset_builder.dart'
    as dataset_builder;

/// Checks `/v1/meta` and, when a newer compatible dataset exists, downloads the
/// bulk exports listed in `/v1/bulk/manifest`, validates them and swaps the
/// dictionary tables transactionally. User progress is never touched and a
/// failed sync always leaves the previous working dataset in place.
final class VocabularySyncService implements VocabularySync {
  VocabularySyncService({
    required AppDatabase db,
    required LocalVocabularyDataSource local,
    required RemoteVocabularyDataSource remote,
    required File databaseFile,
    this.minCheckInterval = const Duration(hours: 24),
    DateTime Function()? clock,
  }) : _db = db,
       _local = local,
       _remote = remote,
       _databaseFile = databaseFile,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final LocalVocabularyDataSource _local;
  final RemoteVocabularyDataSource _remote;
  final File _databaseFile;
  final Duration minCheckInterval;
  final DateTime Function() _clock;

  bool _running = false;

  static const _kAttempt = 'last_sync_attempt_at';
  static const _kSuccess = 'last_sync_success_at';
  static const _kStatus = 'last_sync_status';
  static const _kMessage = 'last_sync_message';

  @override
  Future<SyncStatus> getStatus() async {
    final localVersion =
        await _db.readAppMeta(DatasetMetaKeys.localVersion) ?? 'unknown';
    final schemaVersion =
        await _db.readAppMeta(DatasetMetaKeys.localSchemaVersion) ?? 'unknown';
    return SyncStatus(
      localDatasetVersion: localVersion,
      schemaVersion: schemaVersion,
      lastAttemptAt: DateTime.tryParse(await _db.readAppMeta(_kAttempt) ?? ''),
      lastSuccessAt: DateTime.tryParse(await _db.readAppMeta(_kSuccess) ?? ''),
      status:
          await _db.readAppMeta(_kStatus) ?? VocabularySyncCode.idle.storageKey,
      message: await _db.readAppMeta(_kMessage),
    );
  }

  /// Compares the remote dataset version with the local one. Throttled so it
  /// never runs on every screen open; [force] bypasses the throttle.
  @override
  Future<SyncCheckResult> checkForUpdate({bool force = false}) async {
    final localVersion =
        await _db.readAppMeta(DatasetMetaKeys.localVersion) ?? '0.0.0';
    final now = _clock();
    final lastAttempt = DateTime.tryParse(
      await _db.readAppMeta(_kAttempt) ?? '',
    );
    if (!force &&
        lastAttempt != null &&
        now.difference(lastAttempt) < minCheckInterval) {
      return SyncCheckResult(
        checked: false,
        updateAvailable: false,
        remoteVersion: localVersion,
        localVersion: localVersion,
        message: VocabularySyncCode.throttled.storageKey,
      );
    }

    try {
      final meta = await _remote.fetchMeta();
      // Record the check timestamp only after reaching the server so an offline
      // failure does not suppress automatic sync for the whole throttle window.
      await _db.writeAppMeta(_kAttempt, _clock().toIso8601String());
      await _db.writeAppMeta(_kSuccess, _clock().toIso8601String());
      final remoteVersion = (meta['dataset_version'] ?? '').toString();
      final updateAvailable =
          remoteVersion.isNotEmpty &&
          compareVersions(remoteVersion, localVersion) > 0;
      await _db.writeAppMeta(
        _kStatus,
        (updateAvailable
                ? VocabularySyncCode.updateAvailable
                : VocabularySyncCode.upToDate)
            .storageKey,
      );
      await _db.writeAppMeta(_kMessage, '');
      return SyncCheckResult(
        checked: true,
        updateAvailable: updateAvailable,
        remoteVersion: remoteVersion.isEmpty ? localVersion : remoteVersion,
        localVersion: localVersion,
      );
    } on RemoteApiException catch (e) {
      await _db.writeAppMeta(
        _kStatus,
        (e.kind == RemoteErrorKind.offline
                ? VocabularySyncCode.offline
                : VocabularySyncCode.error)
            .storageKey,
      );
      await _db.writeAppMeta(_kMessage, e.message);
      return SyncCheckResult(
        checked: false,
        updateAvailable: false,
        remoteVersion: localVersion,
        localVersion: localVersion,
        message: e.message,
      );
    } catch (e) {
      await _db.writeAppMeta(_kStatus, VocabularySyncCode.error.storageKey);
      await _db.writeAppMeta(_kMessage, '$e');
      return SyncCheckResult(
        checked: false,
        updateAvailable: false,
        remoteVersion: localVersion,
        localVersion: localVersion,
        message: '$e',
      );
    }
  }

  /// Downloads and applies a newer dataset when one exists.
  @override
  Future<SyncOutcome> syncIfNeeded({bool force = false}) async {
    if (_running) {
      return const SyncOutcome(
        success: false,
        code: VocabularySyncCode.inProgress,
        message: 'Sync already running',
      );
    }
    _running = true;
    final fromVersion =
        await _db.readAppMeta(DatasetMetaKeys.localVersion) ?? '0.0.0';
    String tempPath = '';
    try {
      final check = await checkForUpdate(force: force);
      if (!check.checked) {
        return SyncOutcome(
          success: false,
          code: check.message == VocabularySyncCode.throttled.storageKey
              ? VocabularySyncCode.throttled
              : VocabularySyncCode.offline,
          message: check.message,
          fromVersion: fromVersion,
        );
      }
      if (!check.updateAvailable) {
        return SyncOutcome(
          success: true,
          code: VocabularySyncCode.upToDate,
          fromVersion: fromVersion,
          toVersion: fromVersion,
        );
      }

      final manifest = await _remote.fetchManifest();
      final remoteVersion = (manifest['dataset_version'] ?? '').toString();
      if (remoteVersion.isEmpty || remoteVersion != check.remoteVersion) {
        return await _fail(
          fromVersion,
          VocabularySyncCode.manifestVersionMismatch,
          'Manifest version "$remoteVersion" does not match meta "${check.remoteVersion}"',
        );
      }
      final urls = _resolveBulkUrls(manifest);
      final missing = _requiredFiles
          .where((f) => !urls.containsKey(f))
          .toList();
      if (missing.isNotEmpty) {
        return await _fail(
          fromVersion,
          VocabularySyncCode.manifestIncomplete,
          'Manifest missing files: ${missing.join(', ')}',
        );
      }

      final files = <String, List<int>>{};
      for (final name in _requiredFiles) {
        final bytes = await _remote.downloadBytes(urls[name]!);
        if (bytes.isEmpty) {
          return await _fail(
            fromVersion,
            VocabularySyncCode.downloadFailed,
            'Empty download for $name',
          );
        }
        files[name] = bytes;
      }

      // Persian category names are supplementary; keep existing ones on failure.
      final existingCategories = await _local.getCategories();
      final categoryFa = <String, String>{
        for (final c in existingCategories)
          if (c.nameFa != null && c.nameFa!.isNotEmpty) c.slug: c.nameFa!,
      };
      final categoryGroups = <String, String>{
        for (final c in existingCategories)
          if (c.groupSlug != null) c.slug: c.groupSlug!,
      };

      final curatedRows = await _db
          .customSelect('SELECT * FROM curated_words')
          .get()
          .then(
            (rows) => [for (final r in rows) Map<String, Object?>.from(r.data)],
          );
      final meta = await _remote.fetchMeta();
      final builtAt = _clock().toUtc().toIso8601String();

      tempPath = p.join(
        _databaseFile.parent.path,
        'vocabulary_sync_${DateTime.now().microsecondsSinceEpoch}.sqlite',
      );
      final counts = await Isolate.run(
        () => dataset_builder.buildTemporaryOpenjamDatabase(
          outPath: tempPath,
          meta: meta,
          files: files,
          curatedRows: curatedRows,
          existingCategoryFa: categoryFa,
          existingCategoryGroups: categoryGroups,
          builtAt: builtAt,
        ),
      );

      // Transactional swap of dictionary tables only.
      final escaped = tempPath.replaceAll("'", "''");
      await _db.customStatement("ATTACH DATABASE '$escaped' AS seed");
      try {
        await _db.replaceDictionaryFrom('seed');
      } finally {
        await _db.customStatement('DETACH DATABASE seed');
      }
      await _db.writeAppMeta(DatasetMetaKeys.localVersion, remoteVersion);
      final schema = await _db
          .customSelect(
            "SELECT value FROM dataset_meta WHERE key = 'schema_version'",
          )
          .getSingleOrNull();
      if (schema != null) {
        await _db.writeAppMeta(
          DatasetMetaKeys.localSchemaVersion,
          schema.read<String>('value'),
        );
      }
      await _db.writeAppMeta(_kSuccess, _clock().toIso8601String());
      await _db.writeAppMeta(_kStatus, VocabularySyncCode.success.storageKey);
      await _db.writeAppMeta(_kMessage, '');
      _local.invalidateGameWordCache();

      return SyncOutcome(
        success: true,
        code: VocabularySyncCode.updated,
        fromVersion: fromVersion,
        toVersion: remoteVersion,
        wordsImported: counts['words'] ?? 0,
      );
    } on RemoteApiException catch (e) {
      return await _fail(
        fromVersion,
        e.kind == RemoteErrorKind.offline
            ? VocabularySyncCode.offline
            : VocabularySyncCode.error,
        e.message,
      );
    } catch (e) {
      return await _fail(fromVersion, VocabularySyncCode.error, '$e');
    } finally {
      _running = false;
      if (tempPath.isNotEmpty) {
        final temp = File(tempPath);
        if (temp.existsSync()) {
          try {
            temp.deleteSync();
          } catch (_) {
            // Best-effort cleanup; leftover temp files are harmless.
          }
        }
      }
    }
  }

  Future<SyncOutcome> _fail(
    String fromVersion,
    VocabularySyncCode code,
    String message,
  ) async {
    try {
      await _db.writeAppMeta(_kStatus, code.storageKey);
      await _db.writeAppMeta(_kMessage, message);
    } catch (_) {
      // Status persistence must never mask the original failure.
    }
    return SyncOutcome(
      success: false,
      code: code,
      message: message,
      fromVersion: fromVersion,
    );
  }

  static const List<String> _requiredFiles = [
    'words_en.json',
    'categories.json',
    'word_categories.json',
    'translations_fa.json',
    'expressions.json',
    'phonetics.json',
    'word_forms.json',
  ];

  /// Extracts download URLs from the authoritative manifest. `phonetics` and
  /// `word_forms` are not listed by the manifest, so they are resolved as
  /// siblings of the manifest's `words` URL.
  static Map<String, String> _resolveBulkUrls(Map<String, dynamic> manifest) {
    final files = manifest['files'];
    if (files is! Map) return const {};
    final urls = <String, String>{};
    void put(String name, Object? url) {
      if (url is String && url.isNotEmpty) urls[name] = url;
    }

    put('words_en.json', files['words']);
    put('categories.json', files['categories']);
    put('word_categories.json', files['word_categories']);
    put('expressions.json', files['expressions']);
    final translations = files['translations'];
    if (translations is Map) put('translations_fa.json', translations['fa']);
    final wordsUrl = urls['words_en.json'];
    if (wordsUrl != null && wordsUrl.contains('/')) {
      final base = wordsUrl.substring(0, wordsUrl.lastIndexOf('/'));
      urls.putIfAbsent('phonetics.json', () => '$base/phonetics.json');
      urls.putIfAbsent('word_forms.json', () => '$base/word_forms.json');
    }
    return urls;
  }

  static int compareVersions(String a, String b) {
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

/// Kept for callers that want to decode a manifest response in tests.
Map<String, dynamic> decodeManifest(List<int> bytes) =>
    json.decode(utf8.decode(bytes)) as Map<String, dynamic>;
