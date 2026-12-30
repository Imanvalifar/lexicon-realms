import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/features/books/data/datasources/book_local_data_source.dart';
import 'package:lexicon_realms/features/library/data/librivox_discovery.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

void main() {
  test('metadata requests share work, enforce the full child allowlist and persist offline', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final local = BookLocalDataSource(db);
    const item = {
      'identifier': 'nursery_alice_1705_librivox',
      'title': 'The Nursery Alice',
      'creator': 'Lewis Carroll',
      'language': 'eng',
      'licenseurl': 'http://creativecommons.org/publicdomain/mark/1.0/',
    };
    var count = 0;
    final client = MockClient((request) async {
      count++;
      expect(request.url.host, 'archive.org');
      expect(
        request.url.queryParameters['q'],
        contains('collection:librivoxaudio'),
      );
      expect(request.url.queryParameters['q'], isNot(contains('private')));
      return http.Response(
        jsonEncode({
          'response': {
            'numFound': 5,
            'docs': [
              {...item, 'title': 'Other book'},
              {...item, 'identifier': 'unreviewed_librivox'},
              {
                ...item,
                'licenseurl': 'https://creativecommons.org/licenses/by-nc/4.0/',
              },
              item,
              item,
            ],
          },
        }),
        200,
      );
    });
    final lookup = LibriVoxDiscovery(local, client);
    expect(await lookup.search('private unknown', children: true), isEmpty);
    final views = await Future.wait([
      lookup.search('Alice', children: true),
      lookup.search(' ALICE ', children: true),
    ]);
    expect(views.first.single.title, item['title']);
    expect(views.last.single.archiveId, item['identifier']);
    expect(count, 1);
    final cached = LibriVoxDiscovery(
      local,
      MockClient((_) => throw StateError('offline')),
    );
    expect(
      (await cached.search(
        'Alice',
        children: true,
        refresh: true,
      )).single.author,
      item['creator'],
    );
  });
}
