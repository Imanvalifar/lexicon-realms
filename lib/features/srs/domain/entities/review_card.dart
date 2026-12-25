import 'package:equatable/equatable.dart';

class ReviewCard extends Equatable {
  const ReviewCard({
    required this.wordId,
    required this.repetitions,
    required this.easeFactor,
    required this.intervalDays,
    required this.dueDate,
    this.lastReviewed,
    this.lapses = 0,
    this.totalReviews = 0,
    this.totalCorrect = 0,
  });

  factory ReviewCard.initial(String wordId, {DateTime? now}) {
    final today = (now ?? DateTime.now());
    return ReviewCard(
      wordId: wordId,
      repetitions: 0,
      easeFactor: 2.5,
      intervalDays: 0,
      dueDate: DateTime(today.year, today.month, today.day),
    );
  }

  factory ReviewCard.mastered(String wordId, {DateTime? now}) {
    final today = (now ?? DateTime.now());
    return ReviewCard(
      wordId: wordId,
      repetitions: 5,
      easeFactor: 2.6,
      intervalDays: 30,
      dueDate: DateTime(today.year, today.month, today.day).add(const Duration(days: 30)),
      lastReviewed: today,
      totalReviews: 5,
      totalCorrect: 5,
    );
  }

  final String wordId;
  final int repetitions;
  final double easeFactor;
  final int intervalDays;
  final DateTime dueDate;
  final DateTime? lastReviewed;
  final int lapses;
  final int totalReviews;
  final int totalCorrect;

  bool get isDue {
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return !dueDate.isAfter(endOfToday);
  }

  /// 0.0 to 1.0 mastery estimate shown in the Lexicon Book.
  double get mastery {
    if (repetitions == 0) return totalReviews > 0 ? 0.12 : 0.05;
    if (repetitions >= 5 && intervalDays >= 14) return 1.0;
    return (0.2 + (intervalDays.clamp(1, 21) / 21) * 0.75 + repetitions * 0.05).clamp(0.2, 1.0);
  }

  String get masteryLabel {
    if (repetitions == 0 && totalReviews == 0) return 'New';
    if (repetitions == 0) return 'Learning';
    if (repetitions <= 2) return 'Familiar';
    if (repetitions <= 4) return 'Strong';
    return 'Mastered';
  }

  ReviewCard copyWith({
    int? repetitions,
    double? easeFactor,
    int? intervalDays,
    DateTime? dueDate,
    DateTime? lastReviewed,
    int? lapses,
    int? totalReviews,
    int? totalCorrect,
  }) {
    return ReviewCard(
      wordId: wordId,
      repetitions: repetitions ?? this.repetitions,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      dueDate: dueDate ?? this.dueDate,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      lapses: lapses ?? this.lapses,
      totalReviews: totalReviews ?? this.totalReviews,
      totalCorrect: totalCorrect ?? this.totalCorrect,
    );
  }

  @override
  List<Object?> get props => [
        wordId,
        repetitions,
        easeFactor,
        intervalDays,
        dueDate,
        lastReviewed,
        lapses,
        totalReviews,
        totalCorrect,
      ];
}
