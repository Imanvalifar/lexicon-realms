/// Domain models for real books (Project Gutenberg via Gutendex / official OPDS)
/// and audiobooks (LibriVox), plus their legally-aware matching.
///
/// IDs from the two catalogs are always kept separate: [GutenbergBook.id] and
/// [LibriVoxAudiobook.id] are never conflated.
library;

enum BookLicenseStatus {
  verifiedPublicDomain('Verified public domain (Gutenberg copyright=false)'),
  sourceDeclaredPublicDomain('Public domain declared by source'),
  unverifiedNeedsCheck('Unverified — inspect source license'),
  thirdPartyTextCheckRequired(
    'Third-party source text — license must be checked',
  );

  const BookLicenseStatus(this.label);
  final String label;
}

class BookAuthor {
  const BookAuthor({
    required this.name,
    this.id,
    this.firstName,
    this.lastName,
    this.birthYear,
    this.deathYear,
  });

  final String name;
  final String? id;
  final String? firstName;
  final String? lastName;
  final int? birthYear;
  final int? deathYear;

  String get displayName {
    if (firstName != null && lastName != null && firstName!.isNotEmpty) {
      return '$firstName $lastName'.trim();
    }
    return name.trim();
  }

  /// Surname in both "Carroll, Lewis" and "Lewis Carroll" / first+last forms.
  String get surname {
    final ln = lastName?.trim();
    if (ln != null && ln.isNotEmpty) return ln.toLowerCase();
    if (name.contains(',')) return name.split(',').first.trim().toLowerCase();
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? '' : parts.last.toLowerCase();
  }

  factory BookAuthor.fromJson(Map<String, dynamic> json) => BookAuthor(
    name:
        (json['name'] as String?) ??
        [
          json['first_name'],
          json['last_name'],
        ].whereType<String>().join(' ').trim(),
    id: json['id']?.toString(),
    firstName: json['first_name'] as String?,
    lastName: json['last_name'] as String?,
    birthYear: (json['birth_year'] as num?)?.toInt(),
    deathYear: (json['death_year'] as num?)?.toInt(),
  );
}

class GutenbergBook {
  const GutenbergBook({
    required this.id,
    required this.title,
    required this.authors,
    required this.languages,
    required this.subjects,
    required this.sourceProvider,
    this.copyright,
    this.epubUrl,
    this.htmlUrl,
    this.textUrl,
    this.coverUrl,
    this.licenseStatus = BookLicenseStatus.unverifiedNeedsCheck,
    this.downloadCount,
    this.description,
  });

  /// Project Gutenberg eBook ID (e.g. "11"), always separate from LibriVox ID.
  final String id;
  final String title;
  final List<BookAuthor> authors;
  final List<String> languages;
  final List<String> subjects;
  final String sourceProvider;
  final bool? copyright;

  /// Format URLs extracted from `formats` (EPUB / HTML / plain text).
  final String? epubUrl;
  final String? htmlUrl;
  final String? textUrl;
  final String? coverUrl;
  final BookLicenseStatus licenseStatus;
  final int? downloadCount;
  final String? description;

  String get authorLine => authors.map((a) => a.displayName).join(', ');
  String get gutenbergUrl => 'https://www.gutenberg.org/ebooks/$id';

  String get copyrightStatus {
    if (copyright == false) {
      return 'Public domain in the United States (Gutenberg copyright=false)';
    }
    if (copyright == true) return 'Copyrighted — verify rights before use';
    return 'Copyright status not declared by catalog';
  }

  String get attribution =>
      '"$title" by $authorLine — Project Gutenberg eBook #$id ($gutenbergUrl); $sourceProvider metadata; $copyrightStatus';
}

class LibriVoxChapter {
  const LibriVoxChapter({
    required this.id,
    required this.number,
    required this.title,
    required this.listenUrl,
    this.language,
    this.durationSeconds,
    this.readers = const [],
    this.localAudioPath,
    this.downloadedBytes = 0,
    this.playbackPositionMs = 0,
    this.textTitle,
    this.textBytes = 0,
  });

  final String id;
  final int number;
  final String title;
  final String listenUrl;
  final String? language;
  final int? durationSeconds;
  final List<String> readers;
  final String? localAudioPath;
  final int downloadedBytes;
  final int playbackPositionMs;
  final String? textTitle;
  final int textBytes;
  bool get hasText => textBytes > 0;

  bool get isDownloaded => localAudioPath != null && localAudioPath!.isNotEmpty;

  String get readerLine => readers.join(', ');

  LibriVoxChapter copyWith({
    String? localAudioPath,
    int? downloadedBytes,
    int? playbackPositionMs,
  }) {
    return LibriVoxChapter(
      id: id,
      number: number,
      title: title,
      listenUrl: listenUrl,
      language: language,
      durationSeconds: durationSeconds,
      readers: readers,
      localAudioPath: localAudioPath ?? this.localAudioPath,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      playbackPositionMs: playbackPositionMs ?? this.playbackPositionMs,
      textTitle: textTitle,
      textBytes: textBytes,
    );
  }
}

