import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/wasm.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/web_starter_promotion.dart';
import 'package:sqlite3/wasm.dart' as sqlite;

// Only the loopback Playwright runner supplies this read-only preflight.
@JS('probeStarterQA')
external JSPromise<JSBoolean> _probeFreshOrigin();

@JS('lexiconStartup.seed')
external JSPromise<JSUint8Array> _seed();

@JS('lexiconStartup.resumeSeed')
external JSPromise<JSString> _resumeSeed(JSFunction matches, JSFunction commit);

@JS('lexiconStartup.retry')
external JSPromise<JSAny?> _retry(JSString state);

@JS('lexiconStartup.database')
external void _databaseState(JSString state);

@JS('lexiconStartup.url')
external JSString _assetUrl(JSString name);

Uri get _sqliteUri => Uri.base.resolve(_assetUrl('sqlite3.wasm'.toJS).toDart);

enum WebSeedResume { unavailable, busy, unchanged, promoted }

/// Explicit resume for a previously installed starter. Never invoked by
/// normal startup. On failure, keep the current database and retry this
/// operation after recovery. Never initialize a second player database.
Future<WebSeedResume> resumeWebStarter(AppDatabase db) async {
  JSPromise<JSBoolean> matches(JSString hash) =>
      db.isWebStarterFor(hash.toDart).then((ok) => ok.toJS).toJS;

  JSPromise<JSBoolean> commit(JSUint8Array bytes, JSString hash) =>
      _promote(db, bytes.toDart, hash.toDart).then((ok) => ok.toJS).toJS;

  final result = await _resumeSeed(matches.toJS, commit.toJS).toDart;
  return WebSeedResume.values.byName(result.toDart);
}

// Only the bootstrap's verified raw bytes reach this callback. The source
// uses a separate in-memory VFS and never touches OPFS or IndexedDB.
Future<bool> _promote(AppDatabase db, Uint8List bytes, String hash) async {
  const path = '/verified.sqlite';
  final engine = await sqlite.WasmSqlite3.loadFromUrl(_sqliteUri);
  final vfs = sqlite.InMemoryFileSystem();
  final file = vfs.xOpen(
    sqlite.Sqlite3Filename(path),
    sqlite.SqlFlag.SQLITE_OPEN_CREATE,
  ).file;
  try {
    file.xWrite(bytes, 0);
  } finally {
    file.xClose();
  }
  engine.registerVirtualFileSystem(vfs, makeDefault: true);
  try {
    final raw = engine.open(path, mode: sqlite.OpenMode.readOnly);
    final source = AppDatabase(
      WasmDatabase.opened(raw, enableMigrations: false),
    );
    try {
      return await db.promoteWebStarter(
        verifiedFull: source,
        fullScriptSha256: hash,
      );
    } finally {
      await source.close();
    }
  } finally {
    engine.unregisterVirtualFileSystem(vfs);
  }
}

/// Let the real settings and profile UI start while Drift probes browser
/// storage. Queries still wait for the same connection, including its stream
/// store, and Drift still selects the existing OPFS or IndexedDB database.
Future<PlatformDatabaseHandle> openPlatformDatabase() async {
  if (const bool.fromEnvironment('LEXICON_DEFER_GUEST_QA') &&
      Uri.base.host == '127.0.0.1') {
    final guest = await GuestFirstPlay.begin(
      devOptIn: true,
      probeFreshOrigin: () async {
        final probe = _probeFreshOrigin().toDart;
        return (await probe.timeout(const Duration(seconds: 2))).toDart;
      },
    );
    if (guest != null) {
      // The actual stage and priority IDs are chosen after onboarding. Until
      // that boundary is available, even a confirmed guest needs full data.
      final handle = PlatformDatabaseHandle.deferredGuest(
        guest: guest,
        connectFull: _connect,
      );
      unawaited(_checkDatabase(handle.database));
      return handle;
    }
  }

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
        sqlite3Uri: _sqliteUri,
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
