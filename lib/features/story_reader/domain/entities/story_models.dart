enum StoryProvider {
  lida('lida', 'LIDA Stories'),
  globalStorybooks('global_storybooks', 'Global Storybooks');

  const StoryProvider(this.wireName, this.displayName);

  final String wireName;
  final String displayName;

  static StoryProvider fromWireName(String raw) {
    return switch (raw) {
      'lida' => StoryProvider.lida,
      _ => StoryProvider.globalStorybooks,
    };
  }
}

/// Per-story Creative Commons license metadata, verified from source pages and
/// official Markdown repositories. Bundling inside the APK is restricted to CC BY
/// stories. The commercial catalog also excludes non-commercial and share-alike downloads.
final class StoryLicense {
  const StoryLicense({
    required this.code,
    required this.url,
    required this.isNonCommercial,
    required this.shareAlike,
  });

  final String code;
  final String url;
  final bool isNonCommercial;
  final bool shareAlike;

  bool get canBundleInApk =>
      !isNonCommercial &&
      !shareAlike &&
      (code == 'CC BY 4.0' || code == 'CC BY 3.0');

  String get label => code;

  Map<String, dynamic> toJson() => {
    'code': code,
    'url': url,
    'nc': isNonCommercial,
    'sa': shareAlike,
  };

  factory StoryLicense.fromJson(Map<String, dynamic> json) => StoryLicense(
    code: json['code'] as String,
    url: json['url'] as String,
    isNonCommercial: (json['nc'] as bool?) ?? false,
    shareAlike: (json['sa'] as bool?) ?? false,
  );

  /// [rawLicense] is the license string from Markdown metadata or story HTML.
  factory StoryLicense.parse(
    String rawLicense, {
    required StoryProvider provider,
  }) {
    final cleaned = rawLicense
        .replaceAll('[', '')
        .replaceAll(']', '')
        .trim()
        .toUpperCase()
        .replaceAll(' ', '-');
    final isLida = provider == StoryProvider.lida;
    if (cleaned.contains('BY-NC-SA')) {
      return StoryLicense(
        code: isLida ? 'CC BY-NC-SA 4.0' : 'CC BY-NC-SA 3.0',
        url: isLida
            ? 'https://creativecommons.org/licenses/by-nc-sa/4.0/'
            : 'https://creativecommons.org/licenses/by-nc-sa/3.0/',
        isNonCommercial: true,
        shareAlike: true,
      );
    }
    if (cleaned.contains('BY-NC')) {
      return StoryLicense(
        code: isLida ? 'CC BY-NC 4.0' : 'CC BY-NC 3.0',
        url: isLida
            ? 'https://creativecommons.org/licenses/by-nc/4.0/'
            : 'https://creativecommons.org/licenses/by-nc/3.0/',
        isNonCommercial: true,
        shareAlike: false,
      );
    }
    if (cleaned != 'CC-BY' &&
        cleaned != 'CC-BY-4.0' &&
        (isLida || cleaned != 'CC-BY-3.0')) {
      return StoryLicense(
        code: rawLicense.isEmpty ? 'Unverified' : rawLicense,
        url: '',
        isNonCommercial: false,
        shareAlike: cleaned.contains('-SA'),
      );
    }
    // The publisher's version is confirmed in the reviewed edition index.
    return StoryLicense(
      code: isLida || cleaned == 'CC-BY-4.0' ? 'CC BY 4.0' : 'CC BY 3.0',
      url: isLida || cleaned == 'CC-BY-4.0'
          ? 'https://creativecommons.org/licenses/by/4.0/'
          : 'https://creativecommons.org/licenses/by/3.0/',
      isNonCommercial: false,
      shareAlike: false,
    );
  }
}

/// One verified word-level timestamp for a specific token in a section.
/// [tokenId] matches [StoryToken.id] inside its section. Never derived from
/// duration ratios: generated only by the build-time forced-alignment pipeline.
final class WordTiming {
  const WordTiming({
    required this.tokenId,
    required this.startMs,
    required this.endMs,
  });

  final String tokenId;
  final int startMs;
  final int endMs;

  Map<String, dynamic> toJson() => {
    'tokenId': tokenId,
    'startMs': startMs,
    'endMs': endMs,
  };

  factory WordTiming.fromJson(Map<String, dynamic> json) => WordTiming(
    tokenId: json['tokenId'] as String,
    startMs: (json['startMs'] as num).toInt(),
    endMs: (json['endMs'] as num).toInt(),
  );
}

