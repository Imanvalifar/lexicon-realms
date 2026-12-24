import '../../domain/entities/vocabulary_models.dart';
import '../../domain/services/openjam_category_mapper.dart';

/// Parses Openjam JSON payloads (live API responses) into domain models.
///
/// Tolerant by design: the API omits optional ids on some payloads, so
/// deterministic ids are synthesised when needed.
abstract final class OpenjamParser {
  static VocabularyEntry parseWord(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final english = (json['english'] as String? ?? '').trim().toLowerCase();
    if (english.isEmpty) {
      throw const FormatException('Openjam word payload missing "english"');
    }
    final wordId = (id == null || id.isEmpty) ? 'remote:$english' : id;

    final sensesJson = (json['senses'] as List<dynamic>? ?? const []);
    final senses = <WordSense>[];
    for (var i = 0; i < sensesJson.length; i++) {
      final s = sensesJson[i] as Map<String, dynamic>;
      final pos = (s['part_of_speech'] as String? ?? 'noun').trim();
      final order = (s['sense_order'] as num?)?.toInt() ?? (i + 1);
      final definition = (s['definition_en'] as String? ?? '').trim();
      final senseId = (s['id'] as String?)?.trim().isNotEmpty == true
          ? s['id'] as String
          : 'remote:$wordId:$pos:$order';
      final translations = (s['translations'] as List<dynamic>? ?? const []);
      String fa = '';
      String? faExample;
      for (final t in translations) {
        final tm = t as Map<String, dynamic>;
        if ((tm['language_code'] as String? ?? 'fa') == 'fa') {
          fa = (tm['meaning'] as String? ?? '').trim();
          faExample = tm['example'] as String?;
          break;
        }
      }
      if (definition.isEmpty && fa.isEmpty) continue;
      senses.add(
        WordSense(
          id: senseId,
          wordId: wordId,
          partOfSpeech: pos,
          senseOrder: order,
          definitionEn: definition,
          exampleEn: s['example_en'] as String?,
          translationFa: fa,
          exampleFa: faExample,
          source: 'openjam',
        ),
      );
    }

    String? ipa;
    String? audioUrl;
    final phonetics = (json['phonetics'] as List<dynamic>? ?? const []);
    for (final p in phonetics) {
      final pm = p as Map<String, dynamic>;
      final variant = pm['variant'] as String? ?? 'us';
      if (variant == 'us' || ipa == null) {
        ipa = pm['ipa'] as String?;
        audioUrl = pm['audio_url'] as String?;
      }
      if (variant == 'us') break;
    }

    final categories = <VocabularyCategory>[];
    final catsJson = (json['categories'] as List<dynamic>? ?? const []);
    for (var i = 0; i < catsJson.length; i++) {
      final c = catsJson[i] as Map<String, dynamic>;
      final slug = (c['slug'] as String? ?? '').trim();
      if (slug.isEmpty) continue;
      categories.add(
        VocabularyCategory(
          id: 'remote-cat:$slug',
          slug: slug,
          nameEn: c['name_en'] as String? ?? slug,
          nameFa: c['name_fa'] as String?,
          wordCount: (c['word_count'] as num?)?.toInt(),
        ),
      );
    }

    final primarySlug = categories.isEmpty ? null : categories.first.slug;
    return VocabularyEntry(
      id: wordId,
      dictionaryId: wordId,
      english: english,
      level: json['level'] as String?,
      frequencyRank: (json['frequency_rank'] as num?)?.toInt(),
      ipa: ipa,
      audioUrl: audioUrl,
      emoji: OpenjamCategoryMapper.emojiForLabel(
        OpenjamCategoryMapper.labelForSlug(primarySlug),
      ),
      primaryCategory: OpenjamCategoryMapper.labelForSlug(primarySlug),
      senses: senses,
      categories: categories,
    );
  }

