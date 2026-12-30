import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show compute, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../../library/data/download_request.dart';
import '../../../library/domain/download_control.dart';
import '../../../story_reader/domain/entities/story_models.dart';
import '../../../story_reader/domain/services/story_lemma_resolver.dart';
import '../../../story_reader/domain/services/story_tokenizer.dart';
import '../../domain/entities/book_models.dart';
import '../../domain/repositories/book_repository.dart';
import '../../domain/services/book_matcher.dart';
import '../../domain/services/book_text_parser.dart';
import '../../domain/services/book_text_source_resolver.dart';
import '../../domain/services/reviewed_classic.dart';
import '../datasources/book_local_data_source.dart';
import '../datasources/gutenberg_api.dart';
import '../datasources/librivox_api.dart';

/// Real book catalog + chapter playback repository.
///
/// - Never bundles hardcoded catalog data: searches go to live LibriVox API
///   and Gutendex (third-party) / official Project Gutenberg OPDS.
/// - Catalog metadata is cached in SQLite to avoid excessive API requests.
/// - Book text and chapter MP3s are downloaded ONLY on explicit user action,
///   stored locally and available offline afterward.
final class BookRepositoryImpl implements BookRepository {
  BookRepositoryImpl({
    required BookLocalDataSource local,
    required LibriVoxApi librivox,
    required GutendexClient gutendex,
    required GutenbergOpdsClient opds,
    required Future<StoryLemmaResolver> Function() resolverProvider,
    required Future<Directory> Function() audioDirectoryProvider,
    http.Client? httpClient,
    BookMatcher matcher = const BookMatcher(),
  }) : _local = local,
       _librivox = librivox,
       _gutendex = gutendex,
       _opds = opds,
       _resolverProvider = resolverProvider,
       _audioDirProvider = audioDirectoryProvider,
       _http = httpClient ?? http.Client(),
       _matcher = matcher;

  final BookLocalDataSource _local;
  final LibriVoxApi _librivox;
  final GutendexClient _gutendex;
  final GutenbergOpdsClient _opds;
  final Future<StoryLemmaResolver> Function() _resolverProvider;
  final Future<Directory> Function() _audioDirProvider;
  final http.Client _http;
  final BookMatcher _matcher;
  static const StoryTokenizer _tokenizer = StoryTokenizer();

  final _pending = <String, Future<List<MatchedBook>>>{};

  @override
  Future<List<MatchedBook>> discover({bool refresh = false}) =>
      _online('', null, !refresh);

