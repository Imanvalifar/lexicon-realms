import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

import '../environment/environment_art.dart';
import 'avif_native.dart' if (dart.library.js_interop) 'avif_web.dart' as codec;

/// Still artwork only. Identical asset and width keys share Flutter's cache,
/// including pending decodes. A scroll or rotation never changes the key.
@immutable
class AvifAsset extends ImageProvider<AvifAsset> {
  const AvifAsset(this.path, {this.thumbnailWidth});

  static final _decodedBytes = {
    for (final art in environments.values)
      art.source: art.width * art.height * 4,
  };

  final String path;
  final int? thumbnailWidth;

  @override
  Future<AvifAsset> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  void resolveStreamForKey(
    ImageConfiguration configuration,
    ImageStream stream,
    AvifAsset key,
    ImageErrorListener handleError,
  ) {
    super.resolveStreamForKey(configuration, stream, key, handleError);
    if (key.thumbnailWidth == null) {
      // Home sources are larger than the map paintings. Budget full
      // resolution RGBA from the same dimensions used by the renderer.
      SceneryCache.touch(key, _decodedBytes[key.path] ?? (4 << 20));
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
      other is AvifAsset &&
      path == other.path &&
      thumbnailWidth == other.thumbnailWidth;

  @override
  int get hashCode => Object.hash(path, thumbnailWidth);
}

/// Limit this cache's contribution to the shared Flutter image cache.
/// Never evict active or pending entries. A transition can temporarily
/// exceed the budget while the previous island is still in view.
abstract final class SceneryCache {
  static const _budget = 20 << 20;
  static final _recent = <Object, int>{};

  static void touch(Object key, int bytes) {
    _recent.remove(key);
    _recent[key] = bytes;
    var total = _recent.values.fold(0, (a, b) => a + b);
    if (total <= _budget) return;
    final cache = PaintingBinding.instance.imageCache;
    for (final old in _recent.keys.toList(growable: false)) {
      if (total <= _budget || old == key) break;
      final status = cache.statusForKey(old);
      if (status.live || status.pending) continue;
      total -= _recent.remove(old)!;
      cache.evict(old, includeLive: false);
    }
  }

  /// The returned handle belongs to the caller. The stream and the cache
  /// retain independent handles, including when a decode is shared.
  static Future<ImageInfo> texture(String path) async {
    final provider = ExactAssetImage(path);
    const config = ImageConfiguration.empty;
    final key = await provider.obtainKey(config);
    final stream = provider.resolve(config);
    final result = Completer<ImageInfo>();
    final listener = ImageStreamListener(
      (info, _) => result.complete(info),
      onError: (Object error, StackTrace? stack) =>
          result.completeError(error, stack),
    );
    stream.addListener(listener);
    try {
      final info = await result.future;
      touch(key, info.sizeBytes);
      return info;
    } finally {
      stream.removeListener(listener);
    }
  }
}
