import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/features/library/data/speech/pack_download.dart';
import 'package:lexicon_realms/features/library/data/speech/tiny_catalog.dart';
import 'package:lexicon_realms/features/library/domain/download_control.dart';

void main() {
  const base =
      'https://raw.githubusercontent.com/mallahyari/tiny-ava/$tinyRevision/demo/assets/';
  final file = tinyPack.files.first;
  final bytes = List<int>.generate(file.size, (index) => index % 256);

  test('only the five pinned Tiny-Ava objects can be requested', () {
    final source = PackDownload();
    expect(tinyPack.files.map((f) => source.location(f).toString()), [
      '${base}tiny-ava-v2.json',
      '${base}tiny-ava-v2.onnx',
      '${base}lexicon_en.tsv',
      '${base}g2p/g2p_decoder.onnx',
      '${base}g2p/g2p_encoder.onnx',
    ]);
    expect(tinyPack.bytes, 48254906);
    expect(
      () => source.location((name: '../model', size: 1, sha256: file.sha256)),
      throwsFormatException,
    );
  });

  for (final partial in [true, false]) {
    test('restore missing bytes when Range support is $partial', () async {
      const offset = 100;
      final source = PackDownload(
        client: () => MockClient((request) async {
          expect(request.headers['Range'], 'bytes=100-');
          expect(request.url.query, isEmpty);
          expect(request.followRedirects, isFalse);
          return partial
              ? http.Response.bytes(
                  bytes.sublist(offset),
                  206,
                  headers: {
                    'content-range':
                        'bytes $offset-${file.size - 1}/${file.size}',
                  },
                )
              : http.Response.bytes(bytes, 200);
        }),
      );
      final body = await source.open(file, offset, DownloadControl());
      expect(
        await body.expand((chunk) => chunk).toList(),
        bytes.sublist(offset),
      );
    });
  }

  test(
    'redirects, invalid ranges, truncated and oversized files fail closed',
    () async {
      for (final response in [
        http.Response.bytes(bytes, 302),
        http.Response.bytes(
          bytes,
          206,
          headers: {'content-range': 'bytes 2-10/12'},
        ),
        http.Response.bytes(bytes.sublist(1), 200),
        http.Response.bytes([...bytes, 0], 200),
      ]) {
        final source = PackDownload(
          client: () => MockClient((_) async => response),
        );
        final body = await source.open(file, 0, DownloadControl());
        await expectLater(
          body.drain<void>(),
          throwsA(anyOf(isA<http.ClientException>(), isA<FormatException>())),
        );
      }
    },
  );
  test('cancel before subscribing never contacts the source', () async {
    final source = PackDownload(client: () => throw StateError('network'));
    final control = DownloadControl()..cancel();
    final body = await source.open(file, 0, control);
    await expectLater(body.drain<void>(), throwsA(isA<DownloadCancelled>()));
  });
}
