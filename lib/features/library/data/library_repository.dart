import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../books/data/datasources/book_local_data_source.dart';
import '../../books/domain/entities/book_models.dart';
import '../../books/domain/repositories/book_repository.dart';
import '../../books/domain/services/book_text_source_resolver.dart';
import '../../books/domain/services/reviewed_classic.dart';
import '../../story_reader/domain/entities/story_models.dart';
import '../../story_reader/domain/repositories/story_repository.dart';
import '../domain/catalog_record.dart';
import '../domain/library_item.dart';
import '../domain/reading_position.dart';
import '../domain/reviewed_edition.dart';
import 'edition_store.dart';
import 'librivox_discovery.dart';

/// Publishers normalize to a single edition type before world policy is
/// applied. Source names and notices are only used on the credits route.
abstract interface class CatalogAdapter {
  Future<List<LibraryItem>> fetch(String query, {required bool refresh});
}

class StoryAdapter implements CatalogAdapter {
  StoryAdapter(this.catalog, this.source);
  final ReviewedCatalog catalog;
  final CatalogSource source;
  @override
  Future<List<LibraryItem>> fetch(String query, {required bool refresh}) async {
    final editions = await catalog.read();
    final results = <LibraryItem>[];
    for (final e in editions.values) {
      final lida = e.summary.provider == StoryProvider.lida;
      if (lida != (source == CatalogSource.lida)) continue;
      // The Canadian and Global collections share the same reviewed English
      // files. Canonical IDs collapse aliases, including offline downloads.
      final item = LibraryItem.story(e, sourceOverride: source);
      if (item.matches(query)) results.add(item);
    }
    return results;
  }
}

class ClassicAdapter implements CatalogAdapter {
  ClassicAdapter(this.books);
  final BookRepository books;
  @override
  Future<List<LibraryItem>> fetch(String query, {required bool refresh}) async {
    final booksFound = query.isEmpty
        ? await books.discover(refresh: refresh)
        : await books.search(query, useCache: !refresh);
    return booksFound.map(LibraryItem.book).toList();
  }
}

/// Optional operator-authorized OPDS 2.0 subset. Never embed a patron token
/// or scrape a paywalled feed. The deployment must review the US territory,
/// rights and permitted distribution of every acquisition on its own host.
class StandardEbooksAdapter implements CatalogAdapter {
  StandardEbooksAdapter(this.endpoint, this.local, this.client);
  final Uri endpoint;
  final BookLocalDataSource local;
  final http.Client client;
  static const configured = String.fromEnvironment('LEXICON_REVIEWED_OPDS');

  @override
  Future<List<LibraryItem>> fetch(String query, {required bool refresh}) async {
    if (endpoint.scheme != 'https' ||
        endpoint.userInfo.isNotEmpty ||
        endpoint.hasQuery) {
      throw const FormatException('Expected a credential-free OPDS URL');
    }
    final key = 'opds2:${textDigest(endpoint.toString())}';
    var json = refresh ? null : await local.getCachedApiResponse(key);
    if (json == null) {
      final response = await client
          .get(endpoint, headers: {'Accept': 'application/opds+json'})
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200 ||
          response.bodyBytes.length > 2 * 1024 * 1024) {
        throw const FormatException('Feed unavailable');
      }
      json = utf8.decode(response.bodyBytes);
    }
    final publications = (jsonDecode(json) as Map)['publications'] as List;
    final entries = <MatchedBook>[];
    for (final pub in publications.whereType<Map>()) {
      final meta = pub['metadata'] as Map?;
      final id = meta?['identifier'];
      if (meta == null ||
          id is! String ||
          !id.startsWith('https://standardebooks.org/ebooks/') ||
          meta['language'] != 'en' ||
          meta['rights'] !=
              'https://creativecommons.org/publicdomain/zero/1.0/' ||
          meta['title'] is! String) {
        continue;
      }
      final links = pub['links'] as List? ?? [];
      final link = links
          .whereType<Map>()
          .where(
            (l) =>
                l['type'] == 'application/epub+zip' &&
                l['rel'] == 'http://opds-spec.org/acquisition/open-access',
          )
          .firstOrNull?['href'];
      if (link is! String) continue;
      final url = endpoint.resolve(link);
      if (url.origin != endpoint.origin ||
          url.userInfo.isNotEmpty ||
          url.hasQuery) {
        continue;
      }
      final rawAuthors = meta['author'];
      final names = [
        for (final a in rawAuthors is List ? rawAuthors : [rawAuthors])
          if (a is String)
            a
          else if (a is Map && a['name'] is String)
            a['name'] as String,
      ];
      if (names.isEmpty) continue;
      final title = meta['title'] as String;
      entries.add(
        MatchedBook(
          uid: 'se:${textDigest(id)}',
          score: 0,
          matchReasons: const [],
          description: meta['description'] is String
              ? (meta['description'] as String).replaceAll(
                  RegExp(r'<[^>]*>'),
                  '',
                )
              : null,
          legal: BookLegalMetadata(
            sourceProviders: const ['Standard Ebooks'],
            originalTitle: title,
            author: names.join(', '),
            reader: '',
            recordingUrl: '',
            sourceTextUrl: url.toString(),
            copyrightStatus:
                'US public domain · CC0 1.0 editorial contributions',
            attribution: '$title · ${names.join(', ')}\n$id\n${meta['rights']}',
            licenseVerificationStatus:
                BookLicenseStatus.sourceDeclaredPublicDomain,
          ),
        ),
      );
    }
    await local.saveMatchedBooks(entries);
    await local.cacheApiResponse(key, provider: 'OPDS 2', payloadJson: json);
    return entries
        .map(LibraryItem.book)
        .where((item) => item.matches(query))
        .toList();
  }
}

