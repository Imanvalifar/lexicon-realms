import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/challenge_factory.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';

import '../helpers/test_fixtures.dart';

void main() {
  late final bundle = loadBundleFromDisk();

  GameSessionBloc buildBloc({int goal = 2, int hearts = 2}) {
    final config = SessionConfig(
      title: 'Test Stage',
      mode: GameMode.orchardRush,
      goalCount: goal,
      maxHearts: hearts,
      cefrLevels: const ['A1', 'A2', 'B1', 'B2'],
      categories: const [],
      rewardXp: 100,
      rewardCoins: 50,
      seed: 7,
    );
    return GameSessionBloc(
      config: config,
      challengeFactory: ChallengeFactory(),
      loadCurriculum: LoadCurriculumUseCase(FakeCurriculumRepository(bundle)),
      difficultyStrategy: const FlowDifficultyStrategy(),
      feedbackCorrectDuration: const Duration(milliseconds: 60),
      feedbackWrongDuration: const Duration(milliseconds: 60),
    );
  }

  group('GameSessionBloc', () {
    blocTest<GameSessionBloc, GameSessionState>(
      'ignores stale input and caps optional skill rewards',
      build: () => buildBloc(goal: 5),
      act: (bloc) async {
        bloc.add(const SessionStarted());
        await bloc.stream.firstWhere((s) => s.phase == SessionPhase.countdown);
        bloc.add(const CountdownCompleted());
        await bloc.stream.firstWhere((s) => s.phase == SessionPhase.playing);
        bloc.add(const AnswerSubmitted(isCorrect: false, challengeIndex: 3));
        bloc.add(const AnswerSubmitted(
          isCorrect: true, challengeIndex: 0, bonusPoints: 999,
        ));
        await bloc.stream.firstWhere((s) => s.currentIndex == 1);
      },
      verify: (bloc) {
        expect(bloc.state.score, 150);
        expect(bloc.state.correctCount, 1);
        expect(bloc.state.hearts, 2);
        expect(bloc.state.reviewedWordQualities.values, contains(4));
      },
    );

    blocTest<GameSessionBloc, GameSessionState>(
      'SessionStarted loads curriculum and enters countdown, CountdownCompleted starts playing',
      build: () => buildBloc(),
      act: (bloc) async {
        bloc.add(const SessionStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const CountdownCompleted());
      },
      verify: (bloc) {
        expect(bloc.state.phase, SessionPhase.playing);
        expect(bloc.state.challenges.length, greaterThanOrEqualTo(2));
      },
    );

    blocTest<GameSessionBloc, GameSessionState>(
      'ignores answers outside playing phase',
      build: () => buildBloc(),
      act: (bloc) => bloc.add(const AnswerSubmitted(isCorrect: true)),
      expect: () => const <GameSessionState>[],
      verify: (bloc) => expect(bloc.state.phase, SessionPhase.loading),
    );

    blocTest<GameSessionBloc, GameSessionState>(
      'correct answer scores points, advances wave after feedback and tracks SRS quality',
      build: () => buildBloc(goal: 5),
      act: (bloc) async {
        bloc.add(const SessionStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const CountdownCompleted());
        bloc.add(const AnswerSubmitted(isCorrect: true));
        await Future<void>.delayed(const Duration(milliseconds: 120));
      },
      verify: (bloc) {
        final s = bloc.state;
        expect(s.phase, SessionPhase.playing);
        expect(s.correctCount, 1);
        expect(s.score, 100);
        expect(s.currentIndex, 1);
        expect(s.reviewedWordQualities.values, contains(4));
      },
    );

    blocTest<GameSessionBloc, GameSessionState>(
      'reaching goal count emits won with 3 stars on flawless run',
      build: () => buildBloc(goal: 2, hearts: 3),
      act: (bloc) async {
        bloc.add(const SessionStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const CountdownCompleted());
        for (var i = 0; i < 2; i++) {
          bloc.add(const AnswerSubmitted(isCorrect: true));
          await Future<void>.delayed(const Duration(milliseconds: 5));
          bloc.add(const FeedbackCompleted());
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      },
      verify: (bloc) {
        expect(bloc.state.phase, SessionPhase.won);
        final result = bloc.state.toResult();
        expect(result.isVictory, true);
        expect(result.stars, 3);
        expect(result.reviewedWordQualities.length, greaterThanOrEqualTo(2));
      },
    );

    blocTest<GameSessionBloc, GameSessionState>(
      'losing all hearts emits lost with 0 stars and records mistakes',
      build: () => buildBloc(goal: 10, hearts: 2),
      act: (bloc) async {
        bloc.add(const SessionStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const CountdownCompleted());
        bloc.add(const AnswerSubmitted(isCorrect: false));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        bloc.add(const FeedbackCompleted());
        bloc.add(const AnswerSubmitted(isCorrect: false));
        await Future<void>.delayed(const Duration(milliseconds: 10));
      },
      verify: (bloc) {
        expect(bloc.state.phase, SessionPhase.lost);
        expect(bloc.state.hearts, 0);
        expect(bloc.state.toResult().stars, 0);
        expect(bloc.state.mistakes.length, 2);
        expect(bloc.state.reviewedWordQualities.values.every((q) => q == 1), true);
      },
    );

    blocTest<GameSessionBloc, GameSessionState>(
      'pause and resume preserves playing state and HintUsed increments counter',
      build: () => buildBloc(),
      act: (bloc) async {
        bloc.add(const SessionStarted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const CountdownCompleted());
        bloc.add(const HintUsed());
        bloc.add(const PauseRequested());
        bloc.add(const ResumeRequested());
      },
      expect: () => [
        isA<GameSessionState>().having((s) => s.phase, 'phase', SessionPhase.countdown),
        isA<GameSessionState>().having((s) => s.phase, 'phase', SessionPhase.playing),
        isA<GameSessionState>().having((s) => s.hintsUsed, 'hintsUsed', 1),
        isA<GameSessionState>().having((s) => s.phase, 'phase', SessionPhase.paused),
        isA<GameSessionState>().having((s) => s.phase, 'phase', SessionPhase.playing),
      ],
    );
  });
}

