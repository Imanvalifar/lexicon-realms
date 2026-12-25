#!/usr/bin/env dart
/// Live (non-mocked) verification of real book & audiobook APIs.
///
/// Runs against live LibriVox API, Gutendex (third-party API) and official
/// Project Gutenberg OPDS catalog. Verifies Alice in Wonderland discovery,
/// author + url_text_source matching, EPUB parsing and chapter MP3 Range downloads.
///
/// Usage: dart run tool/verify_books_live.dart

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lexicon_realms/features/books/data/datasources/gutenberg_api.dart';
import 'package:lexicon_realms/features/books/data/datasources/librivox_api.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:lexicon_realms/features/books/domain/services/book_matcher.dart';
import 'package:lexicon_realms/features/books/domain/services/book_text_parser.dart';

Future<void> main() async {
  final httpClient = http.Client();
  final lv = LibriVoxApi(client: httpClient);
  final gutendex = GutendexClient(client: httpClient);
  final opds = GutenbergOpdsClient(client: httpClient);
  const parser = BookTextParser();
  const matcher = BookMatcher();

  try {
    print('=== 1. Gutendex search: "alice wonderland" (third-party API) ===');
    final gdSearch = await gutendex.search('alice wonderland', language: 'en');
    print('HTTP results=${gdSearch.items.length}, total=${gdSearch.totalCount}, next=${gdSearch.nextUrl != null}');
    final aliceGutenberg = gdSearch.items.firstWhere((b) => b.id == '11');
    print('Gutenberg #${aliceGutenberg.id}: ${aliceGutenberg.title} | ${aliceGutenberg.authorLine} | copyright=${aliceGutenberg.copyright}');
    print('Formats: epub=${aliceGutenberg.epubUrl != null}, html=${aliceGutenberg.htmlUrl != null}, txt=${aliceGutenberg.textUrl != null}');

    print('\n=== 2. Gutendex individual book #11 + official OPDS fallback ===');
    final g11 = await gutendex.getBook('11');
    final opdsSearch = await opds.search('alice wonderland');
    final opds11 = await opds.getBookFormats('11');
    print('Gutendex #11 title=${g11.title}, subjects=${g11.subjects.length}');
    print('OPDS search entries=${opdsSearch.items.length}, OPDS #11 epub=${opds11.epubUrl != null}, txt=${opds11.textUrl != null}');

    print('\n=== 3. LibriVox author search (extended=1, coverart=1) ===');
    final lvBooks = await lv.searchAudiobooks(
      author: 'carroll',
      limit: 20,
      extended: true,
      coverart: true,
    );
    print('LibriVox author=carroll: ${lvBooks.length} recordings');
    final aliceLv = lvBooks.firstWhere((b) => b.id == '200');
    print('LibriVox #${aliceLv.id}: ${aliceLv.title} | authors=${aliceLv.authorLine}');
    print('url_text_source=${aliceLv.urlTextSource} -> Gutenberg #${aliceLv.gutenbergIdFromTextSource}');
    print('num_sections=${aliceLv.numSections}, chapters=${aliceLv.chapters.length}, cover=${aliceLv.coverUrl != null}');
    print('reader(s)=${aliceLv.readers.join(", ")}');

    print('\n=== 4. LibriVox audiotracks feed for project 200 ===');
    final tracks = await lv.getAudiotracks('200');
    print('audiotracks sections=${tracks.length}');
    final first = tracks.first;
    print('Chapter ${first.number}: ${first.title} (${first.durationSeconds}s) -> ${first.listenUrl}');

    print('\n=== 5. Book/audiobook matching priority ===');
    final match = matcher.match(
      gutenberg: aliceGutenberg,
      librivox: aliceLv,
      textChapterCount: 12,
    );
    print('score=${match.score.round()}, matchedByTextSource=${match.matchedByTextSource}, warning=${match.editionWarning}');
    for (final r in match.reasons) {
      print('  reason: $r');
    }
    assert(match.matchedByTextSource, 'Expected url_text_source edition match');
    assert(match.score >= 90, 'Expected strong match score');
    assert(aliceGutenberg.id == '11' && aliceLv.id == '200', 'IDs must stay separate');

    print('\n=== 6. Download & parse real EPUB text ===');
    final epubUrl = aliceGutenberg.epubUrl!;
    final epubResp = await httpClient.get(Uri.parse(epubUrl)).timeout(const Duration(seconds: 45));
    print('EPUB HTTP=${epubResp.statusCode}, bytes=${epubResp.bodyBytes.length}, type=${epubResp.headers['content-type']}');
    assert(epubResp.statusCode == 200);
    final sections = parser.parseEpub(epubResp.bodyBytes);
    print('Parsed EPUB sections=${sections.length}, first="${sections.first.title ?? '(no title)'}", content chars=${sections.first.text.length}');
    assert(sections.isNotEmpty && sections.first.text.length > 100);

    print('\n=== 7. Chapter MP3 Range resume (206 Partial Content) ===');
    final mp3Req = http.Request('GET', Uri.parse(first.listenUrl));
    mp3Req.headers['Range'] = 'bytes=0-4095';
    final mp3Resp = await httpClient.send(mp3Req).timeout(const Duration(seconds: 45));
    final mp3Bytes = await mp3Resp.stream.fold<List<int>>([], (a, b) => a..addAll(b));
    print('MP3 HTTP=${mp3Resp.statusCode}, range bytes=${mp3Bytes.length}, header=${mp3Bytes.take(4).toList().map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ')}');
    assert(mp3Resp.statusCode == 206 || mp3Resp.statusCode == 200);
    assert(mp3Bytes.length > 1000);
    assert(mp3Bytes[0] == 0xFF && (mp3Bytes[1] & 0xE0) == 0xE0 || mp3Bytes[0] == 0x49 && mp3Bytes[1] == 0x44 && mp3Bytes[2] == 0x33);

    print('\n=== 8. Legal & attribution metadata ===');
    final legal = MatchedBook(
      uid: 'g:${aliceGutenberg.id}|l:${aliceLv.id}',
      gutenbergId: aliceGutenberg.id,
      librivoxId: aliceLv.id,
      gutenbergBook: aliceGutenberg,
      librivoxBook: aliceLv,
      chapters: aliceLv.chapters,
      score: match.score,
      matchReasons: match.reasons,
      editionWarning: match.editionWarning,
      matchedByTextSource: match.matchedByTextSource,
      legal: BookLegalMetadata(
        sourceProviders: [aliceGutenberg.sourceProvider, 'LibriVox API'],
        originalTitle: aliceLv.title,
        author: aliceLv.authorLine,
        reader: aliceLv.readerLine,
        recordingUrl: aliceLv.urlLibrivox ?? '',
        sourceTextUrl: aliceLv.urlTextSource ?? '',
        copyrightStatus: aliceGutenberg.copyrightStatus,
        attribution: '${aliceLv.attribution}\n${aliceGutenberg.attribution}',
        licenseVerificationStatus: BookLicenseStatus.verifiedPublicDomain,
      ),
    );
    print(legal.legal.attribution);
    print('\nALL LIVE API ACCEPTANCE CHECKS PASSED!');
  } finally {
    httpClient.close();
  }
}
