import '../../domain/entities/review_card.dart';

class ReviewCardModel extends ReviewCard {
  const ReviewCardModel({
    required super.wordId,
    required super.repetitions,
    required super.easeFactor,
    required super.intervalDays,
    required super.dueDate,
    super.lastReviewed,
    super.lapses,
    super.totalReviews,
    super.totalCorrect,
  });

  factory ReviewCardModel.fromEntity(ReviewCard card) {
    return ReviewCardModel(
      wordId: card.wordId,
      repetitions: card.repetitions,
      easeFactor: card.easeFactor,
      intervalDays: card.intervalDays,
      dueDate: card.dueDate,
      lastReviewed: card.lastReviewed,
      lapses: card.lapses,
      totalReviews: card.totalReviews,
      totalCorrect: card.totalCorrect,
    );
  }

  factory ReviewCardModel.fromJson(Map<String, dynamic> json) {
    return ReviewCardModel(
      wordId: json['wordId'] as String,
      repetitions: json['repetitions'] as int? ?? 0,
      easeFactor: (json['easeFactor'] as num?)?.toDouble() ?? 2.5,
      intervalDays: json['intervalDays'] as int? ?? 0,
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? '') ?? DateTime.now(),
      lastReviewed: json['lastReviewed'] != null ? DateTime.tryParse(json['lastReviewed'] as String) : null,
      lapses: json['lapses'] as int? ?? 0,
      totalReviews: json['totalReviews'] as int? ?? 0,
      totalCorrect: json['totalCorrect'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wordId': wordId,
      'repetitions': repetitions,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'dueDate': dueDate.toIso8601String(),
      'lastReviewed': lastReviewed?.toIso8601String(),
      'lapses': lapses,
      'totalReviews': totalReviews,
      'totalCorrect': totalCorrect,
    };
  }
}
