import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('lexiconStartup.sound')
external JSPromise<JSString?> _sound(JSString name);

Future<Uint8List?> getBundledSfxBytes(String fileName) async {
  final b64 = (await _sound(fileName.toJS).toDart)?.toDart;
  return b64 == null ? null : base64Decode(b64);
}
