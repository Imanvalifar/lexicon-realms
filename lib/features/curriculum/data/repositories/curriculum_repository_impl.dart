import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';

import '../../domain/entities/cloze_item.dart';
import '../../domain/entities/grammar_sentence.dart';
import '../../domain/entities/stage.dart';
import '../../domain/entities/treasure_map.dart';
import '../../domain/entities/word_item.dart';
import '../../domain/repositories/curriculum_repository.dart';
import '../datasources/curriculum_local_data_source.dart';

final class CurriculumRepositoryImpl implements CurriculumRepository {
  CurriculumRepositoryImpl(this._localDataSource, this._vocabulary);

  final CurriculumLocalDataSource _localDataSource;

  /// Words come from the offline-first vocabulary database (curated + Openjam),
  /// replacing the old hard-coded assets/data/vocabulary.json asset.
  final VocabularyRepository _vocabulary;

  @override
  Future<Result<List<WordItem>>> getWords() => _guard(() => _vocabulary.getGameWords(), 'vocabulary');

  @override
  Future<Result<List<GrammarSentence>>> getSentences() =>
      _guard(() => _localDataSource.loadSentences(), 'grammar sentences');

  @override
  Future<Result<List<ClozeItem>>> getClozeItems() =>
      _guard(() => _localDataSource.loadClozeItems(), 'cloze items');

  @override
  Future<Result<List<TreasureMap>>> getMaps() => _guard(() => _localDataSource.loadMaps(), 'maps');

  @override
  Future<Result<List<Stage>>> getStages() => _guard(() => _localDataSource.loadStages(), 'stages');

  Future<Result<T>> _guard<T>(Future<T> Function() loader, String label) async {
    try {
      return Success(await loader());
    } catch (e) {
      return ErrorResult(DataLoadFailure('Unable to load $label: $e'));
    }
  }
}