class LibriVoxAudiobook {
  const LibriVoxAudiobook({
    required this.id,
    required this.title,
    required this.authors,
    required this.numSections,
    required this.chapters,
    this.description,
    this.urlTextSource,
    this.gutenbergIdFromTextSource,
    this.language,
    this.copyrightYear,
    this.urlLibrivox,
    this.urlIarchive,
    this.urlRss,
    this.urlZip,
    this.coverUrl,
    this.coverThumbnailUrl,
    this.readers = const [],
    this.genres = const [],
    this.totalTimeSeconds,
    this.licenseStatus = BookLicenseStatus.unverifiedNeedsCheck,
  });

  /// LibriVox project ID (e.g. "200"), always separate from Gutenberg ID.
  final String id;
  final String title;
  final String? description;
  final List<BookAuthor> authors;
  final int numSections;
  final List<LibriVoxChapter> chapters;
  final String? urlTextSource;
  final String? gutenbergIdFromTextSource;
  final String? language;
  final int? copyrightYear;
  final String? urlLibrivox;
  final String? urlIarchive;
  final String? urlRss;
  final String? urlZip;
  final String? coverUrl;
  final String? coverThumbnailUrl;
  final List<String> readers;
  final List<String> genres;
  final int? totalTimeSeconds;
  final BookLicenseStatus licenseStatus;

  String get authorLine => authors.map((a) => a.displayName).join(', ');

  String get attribution =>
      '"$title" by $authorLine, read by ${readers.isEmpty ? 'LibriVox volunteers' : readerLine} '
      '— LibriVox recording #$id (${urlLibrivox ?? 'https://librivox.org/'}); '
      'source text: ${urlTextSource ?? 'not specified'}; '
      '${licenseStatus.label}';

  String get readerLine => readers.join(', ');
}

class BookLegalMetadata {
  const BookLegalMetadata({
    required this.sourceProviders,
    required this.originalTitle,
    required this.author,
    required this.reader,
    required this.recordingUrl,
    required this.sourceTextUrl,
    required this.copyrightStatus,
    required this.attribution,
    required this.licenseVerificationStatus,
    this.coverUrl = '',
  });

  final List<String> sourceProviders;
  final String originalTitle;
  final String author;
  final String reader;
  final String recordingUrl;
  final String sourceTextUrl;
  final String copyrightStatus;
  final String attribution;
  final BookLicenseStatus licenseVerificationStatus;
  final String coverUrl;
}

class BookMatchResult {
  const BookMatchResult({
    required this.score,
    required this.reasons,
    required this.matchedByTextSource,
    this.editionWarning,
    this.chapterCompatibilityScore,
    this.gutenbergIdFromTextSource,
  });

  final double score;
  final List<String> reasons;
  final bool matchedByTextSource;
  final String? editionWarning;
  final double? chapterCompatibilityScore;
  final String? gutenbergIdFromTextSource;
}

class MatchedBook {
  const MatchedBook({
    required this.uid,
    this.gutenbergId,
    this.librivoxId,
    this.gutenbergBook,
    this.librivoxBook,
    this.chapters = const [],
    required this.score,
    required this.matchReasons,
    this.editionWarning,
    this.matchedByTextSource = false,
    this.chapterCompatibilityScore,
    required this.legal,
    this.textDownloaded = false,
    this.textFormat,
    this.downloadedAt,
    this.description,
    this.subjects = const [],
  });

  final String uid;
  final String? gutenbergId;
  final String? librivoxId;
  final GutenbergBook? gutenbergBook;
  final LibriVoxAudiobook? librivoxBook;
  final List<LibriVoxChapter> chapters;
  final double score;
  final List<String> matchReasons;
  final String? editionWarning;
  final bool matchedByTextSource;
  final double? chapterCompatibilityScore;
  final BookLegalMetadata legal;
  final bool textDownloaded;
  final String? textFormat;
  final DateTime? downloadedAt;
  final String? description;
  final List<String> subjects;
  bool get downloaded => textDownloaded || chapters.any((c) => c.isDownloaded);
  int get storedBytes =>
      chapters.fold<int>(0, (n, c) => n + c.textBytes + c.downloadedBytes);

  String get title =>
      gutenbergBook?.title ?? librivoxBook?.title ?? legal.originalTitle;
  String get authorLine =>
      gutenbergBook?.authorLine ?? librivoxBook?.authorLine ?? legal.author;
  String? get coverUrl =>
      gutenbergBook?.coverUrl ??
      librivoxBook?.coverThumbnailUrl ??
      (legal.coverUrl.isEmpty ? null : legal.coverUrl);
}

class BookTextSection {
  const BookTextSection({required this.title, required this.text});

  final String? title;
  final String text;
}

class CatalogPage<T> {
  const CatalogPage({
    required this.items,
    this.nextUrl,
    this.previousUrl,
    this.totalCount,
  });

  final List<T> items;
  final String? nextUrl;
  final String? previousUrl;
  final int? totalCount;
}
