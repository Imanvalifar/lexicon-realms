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
  const AnswerSubmitted({required this.isCorrect, this.userAnswer});

  final bool isCorrect;
  final String? userAnswer;

  @override
  List<Object?> get props => [isCorrect, userAnswer];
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
