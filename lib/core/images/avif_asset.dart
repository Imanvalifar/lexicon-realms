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

  // The atlas can otherwise fill the global cache with nearly 100 MiB of
  // decoded terrain. Keep enough full-size entries for three islands plus a
  // landscape without imposing a cache limit on unrelated Flutter images.
  static const _fullSizeLimit = 10;
  static final _recent = <AvifAsset>{};

  @override
  void resolveStreamForKey(
    ImageConfiguration configuration,
    ImageStream stream,
    AvifAsset key,
    ImageErrorListener handleError,
  ) {
    super.resolveStreamForKey(configuration, stream, key, handleError);
    if (key.thumbnailWidth != null) return;
    _recent
      ..remove(key)
      ..add(key);
    if (_recent.length <= _fullSizeLimit) return;

    final cache = PaintingBinding.instance.imageCache;
    for (final old in _recent.toList(growable: false)) {
      if (_recent.length <= _fullSizeLimit || old == key) break;
      final status = cache.statusForKey(old);
      if (status.live || status.pending) continue;
      _recent.remove(old);
      cache.evict(old, includeLive: false);
    }
  }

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

  /// Direct callers own the result. Live scenes go through the image cache.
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
