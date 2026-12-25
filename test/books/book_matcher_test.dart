import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:lexicon_realms/features/books/domain/services/book_matcher.dart';

void main() {
  const matcher = BookMatcher();

  GutenbergBook aliceGutenberg({
    String id = '11',
    String title = "Alice's Adventures in Wonderland",
    bool? copyright = false,
    String? authorName = 'Carroll, Lewis',
  }) => GutenbergBook(
    id: id,
    title: title,
    authors: [BookAuthor(name: authorName!)],
    languages: const ['en'],
    subjects: const ["Children's stories"],
    sourceProvider: 'Gutendex (third-party API)',
    copyright: copyright,
    epubUrl: 'https://www.gutenberg.org/ebooks/$id.epub3.images',
    textUrl: 'https://www.gutenberg.org/ebooks/$id.txt.utf-8',
  );

  LibriVoxAudiobook aliceLibrivox({
    String id = '200',
    String title = "Alice's Adventures in Wonderland",
    String? urlTextSource = 'https://www.gutenberg.org/etext/11',
    String authorFirst = 'Lewis',
    String authorLast = 'Carroll',
    int numSections = 12,
  }) => LibriVoxAudiobook(
    id: id,
    title: title,
    authors: [
      BookAuthor(
        name: '$authorFirst $authorLast',
        firstName: authorFirst,
        lastName: authorLast,
      ),
    ],
    numSections: numSections,
    chapters: const [],
    urlTextSource: urlTextSource,
    copyrightYear: 1865,
  );

  test('extracts Gutenberg ID from LibriVox url_text_source variants', () {
    expect(
      BookMatcher.extractGutenbergId('https://www.gutenberg.org/etext/11'),
      '11',
    );
    expect(
      BookMatcher.extractGutenbergId('https://www.gutenberg.org/ebooks/11'),
      '11',
    );
    expect(
      BookMatcher.extractGutenbergId(
        'https://www.gutenberg.org/cache/epub/11/pg11.txt',
      ),
      '11',
    );
    expect(
      BookMatcher.extractGutenbergId('https://example.org/other.txt'),
      isNull,
    );
  });

  test(
    'authoritative url_text_source link produces strongest match for Alice',
    () {
      final r = matcher.match(
        gutenberg: aliceGutenberg(),
        librivox: aliceLibrivox(),
        textChapterCount: 12,
      );
      expect(r.matchedByTextSource, isTrue);
      expect(r.score, greaterThanOrEqualTo(90));
      expect(r.reasons.join(' '), contains('url_text_source'));
      expect(r.chapterCompatibilityScore, 1.0);
      expect(r.editionWarning, isNull);
    },
  );

  test('title match alone warns about edition compatibility', () {
    final r = matcher.match(
      gutenberg: aliceGutenberg(),
      librivox: aliceLibrivox(urlTextSource: null),
    );
    expect(r.matchedByTextSource, isFalse);
    expect(r.reasons.join(' '), contains('Exact normalized title'));
    expect(r.editionWarning, contains('no url_text_source link'));
  });

  test('abridged recording or different text source is flagged', () {
    final abridged = matcher.match(
      gutenberg: aliceGutenberg(),
      librivox: aliceLibrivox(
        title: "Alice's Adventures in Wonderland (abridged)",
      ),
    );
    expect(abridged.editionWarning, contains('Abridged'));

    final different = matcher.match(
      gutenberg: aliceGutenberg(id: '11'),
      librivox: aliceLibrivox(
        urlTextSource: 'https://www.gutenberg.org/etext/12',
      ),
    );
    expect(different.matchedByTextSource, isFalse);
    expect(different.editionWarning, contains('Gutenberg #12, not #11'));
  });

  test('chapter structure mismatch lowers compatibility score', () {
    final r = matcher.match(
      gutenberg: aliceGutenberg(),
      librivox: aliceLibrivox(numSections: 12),
      textChapterCount: 3,
    );
    expect(r.chapterCompatibilityScore, 0.0);
    expect(r.editionWarning, contains('Chapter count differs'));
  });
}
