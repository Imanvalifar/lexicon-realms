import 'package:equatable/equatable.dart';

import '../../domain/entities/player_profile.dart';
import '../../domain/services/progression_domain_service.dart';

enum ProgressionStatus { initial, loading, ready }

class ProgressionState extends Equatable {
  const ProgressionState({
    required this.profile,
    required this.status,
    this.lastUpdateResult,
  });

  factory ProgressionState.initial() => ProgressionState(
        profile: PlayerProfile.initial(),
        status: ProgressionStatus.initial,
      );

  final PlayerProfile profile;
  final ProgressionStatus status;
  final ProgressionUpdateResult? lastUpdateResult;

  ProgressionState copyWith({
    PlayerProfile? profile,
    ProgressionStatus? status,
    ProgressionUpdateResult? lastUpdateResult,
    bool clearLastUpdate = false,
  }) {
    return ProgressionState(
      profile: profile ?? this.profile,
      status: status ?? this.status,
      lastUpdateResult: clearLastUpdate ? null : (lastUpdateResult ?? this.lastUpdateResult),
    );
  }

  @override
  List<Object?> get props => [profile, status, lastUpdateResult];
}
