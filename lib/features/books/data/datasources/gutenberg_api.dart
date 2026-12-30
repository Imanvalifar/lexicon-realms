import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../../domain/entities/book_models.dart';
import '../../domain/services/book_text_parser.dart';

/// Third-party REST catalog for Project Gutenberg: https://gutendex.com/
///
/// NOTE: Gutendex is an independent third-party API, NOT an official Project
/// Gutenberg REST API. The official Gutenberg catalog is OPDS (see
/// [GutenbergOpdsClient] below), which is used as a live fallback.
class GutendexClient {
  GutendexClient({http.Client? client, this.baseUrl = 'https://gutendex.com/'})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<CatalogPage<GutenbergBook>> search(
    String query, {
    String language = 'en',
    String? nextUrl,
  }) async {
    final url =
        nextUrl ??
        '${baseUrl}books/?search=${Uri.encodeComponent(query)}&languages=$language&copyright=false';
    final resp = await _getWithOneRetry(url);
    final decoded = json.decode(resp.body) as Map<String, dynamic>;
    final results = (decoded['results'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(parseBook)
        .toList();
    return CatalogPage<GutenbergBook>(
      items: results,
      nextUrl: decoded['next'] as String?,
      previousUrl: decoded['previous'] as String?,
      totalCount: (decoded['count'] as num?)?.toInt(),
    );
  }

  Future<GutenbergBook> getBook(String id) async {
    final resp = await _getWithOneRetry('${baseUrl}books/$id/');
    final decoded = json.decode(resp.body) as Map<String, dynamic>;
    return parseBook(decoded);
  }

  Future<http.Response> _getWithOneRetry(String url) async {
    Exception? last;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final resp = await _client
            .get(Uri.parse(url), headers: const {'Accept': 'application/json'})
            .timeout(const Duration(seconds: 20));
        if (resp.statusCode == 200) return resp;
        last = HttpException('Gutendex HTTP ${resp.statusCode}');
      } catch (e) {
        last = e is Exception ? e : Exception('$e');
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    throw last ?? const HttpException('Gutendex request failed');
  }

  static GutenbergBook parseBook(Map<String, dynamic> m) {
    final formats = (m['formats'] as Map<String, dynamic>? ?? const {}).map(
      (k, v) => MapEntry(k, v.toString()),
    );
    final preferred = BookTextParser.pickPreferredFormat(formats);
    String? cover;
    for (final e in formats.entries) {
      if (e.key.toLowerCase().startsWith('image/jpeg')) {
        cover ??= e.value;
      }
    }
    final copyright = m['copyright'] as bool?;
    final authors = [
      for (final a in (m['authors'] as List<dynamic>? ?? const []))
        if (a is Map<String, dynamic>) BookAuthor.fromJson(a),
    ];
    return GutenbergBook(
      id: m['id'].toString(),
      title: (m['title'] as String?) ?? 'Untitled',
      authors: authors,
      languages: (m['languages'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      subjects: (m['subjects'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      sourceProvider: 'Gutendex (third-party API, not official Gutenberg REST)',
      copyright: copyright,
      epubUrl: preferred != null && preferred.format == 'epub'
          ? preferred.url
          : null,
      htmlUrl: preferred != null && preferred.format == 'html'
          ? preferred.url
          : null,
      textUrl: preferred != null && preferred.format == 'txt'
          ? preferred.url
          : null,
      coverUrl: cover,
      licenseStatus: copyright == false
          ? BookLicenseStatus.verifiedPublicDomain
          : BookLicenseStatus.unverifiedNeedsCheck,
      downloadCount: (m['download_count'] as num?)?.toInt(),
      description: (m['summaries'] as List?)?.whereType<String>().firstOrNull,
    );
  }
}

/// Official Project Gutenberg OPDS catalog client:
/// https://www.gutenberg.org/ebooks/search.opds/
///
/// Used as a live fallback when the third-party Gutendex search is unavailable.
class GutenbergOpdsClient {
  GutenbergOpdsClient({
    http.Client? client,
    this.baseUrl = 'https://www.gutenberg.org',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _headers = {
    'Accept': 'application/atom+xml',
    'User-Agent':
        'LexiconRealms/1.0 (+https://github.com/Imanvalifar/lexicon-realms)',
  };
  static final RegExp _bookIdPattern = RegExp(r'/ebooks/(\d+)\.opds');

  Future<CatalogPage<GutenbergBook>> search(
    String query, {
    String? nextUrl,
  }) async {
    final url = nextUrl != null
        ? (nextUrl.startsWith('http') ? nextUrl : '$baseUrl$nextUrl')
        : '$baseUrl/ebooks/search.opds/?query=${Uri.encodeComponent(query)}';
    final resp = await _client
        .get(Uri.parse(url), headers: _headers)
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != 200) {
      throw HttpException('Gutenberg OPDS HTTP ${resp.statusCode}');
    }
    final doc = XmlDocument.parse(resp.body);
    final entries = doc.findAllElements('entry').toList();
    final books = <GutenbergBook>[];
    for (final entry in entries) {
      final title = entry.findElements('title').firstOrNull?.innerText.trim();
      String? href;
      for (final l in entry.findElements('link')) {
        if (l.getAttribute('rel') == 'subsection') {
          href = l.getAttribute('href');
          if (href != null && _bookIdPattern.hasMatch(href)) break;
        }
      }
      final idMatch = href == null ? null : _bookIdPattern.firstMatch(href);
      if (idMatch == null || title == null || title.isEmpty) continue;
      final authors = [
        for (final a in entry.findElements('author'))
          if (a.findElements('name').isNotEmpty)
            BookAuthor(name: a.findElements('name').first.innerText.trim()),
      ];
      final byline = entry
          .findElements('content')
          .firstOrNull
          ?.innerText
          .trim();
      if (authors.isEmpty && byline != null && byline.isNotEmpty) {
        authors.add(BookAuthor(name: byline));
      }
      books.add(
        GutenbergBook(
          id: idMatch.group(1)!,
          title: title,
          authors: authors,
          languages: const ['en'],
          subjects: const [],
          sourceProvider: 'Project Gutenberg OPDS (official catalog)',
          copyright: null,
          licenseStatus: BookLicenseStatus.unverifiedNeedsCheck,
        ),
      );
    }
    String? next;
    String? prev;
    for (final l in doc.findAllElements('link')) {
      final rel = l.getAttribute('rel');
      final href = l.getAttribute('href');
      if (rel == 'next') next = href;
      if (rel == 'previous') prev = href;
    }
    return CatalogPage<GutenbergBook>(
      items: books,
      nextUrl: next,
      previousUrl: prev,
    );
  }

  /// Fetches acquisition links (EPUB / HTML / TXT / cover) for one OPDS book.
  Future<GutenbergBook> getBookFormats(String id) async {
    final resp = await _client
        .get(Uri.parse('$baseUrl/ebooks/$id.opds'), headers: _headers)
        .timeout(const Duration(seconds: 25));
    if (resp.statusCode != 200) {
      throw HttpException('Gutenberg OPDS book HTTP ${resp.statusCode}');
    }
    final doc = XmlDocument.parse(resp.body);
    String? title;
    final authors = <BookAuthor>[];
    for (final entry in doc.findAllElements('entry')) {
      title ??= entry.findElements('title').firstOrNull?.innerText.trim();
      for (final a in entry.findElements('author')) {
        final name = a.findElements('name').firstOrNull?.innerText.trim();
        if (name != null && name.isNotEmpty) {
          authors.add(BookAuthor(name: name));
        }
      }
    }
    String? epub;
    String? html;
    String? txt;
    String? cover;
    for (final l in doc.findAllElements('link')) {
      final type = (l.getAttribute('type') ?? '').toLowerCase();
      final href = l.getAttribute('href');
      if (href == null || !href.startsWith('http')) continue;
      if (type.startsWith('application/epub+zip')) epub ??= href;
      if (type.startsWith('text/html')) html ??= href;
      if (type.startsWith('text/plain')) txt ??= href;
      if (type.startsWith('image/jpeg') &&
          (l.getAttribute('rel') ?? '').contains('image')) {
        cover ??= href;
      }
    }
    return GutenbergBook(
      id: id,
      title: title ?? 'Book $id',
      authors: authors,
      languages: const ['en'],
      subjects: const [],
      sourceProvider: 'Project Gutenberg OPDS (official catalog)',
      copyright: null,
      epubUrl: epub,
      htmlUrl: html,
      textUrl: txt ?? '$baseUrl/ebooks/$id.txt.utf-8',
      coverUrl: cover,
      licenseStatus: BookLicenseStatus.unverifiedNeedsCheck,
    );
  }
}
