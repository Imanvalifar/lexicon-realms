import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/features/books/data/datasources/book_local_data_source.dart';
import 'package:lexicon_realms/features/books/data/datasources/gutenberg_api.dart';
import 'package:lexicon_realms/features/books/data/datasources/librivox_api.dart';
import 'package:lexicon_realms/features/books/data/repositories/book_repository_impl.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:lexicon_realms/features/books/domain/services/book_text_source_resolver.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

String _sampleBookTxt(int chapters) {
  final b = StringBuffer(
    '*** START OF THE PROJECT GUTENBERG EBOOK TEST ***\n\n',
  );
  for (var i = 1; i <= chapters; i++) {
    b.writeln('CHAPTER $i.\n');
    b.writeln('This is chapter $i of the story. It has plenty of text.\n');
    for (var k = 0; k < 20; k++) {
      b.writeln('Sentence $k in chapter $i with some words to read.\n');
    }
  }
  b.writeln('*** END OF THE PROJECT GUTENBERG EBOOK TEST ***\n');
  return b.toString();
}

List<int> _fakeMp3Bytes(int size) {
  return [0xFF, 0xFB, 0x90, 0x00, ...List<int>.filled(size - 4, 0x55)];
}

void main() {
  test(
    'BookTextSourceResolver includes official mirror and canonical formats',
    () {
      const r = BookTextSourceResolver();
      final c = r.candidates(
        gutenbergId: '11',
        urlTextSource: 'https://www.gutenberg.org/etext/11',
      );
      expect(c, isNotEmpty);
      expect(
        c.any(
          (e) => e.url == 'https://gutenberg.pglaf.org/cache/epub/11/pg11.txt',
        ),
        isTrue,
      );
      expect(
        c.any(
          (e) =>
              e.url ==
              'https://gutenberg.pglaf.org/cache/epub/11/pg11-images.epub',
        ),
        isTrue,
      );
      expect(c.every((e) => e.url.startsWith('https://')), isTrue);
    },
  );

  test('downloadBookText falls back to mirror when www.gutenberg.org throws TLS error', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final local = BookLocalDataSource(db);
    const book = MatchedBook(
      uid: 'g:11|l:200',
      gutenbergId: '11',
      librivoxId: '200',
      score: 100,
      matchReasons: [],
      chapters: [
        LibriVoxChapter(
          id: '1',
          number: 1,
          title: 'Chapter 1',
          listenUrl: 'https://archive.org/1.mp3',
        ),
        LibriVoxChapter(
          id: '2',
          number: 2,
          title: 'Chapter 2',
          listenUrl: 'https://archive.org/2.mp3',
        ),
      ],
      legal: BookLegalMetadata(
        sourceProviders: ['LibriVox API'],
        originalTitle: "Alice's Adventures in Wonderland",
        author: 'Lewis Carroll',
        reader: '',
        recordingUrl: '',
        sourceTextUrl: 'https://www.gutenberg.org/etext/11',
        copyrightStatus: '',
        attribution: '',
        licenseVerificationStatus: BookLicenseStatus.verifiedPublicDomain,
      ),
    );
    await local.saveMatchedBooks([book]);

    final requestedUrls = <String>[];
    final mock = MockClient((req) async {
      requestedUrls.add(req.url.toString());
      if (req.url.host == 'www.gutenberg.org') {
        throw const HandshakeException('CERTIFICATE_VERIFY_FAILED');
      }
      if (req.url.host == 'gutenberg.pglaf.org' &&
          req.url.path.endsWith('.txt')) {
        return http.Response(_sampleBookTxt(2), 200);
      }
      if (req.url.host == 'gutenberg.pglaf.org') {
        // Simulate EPUB/HTML failing on mirror too so TXT is exercised.
        return http.Response('not found', 404);
      }
      throw const SocketException('offline');
    });
    final tmp = Directory.systemTemp.createTempSync('book_dl_test');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final repo = BookRepositoryImpl(
      local: local,
      librivox: throwMockLibrivox(),
      gutendex: throwMockGutendex(),
      opds: throwMockOpds(),
      resolverProvider: () => throw UnimplementedError(),
      audioDirectoryProvider: () async => tmp,
      httpClient: mock,
    );

    final progress = <double>[];
    final updated = await repo.downloadBookText(
      book.uid,
      onProgress: progress.add,
    );
    expect(updated.textDownloaded, isTrue);
    expect(progress.last, equals(1.0));
    expect(requestedUrls.any((u) => u.contains('pglaf.org')), isTrue);
    final c1 = await local.getChapterText(book.uid, 1);
    final c2 = await local.getChapterText(book.uid, 2);
    expect(c1, contains('chapter 1'));
    expect(c2, contains('chapter 2'));
  });

  test('downloadChapterAudio resumes interrupted download with Range 206 and persists file', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final local = BookLocalDataSource(db);
    final fullBytes = _fakeMp3Bytes(4096);
    const listen = 'https://archive.org/ch1.mp3';

    await local.saveMatchedBooks([
      const MatchedBook(
        uid: 'g:11|l:200',
        gutenbergId: '11',
        librivoxId: '200',
        score: 100,
        matchReasons: [],
        chapters: [
          LibriVoxChapter(
            id: '1',
            number: 1,
            title: 'Chapter 1',
            listenUrl: listen,
          ),
        ],
        legal: BookLegalMetadata(
          sourceProviders: ['LibriVox API'],
          originalTitle: "Alice's Adventures in Wonderland",
          author: 'Lewis Carroll',
          reader: 'Reader',
          recordingUrl: listen,
          sourceTextUrl: 'https://www.gutenberg.org/etext/11',
          copyrightStatus: 'Public domain',
          attribution: 'LibriVox',
          licenseVerificationStatus: BookLicenseStatus.verifiedPublicDomain,
        ),
      ),
    ]);

    var calls = 0;
    final mock = MockClient.streaming((req, bodyStream) async {
      calls++;
      await bodyStream.drain<void>();
      if (calls == 1) {
        // First attempt: connection drops mid-stream after 1000 bytes.
        final controller = StreamController<List<int>>();
        controller.add(fullBytes.sublist(0, 1000));
        scheduleMicrotask(() {
          controller.addError(const SocketException('Connection lost'));
          controller.close();
        });
        return http.StreamedResponse(
          controller.stream,
          200,
          contentLength: fullBytes.length,
        );
      }
      // Second attempt: verify Range resume header and serve 206 remainder.
      final range = req.headers['range'];
      expect(range, 'bytes=1000-');
      return http.StreamedResponse(
        Stream.value(fullBytes.sublist(1000)),
        206,
        contentLength: fullBytes.length - 1000,
        headers: {
          'content-range':
              'bytes 1000-${fullBytes.length - 1}/${fullBytes.length}',
        },
      );
    });
    final tmp = Directory.systemTemp.createTempSync('audio_dl_test');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final repo = BookRepositoryImpl(
      local: local,
      librivox: throwMockLibrivox(),
      gutendex: throwMockGutendex(),
      opds: throwMockOpds(),
      resolverProvider: () => throw UnimplementedError(),
      audioDirectoryProvider: () async => tmp,
      httpClient: mock,
    );

    // First attempt fails but leaves partial file.
    await expectLater(
      repo.downloadChapterAudio(bookUid(), 1),
      throwsA(isA<Exception>()),
    );

    // Second attempt resumes and completes.
    await repo.downloadChapterAudio(bookUid(), 1);
    final b = await local.getBook(bookUid());
    final ch = b!.chapters.first;
    expect(ch.isDownloaded, isTrue);
    expect(ch.downloadedBytes, fullBytes.length);
    final saved = File(ch.localAudioPath!);
    expect(saved.existsSync(), isTrue);
    expect(saved.lengthSync(), fullBytes.length);

    // Book metadata (title/author/license) was not clobbered by chapter saves.
    expect(b.title, "Alice's Adventures in Wonderland");
    expect(
      b.legal.licenseVerificationStatus,
      BookLicenseStatus.verifiedPublicDomain,
    );
  });
}

String bookUid() => 'g:11|l:200';

// Unused in download tests: real instances with dummy base URIs (never called
// because these paths are exercised offline in unit tests).
LibriVoxApi throwMockLibrivox() => LibriVoxApi();
GutendexClient throwMockGutendex() => GutendexClient();
GutenbergOpdsClient throwMockOpds() => GutenbergOpdsClient();
