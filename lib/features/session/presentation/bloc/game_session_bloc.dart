import 'dart:async';
import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/challenge_factory.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';
import 'package:lexicon_realms/features/session/domain/services/session_question_source.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

import 'game_session_event.dart';
import 'game_session_state.dart';

/// Authoritative session state machine.
///
/// Flame worlds render this state and submit answers via events; they never
/// own scoring rules. This single-responsibility boundary keeps game logic
/// unit-testable and synchronized across HUD overlays and the canvas.
class GameSessionBloc extends Bloc<GameSessionEvent, GameSessionState> {
  GameSessionBloc({
    required SessionConfig config,
    required ChallengeFactory challengeFactory,
    required LoadCurriculumUseCase loadCurriculum,
    required DifficultyStrategy difficultyStrategy,
    AppLocalizations? l10n,
    SessionQuestionSource? questionSource,
    PlayerProgressRepository? progressRepository,
    String? sessionId,
    int? playerLevel,
    Duration feedbackCorrectDuration = const Duration(milliseconds: 1200),
    Duration feedbackWrongDuration = const Duration(milliseconds: 1900),
  }) : _playerLevel = playerLevel,
       _challengeFactory = challengeFactory,
       _loadCurriculum = loadCurriculum,
       _difficultyStrategy = difficultyStrategy,
       _questionSource = questionSource,
       _progress = progressRepository,
       _sessionId =
           sessionId ?? 'session_${DateTime.now().microsecondsSinceEpoch}',
       _l10n = l10n ?? lookupAppLocalizations(const Locale('en')),
       _feedbackCorrectDuration = feedbackCorrectDuration,
       _feedbackWrongDuration = feedbackWrongDuration,
       super(
         GameSessionState.initial(
           config,
           initialDifficulty: playerLevel == null
               ? null
               : EnemyScaling.forLevel(playerLevel)
                     .applyToDifficulty(DifficultyProfile.normal()),
         ),
       ) {
    on<SessionStarted>(_onStarted);
    on<CountdownCompleted>(_onCountdownCompleted);
    on<AnswerSubmitted>(_onAnswerSubmitted);
    on<FeedbackCompleted>(_onFeedbackCompleted);
    on<PauseRequested>(_onPauseRequested);
    on<ResumeRequested>(_onResumeRequested);
    on<HintUsed>(_onHintUsed);
  }

  /// Untimed training adapters do not run the scoring/feedback pipeline.
  bool get isPractice => false;

  final ChallengeFactory _challengeFactory;
  final LoadCurriculumUseCase _loadCurriculum;
  final DifficultyStrategy _difficultyStrategy;
  final SessionQuestionSource? _questionSource;
  final PlayerProgressRepository? _progress;
  final int? _playerLevel;
  final String _sessionId;
  final AppLocalizations _l10n;
  final Duration _feedbackCorrectDuration;
  final Duration _feedbackWrongDuration;

  Timer? _feedbackTimer;
  SessionPhase _pausedFrom = SessionPhase.playing;

  Future<void> _onStarted(
    SessionStarted event,
    Emitter<GameSessionState> emit,
  ) async {
    final result = await _loadCurriculum();
    final bundle = result.dataOrNull;
    if (bundle == null) {
      emit(
        state.copyWith(
          phase: SessionPhase.lost,
          feedbackMessage: _l10n.errorFailedCurriculum,
        ),
      );
      return;
    }
    // Prefer the reusable vocabulary question generator when available; fall
    // back to the classic per-mode strategies (grammar modes, or if generation
    // fails for any reason).
    List<Challenge>? generated;
    if (_questionSource != null) {
      try {
        generated = await _questionSource.generate(
          state.config,
          priorityWordIds: event.priorityWordIds,
        );
      } catch (_) {
        generated = null;
      }
    }
    final challenges = (generated != null && generated.isNotEmpty)
        ? generated
        : _challengeFactory.create(
            config: state.config,
            bundle: bundle,
            priorityWordIds: event.priorityWordIds,
          );
    if (challenges.isEmpty) {
      emit(
        state.copyWith(
          phase: SessionPhase.lost,
          feedbackMessage: _l10n.errorNoChallenges,
        ),
      );
      return;
    }
    final startedAt = DateTime.now();
    final progress = _progress;
    if (progress != null) {
      unawaited(
        progress.ensureSession(
          _sessionId,
          gameType: state.config.mode.dbValue,
          stageId: state.config.stageId,
          startedAt: startedAt,
        ),
      );
    }
    emit(
      state.copyWith(
        phase: SessionPhase.countdown,
        challenges: challenges,
        startedAt: startedAt,
      ),
    );
  }

