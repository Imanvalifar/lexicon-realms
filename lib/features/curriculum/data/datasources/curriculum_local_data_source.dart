import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../domain/entities/cloze_item.dart';
import '../../domain/entities/grammar_sentence.dart';
import '../../domain/entities/realm.dart';
import '../../domain/entities/stage.dart';
import '../../domain/entities/word_item.dart';
import '../models/curriculum_models.dart';

abstract interface class CurriculumLocalDataSource {
  Future<List<WordItem>> loadWords();
  Future<List<GrammarSentence>> loadSentences();
  Future<List<ClozeItem>> loadClozeItems();
  Future<List<Realm>> loadRealms();
  Future<List<Stage>> loadStages();
}

final class CurriculumLocalDataSourceImpl implements CurriculumLocalDataSource {
  List<WordItem>? _wordsCache;
  List<GrammarSentence>? _sentencesCache;
  List<ClozeItem>? _clozeCache;
  List<Realm>? _realmsCache;
  List<Stage>? _stagesCache;

  Map<String, dynamic>? _grammarRaw;
  Map<String, dynamic>? _campaignRaw;

  @override
  Future<List<WordItem>> loadWords() async {
    if (_wordsCache != null) return _wordsCache!;
    final raw = await rootBundle.loadString('assets/data/vocabulary.json');
    final decoded = json.decode(raw) as List<dynamic>;
    _wordsCache = decoded
        .map((e) => WordModel.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return _wordsCache!;
  }

  Future<Map<String, dynamic>> _loadGrammar() async {
    if (_grammarRaw != null) return _grammarRaw!;
    final raw = await rootBundle.loadString('assets/data/grammar.json');
    _grammarRaw = json.decode(raw) as Map<String, dynamic>;
    return _grammarRaw!;
  }

  Future<Map<String, dynamic>> _loadCampaign() async {
    if (_campaignRaw != null) return _campaignRaw!;
    final raw = await rootBundle.loadString('assets/data/campaign.json');
    _campaignRaw = json.decode(raw) as Map<String, dynamic>;
    return _campaignRaw!;
  }

  @override
  Future<List<GrammarSentence>> loadSentences() async {
    if (_sentencesCache != null) return _sentencesCache!;
    final grammar = await _loadGrammar();
    final list = (grammar['sentences'] as List<dynamic>).cast<Map<String, dynamic>>();
    _sentencesCache = list.map(GrammarSentenceModel.fromJson).toList(growable: false);
    return _sentencesCache!;
  }

  @override
  Future<List<ClozeItem>> loadClozeItems() async {
    if (_clozeCache != null) return _clozeCache!;
    final grammar = await _loadGrammar();
    final list = (grammar['cloze'] as List<dynamic>).cast<Map<String, dynamic>>();
    _clozeCache = list.map(ClozeModel.fromJson).toList(growable: false);
    return _clozeCache!;
  }

  @override
  Future<List<Realm>> loadRealms() async {
    if (_realmsCache != null) return _realmsCache!;
    final campaign = await _loadCampaign();
    final list = (campaign['realms'] as List<dynamic>).cast<Map<String, dynamic>>();
    _realmsCache = list.map(RealmModel.fromJson).toList(growable: false);
    return _realmsCache!;
  }

  @override
  Future<List<Stage>> loadStages() async {
    if (_stagesCache != null) return _stagesCache!;
    final campaign = await _loadCampaign();
    final list = (campaign['stages'] as List<dynamic>).cast<Map<String, dynamic>>();
    _stagesCache = list.map(StageModel.fromJson).toList(growable: false);
    return _stagesCache!;
  }
}
