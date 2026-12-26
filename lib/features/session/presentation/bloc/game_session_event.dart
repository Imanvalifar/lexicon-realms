import 'package:equatable/equatable.dart';

sealed class GameSessionEvent extends Equatable {
  const GameSessionEvent();

  @override
  List<Object?> get props => [];
}

final class SessionStarted extends GameSessionEvent {
  const SessionStarted({this.priorityWordIds = const []});

  final List<String> priorityWordIds;

  @override
  List<Object?> get props => [priorityWordIds];
}

final class CountdownCompleted extends GameSessionEvent {
  const CountdownCompleted();
}

final class AnswerSubmitted extends GameSessionEvent {
  const AnswerSubmitted({
    required this.isCorrect,
    this.userAnswer,
    this.challengeIndex,
    this.bonusPoints = 0,
  });

  /// Ignore stale inputs from a previous round or a disposed playfield.
  final int? challengeIndex;
  final int bonusPoints;

  final bool isCorrect;
  final String? userAnswer;

  @override
  List<Object?> get props => [isCorrect, userAnswer, challengeIndex, bonusPoints];
}

final class FeedbackCompleted extends GameSessionEvent {
  const FeedbackCompleted();
}

final class PauseRequested extends GameSessionEvent {
  const PauseRequested();
}

final class ResumeRequested extends GameSessionEvent {
  const ResumeRequested();
}

final class HintUsed extends GameSessionEvent {
  const HintUsed();
}
