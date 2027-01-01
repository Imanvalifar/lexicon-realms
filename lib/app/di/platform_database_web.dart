import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/wasm.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/features/curriculum/data/datasources/curriculum_local_data_source.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/web_starter_promotion.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/wasm.dart' as sqlite;

// Only the loopback Playwright runner supplies this read-only preflight.
@JS('probeStarterQA')
external JSPromise<JSBoolean> _probeFreshOrigin();

@JS('previewGuestStarterQA')
external JSPromise<JSBoolean> _previewGuest(
  JSString profile,
  JSAny? stage,
  JSNumber deadline,
);

@JS('performance.mark')
external void _mark(JSString name);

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

// Only called from the loopback QA flow. Keep codes independent of user data.
void _guestStatus(String code) {
  try {
    _mark('lexicon-guest-status-$code'.toJS);
  } catch (_) {
    // Diagnostics must never interfere with the full database fallback.
  }
}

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
        try {
          final probe = _probeFreshOrigin().toDart;
          final fresh = (await probe.timeout(const Duration(seconds: 2))).toDart;
          _guestStatus(fresh ? 'preflight-accepted' : 'preflight-refused');
          return fresh;
        } on TimeoutException {
          _guestStatus('preflight-timeout');
          rethrow;
        } catch (_) {
          _guestStatus('preflight-exception');
          rethrow;
        }
      },
    );
    if (guest != null) {
      // This reads only the bundled campaign. Opening the database and
      // checking the persisted profile still wait for the onboarding choice.
      final campaign = _prefetchFirstStage();
      final handle = PlatformDatabaseHandle.deferredGuest(
        guest: guest,
        connectFull: () async {
          if (guest.guestChoiceSaved) {
            _guestStatus('guest-confirmed');
            try {
              const budget = Duration(seconds: 2);
              final deadline = DateTime.now().add(budget);
              final selected = await _previewFirstStage(
                guest,
                campaign,
                deadline,
              ).timeout(budget);
              if (selected &&
                  guest.guestChoiceSaved &&
                  DateTime.now().isBefore(deadline)) {
                _mark('lexicon-guest-starter-candidate'.toJS);
              } else if (selected) {
                _guestStatus(
                  guest.guestChoiceSaved
                      ? 'preview-deadline-at-result'
                      : 'guest-cancelled-after-preview',
                );
              }
            } on TimeoutException {
              _guestStatus('preview-timeout');
            } catch (_) {
              _guestStatus('preview-exception');
            }
          } else {
            _guestStatus('guest-unconfirmed-at-open');
          }
          return _connect();
        },
      );
      unawaited(_checkDatabase(handle.database));
      return handle;
    }
  }

  final db = AppDatabase(DatabaseConnection.delayed(_connect()));
  unawaited(_checkDatabase(db));
  return PlatformDatabaseHandle(database: db);
}

Future<SessionConfig?> _prefetchFirstStage() async {
  _guestStatus('campaign-start');
  try {
    final stages = await CurriculumLocalDataSourceImpl().loadStages();
    final config = SessionConfig.fromStage(stages.first);
    _guestStatus('campaign-ready');
    return config;
  } catch (_) {
    _guestStatus('campaign-unavailable');
    return null;
  }
}

// The actual launch and priority IDs depend on curriculum queries. Preview
// only the campaign candidate, never consume consent or initialize a starter.
Future<bool> _previewFirstStage(
  GuestFirstPlay guest,
  Future<SessionConfig?> campaign,
  DateTime deadline,
) async {
  final config = await campaign;
  if (config == null) return false;
  _guestStatus('campaign-available-at-preview');
  if (!GuestFirstPlay.matchesStarterStage(config)) {
    _guestStatus('stage-mismatch');
    return false;
  }
  final prefs = await SharedPreferences.getInstance();
  _guestStatus('preferences-ready');
  final profile = prefs.getString(AppConstants.kPlayerProfileKey);
  if (!guest.guestChoiceSaved) {
    _guestStatus('guest-cancelled-before-preview');
    return false;
  }
  if (profile == null) {
    _guestStatus('profile-missing-in-preferences');
    return false;
  }
  _guestStatus('preview-hook-called');
  final stage = {
    'level': config.cefrLevels.single,
    'stageId': config.stageId,
    'isReview': config.isSrsReview,
  };
  return (await _previewGuest(
    profile.toJS,
    stage.jsify(),
    deadline.millisecondsSinceEpoch.toJS,
  ).toDart).toDart;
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
