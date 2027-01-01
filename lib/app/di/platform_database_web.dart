import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/wasm.dart';
import 'package:lexicon_realms/app/di/guest_starter.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/features/curriculum/data/datasources/curriculum_local_data_source.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/progression/data/models/player_profile_model.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/dataset_meta_keys.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/web_starter_promotion.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/wasm.dart' as sqlite;

const _devBuild = bool.fromEnvironment('LEXICON_DEV_GUEST_STARTER');
const _rollbackBuild = bool.fromEnvironment('LEXICON_DEV_GUEST_ROLLBACK');
const _qaBuild = bool.fromEnvironment('LEXICON_DEFER_GUEST_QA');

bool get _devOrigin =>
    Uri.base.scheme == 'https' &&
    Uri.base.origin == 'https://dev.lexiconrealms.ir';
bool get _loopback => Uri.base.scheme == 'http' && Uri.base.host == '127.0.0.1';
bool get _qa => _qaBuild && _loopback;

// A loopback test may replace both its bootstrap and compiled entry while
// progress is pending. Ordinary loopback builds retain non-blocking startup.
bool get _guarded => _devOrigin || _qa || (_loopback && !_maySeed().toDart);

@JS('lexiconStartup.guest.probe')
external JSPromise<JSBoolean> _probeFreshOrigin();

@JS('lexiconStartup.guest.preview')
external JSPromise<JSBoolean> _previewGuest(
  JSString profileHash,
  JSAny? stage,
  JSNumber deadline,
);

@JS('lexiconStartup.guest.play')
external JSBoolean? get _playRequested;

@JS('lexiconStartup.guest.install')
external JSPromise<JSBoolean> _installGuest(JSFunction initialize);

@JS('lexiconStartup.openFull')
external JSPromise<JSString> _openFullGuest(JSFunction open);

@JS('lexiconStartup.maySeed')
external JSBoolean _maySeed();

@JS('lexiconStartup.fullReady')
external void _fullReady();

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
  if (!_qa) return;
  try {
    _mark('lexicon-guest-status-$code'.toJS);
  } catch (_) {
    // Diagnostics must never interfere with the full database fallback.
  }
}

Uri get _sqliteUri => Uri.base.resolve(_assetUrl('sqlite3.wasm'.toJS).toDart);

enum WebSeedResume { unavailable, busy, unchanged, promoted }

/// Explicit resume for a previously installed starter. On failure, keep
/// the current database and retry this operation after recovery.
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
  // The release verifier checks the compiled entry independently of the
  // bootstrap and its manifest. QA entry points cannot qualify for release.
  const build = _qaBuild
      ? 'lexicon-build-qa'
      : _devBuild
      ? 'lexicon-build-dev-guest-trial'
      : _rollbackBuild
      ? 'lexicon-build-dev-guest-rollback'
      : 'lexicon-build-release';
  try {
    _mark(build.toJS);
  } catch (_) {
    // Performance marks are optional on older browsers.
  }

  // New installations need BOTH the compile-time flag and the staged
  // bootstrap policy. Recovery is mandatory on Dev even with both off.
  if ((_devBuild && _devOrigin) || _qa) {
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
      final starter = GuestStarter();
      late final PlatformDatabaseHandle handle;
      handle = PlatformDatabaseHandle.deferredGuest(
        guest: guest,
        starter: starter,
        connectFull: () async {
          SessionConfig? candidate;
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
              if (selected != null &&
                  guest.guestChoiceSaved &&
                  DateTime.now().isBefore(deadline)) {
                if (_qa) _mark('lexicon-guest-starter-candidate'.toJS);
                if (_playRequested?.toDart == true) candidate = selected;
              } else if (selected != null) {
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
          final connection = Completer<DatabaseConnection>();
          unawaited(
            _openGuest(handle.database, connection, guest, starter, candidate),
          );
          return connection.future;
        },
      );
      return handle;
    }
  }

  if (_guarded) {
    // This also covers an unflagged Dev rollback, a non-root URL and a
    // missing installer. No services see partial data during recovery.
    final connection = Completer<DatabaseConnection>();
    final existing = AppDatabase(DatabaseConnection.delayed(connection.future));
    await _openFullUnderLock(existing, connection);
    await _requireFull(existing);
    if (_qa) {
      await _observeReopenedProgress(existing);
    }
    unawaited(_checkDatabase(existing));
    return PlatformDatabaseHandle(database: existing);
  }

  final db = AppDatabase(DatabaseConnection.delayed(_connect()));
  unawaited(_checkDatabase(db));
  return PlatformDatabaseHandle(database: db);
}

