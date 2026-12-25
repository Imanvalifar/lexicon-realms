import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/review_card.dart';
import '../../domain/repositories/srs_repository.dart';
import '../../domain/usecases/srs_use_cases.dart';

class SrsState extends Equatable {
  const SrsState({
    required this.cards,
    required this.isLoaded,
  });

  const SrsState.initial() : this(cards: const {}, isLoaded: false);

  final Map<String, ReviewCard> cards;
  final bool isLoaded;

  int get dueCount {
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return cards.values.where((c) => !c.dueDate.isAfter(endOfToday)).length;
  }

  List<String> get dueWordIds {
    final now = DateTime.now();
    final endOfToday = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final due = cards.values.where((c) => !c.dueDate.isAfter(endOfToday)).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return due.map((c) => c.wordId).toList();
  }

  int get masteredCount => cards.values.where((c) => c.mastery >= 0.85).length;

  int get learningCount => cards.values.where((c) => c.mastery < 0.85).length;

  SrsState copyWith({Map<String, ReviewCard>? cards, bool? isLoaded}) {
    return SrsState(
      cards: cards ?? this.cards,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  @override
  List<Object?> get props => [cards, isLoaded];
}

class SrsCubit extends Cubit<SrsState> {
  SrsCubit({
    required SrsRepository repository,
    required ReviewBatchUseCase reviewBatch,
  })  : _repository = repository,
        _reviewBatch = reviewBatch,
        super(const SrsState.initial());

  final SrsRepository _repository;
  final ReviewBatchUseCase _reviewBatch;

  Future<void> load() async {
    final result = await _repository.getCards();
    final cards = result.dataOrNull;
    if (cards != null) {
      emit(SrsState(cards: cards, isLoaded: true));
    } else {
      emit(state.copyWith(isLoaded: true));
    }
  }

  Future<void> applySessionQualities(Map<String, int> qualities) async {
    final result = await _reviewBatch(qualities);
    final updated = result.dataOrNull;
    if (updated != null) {
      emit(SrsState(cards: updated, isLoaded: true));
    }
  }

  /// Adds newly seen words into SRS tracking without penalizing them yet.
  Future<void> registerEncounteredWords(List<String> wordIds) async {
    if (wordIds.isEmpty) return;
    final updated = Map<String, ReviewCard>.from(state.cards);
    var changed = false;
    for (final id in wordIds) {
      if (!updated.containsKey(id)) {
        updated[id] = ReviewCard.initial(id);
        changed = true;
      }
    }
    if (!changed) return;
    await _repository.saveCards(updated);
    emit(SrsState(cards: updated, isLoaded: true));
  }

  /// Marks all [wordIds] as Mastered/Learned (e.g. when a user places at B1
  /// and confirms they already know A1/A2 words).
  Future<void> markWordsMastered(List<String> wordIds) async {
    if (wordIds.isEmpty) return;
    final updated = Map<String, ReviewCard>.from(state.cards);
    final now = DateTime.now();
    for (final id in wordIds) {
      updated[id] = ReviewCard.mastered(id, now: now);
    }
    await _repository.saveCards(updated);
    emit(SrsState(cards: updated, isLoaded: true));
  }
}
