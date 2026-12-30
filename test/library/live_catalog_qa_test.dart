import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:lexicon_realms/features/books/data/datasources/book_local_data_source.dart';
import 'package:lexicon_realms/features/library/data/librivox_discovery.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

void main() {
  test(
    'Live eligible bibliographic records and offline cache',
    () async {
      final db = AppDatabase.memory();
      final client = http.Client();
      addTearDown(db.close);
      addTearDown(client.close);
      final catalog = LibriVoxDiscovery(BookLocalDataSource(db), client);
      for (final (query, children) in [
        ('Pride and Prejudice', false),
        ('Alice', true),
        ('Peter Rabbit', true),
      ]) {
        final hits = await catalog.search(query, children: children);
        printOnFailure('$query ${hits.map((h) => h.archiveId).toList()}');
        expect(hits, isNotEmpty);
      }
      client.close();
      expect(
        (await catalog.search(
          '  PRIDE   and   prejudice ',
          children: false,
        )).any((hit) => hit.author == 'Jane Austen'),
        isTrue,
      );
    },
    skip: !const bool.fromEnvironment('LIVE_BOOK_CATALOG'),
    timeout: const Timeout(Duration(seconds: 65)),
  );
}
