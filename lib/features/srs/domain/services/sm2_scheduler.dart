import 'dart:math' as math;

import '../entities/review_card.dart';

/// Strategy interface for scheduling flashcard reviews.
abstract interface class ReviewScheduler {
  /// Applies SM-2 scheduling given [quality] in range 0..5:
  /// 0-2 = incorrect (lapse), 3 = hard pass, 4 = good pass, 5 = effortless pass.
  ReviewCard review(ReviewCard card, {required int quality, DateTime? now});
}

/// Classic SuperMemo-2 (Piotr Wozniak, 1987) algorithm with a minimum ease floor.
final class Sm2ReviewScheduler implements ReviewScheduler {
  const Sm2ReviewScheduler();

  static const double _minEaseFactor = 1.3;

  @override
  ReviewCard review(ReviewCard card, {required int quality, DateTime? now}) {
    final q = quality.clamp(0, 5);
    final timestamp = now ?? DateTime.now();
    final today = DateTime(timestamp.year, timestamp.month, timestamp.day);

    int repetitions;
    int intervalDays;
    double easeFactor = card.easeFactor;
    var lapses = card.lapses;

    if (q < 3) {
      repetitions = 0;
      intervalDays = 1;
      lapses += 1;
      easeFactor = math.max(_minEaseFactor, easeFactor - 0.20);
    } else {
      if (card.repetitions == 0) {
        intervalDays = 1;
      } else if (card.repetitions == 1) {
        intervalDays = 6;
      } else {
        intervalDays = (card.intervalDays * easeFactor).round().clamp(1, 3650);
      }
      repetitions = card.repetitions + 1;
      easeFactor = math.max(
        _minEaseFactor,
        easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02)),
      );
    }

    return card.copyWith(
      repetitions: repetitions,
      intervalDays: intervalDays,
      easeFactor: double.parse(easeFactor.toStringAsFixed(4)),
      dueDate: today.add(Duration(days: intervalDays)),
      lastReviewed: timestamp,
      lapses: lapses,
      totalReviews: card.totalReviews + 1,
      totalCorrect: card.totalCorrect + (q >= 3 ? 1 : 0),
    );
  }
}
