import 'package:flutter/foundation.dart' show kIsWeb;

import '../../books/domain/entities/book_models.dart';
import '../../books/domain/services/book_text_source_resolver.dart';
import '../../books/domain/services/reviewed_classic.dart';
import '../../story_reader/domain/entities/story_models.dart';
import 'reading_position.dart';
import 'reviewed_edition.dart';

enum CatalogSource { gutenberg, librivox, standard, lida, canada, global }

/// All user-visible shelves and search results share the same audience and
/// rights gate. A reading style never changes the current game world.
class CatalogPolicy {
  const CatalogPolicy({required this.children, this.usPublicDomain = false});
  final bool children;
  final bool usPublicDomain;
  static const adultOrder = [
    CatalogSource.gutenberg,
    CatalogSource.librivox,
    CatalogSource.standard,
    CatalogSource.lida,
    CatalogSource.canada,
  ];
  static const childrenOrder = [
    CatalogSource.canada,
    CatalogSource.lida,
    CatalogSource.global,
    CatalogSource.gutenberg,
    CatalogSource.librivox,
  ];
  List<CatalogSource> get order => children ? childrenOrder : adultOrder;

  static final _source = RegExp(
    r'https?://|www\.|project gutenberg|gutendex|librivox|standard ebooks|storybooks? canada|lida stories|global storybooks',
    caseSensitive: false,
  );
  static bool isUnbranded(String value) => !_source.hasMatch(value);

  bool permits(LibraryItem item) {
    if (!isUnbranded(item.title) || !isUnbranded(item.author)) return false;
    if (!order.contains(item.source)) return false;
    if (item.story != null) {
      return item.edition != null &&
          item.story!.license.canBundleInApk &&
          (!children || item.edition!.children);
    }
    if (children && !ReviewedClassic.permits(item.book!)) return false;
    if (!item.savedText &&
        item.source == CatalogSource.gutenberg &&
        !BookTextSourceResolver.available) {
      return false;
    }
    // A user's previous local copy stays readable. No new acquisition in an
    // unknown territory or on an unverified license.
    return item.savedText || usPublicDomain && item.licensedBook;
  }

  List<LibraryItem> rank(Iterable<LibraryItem> input) {
    final byEdition = <String, LibraryItem>{};
    for (final source in order) {
      for (final item in input) {
        if (item.source != source || !permits(item)) continue;
        final key = item.canonical;
        final previous = byEdition[key];
        if (previous == null || item.downloaded && !previous.downloaded) {
          byEdition[key] = item;
        }
      }
    }
    return byEdition.values.toList();
  }
}

class LibraryItem {
  const LibraryItem.story(
    ReviewedEdition reviewed, {
    StorySummary? local,
    this.hasPersian = false,
    this.audioComplete = false,
    this.extraBytes = 0,
    this.sourceOverride,
  }) : edition = reviewed,
       _saved = local,
       book = null;
  const LibraryItem.book(MatchedBook value, {this.sourceOverride})
    : book = value,
      edition = null,
      _saved = null,
      hasPersian = false,
      audioComplete = false,
      extraBytes = 0;

  final MatchedBook? book;
  final ReviewedEdition? edition;
  final StorySummary? _saved;
  final CatalogSource? sourceOverride;
  final bool hasPersian;
  final bool audioComplete;
  final int extraBytes;
  StorySummary? get story => edition?.summary;
  CatalogSource get source =>
      sourceOverride ??
      (story != null
          ? (story!.provider == StoryProvider.lida
                ? CatalogSource.lida
                : CatalogSource.canada)
          : book!.uid.startsWith('se:')
          ? CatalogSource.standard
          : book!.gutenbergId != null
          ? CatalogSource.gutenberg
          : CatalogSource.librivox);
  String get uid => book?.uid ?? story!.uid;
  String get canonical =>
      edition?.english.digest ??
      (book!.gutenbergId != null ? 'g:${book!.gutenbergId}' : uid);
  String get title => book?.title ?? story!.title;
  // Corporate source credits are kept intact on the edition rights page.
  String get author {
    final byline = book?.authorLine ?? story!.author;
    return byline.startsWith('LIDA ') ? '' : byline;
  }

  String get level => story?.level ?? '';
  String get genre =>
      edition?.genre ??
      book?.subjects.where(CatalogPolicy.isUnbranded).firstOrNull ??
      '';
  bool get included => edition?.included == true;
  bool get savedText => _saved != null || book?.textDownloaded == true;
  bool get canRecord =>
      edition?.clips.isNotEmpty == true &&
      (!kIsWeb || story?.provider != StoryProvider.lida || audioComplete);
  bool get savedAudio => canRecord && audioComplete;
  bool get downloaded =>
      savedText || extraBytes > 0 || book?.downloaded == true;
  bool get licensedBook =>
      book != null &&
      (book!.gutenbergId != null &&
              book!.legal.licenseVerificationStatus ==
                  BookLicenseStatus.verifiedPublicDomain ||
          source == CatalogSource.standard &&
              book!.legal.licenseVerificationStatus ==
                  BookLicenseStatus.sourceDeclaredPublicDomain);
  int get storedBytes =>
      (_saved?.textBytes ?? 0) + (book?.storedBytes ?? 0) + extraBytes;
  int get audioBytes => edition?.clips.fold<int>(0, (n, c) => n + c.bytes) ?? 0;
  int get durationMs =>
      canRecord ? edition!.clips.fold<int>(0, (n, c) => n + c.durationMs) : 0;
  List<LibriVoxChapter> get chapters =>
      book?.chapters.where((c) => c.hasText).toList() ?? const [];
  int get partCount => story?.sectionCount ?? chapters.length;
  int numberAt(int index) => story != null ? index : chapters[index].number;
  double fraction(ReadingPosition p) {
    if (p.completed) return 1;
    // A verified recording can have very different section lengths. Use
    // the same timeline as the player without changing legacy read cursors.
    final clips = edition?.clips;
    if (p.activity == Activity.listen &&
        p.mode == NarrationMode.recording &&
        p.durationMs > 0 &&
        clips != null &&
        clips.length == partCount &&
        clips.elementAtOrNull(p.part)?.durationMs == p.durationMs &&
        durationMs > 0) {
      final before = clips
          .take(p.part)
          .fold<int>(0, (n, c) => n + c.durationMs);
      return ((before + p.milliseconds.clamp(0, p.durationMs)) / durationMs)
          .clamp(0, 1);
    }
    final index = story == null
        ? chapters.indexWhere((c) => c.number == p.part)
        : p.part;
    return partCount == 0 ? 0 : ((index + p.fraction) / partCount).clamp(0, 1);
  }

  bool matches(String query) => [
    title,
    author,
    level,
    genre,
    ...?book?.subjects,
  ].any((s) => s.toLowerCase().contains(query.toLowerCase().trim()));
}
