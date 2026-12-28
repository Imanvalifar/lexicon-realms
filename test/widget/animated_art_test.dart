import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/environment/scenery_renderer.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';

Future<Uint8List> _frame(
  ui.Image base, SceneryRenderer renderer, Size size, double? time,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final depth = canvas.getSaveCount();
  final panel = renderer.profile.panel;
  final wide = panel && size.aspectRatio > 492 / 1024;
  paintImage(
    canvas: canvas,
    rect: Offset.zero & size,
    image: base,
    filterQuality: FilterQuality.low,
    fit: wide ? BoxFit.fill : BoxFit.cover,
    centerSlice: wide ? const Rect.fromLTRB(190, 200, 302, 824) : null,
    scale: wide ? 1024 / size.height : 1,
  );
  if (panel) {
    final scale = size.height / 1024;
    final width = wide ? size.width / scale : 492.0;
    canvas.save();
    canvas.translate((size.width - width * scale) / 2, 0);
    canvas.scale(scale);
    if (time != null) renderer.paint(canvas, Size(width, 1024), time);
    canvas.restore();
  } else if (time != null) {
    renderer.paint(canvas, size, time);
  }
  expect(canvas.getSaveCount(), depth);
  final picture = recorder.endRecording();
  try {
    final result = await picture.toImage(size.width.toInt(), size.height.toInt());
    try {
      final bytes = (await result.toByteData())!;
      return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
    } finally {
      result.dispose();
    }
  } finally {
    picture.dispose();
  }
}

int _differentPixels(Uint8List a, Uint8List b) {
  var changed = 0;
  for (var i = 0; i < a.length; i += 4) {
    if (a[i] != b[i] || a[i + 1] != b[i + 1] || a[i + 2] != b[i + 2]) {
      changed++;
    }
  }
  return changed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final scenes = <String, Scenery>{
    for (final entry in realmProfiles.entries)
      RealmArt.path(null,
        fallback: entry.key,
        children: const {'meadow', 'beach', 'storybook', 'snow'}.contains(entry.key),
      ): entry.value,
    for (final art in GameArt.values)
      for (final entry in (art == GameArt.kid ? kidPanels : adultPanels).entries)
        MapAssets.terrain(entry.key, art): entry.value,
  };
  for (final scene in scenes.entries) {
    test('AVIF motion and coverage / ${scene.key}', () async {
      final renderer = SceneryRenderer(scene.value);
      final image = await AvifAsset(scene.key).decodeImage();
      addTearDown(image.dispose);
      final panel = scene.value.panel;
      expect(image.width / image.height,
          closeTo(panel ? 492 / 1024 : scene.value.aspect!, .00001));
      for (final size in panel
          ? const [Size(194, 480), Size(510, 320)]
          : const [Size(200, 432), Size(480, 224)]) {
        final base = await _frame(image, renderer, size, null);
        final first = await _frame(image, renderer, size, 1.75);
        final later = await _frame(image, renderer, size, 4.25);
        final changed = _differentPixels(first, later);
        expect(changed, greaterThan(6), reason: 'frozen or cropped out at $size');
        expect(_differentPixels(base, first), lessThan(size.width * size.height * .18),
            reason: 'overlay obscures too much of $size');
        if (panel) {
          final edge = (size.height * .9).ceil() * size.width.toInt() * 4;
          expect(_differentPixels(Uint8List.sublistView(base, edge),
              Uint8List.sublistView(first, edge)), 0, reason: 'overlap must remain clear');
        }
      }
    });
  }
}
