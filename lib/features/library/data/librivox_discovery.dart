import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../books/data/datasources/book_local_data_source.dart';
import '../domain/catalog_record.dart';
import '../domain/library_item.dart';
import '../domain/reviewed_edition.dart';

/// Read only bibliographic fields from the public LibriVox collection.
/// The recording, cover, track URLs and text are never imported here.
class LibriVoxDiscovery {
  LibriVoxDiscovery(this.local, this.client);
  final BookLocalDataSource local;
  final http.Client client;
  final _jobs = <String, Future<List<CatalogRecord>>>{};
  static const _children = {
    'nursery_alice_1705_librivox': ('The Nursery Alice', 'Lewis Carroll'),
    'thetaleofpeterrabbitandothers_2008_librivox': (
      'The Tale of Peter Rabbit and Others',
      'Beatrix Potter',
    ),
  };
  static const _pageSize = 20;
  static const _maxPages = 2;

  static List<String> _terms(String input) => RegExp('[a-z0-9]+')
      .allMatches(input.toLowerCase())
      .map((m) => m[0]!)
      .where(
        (w) => !const {'and', 'of', 'the', 'in', 'a', 'librivox'}.contains(w),
      )
      .take(8)
      .toList();

  Future<List<CatalogRecord>> search(
    String input, {
    required bool children,
    bool refresh = false,
  }) {
    var terms = _terms(input);
    if (terms.isEmpty || terms.join().length < 3) return Future.value([]);
    if (children) {
      // Only send a reviewed work title, never arbitrary typed child input.
      final safe = _children.values.where((work) {
        final tokens = _terms('${work.$1} ${work.$2}');
        return terms.every(tokens.contains);
      }).firstOrNull;
      if (safe == null) return Future.value([]);
      terms = _terms(safe.$1);
    }
    final key = 'lv-public-v1:$children:${textDigest(terms.join(" "))}';
    return _jobs.putIfAbsent(
      key,
      () => _lookup(key, terms, children, refresh).whenComplete(() {
        _jobs.remove(key);
      }),
    );
  }

  Future<List<CatalogRecord>> _lookup(
    String key,
    List<String> terms,
    bool children,
    bool refresh,
  ) async {
    final cached = await local.getCachedApiResponse(
      key,
      maxAge: const Duration(days: 30),
    );
    if (!refresh &&
        cached != null &&
        await local.getCachedApiResponse(key) != null) {
      return _parse(jsonDecode(cached) as List, children);
    }
    final docs = <Object?>[];
    final all = terms.map((w) => '"$w"').join(' AND ');
    try {
      for (var page = 1; page <= _maxPages; page++) {
        final uri = Uri.https('archive.org', '/advancedsearch.php', {
          'q': 'collection:librivoxaudio AND (title:($all) OR creator:($all))',
          'fl[]': ['identifier', 'title', 'creator', 'language', 'licenseurl'],
          'rows': '$_pageSize',
          'page': '$page',
          'output': 'json',
        });
        final response = await client
            .get(uri)
            .timeout(const Duration(seconds: 9));
        if (response.statusCode != 200 ||
            response.bodyBytes.length > 256 * 1024) {
          throw const FormatException('Catalog unavailable');
        }
        final data =
            jsonDecode(utf8.decode(response.bodyBytes))['response'] as Map;
        final rows = data['docs'] as List;
        docs.addAll(rows);
        if (rows.length < _pageSize ||
            docs.length >= (data['numFound'] as int)) {
          break;
        }
      }
    } catch (_) {
      if (docs.isEmpty) {
        if (cached == null) rethrow;
        return _parse(jsonDecode(cached) as List, children);
      }
    }
    final entries = _parse(docs, children);
    await local.cacheApiResponse(
      key,
      provider: 'LibriVox via Internet Archive',
      payloadJson: jsonEncode([
        for (final entry in entries)
          {
            'identifier': entry.archiveId,
            'title': entry.title,
            'creator': entry.author,
            'language': 'eng',
            'licenseurl': entry.notice.toString(),
          },
      ]),
    );
    return entries;
  }

  static List<CatalogRecord> _parse(List rows, bool children) {
    final works = <String, CatalogRecord>{};
    for (final row in rows.whereType<Map>()) {
      final id = row['identifier'],
          title = row['title'],
          author = row['creator'];
      if (id is! String ||
          !RegExp(r'^[a-zA-Z0-9._-]+_librivox$').hasMatch(id) ||
          title is! String ||
          author is! String ||
          title.trim().isEmpty ||
          author.trim().isEmpty ||
          !{'eng', 'English', 'en'}.contains(row['language']) ||
          !CatalogPolicy.isUnbranded('$title $author')) {
        continue;
      }
      if (children && _children[id] != (title, author)) continue;
      final license = Uri.tryParse(row['licenseurl']?.toString() ?? '');
      if (license == null ||
          !{'http', 'https'}.contains(license.scheme) ||
          license.host != 'creativecommons.org' ||
          !{
            '/publicdomain/mark/1.0/',
            '/licenses/publicdomain/',
          }.contains(license.path)) {
        continue;
      }
      final hit = CatalogRecord(
        id,
        title,
        author,
        Uri.https('creativecommons.org', license.path),
      );
      final existing = works[hit.key];
      if (existing == null || existing.title.length > title.length) {
        works[hit.key] = hit;
      }
    }
    return works.values.toList();
  }
}
