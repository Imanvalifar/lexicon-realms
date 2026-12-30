import 'dart:convert';
import 'dart:io';

import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/curriculum/data/models/curriculum_models.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/cloze_item.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/grammar_sentence.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';
import 'package:lexicon_realms/features/curriculum/domain/repositories/curriculum_repository.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';

/// In-memory StorageService for fast deterministic unit tests.
class FakeStorageService implements StorageService {
  final Map<String, String> values = {};
  bool failOnWrite = false;

  @override
  bool containsKey(String key) => values.containsKey(key);

  @override
  String? readString(String key) => values[key];

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> writeString(String key, String value) async {
    if (failOnWrite) throw Exception('disk full');
    values[key] = value;
  }
}

class FakeAudioService implements AudioService {
  final List<SoundEffect> played = [];
  bool sfxEnabled = true;
  bool musicEnabled = true;

  @override
  Future<void> dispose() async {}

  @override
  Future<void> init() async {}

  @override
  void playSfx(SoundEffect effect, {double volume = 1.0}) {
    if (sfxEnabled) played.add(effect);
  }

  @override
  void setMusicEnabled({required bool enabled}) => musicEnabled = enabled;

  @override
  void setSfxEnabled({required bool enabled}) => sfxEnabled = enabled;

  @override
  bool get isSfxEnabled => sfxEnabled;

  @override
  bool get isMusicEnabled => musicEnabled;

  @override
  Future<void> startMusic() async {}

  @override
  Future<void> stopMusic() async {}

  @override
  Future<void> blockMusic(MusicBlock reason, {required bool blocked}) async {}
}

class FakeSpeechService implements SpeechService {
  bool enabled = true;
  final List<String> spoken = [];

  @override
  Future<void> init() async {}

  @override
  void setEnabled({required bool enabled}) => this.enabled = enabled;

  @override
  Future<void> speak(String text, {double? rate}) async {
    if (enabled) spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

CurriculumBundle loadBundleFromDisk() {
  final vocabJson = json.decode(File('assets/data/vocabulary.json').readAsStringSync()) as List<dynamic>;
  final words = vocabJson.map((e) => WordModel.fromJson(e as Map<String, dynamic>)).toList();

  final grammar = json.decode(File('assets/data/grammar.json').readAsStringSync()) as Map<String, dynamic>;
  final sentences = (grammar['sentences'] as List<dynamic>)
      .map((e) => GrammarSentenceModel.fromJson(e as Map<String, dynamic>))
      .toList();
  final cloze = (grammar['cloze'] as List<dynamic>)
      .map((e) => ClozeModel.fromJson(e as Map<String, dynamic>))
      .toList();

  final campaign = json.decode(File('assets/data/campaign.json').readAsStringSync()) as Map<String, dynamic>;
  final maps = (campaign['maps'] as List<dynamic>)
      .map((e) => TreasureMapModel.fromJson(e as Map<String, dynamic>))
      .toList();
  final stages = (campaign['stages'] as List<dynamic>)
      .map((e) => StageModel.fromJson(e as Map<String, dynamic>))
      .toList();

  return CurriculumBundle(words: words, sentences: sentences, clozeItems: cloze, maps: maps, stages: stages);
}

class FakeCurriculumRepository implements CurriculumRepository {
  FakeCurriculumRepository(this.bundle);

  final CurriculumBundle bundle;

  @override
  Future<Result<List<ClozeItem>>> getClozeItems() async => Success(bundle.clozeItems);

  @override
  Future<Result<List<GrammarSentence>>> getSentences() async => Success(bundle.sentences);

  @override
  Future<Result<List<TreasureMap>>> getMaps() async => Success(bundle.maps);

  @override
  Future<Result<List<Stage>>> getStages() async => Success(bundle.stages);

  @override
  Future<Result<List<WordItem>>> getWords() async => Success(bundle.words);
}
