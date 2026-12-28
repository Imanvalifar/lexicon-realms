import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/story_lemma_data_source.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_lemma_resolver.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_tokenizer.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

StoryLemmaResolver _buildTestResolver() {
  const lemmas = {
    'go': ('l_go', 'go', 98),
    'run': ('l_run', 'run', 309),
    'child': ('l_child', 'child', 318),
    'good': ('l_good', 'good', 78),
    'well': ('l_well', 'well', 99),
    'better': ('l_better_rare', 'better', 37824), // rare noun row in words
    'it': ('l_it', 'it', 12),
    'do': ('l_do', 'do', 50),
    'call': ('l_call', 'call', 200),
    'back': ('l_back', 'back', 150),
    'dog': ('l_dog', 'dog', 250),
  };
  return StoryLemmaResolver(
    StoryLemmaSnapshot(
      lemmasByEnglish: {
        for (final e in lemmas.entries)
          e.key: LemmaInfo(e.value.$1, e.value.$2, e.value.$3),
      },
      forms: {
        'went': [const FormCandidate('l_go', 'go', 98)],
        'running': [const FormCandidate('l_run', 'run', 309)],
        'children': [const FormCandidate('l_child', 'child', 318)],
        'better': [
          const FormCandidate('l_good', 'good', 78),
          const FormCandidate('l_well', 'well', 99),
        ],
      },
      expressionsByFirstWord: {
        'call': [
          const ExprInfo(
            id: 'expr_call_back',
            text: 'call back',
            words: ['call', 'back'],
            headLemmaId: 'l_call',
          ),
        ],
      },
    ),
  );
}

void main() {
  const tokenizer = StoryTokenizer();
  final resolver = _buildTestResolver();

  test('maps inflections via word_forms without blind stemming', () {
    final resolved = resolver.resolveSection(
      tokenizer.tokenize('The children went running.', sectionId: 's0'),
    );
    final words = resolved.where((t) => t.isWord).toList();
    expect(words[0].lemmaId, isNull); // 'The' unlinked -> stays unlinked safely
    expect(words[1].text, 'children');
    expect(words[1].lemma, 'child');
    expect(words[2].text, 'went');
    expect(words[2].lemma, 'go');
    expect(words[3].lemma, 'run');
    // Original text preserved untouched.
    expect(resolved.map((t) => t.text).join(), 'The children went running.');
  });

  test('word_forms takes priority over rare homograph words row and exposes alternatives', () {
    final r = resolver.resolveWord('better');
    expect(
      r.lemma,
      'good',
    ); // form table primary (freq 78), NOT rare words row 37824
    expect(r.lemmaId, 'l_good');
    expect(r.candidateLemmaIds, ['l_good', 'l_well']);
  });

  test('handles contractions, possessives and uppercase spelling', () {
    expect(resolver.resolveWord("DON'T").lemma, 'do');
    expect(resolver.resolveWord("It's").lemma, 'it');
    expect(resolver.resolveWord("children's").lemma, 'child');
    expect(resolver.resolveWord("dog’s").lemma, 'dog');
    expect(resolver.resolveWord('Children').lemma, 'child');
    expect(resolver.resolveWord('xyzzyunlisted').lemmaId, isNull);
  });

  test('detects multiword expressions without losing per-word lemmas', () {
    final resolved = resolver.resolveSection(
      tokenizer.tokenize('Please call back tomorrow.', sectionId: 's1'),
    );
    final call = resolved.firstWhere((t) => t.text == 'call');
    final back = resolved.firstWhere((t) => t.text == 'back');
    expect(call.expressionId, 'expr_call_back');
    expect(back.expressionId, 'expr_call_back');
    expect(call.lemma, 'call');
    expect(back.lemma, 'back');
  });

  test(
    'StoryLemmaSnapshot SQL loader reads words and word_forms tables',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      await db.customStatement(
        "INSERT INTO words (id, english, frequency_rank, source_list) VALUES ('w_go', 'go', 98, 'test'), ('w_better', 'better', 5000, 'test')",
      );
      await db.customStatement(
        "INSERT INTO word_forms (form, word_id, form_type) VALUES ('went', 'w_go', 'past'), ('better', 'w_go', 'past')",
      );
      final snap = await StoryLemmaDataSource.load(db);
      final r = StoryLemmaResolver(snap);
      expect(r.resolveWord('went').lemma, 'go');
      expect(r.resolveWord('went').lemmaId, 'w_go');
      expect(r.resolveWord('go').lemma, 'go');
    },
  );
}