Future<CurriculumLocalDataSource?> _prefetchFirstStage() async {
  _guestStatus('campaign-start');
  try {
    final campaign = CurriculumLocalDataSourceImpl();
    await campaign.loadStages();
    await campaign.loadMaps();
    _guestStatus('campaign-ready');
    return campaign;
  } catch (_) {
    _guestStatus('campaign-unavailable');
    return null;
  }
}

// Use the same campaign and saved profile as Continue Adventure. A preview
// cannot reserve the writer or consume the choice on behalf of the player.
Future<SessionConfig?> _previewFirstStage(
  GuestFirstPlay guest,
  Future<CurriculumLocalDataSource?> campaign,
  DateTime deadline,
) async {
  final source = await campaign;
  if (source == null) return null;
  _guestStatus('campaign-available-at-preview');
  final prefs = await SharedPreferences.getInstance();
  _guestStatus('preferences-ready');
  final profile = prefs.getString(AppConstants.kPlayerProfileKey);
  if (profile == null) {
    _guestStatus('profile-missing-in-preferences');
    return null;
  }
  final recommended = const StageUnlockPolicy().recommendedNextStage(
    await source.loadMaps(),
    await source.loadStages(),
    PlayerProfileModel.fromJson(jsonDecode(profile) as Map<String, dynamic>),
  );
  if (recommended == null) return null;
  final config = SessionConfig.fromStage(recommended);
  if (!GuestFirstPlay.matchesStarterStage(config)) {
    _guestStatus('stage-mismatch');
    return null;
  }
  if (!guest.guestChoiceSaved) {
    _guestStatus('guest-cancelled-before-preview');
    return null;
  }
  _guestStatus('preview-hook-called');
  final stage = {
    'level': config.cefrLevels.single,
    'stageId': config.stageId,
    'isReview': config.isSrsReview,
  };
  final accepted = await _previewGuest(
    sha256.convert(utf8.encode(profile)).toString().toJS,
    stage.jsify(),
    deadline.millisecondsSinceEpoch.toJS,
  ).toDart;
  return accepted.toDart ? config : null;
}

Future<void> _openFullUnderLock(
  AppDatabase db,
  Completer<DatabaseConnection> connection,
) async {
  Future<JSBoolean> open() async {
    if (connection.isCompleted) return false.toJS;
    connection.complete(_connect());
    await db.customSelect('SELECT 1 FROM words LIMIT 1').getSingle();
    return true.toJS;
  }

  JSPromise<JSBoolean> initialize() => open().toJS;
  while (!connection.isCompleted) {
    try {
      final result = (await _openFullGuest(initialize.toJS).toDart).toDart;
      if (result == 'busy') _guestStatus('writer-busy');
    } catch (_) {
      _guestStatus('full-lock-unavailable');
    }
    // A busy writer or an inaccessible pending store cannot authorize an
    // unlocked second open. After handoff all retries use this connection.
    if (!connection.isCompleted) await _retry('opening'.toJS).toDart;
  }
}

// There is exactly one delayed executor. Once handed to Drift, even a lost
// JS response or an unsupported storage selection must use that executor.
Future<void> _openGuest(
  AppDatabase db,
  Completer<DatabaseConnection> connection,
  GuestFirstPlay guest,
  GuestStarter starter,
  SessionConfig? candidate,
) async {
  var playable = false;
  try {
    if (candidate != null && guest.guestChoiceSaved) {
      final eligible = await starter.requestPlay(candidate);
      if (eligible != null && eligible() && guest.guestChoiceSaved) {
        playable = await _installFirstGame(
          db,
          connection,
          guest,
          candidate,
          eligible,
        );
      }
    }
  } catch (_) {
    _guestStatus('install-refused');
  } finally {
    if (!connection.isCompleted) await _openFullUnderLock(db, connection);
  }

  if (playable) {
    _guestStatus('starter-open');
    if (_qa) {
      starter.observe = (bloc) {
        starter.observe = null;
        unawaited(_observeFirstGame(db, starter, bloc));
      };
      starter.onCurriculumReady = (count) {
        if (count > 16) _guestStatus('full-curriculum');
      };
    }
    starter.allowGame();
  }
  await _requireFull(db);
  starter.releaseHome();
  await _checkDatabase(db);
}

