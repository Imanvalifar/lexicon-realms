import 'package:equatable/equatable.dart';

import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';

import 'challenge.dart';
import 'session_config.dart';

class SessionResult extends Equatable {
  const SessionResult({
    required this.config,
    required this.isVictory,
    required this.score,
    required this.correctCount,
    required this.wrongCount,
    required this.maxCombo,
    required this.heartsRemaining,
    required this.stars,
    required this.durationSeconds,
    required this.wordIdsEncountered,
    required this.reviewedWordQualities,
    required this.mistakes,
  });

  final SessionConfig config;
  final bool isVictory;
  final int score;
  final int correctCount;
  final int wrongCount;
  final int maxCombo;
  final int heartsRemaining;
  final int stars;
  final int durationSeconds;
  final List<String> wordIdsEncountered;
  final Map<String, int> reviewedWordQualities;
  final List<SessionMistake> mistakes;

  String? get stageId => config.stageId;
  GameMode get mode => config.mode;
  double get accuracy {
    final total = correctCount + wrongCount;
    return total == 0 ? 0 : correctCount / total;
  }

  SessionRewardInput toRewardInput() {
    return SessionRewardInput(
      stageId: config.stageId,
      isVictory: isVictory,
      stars: stars,
      score: score,
      correctCount: correctCount,
      wrongCount: wrongCount,
      maxCombo: maxCombo,
      baseXp: config.rewardXp,
      baseCoins: config.rewardCoins,
      isBoss: config.bossName != null,
      wordIdsEncountered: wordIdsEncountered,
      reviewedWordCount: reviewedWordQualities.length,
    );
  }

  @override
  List<Object?> get props => [
        config,
        isVictory,
        score,
        correctCount,
        wrongCount,
        maxCombo,
        heartsRemaining,
        stars,
        durationSeconds,
        wordIdsEncountered,
        reviewedWordQualities,
        mistakes,
      ];
}

/// Star rules:
/// - Loss => 0 stars.
/// - Victory with full hearts and no mistakes => 3 stars.
/// - Victory with at least half hearts remaining => 2 stars.
/// - Otherwise => 1 star.
int computeSessionStars({
  required bool isVictory,
  required int heartsRemaining,
  required int maxHearts,
  required int wrongCount,
}) {
  if (!isVictory) return 0;
  if (heartsRemaining >= maxHearts && wrongCount == 0) return 3;
  if (heartsRemaining >= (maxHearts / 2).ceil()) return 2;
  return 1;
}
