import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../domain/entities/cloze_item.dart';
import '../../domain/entities/grammar_sentence.dart';
import '../../domain/entities/stage.dart';
import '../../domain/entities/treasure_map.dart';
import '../models/curriculum_models.dart';

abstract interface class CurriculumLocalDataSource {
  Future<List<GrammarSentence>> loadSentences();
  Future<List<ClozeItem>> loadClozeItems();
  Future<List<TreasureMap>> loadMaps();
  Future<List<Stage>> loadStages();
}

final class CurriculumLocalDataSourceImpl implements CurriculumLocalDataSource {
  List<GrammarSentence>? _sentencesCache;
  List<ClozeItem>? _clozeCache;
  List<TreasureMap>? _mapsCache;
  List<Stage>? _stagesCache;

  Map<String, dynamic>? _grammarRaw;
  Map<String, dynamic>? _campaignRaw;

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
  Future<List<TreasureMap>> loadMaps() async {
    if (_mapsCache != null) return _mapsCache!;
    final campaign = await _loadCampaign();
    final list = (campaign['maps'] as List<dynamic>).cast<Map<String, dynamic>>();
    _mapsCache = list.map(TreasureMapModel.fromJson).toList(growable: false);
    return _mapsCache!;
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
