import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/download_control.dart';

Future<Uint8List> fetchBytes(
  http.Client client,
  Uri uri, {
  required int limit,
  DownloadControl? control,
  int? expected,
  int completed = 0,
  int? whole,
}) async {
  control?.check();
  if (uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
    throw const FormatException('Expected secure download');
  }
  final request = http.AbortableRequest(
    'GET',
    uri,
    abortTrigger: control?.aborted,
  );
  final response = await client
      .send(request)
      .timeout(const Duration(seconds: 25));
  if (response.statusCode != 200 || (response.contentLength ?? 0) > limit) {
    await response.stream.listen(null).cancel();
    throw http.ClientException('HTTP ${response.statusCode}', uri);
  }
  final data = BytesBuilder(copy: false);
  await for (final chunk in response.stream.timeout(
    const Duration(seconds: 20),
  )) {
    control?.check();
    if (data.length + chunk.length > limit) {
      throw const FormatException('Download too large');
    }
    data.add(chunk);
    control?.onBytes?.call(
      completed + data.length,
      whole ?? expected ?? response.contentLength,
    );
  }
  control?.check();
  if (data.isEmpty || (expected != null && data.length != expected)) {
    throw const FormatException('Incomplete download');
  }
  return data.takeBytes();
}