  Future<void> _completeSession(
    int score,
    int correct,
    int wrong, {
    required bool victory,
  }) async {
    final progress = _progress;
    if (progress == null) return;
    await progress.completeSession(
      sessionId: _sessionId,
      score: score,
      questionsAnswered: correct + wrong,
      correctAnswers: correct,
      incorrectAnswers: wrong,
      victory: victory,
      durationMs: DateTime.now().difference(state.startedAt).inMilliseconds,
    );
  }

  void _onCountdownCompleted(
    CountdownCompleted event,
    Emitter<GameSessionState> emit,
  ) {
    if (state.phase != SessionPhase.countdown) return;
    emit(state.copyWith(phase: SessionPhase.playing));
  }

  void _onAnswerSubmitted(
    AnswerSubmitted event,
    Emitter<GameSessionState> emit,
  ) {
    if (state.phase != SessionPhase.playing) return;
    final challenge = state.currentChallenge;
    if (challenge == null) return;

    if (event.challengeIndex != null &&
        event.challengeIndex != state.currentIndex) {
      return;
    }
    final isCorrect = event.isCorrect;
    final newCombo = isCorrect ? state.combo + 1 : 0;
    final newMultiplier = isCorrect
        ? (1 + newCombo ~/ 3).clamp(1, state.difficulty.maxMultiplierCap)
        : 1;
    // Optional dexterity bonuses count toward score only, never mastery.
    final bonus = event.bonusPoints.clamp(0, 50).toInt();
    final points = isCorrect ? 100 * newMultiplier + bonus : 0;
    final newScore = state.score + points;
    final newHearts = isCorrect ? state.hearts : state.hearts - 1;
    final newCorrectCount = state.correctCount + (isCorrect ? 1 : 0);
    final newWrongCount = state.wrongCount + (isCorrect ? 0 : 1);
    final newConsecutiveMisses = isCorrect ? 0 : state.consecutiveMisses + 1;

    final encountered = [...state.encounteredWordIds];
    if (challenge.wordId != null && !encountered.contains(challenge.wordId)) {
      encountered.add(challenge.wordId!);
    }

    final qualities = Map<String, int>.from(state.reviewedWordQualities);
    if (challenge.wordId != null) {
      final q = isCorrect ? (newCombo >= 3 ? 5 : 4) : 1;
      qualities[challenge.wordId!] = q;
    }

    final mistakes = [...state.mistakes];
    if (!isCorrect) {
      mistakes.insert(
        0,
        SessionMistake(
          promptSummary: challenge.kind == ChallengeKind.spelling
              ? challenge.prompt
              : challenge.prompt.length > 60
              ? '${challenge.prompt.substring(0, 60)}…'
              : challenge.prompt,
          correctAnswer: challenge.correctAnswer,
          explanation: challenge.explanationEn,
          emoji: challenge.emoji,
        ),
      );
      if (mistakes.length > 8) mistakes.removeLast();
    }

    var adjusted = _difficultyStrategy.adjust(
      currentStreak: newCombo,
      consecutiveMisses: newConsecutiveMisses,
      accuracySoFar: (newCorrectCount + newWrongCount) == 0
          ? 1
          : newCorrectCount / (newCorrectCount + newWrongCount),
    );
    final level = _playerLevel;
    if (level != null) {
      adjusted = EnemyScaling.forLevel(level).applyToDifficulty(adjusted);
    }

    final won = newCorrectCount >= state.config.goalCount;
    final lost = !won && newHearts <= 0;

    final baseNext = state.copyWith(
      score: newScore,
      combo: newCombo,
      maxCombo: newCombo > state.maxCombo ? newCombo : state.maxCombo,
      multiplier: newMultiplier,
      hearts: newHearts < 0 ? 0 : newHearts,
      correctCount: newCorrectCount,
      wrongCount: newWrongCount,
      consecutiveMisses: newConsecutiveMisses,
      lastPoints: points,
      difficulty: adjusted,
      encounteredWordIds: encountered,
      reviewedWordQualities: qualities,
      mistakes: mistakes,
    );

    final progress = _progress;
    if (progress != null) {
      unawaited(
        progress.recordAnswer(
          sessionId: _sessionId,
          wordId: challenge.wordId,
          correctAnswer: challenge.correctAnswer,
          isCorrect: isCorrect,
        ),
      );
    }

    if (won) {
      unawaited(
        _completeSession(
          newScore,
          newCorrectCount,
          newWrongCount,
          victory: true,
        ),
      );
      emit(baseNext.copyWith(phase: SessionPhase.won, feedbackIsCorrect: true));
      return;
    }
    if (lost) {
      unawaited(
        _completeSession(
          newScore,
          newCorrectCount,
          newWrongCount,
          victory: false,
        ),
      );
      emit(
        baseNext.copyWith(phase: SessionPhase.lost, feedbackIsCorrect: false),
      );
      return;
    }

    final message = isCorrect
        ? _praiseFor(newCombo)
        : _l10n.correctAnswerPrefix(challenge.correctAnswer);
    emit(
      baseNext.copyWith(
        phase: SessionPhase.feedback,
        feedbackIsCorrect: isCorrect,
        feedbackMessage: message,
      ),
    );

    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(
      isCorrect ? _feedbackCorrectDuration : _feedbackWrongDuration,
      () => add(const FeedbackCompleted()),
    );
  }

