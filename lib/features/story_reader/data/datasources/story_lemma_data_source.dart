import '../../../vocabulary/data/database/app_database.dart';
import '../../domain/services/story_lemma_resolver.dart';

abstract final class StoryLemmaDataSource {
  static Future<StoryLemmaSnapshot> load(AppDatabase db) async {
    final wordRows = await db
        .customSelect('SELECT id, english, frequency_rank FROM words')
        .get();
    final byEnglish = <String, LemmaInfo>{};
    final idToFreq = <String, int>{};
    final idToEnglish = <String, String>{};
    for (final r in wordRows) {
      final english = r.read<String>('english').toLowerCase();
      final info = LemmaInfo(
        r.read<String>('id'),
        r.read<String>('english'),
        r.readNullable<int>('frequency_rank') ?? 0x7fffffff,
      );
      final prev = byEnglish[english];
      if (prev == null || info.freq < prev.freq) {
        byEnglish[english] = info;
      }
      idToFreq[info.id] = info.freq;
      idToEnglish[info.id] = info.english;
    }

    final formRows = await db
        .customSelect('SELECT form, word_id FROM word_forms')
        .get();
    final forms = <String, Map<String, FormCandidate>>{};
    for (final r in formRows) {
      final form = r.read<String>('form').toLowerCase().trim();
      final lemmaId = r.read<String>('word_id');
      final lemma = idToEnglish[lemmaId];
      if (lemma == null) continue;
      final map = forms.putIfAbsent(form, () => <String, FormCandidate>{});
      final existing = map[lemmaId];
      final freq = idToFreq[lemmaId] ?? 0x7fffffff;
      if (existing == null || freq < existing.freq) {
        map[lemmaId] = FormCandidate(lemmaId, lemma, freq);
      }
    }
    final sortedForms = <String, List<FormCandidate>>{
      for (final entry in forms.entries)
        entry.key: (entry.value.values.toList()
          ..sort((a, b) {
            final f = a.freq.compareTo(b.freq);
            return f != 0 ? f : a.lemma.compareTo(b.lemma);
          })),
    };

    final exprRows = await db
        .customSelect('SELECT id, english, head_word_id FROM expressions')
        .get();
    final exprByFirst = <String, List<ExprInfo>>{};
    for (final r in exprRows) {
      final text = r.read<String>('english').trim().toLowerCase();
      if (text.isEmpty) continue;
      final words = text.split(RegExp(r'\s+'));
      if (words.length < 2) continue;
      final info = ExprInfo(
        id: r.read<String>('id'),
        text: text,
        words: words,
        headLemmaId: r.readNullable<String>('head_word_id'),
      );
      exprByFirst.putIfAbsent(words.first, () => []).add(info);
    }
    for (final list in exprByFirst.values) {
      list.sort((a, b) => b.words.length.compareTo(a.words.length));
    }

    return StoryLemmaSnapshot(
      lemmasByEnglish: byEnglish,
      forms: sortedForms,
      expressionsByFirstWord: exprByFirst,
    );
  }
}
