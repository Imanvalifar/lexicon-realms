import 'package:lexicon_realms/core/result/result.dart';

import '../entities/cloze_item.dart';
import '../entities/grammar_sentence.dart';
import '../entities/stage.dart';
import '../entities/treasure_map.dart';
import '../entities/word_item.dart';

abstract interface class CurriculumRepository {
  Future<Result<List<WordItem>>> getWords();
  Future<Result<List<GrammarSentence>>> getSentences();
  Future<Result<List<ClozeItem>>> getClozeItems();
  Future<Result<List<TreasureMap>>> getMaps();
  Future<Result<List<Stage>>> getStages();
}
