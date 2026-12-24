import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';
import 'package:lexicon_realms/features/srs/domain/services/sm2_scheduler.dart';

void main() {
  group('Sm2ReviewScheduler', () {
    const scheduler = Sm2ReviewScheduler();
    final now = DateTime(2026, 12, 24, 15, 30);

    test('first good review (q=4) schedules 1 day and keeps EF 2.5', () {
      final initial = ReviewCard.initial('w1', now: now);
      final next = scheduler.review(initial, quality: 4, now: now);

      expect(next.repetitions, 1);
      expect(next.intervalDays, 1);
      expect(next.easeFactor, 2.5);
      expect(next.dueDate, DateTime(2026, 12, 25));
      expect(next.totalReviews, 1);
      expect(next.totalCorrect, 1);
      expect(next.lapses, 0);
    });

    test('second consecutive pass schedules 6 days', () {
      final c1 = ReviewCard.initial('w1', now: now);
      final r1 = scheduler.review(c1, quality: 4, now: now);
      final r2 = scheduler.review(r1, quality: 4, now: now.add(const Duration(days: 1)));

      expect(r2.repetitions, 2);
      expect(r2.intervalDays, 6);
      expect(r2.easeFactor, 2.5);
    });

    test('third pass multiplies interval by ease factor and boosts EF on q=5', () {
      var card = ReviewCard.initial('w1', now: now);
      card = scheduler.review(card, quality: 5, now: now);
      card = scheduler.review(card, quality: 5, now: now);
      final r3 = scheduler.review(card, quality: 5, now: now);

      expect(card.easeFactor, closeTo(2.7, 1e-6));
      expect(card.intervalDays, 6);
      expect(r3.intervalDays, (6 * 2.7).round());
      expect(r3.repetitions, 3);
      expect(r3.easeFactor, closeTo(2.8, 1e-6));
    });

    test('failed review resets repetitions, increments lapses and lowers EF', () {
      var card = ReviewCard.initial('w1', now: now);
      card = scheduler.review(card, quality: 4, now: now);
      final failed = scheduler.review(card, quality: 1, now: now);

      expect(failed.repetitions, 0);
      expect(failed.intervalDays, 1);
      expect(failed.lapses, 1);
      expect(failed.easeFactor, closeTo(2.3, 1e-6));
      expect(failed.totalCorrect, 1);
      expect(failed.totalReviews, 2);
    });

    test('ease factor never drops below 1.3 floor even on repeated failures', () {
      var card = ReviewCard.initial('w1', now: now).copyWith(easeFactor: 1.3);
      for (var i = 0; i < 10; i++) {
        card = scheduler.review(card, quality: 0, now: now);
      }
      expect(card.easeFactor, 1.3);
      expect(card.lapses, 10);
    });
  });

  group('Result type', () {
    test('fold dispatches onSuccess and onFailure properly', () {
      const Result<int> ok = Success(5);
      const Result<int> err = ErrorResult(StorageFailure('bad'));

      expect(ok.fold(onSuccess: (v) => v * 2, onFailure: (_) => 0), 10);
      expect(err.fold(onSuccess: (v) => v, onFailure: (f) => -1), -1);
      expect(ok.isSuccess, true);
      expect(err.failureOrNull?.message, 'bad');
    });
  });
}
