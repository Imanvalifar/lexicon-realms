import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../domain/entities/book_models.dart';
import '../../domain/services/book_matcher.dart';

/// Live client for the official LibriVox API.
/// https://librivox.org/api/info
///
/// - `limit` is capped at the documented maximum of 500; `offset` provides
///   pagination for larger result sets.
/// - `extended=1` includes `sections` (chapter tracks + readers), `genres`,
///   `translators` and `url_iarchive`; `coverart=1` includes cover image URLs.
/// - Requests are throttled and the response metadata should be cached by the
///   repository to avoid excessive API traffic.
class LibriVoxApi {
  LibriVoxApi({
    http.Client? client,
    this.baseUrl = 'https://librivox.org/api/feed/',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  static const int maxLimit = 500;
  static const Duration minRequestSpacing = Duration(milliseconds: 700);
  DateTime? _lastRequestAt;

  Future<http.Response> _get(
    String endpoint,
    Map<String, String> params, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final spacing = _lastRequestAt == null
        ? Duration.zero
        : minRequestSpacing - DateTime.now().difference(_lastRequestAt!);
    if (spacing > Duration.zero) {
      await Future<void>.delayed(spacing);
    }
    _lastRequestAt = DateTime.now();
    final uri = Uri.parse('$baseUrl$endpoint')
        .replace(queryParameters: {'format': 'json', ...params});
    return _client.get(uri).timeout(timeout);
  }

  static Map<String, dynamic>? _asMap(dynamic v) =>
      v is Map<String, dynamic> ? v : null;

  static List<dynamic> _asList(dynamic v) =>
      v is List ? v : (v is Map ? v.values.toList() : const []);

  static List<Map<String, dynamic>> _maps(dynamic v) =>
      _asList(v).whereType<Map<String, dynamic>>().toList();

  Future<List<LibriVoxAudiobook>> searchAudiobooks({
    String? title,
    String? author,
    int limit = 20,
    int offset = 0,
    bool extended = false,
    bool coverart = false,
  }) async {
    final safeLimit = limit.clamp(1, maxLimit);
    final safeOffset = offset < 0 ? 0 : offset;
    final params = <String, String>{
      'limit': '$safeLimit',
      if (safeOffset > 0) 'offset': '$safeOffset',
      if (extended) 'extended': '1',
      if (coverart) 'coverart': '1',
      if (title != null && title.trim().isNotEmpty) 'title': title.trim(),
      if (author != null && author.trim().isNotEmpty) 'author': author.trim(),
    };
    var resp = await _get('audiobooks/', params);
    var books = _extractBooks(resp);
    if (books.isEmpty && title != null && title.trim().isNotEmpty) {
      // LibriVox `title` is anchored/exact; `^` wildcard matches title prefix.
      final firstWord = title.trim().split(RegExp(r'\s+')).first;
      final anchored = <String, String>{...params, 'title': '^$firstWord'};
      resp = await _get('audiobooks/', anchored);
      books = _extractBooks(resp);
    }
    return books;
  }

  List<LibriVoxAudiobook> _extractBooks(http.Response resp) {
    if (resp.statusCode == 404) return const []; // documented "not found"
    if (resp.statusCode != 200) {
      throw HttpException('LibriVox HTTP ${resp.statusCode}');
    }
    final decoded = json.decode(resp.body);
    final root = _asMap(decoded);
    if (root == null) return const [];
    return _maps(root['books']).map(parseBook).toList();
  }

  Future<LibriVoxAudiobook?> getAudiobook(
    String id, {
    bool extended = true,
    bool coverart = true,
  }) async {
    final resp = await _get('audiobooks/', {
      'id': id,
      if (extended) 'extended': '1',
      if (coverart) 'coverart': '1',
    });
    final books = _extractBooks(resp);
    return books.isEmpty ? null : books.first;
  }

  Future<List<LibriVoxChapter>> getAudiotracks(
    String projectId, {
    int limit = maxLimit,
    int offset = 0,
  }) async {
    final resp = await _get('audiotracks/', {
      'project_id': projectId,
      'limit': '${limit.clamp(1, maxLimit)}',
      if (offset > 0) 'offset': '$offset',
    });
    if (resp.statusCode == 404) return const [];
    if (resp.statusCode != 200) {
      throw HttpException('LibriVox tracks HTTP ${resp.statusCode}');
    }
    final root = _asMap(json.decode(resp.body));
    if (root == null) return const [];
    final list = _maps(root['sections'] ?? root['tracks']);
    return [
      for (var i = 0; i < list.length; i++)
        parseChapter(list[i], fallbackIndex: i),
    ];
  }

  Future<List<BookAuthor>> getAuthors({String? id, String? lastName}) async {
    final resp = await _get('authors/', {'id': ?id, 'last_name': ?lastName});
    if (resp.statusCode != 200) return const [];
    final root = _asMap(json.decode(resp.body));
    if (root == null) return const [];
    return _maps(root['authors'] ?? root['author'])
        .map(BookAuthor.fromJson)
        .toList();
  }

  static String? _str(dynamic v) => v?.toString();

  static String _directMp3Url(String? listenUrl) {
    final raw = (listenUrl ?? '').trim();
    // LibriVox currently returns a direct archive.org MP3 URL in listen_url.
    // If a track page URL is ever returned, keep it so the caller can validate
    // the response content-type / MP3 magic before caching.
    return raw;
  }

  static BookAuthor _parseAuthor(Map<String, dynamic> m) {
    final first = _str(m['first_name']) ?? '';
    final last = _str(m['last_name']) ?? '';
    final name = _str(m['name']) ?? '$first $last'.trim();
    return BookAuthor(
      name: name,
      id: _str(m['id']),
      firstName: first.isEmpty ? null : first,
      lastName: last.isEmpty ? null : last,
      birthYear: int.tryParse(_str(m['dob']) ?? ''),
      deathYear: int.tryParse(_str(m['dod']) ?? ''),
    );
  }

  static LibriVoxChapter parseChapter(
    Map<String, dynamic> m, {
    int fallbackIndex = 0,
  }) {
    final readers = [
      for (final r in _maps(m['readers']))
        if (r['display_name'] != null) r['display_name'].toString(),
    ];
    return LibriVoxChapter(
      id: _str(m['id']) ?? 'track_$fallbackIndex',
      number:
          int.tryParse(_str(m['section_number']) ?? '') ?? fallbackIndex + 1,
      title: _str(m['title']) ?? 'Chapter ${fallbackIndex + 1}',
      listenUrl: _directMp3Url(_str(m['listen_url'])),
      language: _str(m['language']),
      durationSeconds: int.tryParse(_str(m['playtime']) ?? ''),
      readers: readers,
    );
  }

  static LibriVoxAudiobook parseBook(Map<String, dynamic> m) {
    final authors = _maps(m['authors']).map(_parseAuthor).toList();
    final sectionMaps = _maps(m['sections']);
    final chapters = [
      for (var i = 0; i < sectionMaps.length; i++)
        parseChapter(sectionMaps[i], fallbackIndex: i),
    ];
    final readers = <String>[];
    for (final c in chapters) {
      for (final r in c.readers) {
        if (!readers.contains(r)) readers.add(r);
      }
    }
    final textSource = _str(m['url_text_source']);
    final licenseStatus =
        textSource != null && !textSource.contains('gutenberg.org')
        ? BookLicenseStatus.thirdPartyTextCheckRequired
        : BookLicenseStatus.sourceDeclaredPublicDomain;

    return LibriVoxAudiobook(
      id: _str(m['id']) ?? '',
      title: _str(m['title']) ?? 'Untitled',
      description: _str(m['description']),
      authors: authors,
      numSections:
          int.tryParse(_str(m['num_sections']) ?? '') ?? chapters.length,
      chapters: chapters,
      urlTextSource: textSource,
      gutenbergIdFromTextSource: BookMatcher.extractGutenbergId(textSource),
      language: _str(m['language']),
      copyrightYear: int.tryParse(_str(m['copyright_year']) ?? ''),
      urlLibrivox: _str(m['url_librivox']),
      urlIarchive: _str(m['url_iarchive']),
      urlRss: _str(m['url_rss']),
      urlZip: _str(m['url_zip_file']),
      coverUrl: _str(m['coverart_jpg']),
      coverThumbnailUrl: _str(m['coverart_thumbnail']),
      readers: readers,
      genres: [
        for (final g in _maps(m['genres']))
          if (g['name'] != null) g['name'].toString(),
      ],
      totalTimeSeconds: int.tryParse(_str(m['totaltimesecs']) ?? ''),
      licenseStatus: licenseStatus,
    );
  }
}
