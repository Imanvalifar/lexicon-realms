import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/books/data/datasources/book_local_data_source.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

void main() {
  test('saves and reads matched book metadata, chapters, text and playback position', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final local = BookLocalDataSource(db);
    const book = MatchedBook(
      uid: 'g:11|l:200',
      gutenbergId: '11',
      librivoxId: '200',
      score: 100,
      matchReasons: ['LibriVox url_text_source links to Gutenberg eBook #11'],
      matchedByTextSource: true,
      chapters: [
        LibriVoxChapter(
          id: '123439',
          number: 1,
          title: 'Chapter 1',
          listenUrl: 'https://www.archive.org/download/alice_in_wonderland_librivox/wonderland_ch_01_64kb.mp3',
          durationSeconds: 640,
          readers: ['Kristen McQuillin'],
        ),
      ],
      legal: BookLegalMetadata(
        sourceProviders: ['Gutendex (third-party API)', 'LibriVox API'],
        originalTitle: "Alice's Adventures in Wonderland",
        author: 'Lewis Carroll',
        reader: 'Kristen McQuillin',
        recordingUrl: 'https://librivox.org/alices-adventures-in-wonderland-by-lewis-carroll/',
        sourceTextUrl: 'https://www.gutenberg.org/etext/11',
        copyrightStatus: 'Public domain in the United States',
        attribution: 'Alice in Wonderland by Lewis Carroll, LibriVox #200, Gutenberg #11',
        licenseVerificationStatus: BookLicenseStatus.verifiedPublicDomain,
        coverUrl: 'https://archive.org/download/alice_in_wonderland_librivox/Alice_in_Wonderland_thumb.jpg',
      ),
    );
    // Include authors so the BookAuthorJson static dispatch path is covered.
    final withAuthors = MatchedBook(
      uid: book.uid,
      gutenbergId: book.gutenbergId,
      librivoxId: book.librivoxId,
      gutenbergBook: const GutenbergBook(
        id: '11',
        title: "Alice's Adventures in Wonderland",
        authors: [
          BookAuthor(
            name: 'Carroll, Lewis',
            firstName: 'Lewis',
            lastName: 'Carroll',
          ),
        ],
        languages: ['en'],
        subjects: ['Fantasy fiction'],
        sourceProvider: 'Gutendex (third-party API)',
        copyright: false,
      ),
      chapters: book.chapters,
      score: book.score,
      matchReasons: book.matchReasons,
      matchedByTextSource: true,
      legal: book.legal,
    );

    await local.saveMatchedBooks([withAuthors]);
    await local.updateChapterText(
      bookUid: withAuthors.uid,
      chapterNumber: 1,
      textTitle: 'CHAPTER I. Down the Rabbit-Hole',
      textContent:
          'Alice was beginning to get very tired of sitting by her sister.',
    );
    await local.updateChapterAudio(
      bookUid: withAuthors.uid,
      chapterNumber: 1,
      localPath: '/tmp/ch1.mp3',
      downloadedBytes: 5124992,
    );
    await local.updateChapterPosition(
      bookUid: withAuthors.uid,
      chapterNumber: 1,
      positionMs: 12500,
    );
    await local.markBookTextDownloaded(withAuthors.uid, 'epub');

    final reloaded = await local.getBook(withAuthors.uid);
    expect(reloaded, isNotNull);
    expect(reloaded!.gutenbergId, '11');
    expect(reloaded.librivoxId, '200');
    expect(reloaded.textDownloaded, isTrue);
    expect(reloaded.textFormat, 'epub');
    expect(
      reloaded.legal.licenseVerificationStatus,
      BookLicenseStatus.verifiedPublicDomain,
    );
    expect(reloaded.chapters.length, 1);
    expect(reloaded.chapters.first.localAudioPath, '/tmp/ch1.mp3');
    expect(reloaded.chapters.first.playbackPositionMs, 12500);
    expect(
      await local.getChapterText(withAuthors.uid, 1),
      contains('Alice was beginning'),
    );

    expect(await local.needsPreparation(withAuthors.uid, 1), isTrue);
    expect(await local.needsPreparation(withAuthors.uid, 2), isFalse);
    await local.updateChapterTokens(
      bookUid: withAuthors.uid,
      chapterNumber: 1,
      tokensJson: '[]',
      expectedText: 'older edition',
    );
    expect(await local.getChapterTokensJson(withAuthors.uid, 1), isNull);
    await local.updateChapterTokens(
      bookUid: withAuthors.uid,
      chapterNumber: 1,
      tokensJson: '[]',
      expectedText: (await local.getChapterText(withAuthors.uid, 1))!,
    );
    expect(await local.needsPreparation(withAuthors.uid, 1), isFalse);
    await local.updateChapterText(
      bookUid: withAuthors.uid,
      chapterNumber: 1,
      textContent: 'x' * 16385,
    );
    expect(await local.needsPreparation(withAuthors.uid, 1), isFalse);

    await local.cacheApiResponse(
      'search:alice',
      provider: 'LibriVox',
      payloadJson: '["g:11|l:200"]',
    );
    expect(await local.getCachedApiResponse('search:alice'), '["g:11|l:200"]');

    await local.deleteBook(withAuthors.uid);
    expect(await local.getBook(withAuthors.uid), isNull);
  });
}
