import 'package:drift/drift.dart' show Variable;
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';

/// Loads dictionary entries and context-ranked senses for a tapped story token.
/// Never assumes the first dictionary meaning is the right one in context.
final class StoryWordLookup {
  const StoryWordLookup({required this.repository, required this.local});

  final VocabularyRepository repository;
  final LocalVocabularyDataSource local;

  Future<VocabularyEntry?> forLemma(String lemmaId) async {
    return repository.getById(lemmaId);
  }

  Future<VocabularyEntry?> forSurface(String surface) async {
    final entry = await repository.lookup(surface, allowRemote: false);
    return entry ?? repository.lookup(surface, allowRemote: true);
  }

  /// Expression translation/details by Openjam expression ID.
  Future<({String? meaningFa, String? definitionEn, String? exampleEn})?>
  expressionDetails(String expressionId) async {
    final rows = await local.database
        .customSelect(
          'SELECT s.definition_en AS def_en, s.example_en AS ex_en, t.meaning AS fa '
          'FROM expression_senses s LEFT JOIN expression_translations t '
          'ON t.expression_sense_id = s.id AND t.language_code = \'fa\' '
          'WHERE s.expression_id = ? ORDER BY s.sense_order ASC LIMIT 1',
          variables: [Variable<String>(expressionId)],
        )
        .get();
    if (rows.isEmpty) return null;
    final r = rows.first;
    return (
      meaningFa: r.readNullable<String>('fa'),
      definitionEn: r.readNullable<String>('def_en'),
      exampleEn: r.readNullable<String>('ex_en'),
    );
  }

  /// Ranks senses for [tokenSurface] in [contextSentence].
  ///
  /// Combines light syntactic cues (articles -> noun, `to` -> verb, degree
  /// adverbs -> adjective) with content-word overlap between the sense's English
  /// definition and the surrounding sentence words. Returns 0 for ties/unknown.
  static int bestSenseIndex({
    required VocabularyEntry entry,
    required String contextSentence,
    required String tokenSurface,
  }) {
    return bestSenseIndexForSenses(
      senses: [
        for (final s in entry.senses)
          (pos: s.partOfSpeech, def: s.definitionEn),
      ],
      contextSentence: contextSentence,
      tokenSurface: tokenSurface,
    );
  }

  static int bestSenseIndexForSenses({
    required List<({String pos, String def})> senses,
    required String contextSentence,
    required String tokenSurface,
  }) {
    if (senses.isEmpty) return 0;
    final lowerContext = contextSentence.toLowerCase();
    final targetClean = tokenSurface.toLowerCase().replaceAll(
      RegExp(r'[^a-z]'),
      '',
    );
    final contextWords = lowerContext
        .split(RegExp(r'[^a-z]+'))
        .where((w) => w.isNotEmpty)
        .toList();

    final targetIndex = contextWords.indexOf(targetClean);
    final prevWord = targetIndex > 0 ? contextWords[targetIndex - 1] : null;
    const articles = {
      'a',
      'an',
      'the',
      'this',
      'that',
      'my',
      'his',
      'her',
      'its',
      'our',
      'their',
    };
    const degreeAdv = {'very', 'really', 'so', 'too', 'quite'};
    const stopwords = {
      'that',
      'with',
      'from',
      'this',
      'used',
      'someone',
      'something',
      'person',
      'thing',
      'about',
      'into',
      'their',
      'there',
      'have',
      'been',
      'being',
      'make',
      'made',
      'having',
      'state',
      'action',
    };
    final contextSet = contextWords
        .where(
          (w) => w.length > 3 && w != targetClean && !stopwords.contains(w),
        )
        .toSet();

    // Closed-class personal pronouns ("He", "It", "I" ...) must select their
    // pronoun sense over dictionary homographs (e.g. "He" = helium noun entry).
    const personalPronouns = {
      'he',
      'him',
      'his',
      'it',
      'its',
      'i',
      'me',
      'my',
      'mine',
      'we',
      'us',
      'our',
      'ours',
      'they',
      'them',
      'their',
      'theirs',
      'you',
      'your',
      'yours',
      'she',
      'her',
      'hers',
    };
    final isPersonalPronoun = personalPronouns.contains(targetClean);

    var best = 0;
    double bestScore = double.negativeInfinity;
    for (var i = 0; i < senses.length; i++) {
      final pos = senses[i].pos.toLowerCase();
      var score = -i * 0.01; // stable tie-break towards earlier sense_order
      if (prevWord != null) {
        if (articles.contains(prevWord) && pos.contains('noun')) score += 1.5;
        if (prevWord == 'to' && pos.contains('verb')) score += 1.5;
        if (degreeAdv.contains(prevWord) &&
            (pos.contains('adj') ||
                pos.contains('adverb') ||
                pos.contains('verb'))) {
          score += 0.8;
        }
      }
      final defWords = senses[i].def
          .toLowerCase()
          .split(RegExp(r'[^a-z]+'))
          .where((w) => w.length > 3 && !stopwords.contains(w))
          .toSet();
      for (final dw in defWords) {
        if (contextSet.contains(dw)) score += 0.6;
      }
      if (isPersonalPronoun) {
        if (pos == 'pronoun' || pos.contains('pronoun')) {
          score += 4.0;
        } else if (pos == 'noun') {
          score -= 2.5;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        best = i;
      }
    }
    return best;
  }
}
