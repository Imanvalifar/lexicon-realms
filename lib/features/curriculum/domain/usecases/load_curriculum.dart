import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';

import '../entities/cloze_item.dart';
import '../entities/grammar_sentence.dart';
import '../entities/stage.dart';
import '../entities/treasure_map.dart';
import '../entities/word_item.dart';
import '../repositories/curriculum_repository.dart';

/// Aggregated snapshot of the entire static curriculum used by game factories.
class CurriculumBundle {
  const CurriculumBundle({
    required this.words,
    required this.sentences,
    required this.clozeItems,
    required this.maps,
    required this.stages,
  });

  final List<WordItem> words;
  final List<GrammarSentence> sentences;
  final List<ClozeItem> clozeItems;
  final List<TreasureMap> maps;
  final List<Stage> stages;
}

class LoadCurriculumUseCase {
  const LoadCurriculumUseCase(this._repository);

  final CurriculumRepository _repository;

  Future<Result<CurriculumBundle>> call() async {
    final words = await _repository.getWords();
    final wordsData = words.dataOrNull;
    if (wordsData == null) return ErrorResult(words.failureOrNull ?? const DataLoadFailure('Words missing'));

    final sentences = await _repository.getSentences();
    final sentencesData = sentences.dataOrNull;
    if (sentencesData == null) {
      return ErrorResult(sentences.failureOrNull ?? const DataLoadFailure('Sentences missing'));
    }

    final cloze = await _repository.getClozeItems();
    final clozeData = cloze.dataOrNull;
    if (clozeData == null) return ErrorResult(cloze.failureOrNull ?? const DataLoadFailure('Cloze missing'));

    final maps = await _repository.getMaps();
    final mapsData = maps.dataOrNull;
    if (mapsData == null) return ErrorResult(maps.failureOrNull ?? const DataLoadFailure('Maps missing'));

    final stages = await _repository.getStages();
    final stagesData = stages.dataOrNull;
    if (stagesData == null) return ErrorResult(stages.failureOrNull ?? const DataLoadFailure('Stages missing'));

    return Success(
      CurriculumBundle(
        words: wordsData,
        sentences: sentencesData,
        clozeItems: clozeData,
        maps: mapsData,
        stages: stagesData,
      ),
    );
  }
}
