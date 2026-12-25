import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('window.__getLexiconSfxB64')
external JSString? getLexiconSfxB64(JSString name);

List<int>? getBundledSfxBytes(String fileName) {
  try {
    final b64 = getLexiconSfxB64(fileName.toJS)?.toDart;
    if (b64 == null) return null;
    return Uint8List.fromList(base64Decode(b64));
  } catch (_) {
    return null;
  }
}
