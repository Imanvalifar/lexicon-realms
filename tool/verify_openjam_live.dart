// Verifies the live Openjam endpoints used by the app and prints their status
// and response shapes. Run with: dart run tool/verify_openjam_live.dart
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lexicon_realms/features/vocabulary/data/datasources/openjam_parser.dart';

Future<void> main() async {
  final client = http.Client();
  const base = 'https://openjam.amirj4m.com';
  final results = <String, String>{};

  Future<void> check(String label, String path, void Function(Map<String, dynamic>) verify) async {
    try {
      final sw = Stopwatch()..start();
      final res = await client.get(Uri.parse('$base$path')).timeout(const Duration(seconds: 20));
      sw.stop();
      if (res.statusCode != 200) {
        results[label] = 'HTTP ${res.statusCode} in ${sw.elapsedMilliseconds} ms — ${res.body.substring(0, res.body.length.clamp(0, 120))}';
        return;
      }
      final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      verify(json);
      results[label] = 'OK (200) in ${sw.elapsedMilliseconds} ms';
    } catch (e) {
      results[label] = 'ERROR: $e';
    }
  }

  await check('/v1/meta', '/v1/meta', (j) {
    if (j['dataset_version'] == null) throw StateError('missing dataset_version');
  });
  await check('/v1/bulk/manifest', '/v1/bulk/manifest', (j) {
    if (j['files'] is! Map) throw StateError('missing files map');
    final files = j['files'] as Map;
    if (files['words'] == null || files['categories'] == null) {
      throw StateError('missing bulk URLs');
    }
    stdout.writeln('manifest dataset_version: ${j['dataset_version']}');
    stdout.writeln('manifest files: ${jsonEncode(files)}');
  });
  await check('/v1/categories/groups', '/v1/categories/groups', (j) {
    final groups = j['groups'] as List?;
    if (groups == null || groups.isEmpty) throw StateError('empty groups');
    stdout.writeln('groups: ${groups.length}');
  });
  await check('/v1/words/bank', '/v1/words/bank', (j) {
    final entry = OpenjamParser.parseWord(j);
    stdout.writeln('word /bank/: level=${entry.level}, senses=${entry.senses.length}, translations=${entry.senses.map((s) => s.translationFa).toList()}');
  });
  await check('/v1/search?q=run&mode=prefix', '/v1/search?q=run&from=en&mode=prefix&limit=5', (j) {
    final entries = OpenjamParser.parseSearchResults(j);
    stdout.writeln('search run results: ${entries.length} -> ${entries.map((e) => e.english).toList()}');
  });
  await check('/v1/autocomplete?q=ru', '/v1/autocomplete?q=ru&lang=en&limit=5', (_) {});
  await check('/v1/expressions?level=B1', '/v1/expressions?level=B1&limit=5', (j) {
    final list = OpenjamParser.parseExpressions(j);
    stdout.writeln('expressions B1: ${list.length} -> ${list.map((e) => e.english).toList()}');
  });
  await check('/v1/random?level=A1&lang=fa', '/v1/random?level=A1&lang=fa', (_) {});

  stdout.writeln('--- Live Openjam endpoint summary ---');
  results.forEach((k, v) => stdout.writeln('$k : $v'));

  // Audio URL reachability (HEAD request against audio CDN).
  try {
    final head = await client
        .send(http.Request('HEAD', Uri.parse('https://audio.openjam.amirj4m.com/us/apple.mp3')))
        .timeout(const Duration(seconds: 15));
    stdout.writeln('Audio CDN /us/apple.mp3 : HTTP ${head.statusCode}');
  } catch (e) {
    stdout.writeln('Audio CDN /us/apple.mp3 : ERROR $e');
  }
  client.close();
}
