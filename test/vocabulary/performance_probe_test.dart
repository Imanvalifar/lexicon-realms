import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart' hide WordSense, ExpressionSense;
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';

void main() {
  test('probe: load 20k game words from seed', () async {
    final tmp = Directory.systemTemp.createTempSync('lexicon_perf');
    final gz = File('assets/database/vocabulary_seed.sqlite.gz').readAsBytesSync();
    final file = File('${tmp.path}/v.sqlite')..writeAsBytesSync(gzip.decode(gz));
    final db = AppDatabase.openFile(file);
    final local = LocalVocabularyDataSource(db);
    final sw = Stopwatch()..start();
    final words = await local.getGameWordItems();
    sw.stop();
    // ignore: avoid_print
    print('PERF getGameWordItems: ${words.length} words in ${sw.elapsedMilliseconds} ms');
    final sw2 = Stopwatch()..start();
    final hits = await local.searchEnglish('run', 30);
    sw2.stop();
    // ignore: avoid_print
    print('PERF searchEnglish: ${hits.length} hits in ${sw2.elapsedMilliseconds} ms');
    final sw3 = Stopwatch()..start();
    final fa = await local.searchPersian('دویدن', 30);
    sw3.stop();
    // ignore: avoid_print
    print('PERF searchPersian: ${fa.length} hits in ${sw3.elapsedMilliseconds} ms');
    await db.close();
    tmp.deleteSync(recursive: true);
  });
}
