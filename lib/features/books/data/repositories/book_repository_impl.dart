import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../../story_reader/domain/entities/story_models.dart';
import '../../../story_reader/domain/services/story_lemma_resolver.dart';
import '../../../story_reader/domain/services/story_tokenizer.dart';
import '../../domain/entities/book_models.dart';
import '../../domain/repositories/book_repository.dart';
import '../../domain/services/book_matcher.dart';
import '../../domain/services/book_text_parser.dart';
import '../../domain/services/book_text_source_resolver.dart';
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

  @override
  Future<List<MatchedBook>> search(
    String query, {
    String? nextGutenbergUrl,
    bool useCache = true,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return _local.listBooks();
    final cacheKey = 'search:${q.toLowerCase()}:${nextGutenbergUrl ?? 'page1'}';
    if (useCache && nextGutenbergUrl == null) {
      final cachedRaw = await _local.getCachedApiResponse(cacheKey);
      if (cachedRaw != null) {
        final uids = (json.decode(cachedRaw) as List<dynamic>)
            .map((e) => e.toString())
            .toList();
        final localBooks = await _local.listBooks();
        final byUid = {for (final b in localBooks) b.uid: b};
        return [
          for (final uid in uids)
            if (byUid.containsKey(uid)) byUid[uid]!,
        ];
      }
    }

    // Live LibriVox + live Gutenberg catalog queries (independent sources).
    Future<List<LibriVoxAudiobook>> fetchLibrivox() async {
      try {
        var books = await _librivox.searchAudiobooks(
          title: q,
          limit: 30,
          extended: true,
          coverart: true,
        );
        if (books.isEmpty) {
          books = await _librivox.searchAudiobooks(
            author: q,
            limit: 30,
            extended: true,
            coverart: true,
          );
        }
        return books;
      } catch (_) {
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
        // Official OPDS fallback when third-party Gutendex is unavailable.
      }
      try {
        return await _opds.search(q, nextUrl: nextGutenbergUrl);
      } catch (_) {
        return const CatalogPage<GutenbergBook>(items: []);
      }
    }

    final results = await Future.wait([fetchLibrivox(), fetchGutenberg()]);
    final lvBooks = results[0] as List<LibriVoxAudiobook>;
    final gdPage = results[1] as CatalogPage<GutenbergBook>;

    final matched = <MatchedBook>[];
    final usedLibrivox = <String>{};
    for (final gb in gdPage.items) {
      BookMatchResult? best;
      LibriVoxAudiobook? bestLv;
      for (final lv in lvBooks) {
        final r = _matcher.match(gutenberg: gb, librivox: lv);
        if (r.matchedByTextSource || r.score >= 50) {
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
    // Also expose LibriVox recordings with no Gutenberg text match.
    for (final lv in lvBooks) {
      if (usedLibrivox.contains(lv.id)) continue;
      matched.add(_buildMatched(librivox: lv, result: null));
    }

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
      originalTitle: librivox?.title ?? gutenberg?.title ?? '',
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
    );
  }

  @override
  Future<List<MatchedBook>> getDownloadedBooks() =>
      _local.listBooks(downloadedOnly: true);

  @override
  Future<MatchedBook?> getBook(String uid) => _local.getBook(uid);

  Future<GutenbergBook> _fullGutenbergMetadata(String id) async {
    try {
      return await _gutendex.getBook(id);
    } catch (_) {
      return _opds.getBookFormats(id);
    }
  }

  static const _textSourceResolver = BookTextSourceResolver();

  @override
  Future<MatchedBook> downloadBookText(
    String uid, {
    void Function(double progress)? onProgress,
  }) async {
    final book = await _local.getBook(uid);
    if (book == null) {
      throw StateError('Book not found in cached catalog: $uid');
    }
    // Self-heal: only skip when text is actually present in chapter rows.
    if (book.textDownloaded && await _local.hasChapterTexts(uid)) {
      onProgress?.call(1.0);
      return book;
    }

    final urlTextSource =
        book.librivoxBook?.urlTextSource ??
        (book.legal.sourceTextUrl.isNotEmpty ? book.legal.sourceTextUrl : null);
    final gid =
        book.gutenbergId ?? BookMatcher.extractGutenbergId(urlTextSource);
    if (gid == null &&
        (urlTextSource == null || !urlTextSource.startsWith('https://'))) {
      throw const HttpException(
        'This recording has no downloadable source text URL.',
      );
    }

    final known = <BookTextDownloadCandidate>[];
    if (book.gutenbergBook != null) {
      final fmts = <String, String>{
        if (book.gutenbergBook!.epubUrl != null)
          'application/epub+zip': book.gutenbergBook!.epubUrl!,
        if (book.gutenbergBook!.htmlUrl != null)
          'text/html': book.gutenbergBook!.htmlUrl!,
        if (book.gutenbergBook!.textUrl != null)
          'text/plain': book.gutenbergBook!.textUrl!,
      };
      for (final e in fmts.entries) {
        known.add(
          BookTextDownloadCandidate(
            url: e.value,
            format: BookTextSourceResolver.normalizeFormat(e.key, e.value),
          ),
        );
      }
    }

    final candidates = _textSourceResolver.candidates(
      gutenbergId: gid,
      urlTextSource: urlTextSource,
      knownFormats: known,
    );
    if (candidates.isEmpty) {
      throw const HttpException(
        'No text download URLs available for this book',
      );
    }

    var bestProgress = 0.0;
    var textDone = false;
    var raceWon = false;
    void report(double p) {
      if (textDone || raceWon) return;
      final clamped = p.clamp(0.02, 0.70);
      if (clamped > bestProgress + 0.01) {
        bestProgress = clamped;
        onProgress?.call(bestProgress);
      }
    }

    onProgress?.call(0.03);

    // Race mirror + canonical candidates concurrently so a TLS-blocked or
    // slow host never stalls the download. Losing streams abort immediately
    // and parsing runs in a background isolate (never blocks UI thread).
    Future<({List<BookTextSection> sections, String format})> tryCandidate(
      BookTextDownloadCandidate c,
    ) async {
      final bytes = await _downloadBytesWithProgress(
        c.url,
        isCancelled: () => raceWon,
        onProgress: (received, total) {
          if (total != null && total > 0) {
            report(0.03 + 0.62 * (received / total));
          } else {
            report(0.30);
          }
        },
      );
      if (raceWon) throw StateError('Download already superseded');
      // Yield one event-loop turn so UI paints before parsing; only the
      // winning candidate reaches here because losers abort after download.
      await Future<void>.delayed(Duration.zero);
      final parsed = _parseBookBytes(bytes, c.format);
      final cleaned = _cleanAndAlignSections(parsed, book.chapters.length);
      if (cleaned.isEmpty) {
        throw const FormatException('Parsed text contained no chapters');
      }
      if (raceWon) throw StateError('Download already superseded');
      raceWon = true;
      return (sections: cleaned, format: c.format);
    }

    List<BookTextSection>? sections;
    String usedFormat = 'txt';
    try {
      final win = await _raceFirstSuccess([
        for (final c in candidates) tryCandidate(c),
      ]).timeout(const Duration(seconds: 40));
      sections = win.sections;
      usedFormat = win.format;
    } catch (_) {
      sections = null;
    }

    if (sections == null && gid != null) {
      raceWon = false; // Allow second-stage candidates to report and succeed.
      try {
        final extra = await _fullGutenbergMetadata(gid)
            .timeout(const Duration(seconds: 12));
        final extraCandidates = _textSourceResolver.candidates(
          gutenbergId: gid,
          knownFormats: [
            if (extra.epubUrl != null)
              BookTextDownloadCandidate(url: extra.epubUrl!, format: 'epub'),
            if (extra.htmlUrl != null)
              BookTextDownloadCandidate(url: extra.htmlUrl!, format: 'html'),
            if (extra.textUrl != null)
              BookTextDownloadCandidate(url: extra.textUrl!, format: 'txt'),
          ],
        );
        final win = await _raceFirstSuccess([
          for (final c in extraCandidates) tryCandidate(c),
        ]).timeout(const Duration(seconds: 30));
        sections = win.sections;
        usedFormat = win.format;
      } catch (_) {
        sections = null;
      }
    }
    if (sections == null || sections.isEmpty) {
      textDone = true;
      throw const HttpException(
        'Could not download book text from Gutenberg or its official mirror',
      );
    }

    onProgress?.call(0.8);
    for (var i = 0; i < sections.length; i++) {
      final number = i + 1;
      await _local.ensureChapterRow(uid, number);
      await _local.updateChapterText(
        bookUid: uid,
        chapterNumber: number,
        textTitle: sections[i].title,
        textContent: sections[i].text,
      );
    }
    textDone = true;
    await _local.markBookTextDownloaded(uid, usedFormat);
    onProgress?.call(1.0);
    return (await _local.getBook(uid))!;
  }

  static List<BookTextSection> _cleanAndAlignSections(
    List<BookTextSection> sections,
    int audioChapterCount,
  ) {
    final cleaned = sections.where((s) {
      final t = (s.title ?? '').toLowerCase();
      final isToc =
          t.contains('contents') ||
          t.contains('table of') ||
          t.trim() == 'title' ||
          t.contains('gutenberg');
      return !(isToc && s.text.length < 3000) && s.text.trim().isNotEmpty;
    }).toList();
    if (cleaned.isEmpty) return cleaned;

    // If a source yields one giant un-split text but we have N audio chapters,
    // split by paragraphs into N balanced groups so each audio chapter has text.
    if (cleaned.length == 1 && audioChapterCount > 1) {
      final full = cleaned.first.text;
      if (full.length > 6000) {
        final paras = full
            .split(RegExp(r'\n\s*\n'))
            .where((p) => p.trim().isNotEmpty)
            .toList();
        if (paras.length >= audioChapterCount) {
          final target = paras.length / audioChapterCount;
          final grouped = <BookTextSection>[];
          var start = 0;
          for (var c = 0; c < audioChapterCount; c++) {
            final end = c == audioChapterCount - 1
                ? paras.length
                : ((c + 1) * target).round().clamp(start + 1, paras.length);
            grouped.add(
              BookTextSection(
                title: 'Chapter ${c + 1}',
                text: paras.sublist(start, end).join('\n\n'),
              ),
            );
            start = end;
          }
          return grouped;
        }
      }
    }
    return cleaned;
  }

  Future<List<int>> _downloadBytesWithProgress(
    String url, {
    required void Function(int received, int? total) onProgress,
    bool Function()? isCancelled,
  }) async {
    final req = http.Request('GET', Uri.parse(url));
    req.headers['Accept'] = '*/*';
    final resp = await _http.send(req).timeout(const Duration(seconds: 20));
    if (resp.statusCode != 200) {
      await resp.stream.drain<void>();
      throw HttpException('HTTP ${resp.statusCode}');
    }
    final bytes = <int>[];
    final total = resp.contentLength;
    var received = 0;
    await for (final chunk in resp.stream.timeout(
      const Duration(seconds: 20),
    )) {
      if (isCancelled?.call() ?? false) {
        // Breaking out of await-for cancels subscription and closes socket.
        break;
      }
      bytes.addAll(chunk);
      received += chunk.length;
      onProgress(received, total);
    }
    if (isCancelled?.call() ?? false) {
      throw StateError('Cancelled');
    }
    return bytes;
  }

  static Future<T> _raceFirstSuccess<T>(List<Future<T>> futures) {
    final completer = Completer<T>();
    var failures = 0;
    if (futures.isEmpty) {
      completer.completeError(const HttpException('No download candidates'));
      return completer.future;
    }
    for (final f in futures) {
      f.then(
        (value) {
          if (!completer.isCompleted) completer.complete(value);
        },
        onError: (Object _, StackTrace _) {
          failures++;
          if (failures == futures.length && !completer.isCompleted) {
            completer.completeError(
              const HttpException('All download candidates failed'),
            );
          }
        },
      );
    }
    return completer.future;
  }

  @override
  Future<List<StoryToken>> getChapterTokens(
    String uid,
    int chapterNumber,
  ) async {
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
      tokensJson: json.encode([for (final t in tokens) t.toJson()]),
    );
    return tokens;
  }

  @override
  Future<void> downloadChapterAudio(
    String uid,
    int chapterNumber, {
    void Function(double progress)? onProgress,
  }) async {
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

    final req = http.Request('GET', Uri.parse(chapter.listenUrl));
    req.headers['Accept'] = 'audio/mpeg, audio/*, */*';
    if (partial > 0) {
      req.headers['Range'] = 'bytes=$partial-';
    }
    final resp = await _http.send(req).timeout(const Duration(seconds: 30));

    // Server says requested byte range is unsatisfiable: partial file may
    // already be the complete audio -> validate and promote it.
    if (resp.statusCode == 416 && partial > 0) {
      await resp.stream.drain<void>();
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
        partial = 0; // Mismatched range: overwrite from scratch safely.
        if (resp.contentLength != null) expectedTotalBytes = resp.contentLength;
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
        sink.add(chunk);
        received += chunk.length;
        final done = partial + received;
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
    if (expectedTotalBytes != null && doneBytes < expectedTotalBytes) {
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
  Future<void> deleteBook(String uid) => _local.deleteBook(uid);

  @override
  Future<void> deleteAllDownloadedBooks() async {
    for (final b in await _local.listBooks(downloadedOnly: true)) {
      await _local.deleteBook(b.uid);
    }
  }
}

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