Future<bool> _installFirstGame(
  AppDatabase db,
  Completer<DatabaseConnection> connection,
  GuestFirstPlay guest,
  SessionConfig config,
  bool Function() eligible,
) async {
  Future<JSBoolean> initialize(
    JSUint8Array bytes,
    JSString id,
    JSFunction current,
    JSFunction reserve,
  ) async {
    if (connection.isCompleted || !guest.guestChoiceSaved || !eligible()) {
      return false.toJS;
    }
    final seed = bytes.toDart;
    var installed = false;
    var supported = false;
    bool currentOffer() => (current.callAsFunction() as JSBoolean).toDart;
    connection.complete(
      _connect(
        initialize: () async {
          // Only Drift's new-file callback can consume the choice. Never
          // throw into the worker: its error path can persist an empty DB.
          try {
            final accepted = guest.takeFor(
              config,
              priorityWordIds: const [],
              guestStillVerified: eligible(),
              databaseUnopened: true,
              starterSupported: currentOffer(),
            );
            if (accepted && (reserve.callAsFunction() as JSBoolean).toDart) {
              installed = true;
              return seed;
            }
          } catch (_) {
            _guestStatus('initializer-refused');
          }
          return _loadSeedDatabaseBytes();
        },
        storage: (value) {
          supported = const {
            WasmStorageImplementation.opfsShared,
            WasmStorageImplementation.opfsLocks,
            WasmStorageImplementation.sharedIndexedDb,
          }.contains(value);
        },
      ),
    );
    // Keep the JS writer lock until SQLite has actually opened the file.
    await _enableForeignKeys(db);
    final valid = installed &&
        supported &&
        await db.isWebStarterFor(id.toDart) &&
        eligible() &&
        currentOffer();
    return valid.toJS;
  }

  JSPromise<JSBoolean> open(
    JSUint8Array bytes,
    JSString id,
    JSFunction check,
    JSFunction reserve,
  ) => initialize(bytes, id, check, reserve).toJS;
  return (await _installGuest(open.toJS).toDart).toDart;
}

Future<void> _observeReopenedProgress(AppDatabase db) async {
  try {
    final answer = await db.select(db.answerHistory).getSingle();
    final session = await db.select(db.gameSessions).getSingle();
    final mastery = await db.select(db.learningProgress).getSingle();
    final more = await db
        .customSelect('SELECT 1 FROM words LIMIT 1 OFFSET 16')
        .getSingleOrNull();
    if (answer.sessionId == session.id &&
        answer.wordId != null &&
        mastery.wordId == answer.wordId &&
        mastery.attempts == 1 &&
        more != null) {
      _guestStatus('reopened-progress');
    }
  } catch (_) {
    // This observation is meaningful only for the one-answer QA scenario.
  }
}

