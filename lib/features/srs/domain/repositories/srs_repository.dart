import 'package:lexicon_realms/core/result/result.dart';

import '../entities/review_card.dart';

abstract interface class SrsRepository {
  Future<Result<Map<String, ReviewCard>>> getCards();
  Future<Result<void>> saveCards(Map<String, ReviewCard> cards);
}
