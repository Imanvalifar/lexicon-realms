import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/wasm.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

@JS('lexiconStartup.seed')
external JSPromise<JSUint8Array> _seed();

@JS('lexiconStartup.retry')
external JSPromise<JSAny?> _retry(JSString state);

@JS('lexiconStartup.database')
external void _databaseState(JSString state);

@JS('lexiconStartup.url')
external JSString _assetUrl(JSString name);

/// Let the real settings and profile UI start while Drift probes browser
/// storage. Queries still wait for the same connection, including its stream
/// store, and Drift still selects the existing OPFS or IndexedDB database.
Future<PlatformDatabaseHandle> openPlatformDatabase() async {
  final db = AppDatabase(DatabaseConnection.delayed(_connect()));
  unawaited(_checkDatabase(db));
  return PlatformDatabaseHandle(database: db);
}

Future<DatabaseConnection> _connect() async {
  while (true) {
    _databaseState('opening'.toJS);
    try {
      final result = await WasmDatabase.open(
        databaseName: 'lexicon_realms',
        sqlite3Uri: Uri.base.resolve(_assetUrl('sqlite3.wasm'.toJS).toDart),
        driftWorkerUri: Uri.base.resolve(
          _assetUrl('drift_worker.js'.toJS).toDart,
        ),
        initializeDatabase: _loadSeedDatabaseBytes,
      );
      return result.resolvedExecutor;
    } catch (_) {
      await _retry('opening'.toJS).toDart;
    }
  }
}

Future<void> _checkDatabase(AppDatabase db) async {
  try {
    // The worker opens SQLite lazily. Probe a real row to catch WASM errors
    // even if the player is still in the language picker.
    await db.customSelect('SELECT 1 FROM words LIMIT 1').getSingle();
    _databaseState('ready'.toJS);
  } catch (_) {
    _databaseState('failed'.toJS);
  }
}

Future<Uint8List> _loadSeedDatabaseBytes() async {
  // Drift's worker posts null in a finally block if this callback throws.
  // Keep this request alive across retries so an interrupted download can
  // never create an empty, persistent database.
  while (true) {
    try {
      final bytes = (await _seed().toDart).toDart;
      // Older browsers without DecompressionStream return the gzip bytes.
      final data = bytes[0] == 0x1f
          ? const GZipDecoder().decodeBytes(bytes, verify: true)
          : bytes;
      if (ascii.decode(data.sublist(0, 16)) != 'SQLite format 3\x00') {
        throw const FormatException('Invalid vocabulary database');
      }
      return data;
    } catch (_) {
      await _retry('seed'.toJS).toDart;
    }
  }
}
