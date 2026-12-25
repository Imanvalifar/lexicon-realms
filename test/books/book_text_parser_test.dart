import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/books/domain/services/book_text_parser.dart';

void main() {
  const parser = BookTextParser();

  test(
    'prefers EPUB then HTML then plain text and tolerates charset suffixes',
    () {
      final a = BookTextParser.pickPreferredFormat({
        'text/plain; charset=utf-8': 'text.txt',
        'text/html': 'book.html',
        'application/epub+zip': 'book.epub',
      });
      expect(a?.format, 'epub');
      expect(
        BookTextParser.pickPreferredFormat({
          'text/html': 'h',
          'text/plain; charset=us-ascii': 't',
        })?.format,
        'html',
      );
      expect(
        BookTextParser.pickPreferredFormat({'text/plain; charset=utf-8': 't'})
            ?.format,
        'txt',
      );
      expect(
        BookTextParser.pickPreferredFormat({'application/pdf': 'x'}),
        isNull,
      );
    },
  );

  test('plain text strips Gutenberg boilerplate and preserves chapter/paragraph formatting', () {
    const raw = '''*** START OF THE PROJECT GUTENBERG EBOOK ALICE'S ADVENTURES IN WONDERLAND ***

Title line

CHAPTER I. Down the Rabbit-Hole

Alice was beginning to get very tired of sitting by her sister.

  On the bank,  she thought.

CHAPTER II. The Pool of Tears

"Curiouser and curiouser!" cried Alice.
*** END OF THE PROJECT GUTENBERG EBOOK ALICE'S ADVENTURES IN WONDERLAND ***''';
    final secs = parser.parsePlainText(raw);
    expect(secs.length, 2);
    expect(secs[0].title, 'CHAPTER I. Down the Rabbit-Hole');
    expect(secs[0].text, contains('Alice was beginning to get very tired'));
    expect(secs[0].text, contains('\n\n'));
    expect(secs[0].text, contains('On the bank, she thought.'));
    expect(secs[1].title, 'CHAPTER II. The Pool of Tears');
    expect(secs.join(' '), isNot(contains('PROJECT GUTENBERG')));
  });

  test('HTML parser extracts headings and paragraphs with entity decoding', () {
    const html = '''<html><head><title>x</title></head><body>
<h2>CHAPTER I.</h2>
<p>Alice &amp; the White Rabbit &mdash; she ran!</p>
<p>She said &ldquo;Curiouser!&rdquo;</p>
<h2>CHAPTER II.</h2>
<p>The pool of tears.</p>
</body></html>''';
    final secs = parser.parseHtml(html);
    expect(secs.length, 2);
    expect(secs[0].title, 'CHAPTER I.');
    expect(secs[0].text, contains('Alice & the White Rabbit — she ran!'));
    expect(secs[0].text, contains('“Curiouser!”'));
    expect(secs[1].title, 'CHAPTER II.');
  });

  test('EPUB parser follows container.xml -> OPF spine in order', () {
    final zip = Archive();
    void add(String name, String content) => zip.addFile(
      ArchiveFile(name, utf8.encode(content).length, utf8.encode(content)),
    );
    add('META-INF/container.xml', '''<?xml version="1.0"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
<rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles>
</container>''');
    add('OEBPS/content.opf', '''<?xml version="1.0"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
<manifest>
<item id="c1" href="Text/ch1.xhtml" media-type="application/xhtml+xml"/>
<item id="c2" href="Text/ch2.xhtml" media-type="application/xhtml+xml"/>
</manifest>
<spine><itemref idref="c1"/><itemref idref="c2"/></spine>
</package>''');
    add(
      'OEBPS/Text/ch1.xhtml',
      '''<html><body><h1>Chapter One</h1><p>First paragraph.</p><p>Second paragraph.</p></body></html>''',
    );
    add(
      'OEBPS/Text/ch2.xhtml',
      '''<html><body><h1>Chapter Two</h1><p>Third paragraph &amp; more.</p></body></html>''',
    );
    final bytes = ZipEncoder().encode(zip);
    final secs = parser.parseEpub(bytes);
    expect(secs.length, 2);
    expect(secs[0].title, 'Chapter One');
    expect(secs[0].text, 'First paragraph.\n\nSecond paragraph.');
    expect(secs[1].title, 'Chapter Two');
    expect(secs[1].text, 'Third paragraph & more.');
  });
}
