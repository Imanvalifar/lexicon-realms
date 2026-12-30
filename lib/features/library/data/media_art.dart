import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/images/avif_native.dart';

/// Native media APIs need a local file, not a Flutter asset key. Only the
/// finite set of reviewed bundled illustrations and world scenes is accepted.
class MediaArt {
  MediaArt({this.directory = getTemporaryDirectory});

  final Future<Directory> Function() directory;
  final _pending = <String, Future<Uri>>{};
  static const size = 512;

  Future<Uri> resolve(String asset) => _pending.putIfAbsent(
    asset,
    () => _cache(asset).whenComplete(() {
      _pending.remove(asset);
    }),
  );

  Future<Uri> _cache(String asset) async {
    final scene = asset.endsWith('.avif');
    final bytes = await rootBundle.load(asset);
    final folder = Directory('${(await directory()).path}/reading-art-v1');
    await folder.create(recursive: true);
    final source = bytes.buffer.asUint8List(
      bytes.offsetInBytes,
      bytes.lengthInBytes,
    );
    final key = sha256.convert(source);
    final file = File('${folder.path}/$key.${scene ? "png" : "jpg"}');
    if (await file.exists() && await file.length() > 0) return file.uri;
    // The reviewed JPEGs are already square, 364px or 546px. Convert only
    // AVIF scenes for older system decoders, once per bundled scene.
    final data = scene ? await _scene(source) : bytes;
    final temp = File('${file.path}.partial');
    await temp.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    return (await temp.rename(file.path)).uri;
  }

  Future<ByteData> _scene(Uint8List source) async {
    final image = await decodeStill(source, size);
    try {
      final side = (image.width < image.height ? image.width : image.height)
          .toDouble();
      final recording = ui.PictureRecorder();
      final canvas = ui.Canvas(recording);
      canvas.drawImageRect(
        image,
        ui.Rect.fromCenter(
          center: ui.Offset(image.width / 2, image.height / 2),
          width: side,
          height: side,
        ),
        ui.Rect.fromLTWH(0, 0, side, side),
        ui.Paint(),
      );
      final picture = recording.endRecording();
      try {
        final square = await picture.toImage(side.toInt(), side.toInt());
        try {
          return (await square.toByteData(format: ui.ImageByteFormat.png))!;
        } finally {
          square.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      image.dispose();
    }
  }
}