  /// Parses `/v1/search` or `/v1/words` style lists into lightweight entries.
  static List<VocabularyEntry> parseSearchResults(Map<String, dynamic> json) {
    final list =
        (json['results'] ?? json['words'] ?? json['data'] ?? const [])
            as List<dynamic>;
    final out = <VocabularyEntry>[];
    for (final item in list) {
      if (item is! Map<String, dynamic>) continue;
      final english =
          (item['english'] as String? ?? item['word'] as String? ?? '')
              .trim()
              .toLowerCase();
      if (english.isEmpty) continue;
      final id = (item['id'] as String?) ?? 'remote:$english';
      final sensesJson = item['senses'] as List<dynamic>?;
      final senses = <WordSense>[];
      if (sensesJson != null && sensesJson.isNotEmpty) {
        for (var i = 0; i < sensesJson.length; i++) {
          final s = sensesJson[i] as Map<String, dynamic>;
          final pos = s['part_of_speech'] as String? ?? 'noun';
          final order = (s['sense_order'] as num?)?.toInt() ?? i + 1;
          final sid = (s['id'] as String?) ?? 'remote:$id:$pos:$order';
          String fa = '';
          String? faEx;
          for (final t in (s['translations'] as List<dynamic>? ?? const [])) {
            final tm = t as Map<String, dynamic>;
            if ((tm['language_code'] as String? ?? 'fa') == 'fa') {
              fa = tm['meaning'] as String? ?? '';
              faEx = tm['example'] as String?;
              break;
            }
          }
          senses.add(
            WordSense(
              id: sid,
              wordId: id,
              partOfSpeech: pos,
              senseOrder: order,
              definitionEn: s['definition_en'] as String? ?? '',
              exampleEn: s['example_en'] as String?,
              translationFa: fa,
              exampleFa: faEx,
            ),
          );
        }
      } else {
        // Flat shape: translations may be a list of strings or objects.
        final tr = item['translations'] as List<dynamic>? ?? const [];
        String fa =
            item['translation_fa'] as String? ??
            item['meaning'] as String? ??
            '';
        for (final t in tr) {
          if (t is String && fa.isEmpty) fa = t;
          if (t is Map && (t['language_code'] ?? 'fa') == 'fa') {
            fa = t['meaning'] as String? ?? fa;
          }
        }
        final pos = item['part_of_speech'] as String? ?? 'noun';
        senses.add(
          WordSense(
            id: 'remote:$id:$pos:1',
            wordId: id,
            partOfSpeech: pos,
            senseOrder: 1,
            definitionEn:
                item['definition_en'] as String? ??
                item['definition'] as String? ??
                '',
            exampleEn: item['example_en'] as String?,
            translationFa: fa,
          ),
        );
      }
      out.add(
        VocabularyEntry(
          id: id,
          dictionaryId: id,
          english: english,
          level: item['level'] as String?,
          frequencyRank: (item['frequency_rank'] as num?)?.toInt(),
          senses: senses,
          primaryCategory: OpenjamCategoryMapper.labelForSlug(
            (item['category'] as String?) ?? (item['category_slug'] as String?),
          ),
        ),
      );
    }
    return out;
  }

  static List<VocabularyExpression> parseExpressions(
    Map<String, dynamic> json,
  ) {
    final list =
        (json['expressions'] ?? json['results'] ?? const []) as List<dynamic>;
    final out = <VocabularyExpression>[];
    for (final item in list) {
      if (item is! Map<String, dynamic>) continue;
      final english = (item['english'] as String? ?? '').trim();
      if (english.isEmpty) continue;
      final id = item['id'] as String? ?? 'expr:$english';
      final senses = <ExpressionSense>[];
      for (
        var i = 0;
        i < (item['senses'] as List<dynamic>? ?? const []).length;
        i++
      ) {
        final s = (item['senses'] as List<dynamic>)[i] as Map<String, dynamic>;
        String fa = '';
        String? faEx;
        for (final t in (s['translations'] as List<dynamic>? ?? const [])) {
          final tm = t as Map<String, dynamic>;
          if ((tm['language_code'] as String? ?? 'fa') == 'fa') {
            fa = tm['meaning'] as String? ?? '';
            faEx = tm['example'] as String?;
            break;
          }
        }
        senses.add(
          ExpressionSense(
            id: s['id'] as String? ?? '$id:sense:$i',
            senseOrder: (s['sense_order'] as num?)?.toInt() ?? i + 1,
            definitionEn: s['definition_en'] as String? ?? '',
            exampleEn: s['example_en'] as String?,
            translationFa: fa,
            exampleFa: faEx,
          ),
        );
      }
      final phon = (item['phonetics'] as List<dynamic>? ?? const []);
      final firstPhon = phon.isNotEmpty && phon.first is Map<String, dynamic>
          ? phon.first as Map<String, dynamic>
          : const <String, dynamic>{};
      out.add(
        VocabularyExpression(
          id: id,
          english: english,
          headEnglish: item['head_english'] as String?,
          level: item['level'] as String?,
          frequencyRank: (item['frequency_rank'] as num?)?.toInt(),
          ipa: firstPhon['ipa'] as String?,
          audioUrl: firstPhon['audio_url'] as String?,
          senses: senses,
        ),
      );
    }
    return out;
  }
}
