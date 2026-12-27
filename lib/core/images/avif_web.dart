import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui_web' as ui_web;

import 'package:web/web.dart' as web;

@JS('createImageBitmap')
external JSPromise<web.ImageBitmap> _createBitmap(
  web.Blob blob,
  web.ImageBitmapOptions options,
);

Future<ui.Image> decodeStill(Uint8List bytes, int? thumbnailWidth) async {
  final file = web.Blob(
    <web.BlobPart>[bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'image/avif'),
  );
  final options = web.ImageBitmapOptions(premultiplyAlpha: 'premultiply');
  if (thumbnailWidth != null) options.resizeWidth = thumbnailWidth;
  final bitmap = await _createBitmap(file, options).toDart;
  // Flutter takes ownership, avoiding a readback through a canvas or PNG.
  return ui_web.createImageFromImageBitmap(bitmap);
}
