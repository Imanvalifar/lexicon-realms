import 'package:lexicon_realms/core/result/result.dart';

import '../entities/review_card.dart';
import '../repositories/srs_repository.dart';
import '../services/sm2_scheduler.dart';

class ReviewBatchUseCase {
  const ReviewBatchUseCase(this._repository, this._scheduler);

  final SrsRepository _repository;
  final ReviewScheduler _scheduler;

  Future<Result<Map<String, ReviewCard>>> call(
    Map<String, int> wordQualities, {
    DateTime? now,
  }) async {
    if (wordQualities.isEmpty) {
      final existing = await _repository.getCards();
      return existing;
    }
    final cardsResult = await _repository.getCards();
    final failure = cardsResult.failureOrNull;
    if (failure != null) return ErrorResult(failure);

    final cards = Map<String, ReviewCard>.from(cardsResult.dataOrNull ?? {});
    wordQualities.forEach((wordId, quality) {
      final card = cards[wordId] ?? ReviewCard.initial(wordId, now: now);
      cards[wordId] = _scheduler.review(card, quality: quality, now: now);
    });

    final saveResult = await _repository.saveCards(cards);
    if (saveResult.failureOrNull != null) return ErrorResult(saveResult.failureOrNull!);
    return Success(cards);
  }
}

class GetDueCardsUseCase {
  const GetDueCardsUseCase(this._repository);

  final SrsRepository _repository;

  Future<Result<List<ReviewCard>>> call({DateTime? now}) async {
    final cardsResult = await _repository.getCards();
    final failure = cardsResult.failureOrNull;
    if (failure != null) return ErrorResult(failure);

    final cards = cardsResult.dataOrNull ?? {};
    final endOfToday = now != null
        ? DateTime(now.year, now.month, now.day, 23, 59, 59)
        : DateTime.now();

    final due = cards.values.where((c) => !c.dueDate.isAfter(endOfToday)).toList()
      ..sort((a, b) {
        // Prioritize learning cards & most overdue first
        final dueCompare = a.dueDate.compareTo(b.dueDate);
        if (dueCompare != 0) return dueCompare;
        return a.repetitions.compareTo(b.repetitions);
      });
    return Success(List.unmodifiable(due));
  }
}
