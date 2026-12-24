import 'package:equatable/equatable.dart';

import '../../domain/services/progression_domain_service.dart';

sealed class ProgressionEvent extends Equatable {
  const ProgressionEvent();

  @override
  List<Object?> get props => [];
}

final class ProgressionStarted extends ProgressionEvent {
  const ProgressionStarted();
}

final class ProgressionSessionCompleted extends ProgressionEvent {
  const ProgressionSessionCompleted(this.input);

  final SessionRewardInput input;

  @override
  List<Object?> get props => [input];
}

final class ProgressionOutcomeConsumed extends ProgressionEvent {
  const ProgressionOutcomeConsumed();
}

final class PlayerNameChanged extends ProgressionEvent {
  const PlayerNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}