// QA evidence only. Observe the application's own BLoC and committed rows.
// The browser sends a normal keyboard answer and holds the first seed part.
Future<void> _observeFirstGame(
  AppDatabase db,
  GuestStarter starter,
  GameSessionBloc bloc,
) async {
  try {
    final playing = await bloc.stream.firstWhere(
      (state) => state.phase == SessionPhase.playing,
    );
    final question = playing.currentChallenge;
    if (question == null ||
        question.wordId == null ||
        !GuestFirstPlay.matchesStarterStage(playing.config) ||
        playing.challenges.length > 16) {
      return;
    }
    _guestStatus('game-playing');
    final feedback = await bloc.stream.firstWhere(
      (state) => state.phase == SessionPhase.feedback,
    );
    // recordAnswer is deliberately asynchronous and writes via custom SQL.
    final history = db.select(db.answerHistory);
    for (var i = 0; i < 200 && await history.getSingleOrNull() == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    final answer = await history.getSingle();
    final session = await db.select(db.gameSessions).getSingle();
    final mastery = await db.select(db.learningProgress).getSingle();
    if (session.stageId != playing.config.stageId ||
        answer.sessionId != session.id ||
        answer.isCorrect != feedback.feedbackIsCorrect ||
        answer.wordId != question.wordId ||
        mastery.wordId != answer.wordId ||
        mastery.attempts != 1 ||
        !await _incomplete(db)) {
      return;
    }
    _guestStatus('answer-saved');
    await starter.full;
    if (!bloc.isClosed &&
        identical(playing.challenges, bloc.state.challenges) &&
        await history.getSingle() == answer &&
        await db.select(db.gameSessions).getSingle() == session &&
        await db.select(db.learningProgress).getSingle() == mastery) {
      _guestStatus('game-preserved');
    }
  } catch (_) {
    _guestStatus('game-observation-ended');
  }
}

Future<void> _enableForeignKeys(AppDatabase db) async {
  await db.customStatement('PRAGMA foreign_keys = ON');
  final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
  if (fk.data.values.single != 1) throw StateError('Foreign keys unavailable');
}

Future<bool> _incomplete(AppDatabase db) async {
  final meta = await db.readAllDatasetMeta();
  final version = await db.readAppMeta(DatasetMetaKeys.localVersion);
  if (meta.containsKey('web_seed_state') ||
      (version?.startsWith('starter:') ?? false) ||
      (meta['dataset_version']?.startsWith('starter:') ?? false)) {
    return true;
  }
  if (!_maySeed().toDart) {
    // A crash after commit can leave the browser fence behind. Missing
    // SQLite markers alone are insufficient evidence of a complete copy.
    final expected = int.tryParse(meta['word_count'] ?? '') ?? 0;
    final count = await db
        .customSelect('SELECT COUNT(*) AS n FROM words')
        .getSingle();
    if (version == null ||
        version.isEmpty ||
        version != meta['dataset_version'] ||
        expected <= 16 ||
        count.read<int>('n') != expected) {
      throw StateError('Unverified guest dictionary');
    }
  }
  return false;
}

// Never return a partial database to home, review or cloud after a restart.
// Offline, stale, busy and failed transactions all retain the same file.
Future<void> _requireFull(AppDatabase db) async {
  while (true) {
    try {
      var pending = await _incomplete(db);
      if (pending) {
        await _enableForeignKeys(db);
        _guestStatus('resuming');
        final result = await resumeWebStarter(db);
        pending = await _incomplete(db);
        if (!pending && result == WebSeedResume.promoted) {
          _guestStatus('promoted');
        }
      }
      if (!pending) {
        _fullReady();
        return;
      }
    } catch (_) {
      _guestStatus('resume-failed');
    }
    _guestStatus('waiting-for-retry');
    await _retry('seed'.toJS).toDart;
  }
}

Future<DatabaseConnection> _connect({
  Future<Uint8List> Function()? initialize,
  void Function(WasmStorageImplementation)? storage,
}) async {
  while (true) {
    _databaseState('opening'.toJS);
    try {
      final result = await WasmDatabase.open(
        databaseName: 'lexicon_realms',
        sqlite3Uri: _sqliteUri,
        driftWorkerUri: Uri.base.resolve(
          _assetUrl('drift_worker.js'.toJS).toDart,
        ),
        initializeDatabase: initialize ?? _loadSeedDatabaseBytes,
      );
      storage?.call(result.chosenImplementation);
      return result.resolvedExecutor;
    } catch (_) {
      // A retry must inspect any persisted file and cannot reuse consent.
      initialize = null;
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
      // Drift may choose a different backend if browser permissions change.
      // Never initialize a second file while the original is outstanding.
      if ((_devOrigin || _loopback) && !_maySeed().toDart) {
        _databaseState('failed'.toJS);
        // The recovery button reloads and probes storage again. Do not
        // throw or resolve to null, which could persist an empty file.
        return await Completer<Uint8List>().future;
      }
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
