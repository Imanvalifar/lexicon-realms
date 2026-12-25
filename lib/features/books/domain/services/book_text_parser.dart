import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../entities/book_models.dart';

/// Parses real book text from EPUB, HTML or plain text, preferring EPUB > HTML
/// > plain text. Preserves chapter/section titles and paragraph formatting.
/// No word-level timing is inferred; this is purely structured text extraction.
class BookTextParser {
  const BookTextParser();

  static final RegExp _gutenbergStart = RegExp(
    r'\*{3}\s*(?:START|BEGIN) OF (?:THE |THIS )?PROJECT GUTENBERG EBOOK[^\n]*\*{3}',
    caseSensitive: false,
  );
  static final RegExp _gutenbergEnd = RegExp(
    r'\*{3}\s*END OF (?:THE |THIS )?PROJECT GUTENBERG EBOOK[^\n]*\*{3}',
    caseSensitive: false,
  );
  static final RegExp _chapterHeading = RegExp(
    r'^\s*(?:CHAPTER|Chapter|PART|Part|BOOK|Book)\s+[IVXLCDM0-9]+[^\n]*$',
    multiLine: true,
  );

  static String decodeEntities(String input) {
    return input.replaceAllMapped(
      RegExp(r'&(?:#x([0-9a-fA-F]+)|#([0-9]+)|([a-zA-Z]+));'),
      (m) {
        final hex = m.group(1);
        final dec = m.group(2);
        final name = m.group(3)?.toLowerCase();
        int? code;
        if (hex != null) code = int.tryParse(hex, radix: 16);
        if (dec != null) code = int.tryParse(dec);
        if (code != null) {
          if (code > 0x10ffff) return m.group(0)!;
          try {
            return String.fromCharCode(code);
          } catch (_) {
            return m.group(0)!;
          }
        }
        return switch (name) {
          'amp' => '&',
          'lt' => '<',
          'gt' => '>',
          'quot' => '"',
          'apos' => "'",
          'nbsp' => ' ',
          'mdash' => '—',
          'ndash' => '–',
          'lsquo' => '‘',
          'rsquo' => '’',
          'ldquo' => '“',
          'rdquo' => '”',
          'hellip' => '…',
          'copy' => '©',
          _ => m.group(0)!,
        };
      },
    );
  }

  static String _cleanText(String raw) {
    var s = decodeEntities(raw).replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    s = s.replaceAll(RegExp(r'[ \t\u00A0]+'), ' ');
    return s.trim();
  }

  /// Picks EPUB first, then HTML, then plain text from Gutendex/OPDS `formats`.
  static ({String format, String url})? pickPreferredFormat(
    Map<String, String> formats,
  ) {
    String? epub;
    String? html;
    String? txt;
    for (final e in formats.entries) {
      final key = e.key.toLowerCase();
      if (key.startsWith('application/epub+zip')) {
        epub ??= e.value;
      } else if (key.startsWith('text/html')) {
        html ??= e.value;
      } else if (key.startsWith('text/plain')) {
        txt ??= e.value;
      }
    }
    if (epub != null) return (format: 'epub', url: epub);
    if (html != null) return (format: 'html', url: html);
    if (txt != null) return (format: 'txt', url: txt);
    return null;
  }

  /// Parses EPUB ZIP using `META-INF/container.xml` -> OPF manifest & spine.
  List<BookTextSection> parseEpub(List<int> bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final entries = <String, ArchiveFile>{};
    for (final f in archive.files) {
      if (f.isFile) entries[f.name] = f;
    }

    final container = entries['META-INF/container.xml'];
    if (container == null) {
      throw const FormatException('EPUB missing META-INF/container.xml');
    }
    final containerXml = XmlDocument.parse(
      utf8.decode(container.content as List<int>),
    );
    final rootfile = containerXml
        .findAllElements('rootfile')
        .firstWhere(
          (e) => e.getAttribute('full-path') != null,
          orElse: () =>
              throw const FormatException('EPUB missing OPF rootfile'),
        );
    final opfPath = rootfile.getAttribute('full-path')!;
    final opfFile = entries[opfPath];
    if (opfFile == null) {
      throw FormatException('EPUB missing OPF file: $opfPath');
    }
    final opf = XmlDocument.parse(utf8.decode(opfFile.content as List<int>));
    final hrefById = <String, String>{};
    for (final item in opf.findAllElements('item')) {
      final id = item.getAttribute('id');
      final href = item.getAttribute('href');
      if (id != null && href != null) hrefById[id] = href;
    }
    final opfDir = p.url.dirname(opfPath);
    final orderedHrefs = <String>[];
    for (final ref in opf.findAllElements('itemref')) {
      final idref = ref.getAttribute('idref');
      if (idref == null) continue;
      final href = hrefById[idref];
      if (href == null) continue;
      if (!href.toLowerCase().contains('.xhtml') &&
          !href.toLowerCase().contains('.html') &&
          !href.toLowerCase().contains('.htm')) {
        continue;
      }
      orderedHrefs.add(opfDir.isEmpty ? href : p.url.join(opfDir, href));
    }
    if (orderedHrefs.isEmpty) {
      // Fallback: all XHTML/HTML files sorted by name.
      orderedHrefs.addAll(
        entries.keys
            .where(
              (k) =>
                  k.toLowerCase().endsWith('.xhtml') ||
                  k.toLowerCase().endsWith('.html'),
            )
            .toList()
          ..sort(),
      );
    }

    final sections = <BookTextSection>[];
    for (final href in orderedHrefs) {
      final file = entries[href];
      if (file == null) continue;
      final html = utf8.decode(file.content as List<int>, allowMalformed: true);
      sections.addAll(parseHtml(html));
      if (sections.length >= 1200) break;
    }
    return sections;
  }

