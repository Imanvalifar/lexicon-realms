/// Immutable vocabulary domain models.
///
/// The database keeps every meaning of a word as its own [WordSense] with its
/// own translation — a polysemous word such as "bank" is never flattened into a
/// single translation string.
library;

class WordSense {
  const WordSense({
    required this.id,
    required this.wordId,
    required this.partOfSpeech,
    required this.senseOrder,
    required this.definitionEn,
    this.exampleEn,
    required this.translationFa,
    this.exampleFa,
    this.source = 'openjam',
  });

  final String id;
  final String wordId;
  final String partOfSpeech;
  final int senseOrder;
  final String definitionEn;
  final String? exampleEn;
  final String translationFa;
  final String? exampleFa;

  /// `openjam` or `curated` — curated senses are app-authored and take priority.
  final String source;

  bool get isCurated => source == 'curated';
}

class VocabularyEntry {
  const VocabularyEntry({
    required this.id,
    required this.dictionaryId,
    required this.english,
    this.level,
    this.frequencyRank,
    this.ipa,
    this.audioUrl,
    this.emoji,
    this.primaryCategory,
    this.curatedId,
    this.senses = const [],
    this.categories = const [],
    this.forms = const [],
    this.synonyms = const [],
    this.antonyms = const [],
    this.collocations = const [],
  });

  /// Stable application key: curated id (e.g. `a1_apple`) when the word is part
  /// of the curated set, otherwise the Openjam word id. Used for SRS/progress.
  final String id;

  /// Id of the row in the dictionary `words` table (Openjam UUID or
  /// `curated:<id>` for curated-only words).
  final String dictionaryId;
  final String english;
  final String? level;
  final int? frequencyRank;
  final String? ipa;
  final String? audioUrl;
  final String? emoji;
  final String? primaryCategory;
  final String? curatedId;
  final List<WordSense> senses;
  final List<VocabularyCategory> categories;
  final List<String> forms;
  final List<String> synonyms;
  final List<String> antonyms;
  final List<String> collocations;

  bool get isCurated => curatedId != null;

  /// Curated sense (if any) wins for primary display; otherwise the first
  /// Openjam sense by (senseOrder, partOfSpeech).
  WordSense? get primarySense {
    if (senses.isEmpty) return null;
    final curated = senses.where((s) => s.isCurated).toList();
    if (curated.isNotEmpty) return curated.first;
    final sorted = [...senses]
      ..sort((a, b) {
        final byOrder = a.senseOrder.compareTo(b.senseOrder);
        return byOrder != 0
            ? byOrder
            : a.partOfSpeech.compareTo(b.partOfSpeech);
      });
    return sorted.first;
  }

  String get translationFa => primarySense?.translationFa ?? '';
  String get definitionEn => primarySense?.definitionEn ?? '';
  String? get exampleEn => primarySense?.exampleEn;
  String? get exampleFa => primarySense?.exampleFa;
  String get pos => primarySense?.partOfSpeech ?? '';

  /// All distinct Persian meanings across senses (for reverse search display).
  List<String> get persianMeanings {
    final seen = <String>{};
    final out = <String>[];
    for (final s in senses) {
      final m = s.translationFa.trim();
      if (m.isNotEmpty && seen.add(m)) out.add(m);
    }
    return out;
  }
}

class VocabularyCategory {
  const VocabularyCategory({
    required this.id,
    required this.slug,
    required this.nameEn,
    this.nameFa,
    this.groupSlug,
    this.wordCount,
  });

  final String id;
  final String slug;
  final String nameEn;
  final String? nameFa;
  final String? groupSlug;
  final int? wordCount;
}

class ExpressionSense {
  const ExpressionSense({
    required this.id,
    required this.senseOrder,
    required this.definitionEn,
    this.exampleEn,
    required this.translationFa,
    this.exampleFa,
  });

  final String id;
  final int senseOrder;
  final String definitionEn;
  final String? exampleEn;
  final String translationFa;
  final String? exampleFa;
}

class VocabularyExpression {
  const VocabularyExpression({
    required this.id,
    required this.english,
    this.headEnglish,
    this.level,
    this.frequencyRank,
    this.ipa,
    this.audioUrl,
    this.senses = const [],
  });

  final String id;
  final String english;
  final String? headEnglish;
  final String? level;
  final int? frequencyRank;
  final String? ipa;
  final String? audioUrl;
  final List<ExpressionSense> senses;

  String get translationFa => senses.isEmpty ? '' : senses.first.translationFa;
  String get definitionEn => senses.isEmpty ? '' : senses.first.definitionEn;
}

class DatasetInfo {
  const DatasetInfo({
    required this.datasetVersion,
    required this.schemaVersion,
    required this.wordCount,
    required this.senseCount,
    required this.translationCount,
    required this.categoryCount,
    required this.expressionCount,
    required this.curatedWordCount,
    required this.license,
    required this.sourceAttribution,
    required this.builtAt,
  });

  final String datasetVersion;
  final String schemaVersion;
  final int wordCount;
  final int senseCount;
  final int translationCount;
  final int categoryCount;
  final int expressionCount;
  final int curatedWordCount;
  final String license;
  final String sourceAttribution;
  final String builtAt;
}

enum SearchLanguage { english, persian }

enum VocabularySyncCode {
  idle('idle'),
  updateAvailable('update_available'),
  upToDate('up_to_date'),
  offline('offline'),
  error('error'),
  inProgress('in_progress'),
  throttled('throttled'),
  manifestVersionMismatch('manifest_version_mismatch'),
  manifestIncomplete('manifest_incomplete'),
  downloadFailed('download_failed'),
  success('success'),
  updated('updated');

  const VocabularySyncCode(this.storageKey);

  final String storageKey;

  static VocabularySyncCode? fromStorage(String value) {
    for (final code in values) {
      if (code.storageKey == value) return code;
    }
    return null;
  }
}

/// Persisted sync state (stored in `app_meta`).
class SyncStatus {
  const SyncStatus({
    required this.localDatasetVersion,
    required this.schemaVersion,
    this.lastAttemptAt,
    this.lastSuccessAt,
    required this.status,
    this.message,
  });

  final String localDatasetVersion;
  final String schemaVersion;
  final DateTime? lastAttemptAt;
  final DateTime? lastSuccessAt;
  final String status;
  VocabularySyncCode? get code => VocabularySyncCode.fromStorage(status);
  final String? message;
}

class SyncCheckResult {
  const SyncCheckResult({
    required this.checked,
    required this.updateAvailable,
    required this.remoteVersion,
    required this.localVersion,
    this.message,
  });

  final bool checked;
  final bool updateAvailable;
  final String remoteVersion;
  final String localVersion;
  final String? message;
}

class SyncOutcome {
  const SyncOutcome({
    required this.success,
    required this.code,
    this.message,
    this.fromVersion,
    this.toVersion,
    this.wordsImported = 0,
  });

  final bool success;
  final VocabularySyncCode code;
  String get status => code.storageKey;
  final String? message;
  final String? fromVersion;
  final String? toVersion;
  final int wordsImported;
}
