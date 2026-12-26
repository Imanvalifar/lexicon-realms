import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/games/boss_battle/game/boss_battle_game.dart';
import 'package:lexicon_realms/features/games/rune_bridge/game/rune_bridge_game.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:lexicon_realms/features/games/spell_forge/game/spell_forge_game.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/challenge_factory.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';

void main() {
  late final bundle = loadBundleFromDisk();

  GameSessionBloc makeBloc(GameMode mode) {
    return GameSessionBloc(
      config: SessionConfig(
        title: 'Flame Smoke ${mode.name}',
        mode: mode,
        goalCount: 3,
        maxHearts: 4,
        cefrLevels: const ['A1', 'A2'],
        categories: const [],
        rewardXp: 100,
        rewardCoins: 50,
        bossName: mode == GameMode.bossBattle ? 'Test Boss' : null,
        seed: 99,
      ),
      challengeFactory: ChallengeFactory(),
      loadCurriculum: LoadCurriculumUseCase(FakeCurriculumRepository(bundle)),
      difficultyStrategy: const FlowDifficultyStrategy(),
      feedbackCorrectDuration: const Duration(milliseconds: 60),
      feedbackWrongDuration: const Duration(milliseconds: 60),
    );
  }

  Future<void> mountAndStart(
    WidgetTester tester,
    GameSessionBloc bloc,
    FlameGame game,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    bloc.add(const SessionStarted());
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 1280,
            height: 720,
            child: GameWidget<FlameGame>(game: game),
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(bloc.state.phase, SessionPhase.countdown);
    expect(game.isLoaded, true);

    bloc.add(const CountdownCompleted());
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(bloc.state.phase, SessionPhase.playing);
  }

  Future<void> tearDownGame(WidgetTester tester, GameSessionBloc bloc) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.runAsync(() async {
      await bloc.close().timeout(const Duration(milliseconds: 200), onTimeout: () {});
    });
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('SpellForgeGame mounts, spells word, clears wrong letters and renders',
      (tester) async {
    final bloc = makeBloc(GameMode.spellForge);
    final game = SpellForgeGame(
      sessionBloc: bloc,
      audioService: FakeAudioService(),
      speechService: FakeSpeechService(),
    );
    await mountAndStart(tester, bloc, game);

    final answer = bloc.state.currentChallenge!.correctAnswer;
    expect(game.slotCenters.length, answer.length);

    for (final ch in answer.split('')) {
      game.typeLetterFromKeyboard(ch);
      await tester.pump(const Duration(milliseconds: 30));
    }
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(bloc.state.correctCount, 1);

    game.typeLetterFromKeyboard('z');
    game.backspace();
    game.useHint();
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.takeException(), isNull);

    await tearDownGame(tester, bloc);
  });

  testWidgets('RuneBridgeGame mounts, places runes via hints, crosses bridge and renders',
      (tester) async {
    final bloc = makeBloc(GameMode.runeBridge);
    final game = RuneBridgeGame(
      sessionBloc: bloc,
      audioService: FakeAudioService(),
      speechService: FakeSpeechService(),
    );
    await mountAndStart(tester, bloc, game);

    expect(game.challengeWordCount, greaterThan(1));
    for (var i = 0; i < game.challengeWordCount; i++) {
      game.useHint();
      await tester.pump(const Duration(milliseconds: 40));
    }
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(bloc.state.correctCount, greaterThanOrEqualTo(1));
    expect(tester.takeException(), isNull);

    await tearDownGame(tester, bloc);
  });

  testWidgets('Rebuilding with portrait camera keeps a partial word and its bonus',
      (tester) async {
    final bloc = makeBloc(GameMode.spellForge);
    final first = SpellForgeGame(
      sessionBloc: bloc, audioService: FakeAudioService(), speechService: FakeSpeechService(),
    );
    await mountAndStart(tester, bloc, first);
    final answer = bloc.state.currentChallenge!.correctAnswer;
    first.typeLetterFromKeyboard(answer[0]);
    expect(first.currentLetters, [answer[0]]);
    tester.view.physicalSize = const Size(390, 844);
    final second = SpellForgeGame(
      sessionBloc: bloc, audioService: FakeAudioService(), speechService: FakeSpeechService(),
      layout: GameLayout.fromViewport(const Size(390, 844), hudTopDp: 260),
      memory: first.memory,
    );
    await tester.pumpWidget(MaterialApp(home: GameWidget<FlameGame>(game: second)));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
    expect(second.currentLetters, first.currentLetters);
    for (final letter in answer.substring(1).split('')) {
      second.typeLetterFromKeyboard(letter);
    }
    await tester.pump();
    expect(bloc.state.score, 135);
    await tearDownGame(tester, bloc);
  });

  testWidgets('Children get help on timeout, and a hint never eliminates the answer',
      (tester) async {
    final bloc = makeBloc(GameMode.bossBattle);
    final game = BossBattleGame(
      sessionBloc: bloc, audioService: FakeAudioService(), speechService: FakeSpeechService(),
      worldMode: WorldMode.children,
    );
    await mountAndStart(tester, bloc, game);
    for (var i = 0; i < 330; i++) {
      game.update(0.1);
    }
    await tester.pump();
    expect(bloc.state.hearts, 4);
    expect(bloc.state.hintsUsed, 1);
    expect(game.memory.hidden, isNotEmpty);
    final q = bloc.state.currentChallenge!;
    game.onOptionPressed(q.options.indexOf(q.correctAnswer));
    await tester.pump();
    expect(bloc.state.correctCount, 1);
    await tearDownGame(tester, bloc);
  });

  testWidgets('BossBattleGame mounts, resolves spell options and timer, renders cleanly',
      (tester) async {
    final bloc = makeBloc(GameMode.bossBattle);
    final game = BossBattleGame(
      sessionBloc: bloc,
      audioService: FakeAudioService(),
      speechService: FakeSpeechService(),
    );
    await mountAndStart(tester, bloc, game);

    final time = game.turnSecondsLeft;
    bloc.add(const PauseRequested());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(game.turnSecondsLeft, time);
    bloc.add(const ResumeRequested());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    // The star starts gold and can be banked once, even after a pause.
    game.memory.rhythm = 0;
    game.focusStar();
    expect(game.focusBonus, 50);
    final first = bloc.state.currentChallenge!;
    game.onOptionPressed(first.options.indexOf(first.correctAnswer));
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(bloc.state.correctCount, 1);
    expect(bloc.state.score, 150);

    game.useHint();
    game.memory.rhythm = 0;
    game.focusStar();
    expect(game.focusBonus, 0);
    for (var idx = 0; idx < 4; idx++) {
      game.onOptionPressed(idx);
    }
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(tester.takeException(), isNull);

    await tearDownGame(tester, bloc);
  });
}
