import 'package:equatable/equatable.dart';

import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_result.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';

/// Finite State Machine phases for every game session.
enum SessionPhase { loading, countdown, playing, feedback, paused, won, lost }

class GameSessionState extends Equatable {
  const GameSessionState({
    required this.config,
    required this.phase,
    required this.challenges,
    required this.currentIndex,
    required this.score,
    required this.combo,
    required this.maxCombo,
    required this.multiplier,
    required this.hearts,
    required this.correctCount,
    required this.wrongCount,
    required this.consecutiveMisses,
    required this.hintsUsed,
    this.feedbackIsCorrect,
    this.lastPoints = 0,
    required this.feedbackMessage,
    required this.difficulty,
    required this.encounteredWordIds,
    required this.reviewedWordQualities,
    required this.mistakes,
    required this.startedAt,
  });

  factory GameSessionState.initial(
    SessionConfig config, {
    DifficultyProfile? initialDifficulty,
  }) {
    return GameSessionState(
      config: config,
      phase: SessionPhase.loading,
      challenges: const [],
      currentIndex: 0,
      score: 0,
      combo: 0,
      maxCombo: 0,
      multiplier: 1,
      hearts: config.maxHearts,
      correctCount: 0,
      wrongCount: 0,
      consecutiveMisses: 0,
      hintsUsed: 0,
      feedbackIsCorrect: null,
      lastPoints: 0,
      feedbackMessage: '',
      difficulty: initialDifficulty ?? DifficultyProfile.normal(),
      encounteredWordIds: const [],
      reviewedWordQualities: const {},
      mistakes: const [],
      startedAt: DateTime.now(),
    );
  }

  final SessionConfig config;
  final SessionPhase phase;
  final List<Challenge> challenges;
  final int currentIndex;
  final int score;
  final int combo;
  final int maxCombo;
  final int multiplier;
  final int hearts;
  final int correctCount;
  final int wrongCount;
  final int consecutiveMisses;
  final int hintsUsed;
  final bool? feedbackIsCorrect;
  final int lastPoints;
  final String feedbackMessage;
  final DifficultyProfile difficulty;
  final List<String> encounteredWordIds;
  final Map<String, int> reviewedWordQualities;
  final List<SessionMistake> mistakes;
  final DateTime startedAt;

  Challenge? get currentChallenge {
    if (challenges.isEmpty) return null;
    final safeIndex = currentIndex.clamp(0, challenges.length - 1);
    return challenges[safeIndex];
  }

  double get progress => (correctCount / config.goalCount).clamp(0.0, 1.0);

  double get accuracy {
    final total = correctCount + wrongCount;
    return total == 0 ? 1.0 : correctCount / total;
  }

  /// Remaining boss HP ratio (for bossBattle mode) from 1.0 down to 0.0.
  double get bossHpRatio =>
      (1 - correctCount / config.goalCount).clamp(0.0, 1.0);

  GameSessionState copyWith({
    SessionPhase? phase,
    List<Challenge>? challenges,
    int? currentIndex,
    int? score,
    int? combo,
    int? maxCombo,
    int? multiplier,
    int? hearts,
    int? correctCount,
    int? wrongCount,
    int? consecutiveMisses,
    int? hintsUsed,
    bool? feedbackIsCorrect,
    bool clearFeedback = false,
    int? lastPoints,
    String? feedbackMessage,
    DifficultyProfile? difficulty,
    List<String>? encounteredWordIds,
    Map<String, int>? reviewedWordQualities,
    List<SessionMistake>? mistakes,
    DateTime? startedAt,
  }) {
    return GameSessionState(
      config: config,
      phase: phase ?? this.phase,
      challenges: challenges ?? this.challenges,
      currentIndex: currentIndex ?? this.currentIndex,
      score: score ?? this.score,
      combo: combo ?? this.combo,
      maxCombo: maxCombo ?? this.maxCombo,
      multiplier: multiplier ?? this.multiplier,
      hearts: hearts ?? this.hearts,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      consecutiveMisses: consecutiveMisses ?? this.consecutiveMisses,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      feedbackIsCorrect: clearFeedback
          ? null
          : (feedbackIsCorrect ?? this.feedbackIsCorrect),
      lastPoints: lastPoints ?? this.lastPoints,
      feedbackMessage: feedbackMessage ?? this.feedbackMessage,
      difficulty: difficulty ?? this.difficulty,
      encounteredWordIds: encounteredWordIds ?? this.encounteredWordIds,
      reviewedWordQualities:
          reviewedWordQualities ?? this.reviewedWordQualities,
      mistakes: mistakes ?? this.mistakes,
      startedAt: startedAt ?? this.startedAt,
    );
  }

  SessionResult toResult() {
    final duration = DateTime.now().difference(startedAt).inSeconds;
    var stars = computeSessionStars(
      isVictory: phase == SessionPhase.won,
      heartsRemaining: hearts,
      maxHearts: config.maxHearts,
      wrongCount: wrongCount,
    );
    if (stars == 3 && hintsUsed >= 4) stars = 2;

    return SessionResult(
      config: config,
      isVictory: phase == SessionPhase.won,
      score: score,
      correctCount: correctCount,
      wrongCount: wrongCount,
      maxCombo: maxCombo,
      heartsRemaining: hearts,
      stars: stars,
      durationSeconds: duration < 1 ? 1 : duration,
      wordIdsEncountered: encounteredWordIds,
      reviewedWordQualities: reviewedWordQualities,
      mistakes: mistakes,
    );
  }

  @override
  List<Object?> get props => [
    config,
    phase,
    challenges,
    currentIndex,
    score,
    combo,
    maxCombo,
    multiplier,
    hearts,
    correctCount,
    wrongCount,
    consecutiveMisses,
    hintsUsed,
    feedbackIsCorrect,
    lastPoints,
    feedbackMessage,
    difficulty,
    encounteredWordIds,
    reviewedWordQualities,
    mistakes,
    startedAt,
  ];
}