  void _onFeedbackCompleted(
    FeedbackCompleted event,
    Emitter<GameSessionState> emit,
  ) {
    if (state.phase != SessionPhase.feedback) return;
    _feedbackTimer?.cancel();
    emit(
      state.copyWith(
        phase: SessionPhase.playing,
        currentIndex: state.currentIndex + 1,
        clearFeedback: true,
        feedbackMessage: '',
      ),
    );
  }

  void _onPauseRequested(PauseRequested event, Emitter<GameSessionState> emit) {
    if (state.phase == SessionPhase.paused ||
        state.phase == SessionPhase.won ||
        state.phase == SessionPhase.lost ||
        state.phase == SessionPhase.loading) {
      return;
    }
    _pausedFrom = state.phase;
    _feedbackTimer?.cancel();
    emit(state.copyWith(phase: SessionPhase.paused));
  }

  void _onResumeRequested(
    ResumeRequested event,
    Emitter<GameSessionState> emit,
  ) {
    if (state.phase != SessionPhase.paused) return;
    if (_pausedFrom == SessionPhase.feedback) {
      emit(
        state.copyWith(
          phase: SessionPhase.playing,
          currentIndex: state.currentIndex + 1,
          clearFeedback: true,
          feedbackMessage: '',
        ),
      );
    } else {
      emit(state.copyWith(phase: _pausedFrom));
    }
  }

  void _onHintUsed(HintUsed event, Emitter<GameSessionState> emit) {
    if (state.phase != SessionPhase.playing) return;
    emit(state.copyWith(hintsUsed: state.hintsUsed + 1));
  }

  String _praiseFor(int combo) {
    if (combo >= 8) return _l10n.praiseLegendary(combo);
    if (combo >= 5) return _l10n.praiseUnstoppable(combo);
    if (combo >= 3) return _l10n.praiseBrilliant(combo);
    return [
      _l10n.praiseSpotOn,
      _l10n.praiseExcellent,
      _l10n.praiseWellDone,
      _l10n.praiseNiceCatch,
      _l10n.praisePerfect,
    ][combo.clamp(0, 4)];
  }

  @override
  Future<void> close() {
    _feedbackTimer?.cancel();
    return super.close();
  }
}
