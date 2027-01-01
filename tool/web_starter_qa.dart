// Alternate loopback test target only. No route from lib/main.dart.
import 'dart:async';
import 'dart:js_interop';

import 'package:drift/wasm.dart';
import 'package:flutter/material.dart';
import 'package:lexicon_realms/app/di/platform_database_web.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/curriculum/data/datasources/curriculum_local_data_source.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/web_starter_promotion.dart';
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';

@JS('probeStarterQA')
external JSPromise<JSBoolean> _probeFreshOrigin();

@JS('openStarterQA')
external JSPromise<JSBoolean> _open(JSAny? context, JSFunction initialize);

@JS('lexiconStartup.url')
external JSString _url(JSString name);

@JS('performance.mark')
external void _mark(JSString name);

void _check(bool ok, String message) {
  if (!ok) throw StateError(message);
}

Future<AppDatabase> _install(SessionConfig config) async {
  late AppDatabase db;
  Uri asset(String name) => Uri.base.resolve(_url(name.toJS).toDart);

  Future<JSBoolean> initialize(JSUint8Array bytes, JSString hash) async {
    // All transport checks precede Drift's initializer. It must never
    // receive null on download failure, even in the disposable QA store.
    final seed = bytes.toDart;
    var initialized = false;
    final result = await WasmDatabase.open(
      databaseName: 'lexicon_realms_starter_qa',
      sqlite3Uri: asset('sqlite3.wasm'),
      driftWorkerUri: asset('drift_worker.js'),
      initializeDatabase: () async {
        initialized = true;
        return seed;
      },
    );
    db = AppDatabase(result.resolvedExecutor);
    const supported = {
      WasmStorageImplementation.opfsShared,
      WasmStorageImplementation.opfsLocks,
      WasmStorageImplementation.sharedIndexedDb,
    };
    if (!supported.contains(result.chosenImplementation)) {
      await db.close();
      return false.toJS;
    }
    await db.customStatement('PRAGMA foreign_keys = ON');
    final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
    final valid = initialized &&
        fk.data.values.single == 1 &&
        await db.isWebStarterFor(hash.toDart);
    if (!valid) await db.close();
    return valid.toJS;
  }

  final guest = {
    'newGuest': true,
    'hasProfile': false,
    'hasDatabase': false,
    'isReview': config.isSrsReview,
    'level': config.cefrLevels.single,
    'stageId': config.stageId,
  };
  JSPromise<JSBoolean> install(JSUint8Array bytes, JSString hash) =>
      initialize(bytes, hash).toJS;

  final opened = await _open(guest.jsify(), install.toJS).toDart;
  _check(opened.toDart, 'QA requires an empty, supported loopback origin');
  return db;
}

Future<String> _ask(Challenge question) {
  final answer = Completer<String>();
  runApp(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(question.prompt),
              for (final option in question.options)
                TextButton(
                  onPressed: () {
                    if (!answer.isCompleted) answer.complete(option);
                  },
                  child: Text(option),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  return answer.future;
}

Future<void> main() async {
  if (!const bool.fromEnvironment('LEXICON_STARTER_QA') ||
      Uri.base.host != '127.0.0.1') {
    throw StateError('Disabled outside the explicit QA runner');
  }
  final binding = WidgetsFlutterBinding.ensureInitialized();
  final stages = await CurriculumLocalDataSourceImpl().loadStages();
  final config = SessionConfig.fromStage(stages.first).withSeed(1);
  _check(
    config.mode == GameMode.orchardRush &&
        config.categories.single == 'Animals' &&
        config.cefrLevels.single == 'A1' &&
        config.stageId == 'wildpaw_isle_1' &&
        !config.isSrsReview,
    'Unexpected first stage',
  );

  // The real onboarding boundary must refuse even this empty, supported
  // origin without guest consent. The synthetic fixture below is separate.
  final pending = await GuestFirstPlay.begin(
    devOptIn: const bool.fromEnvironment('LEXICON_STARTER_QA'),
    probeFreshOrigin: () async => (await _probeFreshOrigin().toDart).toDart,
  );
  _check(
    pending != null &&
        !pending.takeFor(
          config,
          priorityWordIds: const [],
          guestStillVerified: true,
          databaseUnopened: true,
          starterSupported: true,
        ),
    'Empty storage alone must never authorize first play',
  );
  final db = await _install(config);
  await initServiceLocator(databaseOverride: db);
  final bloc = sl<GameSessionBloc>(param1: config, param2: 1);
  bloc.add(const SessionStarted());
  final start = await bloc.stream.first;
  _check(start.phase == SessionPhase.countdown, 'Curriculum failed');
  bloc.add(const CountdownCompleted());
  final playing = await bloc.stream.first;
  final question = playing.currentChallenge!;
  _check(
    playing.phase == SessionPhase.playing &&
        question.wordId != null &&
        playing.challenges.length <= 16 &&
        question.options.contains(question.correctAnswer),
    'No starter vocabulary challenge',
  );

  final semantics = binding.ensureSemantics();
  final answer = _ask(question);
  await binding.endOfFrame;
  final promotion = resumeWebStarter(db);
  final selected = await answer;
  final correct = selected == question.correctAnswer;
  bloc.add(AnswerSubmitted(isCorrect: correct, userAnswer: selected));
  _check((await bloc.stream.first).phase == SessionPhase.feedback, 'No feedback');

  // The BLoC deliberately records answers asynchronously. Observe the actual
  // transaction before the browser runner releases the paused seed part.
  final history = db.select(db.answerHistory);
  for (var i = 0; i < 200 && await history.getSingleOrNull() == null; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
  final row = await history.getSingle();
  final progress = await db.select(db.learningProgress).getSingle();
  final session = await db.select(db.gameSessions).getSingle();
  _check(
    row.sessionId == session.id &&
        session.stageId == config.stageId &&
        row.wordId == question.wordId &&
        row.isCorrect == correct &&
        progress.wordId == question.wordId &&
        progress.attempts == 1 &&
        await db.readDatasetMeta('web_seed_state') == 'incomplete',
    'Answer missing before promotion',
  );
  _mark('qa-answer-saved'.toJS);
  _check(await promotion == WebSeedResume.promoted, 'Promotion failed');
  final local = sl<LocalVocabularyDataSource>()..invalidateGameWordCache();
  _check(
    await history.getSingle() == row &&
        await db.select(db.learningProgress).getSingle() == progress &&
        await db.select(db.gameSessions).getSingle() == session &&
        await db.readDatasetMeta('web_seed_state') == null &&
        (await local.getGameWordItems()).length > 16 &&
        identical(playing.challenges, bloc.state.challenges) &&
        await resumeWebStarter(db) == WebSeedResume.unchanged,
    'Promotion changed existing play or left an incomplete dictionary',
  );
  semantics.dispose();
  await bloc.close();
  await db.close();
  _mark('qa-promoted'.toJS);
}
