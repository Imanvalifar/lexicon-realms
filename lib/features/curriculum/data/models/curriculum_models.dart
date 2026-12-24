import '../../domain/entities/cloze_item.dart';
import '../../domain/entities/game_mode.dart';
import '../../domain/entities/grammar_sentence.dart';
import '../../domain/entities/realm.dart';
import '../../domain/entities/stage.dart';
import '../../domain/entities/word_item.dart';

class WordModel extends WordItem {
  const WordModel({
    required super.id,
    required super.word,
    required super.phonetic,
    required super.pos,
    required super.level,
    required super.category,
    required super.emoji,
    required super.definitionEn,
    required super.translationFa,
    required super.exampleEn,
    required super.exampleFa,
    required super.synonyms,
    required super.antonyms,
    required super.collocations,
  });

  factory WordModel.fromJson(Map<String, dynamic> json) {
    return WordModel(
      id: json['id'] as String,
      word: json['word'] as String,
      phonetic: json['phonetic'] as String? ?? '',
      pos: json['pos'] as String? ?? '',
      level: json['level'] as String? ?? 'A1',
      category: json['category'] as String? ?? 'General',
      emoji: json['emoji'] as String? ?? '✨',
      definitionEn: json['definitionEn'] as String,
      translationFa: json['translationFa'] as String? ?? '',
      exampleEn: json['exampleEn'] as String? ?? '',
      exampleFa: json['exampleFa'] as String? ?? '',
      synonyms: (json['synonyms'] as List<dynamic>? ?? []).cast<String>(),
      antonyms: (json['antonyms'] as List<dynamic>? ?? []).cast<String>(),
      collocations: (json['collocations'] as List<dynamic>? ?? []).cast<String>(),
    );
  }
}

class GrammarSentenceModel extends GrammarSentence {
  const GrammarSentenceModel({
    required super.id,
    required super.sentence,
    required super.level,
    required super.topic,
    required super.translationFa,
    required super.tipEn,
    required super.tipFa,
  });

  factory GrammarSentenceModel.fromJson(Map<String, dynamic> json) {
    return GrammarSentenceModel(
      id: json['id'] as String,
      sentence: json['sentence'] as String,
      level: json['level'] as String? ?? 'A1',
      topic: json['topic'] as String? ?? 'Grammar',
      translationFa: json['translationFa'] as String? ?? '',
      tipEn: json['tipEn'] as String? ?? '',
      tipFa: json['tipFa'] as String? ?? '',
    );
  }
}

class ClozeModel extends ClozeItem {
  const ClozeModel({
    required super.id,
    required super.promptEn,
    required super.translationFa,
    required super.answer,
    required super.distractors,
    required super.level,
    required super.topic,
    required super.tipEn,
    required super.tipFa,
  });

  factory ClozeModel.fromJson(Map<String, dynamic> json) {
    return ClozeModel(
      id: json['id'] as String,
      promptEn: json['promptEn'] as String,
      translationFa: json['translationFa'] as String? ?? '',
      answer: json['answer'] as String,
      distractors: (json['distractors'] as List<dynamic>? ?? []).cast<String>(),
      level: json['level'] as String? ?? 'A2',
      topic: json['topic'] as String? ?? 'Grammar',
      tipEn: json['tipEn'] as String? ?? '',
      tipFa: json['tipFa'] as String? ?? '',
    );
  }
}

class RealmModel extends Realm {
  const RealmModel({
    required super.id,
    required super.name,
    required super.subtitle,
    required super.mode,
    required super.unlockStars,
    required super.primaryColor,
    required super.secondaryColor,
    required super.emoji,
  });

  factory RealmModel.fromJson(Map<String, dynamic> json) {
    return RealmModel(
      id: json['id'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      mode: GameMode.fromDb(json['mode'] as String? ?? 'wordCatcher'),
      unlockStars: json['unlockStars'] as int? ?? 0,
      primaryColor: json['primaryColor'] as int? ?? 0xFF7C5CFF,
      secondaryColor: json['secondaryColor'] as int? ?? 0xFF22D3EE,
      emoji: json['emoji'] as String? ?? '🌍',
    );
  }
}

class StageModel extends Stage {
  const StageModel({
    required super.id,
    required super.realmId,
    required super.index,
    required super.title,
    required super.mode,
    required super.cefrLevels,
    required super.categories,
    required super.goalCount,
    required super.maxHearts,
    required super.rewardCoins,
    required super.rewardXp,
    super.bossName,
    super.bossTitle,
  });

  factory StageModel.fromJson(Map<String, dynamic> json) {
    return StageModel(
      id: json['id'] as String,
      realmId: json['realmId'] as String,
      index: json['index'] as int? ?? 1,
      title: json['title'] as String,
      mode: GameMode.fromDb(json['mode'] as String? ?? 'wordCatcher'),
      cefrLevels: (json['cefrLevels'] as List<dynamic>? ?? []).cast<String>(),
      categories: (json['categories'] as List<dynamic>? ?? []).cast<String>(),
      goalCount: json['goalCount'] as int? ?? 6,
      maxHearts: json['maxHearts'] as int? ?? 3,
      rewardCoins: json['rewardCoins'] as int? ?? 50,
      rewardXp: json['rewardXp'] as int? ?? 100,
      bossName: json['bossName'] as String?,
      bossTitle: json['bossTitle'] as String?,
    );
  }
}