class LibrarySnapshot {
  const LibrarySnapshot(
    this.items,
    this.history, {
    this.partial = false,
    this.records = const [],
  });
  final List<CatalogRecord> records;
  final List<LibraryItem> items;
  final List<ReadingPosition> history;
  final bool partial;
}

class LibraryRepository {
  LibraryRepository(
    this.books,
    this.stories,
    this.catalog,
    this.extras,
    this.progress,
    this.local, {
    http.Client? client,
  }) : client = client ?? http.Client();
  final BookRepository books;
  final StoryRepository stories;
  final ReviewedCatalog catalog;
  final EditionStore extras;
  final ProgressStore progress;
  final BookLocalDataSource local;
  final http.Client client;

  late final _discovery = LibriVoxDiscovery(local, client);

  Future<LibrarySnapshot> shelf(CatalogPolicy policy) async {
    final editions = await catalog.read();
    final localStories = await stories.getOfflineStories();
    final localBooks = await books.search('');
    if (policy.usPublicDomain &&
        BookTextSourceResolver.available &&
        !localBooks.any((b) => b.uid == ReviewedClassic.book.uid)) {
      await local.saveMatchedBooks([ReviewedClassic.book]);
    }
    final files = await extras.list();
    final byUid = {for (final s in localStories) s.uid: s};
    final items = <LibraryItem>[
      for (final b in localBooks) LibraryItem.book(b),
      if (policy.usPublicDomain &&
          BookTextSourceResolver.available &&
          !localBooks.any((b) => b.uid == ReviewedClassic.book.uid))
        const LibraryItem.book(ReviewedClassic.book),
      for (final entry in editions.values)
        _item(
          entry,
          byUid[entry.summary.uid],
          files[entry.summary.uid] ?? const StoredExtras(),
        ),
    ];
    return LibrarySnapshot(policy.rank(items), await progress.recent());
  }

  LibraryItem _item(
    ReviewedEdition entry,
    StorySummary? saved,
    StoredExtras data,
  ) => LibraryItem.story(
    entry,
    local: saved,
    extraBytes: data.bytes,
    hasPersian: data.translated || entry.included && entry.persian != null,
    audioComplete:
        entry.clips.isNotEmpty &&
        (entry.included || data.sections == entry.clips.length),
  );

  Future<LibrarySnapshot> online(
    CatalogPolicy policy,
    String query, {
    required bool refresh,
  }) async {
    final sources = <CatalogAdapter>[
      for (final source in policy.order)
        if ([
          CatalogSource.lida,
          CatalogSource.canada,
          CatalogSource.global,
        ].contains(source))
          StoryAdapter(catalog, source),
      if (policy.usPublicDomain &&
          !policy.children &&
          BookTextSourceResolver.available)
        ClassicAdapter(books),
      if (policy.usPublicDomain &&
          !policy.children &&
          StandardEbooksAdapter.configured.isNotEmpty)
        StandardEbooksAdapter(
          Uri.parse(StandardEbooksAdapter.configured),
          local,
          client,
        ),
    ];
    var partial = false;
    final records = query.isEmpty
        ? Future.value(<CatalogRecord>[])
        : _discovery
              .search(query, children: policy.children, refresh: refresh)
              .catchError((Object _) {
                partial = true;
                return <CatalogRecord>[];
              });
    final results = await Future.wait(
      sources.map((source) async {
        try {
          return await source.fetch(query, refresh: refresh);
        } catch (_) {
          partial = true;
          return <LibraryItem>[];
        }
      }),
    );
    final shelfNow = await shelf(policy);
    final items = policy.rank([...shelfNow.items, ...results.expand((r) => r)]);
    final available = items
        .map((b) => CatalogRecord.workKey(b.title, b.author))
        .toSet();
    final references = (await records)
        .where((r) => !available.contains(r.key))
        .toList();
    return LibrarySnapshot(
      items,
      shelfNow.history,
      partial: partial,
      records: references,
    );
  }

  void dispose() => client.close();
}
