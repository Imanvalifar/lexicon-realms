import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// One sheet per active world. Ignore stale loads after a switch or disposal.
mixin BoardSprites<T extends StatefulWidget> on State<T> {
  String get sheetPath;
  String? _path;
  ui.Image? spriteSheet;
  int _revision = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final path = sheetPath;
    if (_path == path) return;
    _path = path;
    spriteSheet?.dispose();
    spriteSheet = null;
    unawaited(_load(path, ++_revision));
  }

  Future<void> _load(String path, int revision) async {
    try {
      final bytes = await rootBundle.load(path);
      if (!mounted || revision != _revision) return;
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      try {
        final image = (await codec.getNextFrame()).image;
        if (mounted && revision == _revision) {
          setState(() => spriteSheet = image);
        } else {
          image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (error) {
      debugPrint('Using vector pieces for $path: $error');
    }
  }

  @override
  void dispose() {
    spriteSheet?.dispose();
    super.dispose();
  }
}
