import 'package:equatable/equatable.dart';

/// Adaptive difficulty profile consumed by the real-time Flame game loops.
class DifficultyProfile extends Equatable {
  const DifficultyProfile({
    required this.speedMultiplier,
    required this.maxMultiplierCap,
    required this.decoyLetters,
    required this.turnSeconds,
  });

  factory DifficultyProfile.normal() => const DifficultyProfile(
    speedMultiplier: 1.0,
    maxMultiplierCap: 5,
    decoyLetters: 2,
    turnSeconds: 30,
  );

  final double speedMultiplier;
  final int maxMultiplierCap;
  final int decoyLetters;
  final double turnSeconds;

  DifficultyProfile scaledBy({
    double speedFactor = 1.0,
    double turnFactor = 1.0,
  }) {
    return DifficultyProfile(
      speedMultiplier: speedMultiplier * speedFactor,
      maxMultiplierCap: maxMultiplierCap,
      decoyLetters: decoyLetters,
      turnSeconds: turnSeconds * turnFactor,
    );
  }

  @override
  List<Object?> get props => [
    speedMultiplier,
    maxMultiplierCap,
    decoyLetters,
    turnSeconds,
  ];
}

abstract interface class DifficultyStrategy {
  DifficultyProfile adjust({
    required int currentStreak,
    required int consecutiveMisses,
    required double accuracySoFar,
  });
}

/// Flow-state adaptive difficulty:
/// - Rewards streaks with slightly faster, more exciting waves (up to 1.6x).
/// - Eases pace when a learner is struggling (down to 0.78x) to protect flow.
final class FlowDifficultyStrategy implements DifficultyStrategy {
  const FlowDifficultyStrategy();

  @override
  DifficultyProfile adjust({
    required int currentStreak,
    required int consecutiveMisses,
    required double accuracySoFar,
  }) {
    var speed = 1.0;
    if (consecutiveMisses >= 2 || accuracySoFar < 0.45) {
      speed = 0.78;
    } else if (currentStreak >= 8) {
      speed = 1.5;
    } else if (currentStreak >= 5) {
      speed = 1.32;
    } else if (currentStreak >= 3) {
      speed = 1.18;
    }
    final cap = currentStreak >= 6 ? 6 : 5;
    return DifficultyProfile(
      speedMultiplier: speed,
      maxMultiplierCap: cap,
      decoyLetters: speed >= 1.3 ? 3 : 2,
      turnSeconds: speed >= 1.3 ? 24 : 30,
    );
  }
}