  @override
  Future<List<MatchedBook>> search(
    String query, {
    String? nextGutenbergUrl,
    bool useCache = true,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return _local.listBooks();
    return _online(q, nextGutenbergUrl, useCache);
  }

  Future<List<MatchedBook>> _online(String query, String? next, bool cache) {
    final key = '${query.toLowerCase()}|$next';
    return _pending.putIfAbsent(
      key,
      () => _lookup(query, next, cache).whenComplete(() {
        _pending.remove(key);
      }),
    );
  }

  Future<List<MatchedBook>> _lookup(
    String q,
    String? nextGutenbergUrl,
    bool useCache,
  ) async {
    final cacheKey =
        'search-v2:${q.toLowerCase()}:${nextGutenbergUrl ?? 'page1'}';
    if (useCache && nextGutenbergUrl == null) {
      final cachedRaw = await _local.getCachedApiResponse(cacheKey);
      if (cachedRaw != null) {
        final uids = (json.decode(cachedRaw) as List<dynamic>)
            .map((e) => e.toString())
            .toList();
        final localBooks = await _local.listBooks();
        final byUid = {for (final b in localBooks) b.uid: b};
        if (uids.isNotEmpty && uids.every(byUid.containsKey)) {
          return [for (final uid in uids) byUid[uid]!];
        }
      }
    }

    // Live LibriVox + live Gutenberg catalog queries (independent sources).
    var audioFailed = false;
    var textFailed = false;
    Future<List<LibriVoxAudiobook>> fetchLibrivox() async {
      try {
        var books = await _librivox.searchAudiobooks(
          title: q,
          limit: 30,
          extended: true,
          coverart: true,
        );
        if (books.isEmpty && q.isNotEmpty) {
          books = await _librivox.searchAudiobooks(
            author: q,
            limit: 30,
            extended: true,
            coverart: true,
          );
        }
        return books
            .where(
              (b) =>
                  b.language?.toLowerCase() == 'english' ||
                  b.language?.toLowerCase() == 'en',
            )
            .toList();
      } catch (_) {
        audioFailed = true;
        return const [];
      }
    }

    Future<CatalogPage<GutenbergBook>> fetchGutenberg() async {
      try {
        final page = nextGutenbergUrl != null
            ? await _gutendex.search(q, nextUrl: nextGutenbergUrl)
            : await _gutendex.search(q, language: 'en');
        if (page.items.isNotEmpty) return page;
      } catch (_) {
        textFailed = true;
      }
      // OPDS requires a contact user-agent. Web browsers cannot set it.
      if (kIsWeb || q.isEmpty) {
        return const CatalogPage<GutenbergBook>(items: []);
      }
      try {
        final page = await _opds.search(q, nextUrl: nextGutenbergUrl);
        textFailed = false;
        return page;
      } catch (_) {
        return const CatalogPage<GutenbergBook>(items: []);
      }
    }

    final results = await Future.wait([fetchLibrivox(), fetchGutenberg()]);
    final lvBooks = results[0] as List<LibriVoxAudiobook>;
    final gdPage = results[1] as CatalogPage<GutenbergBook>;

    if (textFailed && (audioFailed || gdPage.items.isEmpty)) {
      throw const HttpException('Catalog unavailable');
    }
    final matched = <MatchedBook>[];
    final usedLibrivox = <String>{};
    for (final gb in gdPage.items) {
      BookMatchResult? best;
      LibriVoxAudiobook? bestLv;
      for (final lv in lvBooks) {
        final r = _matcher.match(gutenberg: gb, librivox: lv);
        // Text-source IDs establish edition provenance, never audio boundaries.
        if (r.matchedByTextSource && !usedLibrivox.contains(lv.id)) {
          if (best == null || r.score > best.score) {
            best = r;
            bestLv = lv;
          }
        }
      }
      if (best != null && bestLv != null) {
        usedLibrivox.add(bestLv.id);
        matched.add(
          _buildMatched(gutenberg: gb, librivox: bestLv, result: best),
        );
      } else {
        matched.add(_buildMatched(gutenberg: gb, result: null));
      }
    }
    // An unmatched recording supplies neither cleared text nor verified boundaries.
    matched.removeWhere(
      (b) =>
          b.legal.licenseVerificationStatus !=
              BookLicenseStatus.verifiedPublicDomain ||
          b.gutenbergId == null ||
          b.gutenbergId == ReviewedClassic.id ||
          b.gutenbergBook?.copyright != false ||
          !(b.gutenbergBook?.languages.contains('en') ?? false),
    );
    await _local.saveMatchedBooks(matched);
    await _local.cacheApiResponse(
      cacheKey,
      provider: 'LibriVox + Gutendex/OPDS',
      payloadJson: json.encode([for (final b in matched) b.uid]),
    );
    final localBooks = await _local.listBooks();
    final byUid = {for (final b in localBooks) b.uid: b};
    return [
      for (final m in matched)
        if (byUid.containsKey(m.uid)) byUid[m.uid]!,
    ];
  }

  MatchedBook _buildMatched({
    GutenbergBook? gutenberg,
    LibriVoxAudiobook? librivox,
    BookMatchResult? result,
  }) {
    final gid = gutenberg?.id ?? result?.gutenbergIdFromTextSource;
    final lid = librivox?.id;
    final uid = gid != null && lid != null
        ? 'g:$gid|l:$lid'
        : (gid != null ? 'g:$gid' : 'l:$lid');
    final providers = <String>[
      if (gutenberg != null) gutenberg.sourceProvider,
      if (librivox != null) 'LibriVox API',
    ];
    final license = gutenberg == null
        ? (librivox?.licenseStatus ?? BookLicenseStatus.unverifiedNeedsCheck)
        : (gutenberg.copyright == false
              ? BookLicenseStatus.verifiedPublicDomain
              : (librivox?.licenseStatus ?? gutenberg.licenseStatus));
    final legal = BookLegalMetadata(
      sourceProviders: providers,
      originalTitle: gutenberg?.title ?? librivox?.title ?? '',
      author: gutenberg?.authorLine ?? librivox?.authorLine ?? '',
      reader: librivox?.readerLine ?? '',
      recordingUrl: librivox?.urlLibrivox ?? '',
      sourceTextUrl:
          librivox?.urlTextSource ??
          gutenberg?.epubUrl ??
          gutenberg?.htmlUrl ??
          gutenberg?.textUrl ??
          '',
      copyrightStatus:
          gutenberg?.copyrightStatus ??
          (librivox?.copyrightYear != null
              ? 'Source text copyright year ${librivox?.copyrightYear} — verify public-domain status'
              : 'Copyright status not declared by catalog'),
      attribution: [
        if (librivox != null) librivox.attribution,
        if (gutenberg != null) gutenberg.attribution,
      ].join('\n'),
      licenseVerificationStatus: license,
      coverUrl: gutenberg?.coverUrl ?? librivox?.coverThumbnailUrl ?? '',
    );
    return MatchedBook(
      uid: uid,
      gutenbergId: gid,
      librivoxId: lid,
      gutenbergBook: gutenberg,
      librivoxBook: librivox,
      chapters: librivox?.chapters ?? const [],
      score: result?.score ?? 0,
      matchReasons:
          result?.reasons ??
          (gutenberg != null && librivox == null
              ? ['Gutenberg text only — no LibriVox recording matched']
              : ['LibriVox recording only — no Gutenberg text matched']),
      editionWarning: result?.editionWarning,
      matchedByTextSource: result?.matchedByTextSource ?? false,
      chapterCompatibilityScore: result?.chapterCompatibilityScore,
      legal: legal,
      description: gutenberg?.description
          ?.replaceAll(RegExp(r'<[^>]+>'), ' ')
          .trim(),
      subjects: gutenberg?.subjects ?? const [],
    );
  }

  @override
  Future<List<MatchedBook>> getDownloadedBooks() =>
      _local.listBooks(downloadedOnly: true);

  @override
  Future<MatchedBook?> getBook(String uid) => _local.getBook(uid);

  static const _textSourceResolver = BookTextSourceResolver();

  @override
  Future<MatchedBook> downloadBookText(
    String uid, {
    void Function(double)? onProgress,
    DownloadControl? control,
  }) async {
    final book = await _local.getBook(uid);
    if (book == null) throw StateError('Missing edition');
    if (book.textDownloaded && await _local.hasChapterTexts(uid)) {
      onProgress?.call(1);
      return book;
    }
    final gid = book.gutenbergId;
    final standard =
        book.uid.startsWith('se:') &&
        book.legal.licenseVerificationStatus ==
            BookLicenseStatus.sourceDeclaredPublicDomain;
    if (!standard &&
        (gid == null ||
            !RegExp(r'^\d+$').hasMatch(gid) ||
            book.legal.licenseVerificationStatus !=
                BookLicenseStatus.verifiedPublicDomain)) {
      throw const FormatException('No verified text rights');
    }
    // The public website is not a bulk download API. Only the approved
    // mirror is used, sequentially, and only after a user action.
    final reviewed = ReviewedClassic.permits(book);
    if (!standard && !BookTextSourceResolver.available) {
      throw const HttpException('No approved web mirror');
    }
    final candidates = standard
        ? [
            BookTextDownloadCandidate(
              url: book.legal.sourceTextUrl,
              format: 'epub',
            ),
          ]
        : _textSourceResolver
              .candidates(gutenbergId: gid)
              .where(
                (e) =>
                    Uri.parse(e.url).origin ==
                        BookTextSourceResolver.pglafOrigin &&
                    (!reviewed || e.format == 'txt'),
              )
              .toList();
    candidates.sort(
      (a, b) => a.format == 'txt'
          ? -1
          : b.format == 'txt'
          ? 1
          : 0,
    );
    for (final option in candidates) {
      control?.check();
      List<BookTextSection> parts;
      try {
        final bytes = await fetchBytes(
          _http,
          Uri.parse(
            standard
                ? option.url
                : BookTextSourceResolver.downloadUrl(option.url),
          ),
          limit: 20 * 1024 * 1024,
          control: control,
        );
        control?.check();
        final parsed = reviewed
            ? [ReviewedClassic.section(bytes)]
            : await compute(_parsePayload, (bytes, option.format));
        parts = parsed.where((part) {
          final heading = part.title?.toLowerCase() ?? '';
          return part.text.trim().isNotEmpty &&
              !heading.contains('gutenberg') &&
              !heading.contains('colophon') &&
              !heading.contains('imprint') &&
              !heading.contains('uncopyright') &&
              !heading.contains('contents');
        }).toList();
        if (parts.isEmpty) continue;
      } catch (_) {
        control?.check();
        continue;
      }
      onProgress?.call(.85);
      await _local.storeText(
        uid,
        parts,
        reviewed ? ReviewedClassic.format : option.format,
        check: control?.check,
      );
      onProgress?.call(1);
      return (await _local.getBook(uid))!;
    }
    throw const HttpException('No downloadable text');
  }

  final _chapters = <(String, int), Future<List<StoryToken>>>{};
  int _request = 0;

  @override
  Future<List<StoryToken>> getChapterTokens(
    String uid,
    int chapterNumber,
  ) async {
    final request = ++_request;
    final tokens = await _load(uid, chapterNumber);
    if (tokens.isNotEmpty && request == _request) {
      unawaited(_prepare(uid, chapterNumber + 1, request));
    }
    return tokens;
  }

  // Both narration and reading share the same SQLite token cache. Give the
  // current page the first frame, and skip stale work during rapid navigation.
  Future<void> _prepare(String uid, int number, int request) async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 180));
      if (request != _request || !await _local.needsPreparation(uid, number)) {
        return;
      }
      if (request == _request) await _load(uid, number);
    } catch (_) {
      // Normal chapter access will retry and surface persistent errors.
    }
  }

  Future<List<StoryToken>> _load(String uid, int number) {
    final key = (uid, number);
    return _chapters.putIfAbsent(
      key,
      () => _readChapter(uid, number).whenComplete(() {
        _chapters.remove(key);
      }),
    );
  }

  Future<List<StoryToken>> _readChapter(String uid, int chapterNumber) async {
    final cached = await _local.getChapterTokensJson(uid, chapterNumber);
    if (cached != null) {
      return (json.decode(cached) as List<dynamic>)
          .map((e) => StoryToken.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    final text = await _local.getChapterText(uid, chapterNumber);
    if (text == null || text.isEmpty) return const [];
    final resolver = await _resolverProvider();
    final tokens = resolver.resolveSection(
      _tokenizer.tokenize(text, sectionId: 'c$chapterNumber'),
    );
    await _local.updateChapterTokens(
      bookUid: uid,
      chapterNumber: chapterNumber,
      expectedText: text,
      tokensJson: json.encode([for (final t in tokens) t.toJson()]),
    );
    return tokens;
  }

  @override
  Future<void> downloadChapterAudio(
    String uid,
    int chapterNumber, {
    void Function(double progress)? onProgress,
    DownloadControl? control,
  }) async {
    control?.check();
    if (kIsWeb) {
      // Browsers cannot persist downloaded MP3 files for offline playback;
      // chapters still stream directly from LibriVox.
      throw UnsupportedError(
        'Offline audio downloads are not available on the web. '
        'Use streaming playback instead.',
      );
    }
    var book = await _local.getBook(uid);
    if (book == null) throw StateError('Book not found: $uid');

    LibriVoxChapter? findChapter(MatchedBook b) =>
        b.chapters.where((c) => c.number == chapterNumber).firstOrNull;

    var chapter = findChapter(book);
    // Lazy-hydrate chapter tracks from LibriVox audiotracks if missing or empty.
    if ((chapter == null || chapter.listenUrl.isEmpty) &&
        book.librivoxId != null) {
      final tracks = await _librivox.getAudiotracks(book.librivoxId!);
      if (tracks.isNotEmpty) {
        await _local.saveChapters(uid, tracks);
        book = (await _local.getBook(uid))!;
        chapter = findChapter(book);
      }
    }
    if (chapter == null || chapter.listenUrl.isEmpty) {
      throw UnsupportedError(
        'No recording track available for chapter $chapterNumber',
      );
    }

    if (chapter.isDownloaded &&
        _hasValidMp3Head(File(chapter.localAudioPath!))) {
      onProgress?.call(1);
      return;
    }
    final baseDir = await _audioDirProvider();
    final safeUid = uid.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final dir = Directory(p.join(baseDir.path, 'book_audio', safeUid));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final partFile = File(p.join(dir.path, 'c$chapterNumber.mp3.part'));
    final finalFile = File(p.join(dir.path, 'c$chapterNumber.mp3'));

    var partial = partFile.existsSync() ? partFile.lengthSync() : 0;
    if (partial > 0 && !_hasValidMp3Head(partFile)) {
      partial = 0; // Corrupt header: start fresh (FileMode.write truncates).
    }

    final req = http.AbortableRequest(
      'GET',
      Uri.parse(chapter.listenUrl),
      abortTrigger: control?.aborted,
    );
    req.headers['Accept'] = 'audio/mpeg, audio/*, */*';
    if (partial > 0) {
      req.headers['Range'] = 'bytes=$partial-';
    }
    final resp = await _http.send(req).timeout(const Duration(seconds: 30));

    // Server says requested byte range is unsatisfiable: partial file may
    // already be the complete audio -> validate and promote it.
    if (resp.statusCode == 416 && partial > 0) {
      await resp.stream.drain<void>();
      if (resp.headers['content-range'] != 'bytes */$partial') {
        await partFile.delete();
        throw const HttpException('Unverified partial audio size');
      }
      control?.check();
      await _finalizePartFile(partFile, finalFile, uid, chapterNumber);
      onProgress?.call(1.0);
      return;
    }

    int? expectedTotalBytes;
    if (partial > 0 && resp.statusCode == 206) {
      // Verify Content-Range starts exactly at our resume offset.
      final cr = resp.headers['content-range'] ?? '';
      final m = RegExp(r'bytes (\d+)-(\d+)/(\d+|\*)').firstMatch(cr);
      if (m != null && int.parse(m.group(1)!) == partial) {
        final end = int.parse(m.group(2)!);
        if (m.group(3) != '*') {
          expectedTotalBytes = int.parse(m.group(3)!);
        } else {
          expectedTotalBytes = partial + (end - partial + 1);
        }
      } else {
        await resp.stream.drain<void>();
        await partFile.delete();
        throw const HttpException('Mismatched byte range');
      }
    } else if (resp.statusCode == 200) {
      partial = 0;
      expectedTotalBytes = resp.contentLength;
    } else {
      await resp.stream.drain<void>();
      throw HttpException('Chapter audio HTTP ${resp.statusCode}');
    }

    var received = 0;
    var lastReported = -1.0;
    var lastReportTime = DateTime.fromMillisecondsSinceEpoch(0);
    final sink = partFile.openWrite(
      mode: partial > 0 ? FileMode.append : FileMode.write,
    );
    try {
      await for (final chunk in resp.stream.timeout(
        const Duration(seconds: 30),
      )) {
        control?.check();
        sink.add(chunk);
        received += chunk.length;
        final done = partial + received;
        control?.onBytes?.call(done, expectedTotalBytes);
        if (expectedTotalBytes != null && expectedTotalBytes > 0) {
          final frac = (done / expectedTotalBytes).clamp(0.0, 0.99);
          final now = DateTime.now();
          if (frac - lastReported >= 0.01 ||
              now.difference(lastReportTime) >=
                  const Duration(milliseconds: 250)) {
            lastReported = frac;
            lastReportTime = now;
            onProgress?.call(frac);
          }
        } else {
          onProgress?.call(0.5);
        }
      }
    } finally {
      await sink.close();
    }

    final doneBytes = partFile.lengthSync();
    control?.check();
    if (expectedTotalBytes != null && doneBytes != expectedTotalBytes) {
      // Keep `.part` so the next tap resumes from `doneBytes`.
      throw HttpException(
        'Incomplete audio download ($doneBytes/$expectedTotalBytes bytes)',
      );
    }
    await _finalizePartFile(partFile, finalFile, uid, chapterNumber);
    onProgress?.call(1.0);
  }

  static bool _hasValidMp3Head(File file) {
    if (!file.existsSync()) return false;
    final raf = file.openSync(mode: FileMode.read);
    try {
      final len = raf.lengthSync();
      if (len < 1000) return false;
      final data = raf.readSync(4);
      return data.length == 4 && _looksLikeMp3Head(data);
    } finally {
      raf.closeSync();
    }
  }

  Future<void> _finalizePartFile(
    File partFile,
    File finalFile,
    String uid,
    int chapterNumber,
  ) async {
    if (!_hasValidMp3Head(partFile)) {
      // Remove invalid data so a corrupt file never loops forever.
      if (partFile.existsSync()) partFile.deleteSync();
      throw const FormatException('Downloaded file is not a valid MP3 stream');
    }
    final doneBytes = partFile.lengthSync();
    if (finalFile.existsSync()) finalFile.deleteSync();
    partFile.renameSync(finalFile.path);
    await _local.updateChapterAudio(
      bookUid: uid,
      chapterNumber: chapterNumber,
      localPath: finalFile.path,
      downloadedBytes: doneBytes,
    );
  }

  static bool _looksLikeMp3Head(List<int> b) {
    if (b.length < 3) return false;
    final hasId3 = b[0] == 0x49 && b[1] == 0x44 && b[2] == 0x33;
    final hasSync = b[0] == 0xFF && (b[1] & 0xE0) == 0xE0;
    return hasId3 || hasSync;
  }

  @override
  Future<void> savePlaybackPosition(
    String uid,
    int chapterNumber,
    int positionMs,
  ) => _local.updateChapterPosition(
    bookUid: uid,
    chapterNumber: chapterNumber,
    positionMs: positionMs < 0 ? 0 : positionMs,
  );

  @override
  Future<void> deleteBook(String uid) {
    ++_request;
    return _local.deleteBook(uid);
  }

  @override
  Future<void> deleteAllDownloadedBooks() async {
    ++_request;
    for (final b in await _local.listBooks(downloadedOnly: true)) {
      await _local.deleteBook(b.uid);
    }
  }
}

List<BookTextSection> _parsePayload((List<int>, String) data) =>
    _parseBookBytes(data.$1, data.$2);

/// Parses a downloaded text payload with the appropriate parser. Runs once on
/// the winning mirror candidate only.
List<BookTextSection> _parseBookBytes(List<int> bytes, String format) {
  const parser = BookTextParser();
  switch (format) {
    case 'epub':
      return parser.parseEpub(bytes);
    case 'html':
      return parser.parseHtml(utf8.decode(bytes, allowMalformed: true));
    default:
      final text = utf8.decode(bytes, allowMalformed: true);
      final trimmed = text.trimLeft().toLowerCase();
      if (trimmed.startsWith('<html') || trimmed.startsWith('<!doctype html')) {
        return parser.parseHtml(text);
      }
      return parser.parsePlainText(text);
  }
}
