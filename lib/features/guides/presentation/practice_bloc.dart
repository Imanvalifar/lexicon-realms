import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';

/// The boards submit the same AnswerSubmitted events as in play. This
/// implementation has no session source, clock, ledger or result route.
class PracticeBloc extends Bloc<GameSessionEvent, GameSessionState>
    implements GameSessionBloc {
  PracticeBloc(GameMode mode) : super(_initial(mode)) {
    on<GameSessionEvent>((event, emit) {
      if (event is AnswerSubmitted &&
          state.phase == SessionPhase.playing &&
          (event.challengeIndex == null || event.challengeIndex == 0)) {
        emit(
          state.copyWith(
            phase: SessionPhase.feedback,
            feedbackIsCorrect: event.isCorrect,
          ),
        );
      } else if (event is PauseRequested &&
          state.phase == SessionPhase.playing) {
        emit(state.copyWith(phase: SessionPhase.paused));
      } else if (event is ResumeRequested &&
          state.phase == SessionPhase.paused) {
        emit(state.copyWith(phase: SessionPhase.playing));
      }
    });
  }
  @override
  bool get isPractice => true;

  static GameSessionState _initial(GameMode mode) {
    final (kind, options, answer) = switch (mode) {
      GameMode.spellForge => (
        ChallengeKind.spelling,
        const ['t', 'c', 'a'],
        'cat',
      ),
      GameMode.runeBridge => (
        ChallengeKind.sentenceOrder,
        const ['cats', 'I', 'like'],
        'I like cats',
      ),
      GameMode.bossBattle => (
        ChallengeKind.cloze,
        const ['is', 'am', 'are', 'be'],
        'am',
      ),
      GameMode.orchardRush => (
        ChallengeKind.meaningToWord,
        const ['moon', 'apple', 'milk'],
        'apple',
      ),
      GameMode.prismPutt => (
        ChallengeKind.meaningToWord,
        const ['red', 'blue', 'green'],
        'blue',
      ),
      GameMode.treasureQuest => (
        ChallengeKind.antonymMatch,
        const ['big', 'fast', 'cold'],
        'cold',
      ),
    };
    final config = SessionConfig(
      mode: mode,
      title: '',
      goalCount: 1,
      maxHearts: 0,
      cefrLevels: const ['A1'],
      categories: const [],
      rewardCoins: 0,
      rewardXp: 0,
      seed: 7,
    );
    return GameSessionState.initial(config).copyWith(
      phase: SessionPhase.playing,
      challenges: [
        Challenge(
          id: 'practice.${mode.dbValue}',
          kind: kind,
          prompt: '',
          options: options,
          correctAnswer: answer,
          spokenText: '',
        ),
      ],
    );
  }
}