/// One story page / section. [text] is the exact original story text.
final class StorySection {
  const StorySection({
    required this.id,
    required this.index,
    required this.text,
    this.bundledAudioAsset,
    this.localAudioPath,
    this.remoteAudioUrl,
    this.timings,
  });

  final String id;
  final int index;
  final String text;

  /// Bundled narration asset (path inside Flutter asset bundle, without leading `assets/`).
  final String? bundledAudioAsset;

  /// Downloaded narration MP3 stored on local app storage.
  final String? localAudioPath;

  /// Remote narration URL (source audio).
  final String? remoteAudioUrl;

  /// Verified word-level timestamps (null unless alignment passed validation).
  final List<WordTiming>? timings;

  bool get hasVerifiedTimings => timings != null && timings!.isNotEmpty;

  /// Whether any audio source is configured (bundled, local or remote).
  bool get hasAudioSource =>
      (bundledAudioAsset != null && bundledAudioAsset!.isNotEmpty) ||
      (localAudioPath != null && localAudioPath!.isNotEmpty) ||
      (remoteAudioUrl != null && remoteAudioUrl!.isNotEmpty);

  StorySection copyWith({String? localAudioPath, List<WordTiming>? timings}) {
    return StorySection(
      id: id,
      index: index,
      text: text,
      bundledAudioAsset: bundledAudioAsset,
      localAudioPath: localAudioPath ?? this.localAudioPath,
      remoteAudioUrl: remoteAudioUrl,
      timings: timings ?? this.timings,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'index': index,
    'text': text,
    if (bundledAudioAsset != null) 'bundledAudioAsset': bundledAudioAsset,
    if (localAudioPath != null) 'localAudioPath': localAudioPath,
    if (remoteAudioUrl != null) 'remoteAudioUrl': remoteAudioUrl,
    if (timings != null) 'timings': [for (final t in timings!) t.toJson()],
  };

  factory StorySection.fromJson(Map<String, dynamic> json) => StorySection(
    id: json['id'] as String,
    index: (json['index'] as num).toInt(),
    text: json['text'] as String,
    bundledAudioAsset: json['bundledAudioAsset'] as String?,
    localAudioPath: json['localAudioPath'] as String?,
    remoteAudioUrl: json['remoteAudioUrl'] as String?,
    timings: (json['timings'] as List<dynamic>?)
        ?.map((e) => WordTiming.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

/// A story page/section plus its pre-tokenized, lemma-linked tokens.
final class TokenizedSection {
  const TokenizedSection({required this.section, required this.tokens});

  final StorySection section;
  final List<StoryToken> tokens;
}

final class StorySummary {
  const StorySummary({
    required this.uid,
    required this.provider,
    required this.sourceId,
    required this.title,
    required this.level,
    required this.author,
    required this.illustrator,
    this.narrator,
    required this.license,
    required this.sourceUrl,
    required this.markdownUrl,
    required this.bundled,
    required this.sectionCount,
    this.sectionAudioBundled = false,
    this.audioDownloaded = false,
    this.textBytes = 0,
  });

  final String uid;
  final StoryProvider provider;
  final String sourceId;
  final String title;
  final String level;
  final String author;
  final String illustrator;
  final String? narrator;
  final StoryLicense license;
  final String sourceUrl;
  final String markdownUrl;
  final bool bundled;
  final int sectionCount;
  final bool sectionAudioBundled;
  final bool audioDownloaded;
  final int textBytes;

  /// Full attribution string for CC BY / CC BY-NC / CC BY-NC-SA compliance.
  String get attributionSummary {
    final parts = <String>[
      '"$title"',
      if (author.isNotEmpty) 'by $author',
      if (illustrator.isNotEmpty) 'illustrated by $illustrator',
      if (narrator != null && narrator!.isNotEmpty) 'read by $narrator',
      license.code,
      provider.displayName,
    ];
    return parts.join(' • ');
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'provider': provider.wireName,
    'sourceId': sourceId,
    'title': title,
    'level': level,
    'author': author,
    'illustrator': illustrator,
    if (narrator != null) 'narrator': narrator,
    'license': license.toJson(),
    'sourceUrl': sourceUrl,
    'markdownUrl': markdownUrl,
    'bundled': bundled,
    'sectionCount': sectionCount,
    'sectionAudioBundled': sectionAudioBundled,
    'audioDownloaded': audioDownloaded,
  };

  factory StorySummary.fromJson(Map<String, dynamic> json) => StorySummary(
    uid: json['uid'] as String,
    provider: StoryProvider.fromWireName(json['provider'] as String),
    sourceId: json['sourceId'] as String,
    title: json['title'] as String,
    level: (json['level'] as String?) ?? '',
    author: (json['author'] as String?) ?? '',
    illustrator: (json['illustrator'] as String?) ?? '',
    narrator: json['narrator'] as String?,
    license: StoryLicense.fromJson(json['license'] as Map<String, dynamic>),
    sourceUrl: json['sourceUrl'] as String,
    markdownUrl: json['markdownUrl'] as String,
    bundled: (json['bundled'] as bool?) ?? false,
    sectionCount: (json['sectionCount'] as num).toInt(),
    sectionAudioBundled: (json['sectionAudioBundled'] as bool?) ?? false,
    audioDownloaded: (json['audioDownloaded'] as bool?) ?? false,
  );
}

final class StoryContent {
  const StoryContent({required this.summary, required this.sections});

  final StorySummary summary;
  final List<StorySection> sections;
}

/// Token produced by the story tokenizer. Concatenating [text] of all tokens in
/// order exactly reproduces the original paragraph, preserving spaces and
/// punctuation. Only [isWord] tokens are tappable vocabulary items.
final class StoryToken {
  const StoryToken({
    required this.id,
    required this.index,
    required this.text,
    required this.isWord,
    required this.sentenceIndex,
    required this.startChar,
    required this.endChar,
    this.lemmaId,
    this.lemma,
    this.expressionId,
    this.expressionText,
    this.candidateLemmaIds = const [],
  });

  final String id;
  final int index;
  final String text;
  final bool isWord;
  final int sentenceIndex;
  final int startChar;
  final int endChar;

  /// Canonical Openjam `words.id` of the resolved lemma (null if unlinked).
  final String? lemmaId;

  /// Canonical English lemma spelling (e.g. `go` for `went`).
  final String? lemma;

  final String? expressionId;
  final String? expressionText;

  /// All candidate lemma IDs supplied by Openjam `word_forms` (e.g. `better`
  /// maps to both `good` and `well`), sorted by frequency so disambiguation UI
  /// can offer alternatives without guessing stems.
  final List<String> candidateLemmaIds;

  /// Effective lemma ID used for vocabulary-status coloring.
  String? get effectiveLemmaId => lemmaId;

  StoryToken copyWith({
    String? lemmaId,
    String? lemma,
    String? expressionId,
    String? expressionText,
    List<String>? candidateLemmaIds,
  }) {
    return StoryToken(
      id: id,
      index: index,
      text: text,
      isWord: isWord,
      sentenceIndex: sentenceIndex,
      startChar: startChar,
      endChar: endChar,
      lemmaId: lemmaId ?? this.lemmaId,
      lemma: lemma ?? this.lemma,
      expressionId: expressionId ?? this.expressionId,
      expressionText: expressionText ?? this.expressionText,
      candidateLemmaIds: candidateLemmaIds ?? this.candidateLemmaIds,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'index': index,
    'text': text,
    'isWord': isWord,
    'sentenceIndex': sentenceIndex,
    'startChar': startChar,
    'endChar': endChar,
    if (lemmaId != null) 'lemmaId': lemmaId,
    if (lemma != null) 'lemma': lemma,
    if (expressionId != null) 'expressionId': expressionId,
    if (expressionText != null) 'expressionText': expressionText,
    if (candidateLemmaIds.isNotEmpty) 'candidateLemmaIds': candidateLemmaIds,
  };

  factory StoryToken.fromJson(Map<String, dynamic> json) => StoryToken(
    id: json['id'] as String,
    index: (json['index'] as num).toInt(),
    text: json['text'] as String,
    isWord: (json['isWord'] as bool?) ?? false,
    sentenceIndex: (json['sentenceIndex'] as num?)?.toInt() ?? 0,
    startChar: (json['startChar'] as num?)?.toInt() ?? 0,
    endChar: (json['endChar'] as num?)?.toInt() ?? 0,
    lemmaId: json['lemmaId'] as String?,
    lemma: json['lemma'] as String?,
    expressionId: json['expressionId'] as String?,
    expressionText: json['expressionText'] as String?,
    candidateLemmaIds:
        (json['candidateLemmaIds'] as List<dynamic>?)?.cast<String>() ??
        const [],
  );
}
