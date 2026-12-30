import 'package:http/http.dart' as http;

import '../../domain/download_control.dart';
import 'tiny_catalog.dart';
import 'voice_pack_store.dart';

/// Only immutable, reviewed model data. No text, identifiers or API keys.
class PackDownload {
  PackDownload({http.Client Function()? client})
    : _client = client ?? http.Client.new;
  final http.Client Function() _client;
  static const _source =
      'https://raw.githubusercontent.com/mallahyari/tiny-ava/$tinyRevision/demo/assets/';

  Uri location(PackFile file) {
    if (!tinyPack.files.contains(file)) {
      throw const FormatException('Unknown file');
    }
    final path = switch (file.name) {
      'tiny-config.json' => 'tiny-ava-v2.json',
      'g2p_encoder.onnx' || 'g2p_decoder.onnx' => 'g2p/${file.name}',
      _ => file.name,
    };
    return Uri.parse(_source).resolve(path);
  }

  Future<Stream<List<int>>> open(
    PackFile file,
    int offset,
    DownloadControl control,
  ) async {
    if (offset < 0 || offset >= file.size) throw RangeError.value(offset);
    return _read(location(file), file.size, offset, control);
  }

  Stream<List<int>> _read(
    Uri uri,
    int size,
    int offset,
    DownloadControl control,
  ) async* {
    control.check();
    final client = _client();
    try {
      final request =
          http.AbortableRequest('GET', uri, abortTrigger: control.aborted)
            ..followRedirects = false
            ..headers['Accept-Encoding'] = 'identity';
      if (offset > 0) request.headers['Range'] = 'bytes=$offset-';
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 20));
      final partial = response.statusCode == 206;
      if (partial
          ? response.headers['content-range'] !=
                'bytes $offset-${size - 1}/$size'
          : response.statusCode != 200) {
        throw http.ClientException('Invalid model response', uri);
      }
      // A server may send the entire object after a Range request.
      // The installer verifies the complete file, including the saved prefix.
      var skip = partial ? 0 : offset;
      var remaining = partial ? size - offset : size;
      if (response.contentLength != null &&
          response.contentLength != remaining) {
        throw const FormatException('Incorrect model size');
      }
      await for (final bytes in response.stream) {
        control.check();
        remaining -= bytes.length;
        if (remaining < 0) throw const FormatException('Oversized response');
        if (skip >= bytes.length) {
          skip -= bytes.length;
          continue;
        }
        yield skip == 0 ? bytes : bytes.sublist(skip);
        skip = 0;
      }
      if (remaining != 0) {
        throw http.ClientException('Incomplete download', uri);
      }
    } finally {
      client.close();
    }
  }
}