  /// Parses HTML book pages, stripping Gutenberg boilerplate and recognizing
  /// headings as section boundaries.
  List<BookTextSection> parseHtml(String rawHtml) {
    var html = rawHtml.replaceAll('\r\n', '\n');
    html = html.replaceAll(
      RegExp(r'<script[\s\S]*?</script>', caseSensitive: false),
      '',
    );
    html = html.replaceAll(
      RegExp(r'<style[\s\S]*?</style>', caseSensitive: false),
      '',
    );
    html = html.replaceAll(
      RegExp(r'<head[\s\S]*?</head>', caseSensitive: false),
      '',
    );
    final start = _gutenbergStart.firstMatch(html);
    if (start != null) html = html.substring(start.end);
    final end = _gutenbergEnd.firstMatch(html);
    if (end != null) html = html.substring(0, end.start);

    // Split by heading tags (chapter titles).
    final headingPattern = RegExp(
      r'<(h[1-6])[^>]*>([\s\S]*?)</\1>',
      caseSensitive: false,
    );
    final matches = headingPattern.allMatches(html).toList();
    final sections = <BookTextSection>[];
    if (matches.isEmpty) {
      final body = _extractParagraphs(html);
      if (body.isNotEmpty) {
        sections.add(BookTextSection(title: null, text: body));
      }
      return sections;
    }
    for (var i = 0; i < matches.length; i++) {
      final m = matches[i];
      final title = _cleanText(
        (m.group(2) ?? '').replaceAll(RegExp(r'<[^>]+>'), ''),
      );
      final from = m.end;
      final to = i + 1 < matches.length ? matches[i + 1].start : html.length;
      final body = _extractParagraphs(html.substring(from, to));
      if (body.isNotEmpty) {
        sections.add(
          BookTextSection(title: title.isEmpty ? null : title, text: body),
        );
      }
    }
    return sections;
  }

  String _extractParagraphs(String html) {
    var s = html;
    s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    s = s.replaceAll(
      RegExp(r'</(?:p|div|blockquote|li|h[1-6]|pre|tr)>', caseSensitive: false),
      '\n\n',
    );
    s = s.replaceAll(RegExp(r'<[^>]+>'), '');
    final paras = s
        .split(RegExp(r'\n\s*\n'))
        .map(_cleanText)
        .where((t) => t.isNotEmpty)
        .toList();
    return paras.join('\n\n');
  }

  /// Parses plain text, stripping Gutenberg header/footer and splitting on
  /// chapter headings while preserving original paragraph breaks.
  List<BookTextSection> parsePlainText(String raw) {
    var text = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final start = _gutenbergStart.firstMatch(text);
    if (start != null) text = text.substring(start.end);
    final end = _gutenbergEnd.firstMatch(text);
    if (end != null) text = text.substring(0, end.start);
    text = text.trim();
    if (text.isEmpty) return const [];

    final matches = _chapterHeading.allMatches(text).toList();
    if (matches.isEmpty) {
      return [BookTextSection(title: null, text: _normalizeParagraphs(text))];
    }
    final sections = <BookTextSection>[];
    for (var i = 0; i < matches.length; i++) {
      final title = _cleanText(matches[i].group(0)!);
      final from = matches[i].end;
      final to = i + 1 < matches.length ? matches[i + 1].start : text.length;
      final body = _normalizeParagraphs(text.substring(from, to));
      if (body.isNotEmpty) {
        sections.add(BookTextSection(title: title, text: body));
      }
    }
    return sections;
  }

  String _normalizeParagraphs(String s) {
    return s
        .split(RegExp(r'\n\s*\n'))
        .map((p) => p.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((p) => p.isNotEmpty)
        .join('\n\n');
  }
}
