import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

import 'avif_native.dart' if (dart.library.js_interop) 'avif_web.dart' as codec;

/// Still artwork only. Identical asset and width keys share Flutter's cache,
/// including pending decodes. A scroll or rotation never changes the key.
@immutable
class AvifAsset extends ImageProvider<AvifAsset> {
  const AvifAsset(this.path, {this.thumbnailWidth});

  final String path;
  final int? thumbnailWidth;

  @override
  Future<AvifAsset> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(AvifAsset key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(key._load());

  Future<ImageInfo> _load() async {
    try {
      return ImageInfo(image: await decodeImage(), debugLabel: path);
    } catch (_) {
      PaintingBinding.instance.imageCache.evict(this);
      rethrow;
    }
  }

  /// Flame owns and disposes its own image instead of disposing a shared
  /// Flutter cache entry. Both paths use the same platform decoder.
  Future<ui.Image> decodeImage() async {
    final bytes = await rootBundle.load(path);
    return codec.decodeStill(
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      thumbnailWidth,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AvifAsset && path == other.path &&
      thumbnailWidth == other.thumbnailWidth;

  @override
  int get hashCode => Object.hash(path, thumbnailWidth);
}
