import 'dart:ui' as ui;

import 'package:avif_native/avif_native.dart';
import 'package:flutter/foundation.dart';

typedef _Pixels = ({Uint8List rgba, int width, int height});

_Pixels _unpack(Uint8List bytes) {
  // Flutter consumes premultiplied RGBA. This matters at the transparent
  // edges that blend neighboring stretches of terrain.
  final image = decodeAvif(bytes, premultiplyAlpha: true);
  return (
    rgba: image.frames.single.rgba,
    width: image.width,
    height: image.height,
  );
}

Future<ui.Image> decodeStill(Uint8List bytes, int? thumbnailWidth) async {
  final pixels = await compute(_unpack, bytes, debugLabel: 'AVIF background');
  final buffer = await ui.ImmutableBuffer.fromUint8List(pixels.rgba);
  try {
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: pixels.width,
      height: pixels.height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    try {
      final codec = await descriptor.instantiateCodec(targetWidth: thumbnailWidth);
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}
