import 'dart:convert';

import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';

import '../../domain/entities/review_card.dart';
import '../../domain/repositories/srs_repository.dart';
import '../models/review_card_model.dart';

final class SrsRepositoryImpl implements SrsRepository {
  SrsRepositoryImpl(this._storage);

  final StorageService _storage;

  @override
  Future<Result<Map<String, ReviewCard>>> getCards() async {
    try {
      final raw = _storage.readString(AppConstants.kSrsCardsKey);
      if (raw == null || raw.isEmpty) return const Success(<String, ReviewCard>{});
      final map = json.decode(raw) as Map<String, dynamic>;
      final result = <String, ReviewCard>{};
      map.forEach((key, value) {
        result[key] = ReviewCardModel.fromJson(value as Map<String, dynamic>);
      });
      return Success(result);
    } catch (e) {
      return ErrorResult(StorageFailure('Failed to read SRS cards: $e'));
    }
  }

  @override
  Future<Result<void>> saveCards(Map<String, ReviewCard> cards) async {
    try {
      final encoded = json.encode(
        cards.map((key, card) => MapEntry(key, ReviewCardModel.fromEntity(card).toJson())),
      );
      await _storage.writeString(AppConstants.kSrsCardsKey, encoded);
      return const Success(null);
    } catch (e) {
      return ErrorResult(StorageFailure('Failed to save SRS cards: $e'));
    }
  }
}
