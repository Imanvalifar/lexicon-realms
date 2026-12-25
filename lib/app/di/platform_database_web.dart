import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/wasm.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

@JS('window.__lexiconVocabSeedB64')
external JSString? get _seedBase64;

/// Web: opens a drift WASM database persisted in the browser (OPFS or
/// IndexedDB). On the very first launch the bundled seed (inlined via
/// `vocab_seed.js` as base64) is expanded in memory and handed to drift.
///
/// The seed is delivered through a `<script>` tag rather than fetched as a
/// binary file so download managers (e.g. IDM) never intercept it and pop up
/// download dialogs or cancel the browser request.
Future<PlatformDatabaseHandle> openPlatformDatabase() async {
  final result = await WasmDatabase.open(
    databaseName: 'lexicon_realms',
    sqlite3Uri: Uri.base.resolve('sqlite3.wasm'),
    driftWorkerUri: Uri.base.resolve('drift_worker.js'),
    initializeDatabase: _loadSeedDatabaseBytes,
  );
  return PlatformDatabaseHandle(
    database: AppDatabase(result.resolvedExecutor),
  );
}

Future<Uint8List?> _loadSeedDatabaseBytes() async {
  final b64 = _seedBase64?.toDart;
  if (b64 == null || b64.isEmpty) {
    throw Exception('Vocabulary seed script (vocab_seed.js) is not loaded');
  }
  final gz = base64Decode(b64);
  final raw = const GZipDecoder().decodeBytes(gz);
  return Uint8List.fromList(raw);
}
