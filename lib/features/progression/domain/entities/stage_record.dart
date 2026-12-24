import 'package:equatable/equatable.dart';

class StageRecord extends Equatable {
  const StageRecord({
    required this.stageId,
    this.stars = 0,
    this.bestScore = 0,
    this.attempts = 0,
    this.completions = 0,
  });

  final String stageId;
  final int stars;
  final int bestScore;
  final int attempts;
  final int completions;

  bool get isCompleted => stars > 0;

  StageRecord copyWith({
    int? stars,
    int? bestScore,
    int? attempts,
    int? completions,
  }) {
    return StageRecord(
      stageId: stageId,
      stars: stars ?? this.stars,
      bestScore: bestScore ?? this.bestScore,
      attempts: attempts ?? this.attempts,
      completions: completions ?? this.completions,
    );
  }

  @override
  List<Object?> get props => [stageId, stars, bestScore, attempts, completions];
}
