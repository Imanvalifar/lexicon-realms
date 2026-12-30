import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/environment/environment_renderer.dart';
import 'package:lexicon_realms/core/environment/motion_mesh.dart';
import 'package:lexicon_realms/core/environment/sanctuary_profiles.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/environment/scenery_renderer.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';

Future<Uint8List> _frame(
  EnvironmentRenderer art,
  Size size,
  double time, {
  SceneryRenderer? overlay,
  bool still = false,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final depth = canvas.getSaveCount();
  art.paint(canvas, size, time, 1, still: still);
  overlay?.paint(canvas, size, time);
  expect(canvas.getSaveCount(), depth);
  final picture = recorder.endRecording();
  try {
    final result = await picture.toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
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
    for (final entry in sanctuaryProfiles.entries)
      environments[entry.key]!.source: entry.value,
    for (final entry in RealmArt.islands.entries) ...{
      RealmArt.path(entry.key): realmProfiles[entry.value.adult]!,
      RealmArt.path(entry.key, children: true): realmProfiles[entry.value.kid]!,
    },
    for (final art in GameArt.values)
      for (final entry
          in (art == GameArt.kid ? kidPanels : adultPanels).entries)
        MapAssets.terrain(entry.key, art): entry.value,
  };
  test('every campaign surface has a registered motion texture', () {
    expect(
      environments.values.map((art) => art.source).toSet(),
      scenes.keys.toSet(),
    );
    expect(environments.length, 236);
  });

  for (final art in environments.values) {
    test('AVIF motion and coverage / ${art.key}', () async {
      final profile = scenes[art.source]!;
      final renderer = SceneryRenderer(profile);
      final image = await AvifAsset(art.source).decodeImage();
      addTearDown(image.dispose);
      expect((image.width, image.height), (art.width, art.height));
      expect(art.ground != null, profile.panel);
      expect(
        image.width / image.height,
        closeTo(profile.panel ? 492 / 1024 : profile.aspect!, .00001),
      );
      final mask = await SceneryCache.texture(art.mask);
      addTearDown(mask.dispose);
      expect(mask.image.width, (art.width / 3).round());
      expect(mask.image.height, (art.height / 3).round());
      final tile = profile.panel
          ? await AvifAsset(art.clearing).decodeImage()
          : null;
      if (tile != null) {
        expect((tile.width, tile.height), (1024, 1024));
        addTearDown(tile.dispose);
      }
      final surface = EnvironmentRenderer(
        art,
        image,
        clearing: tile,
        focusX: profile.focusX,
        focusY: profile.focusY,
      );
      addTearDown(surface.dispose);
      if (art.rotor != null) {
        final layer = await SceneryCache.texture(art.layer);
        addTearDown(layer.dispose);
        expect(layer.image.width, art.rotor!.radius * 4);
        expect(layer.image.height, art.rotor!.radius * 2);
        surface.rotorSheet = layer.image;
      }
      final program = await EnvironmentRenderer.program;
      expect(program, isNotNull);
      surface.bind(program!, mask.image);
      for (final size
          in profile.panel
              ? const [Size(194, 480), Size(412, 320)]
              : const [Size(200, 432), Size(480, 224)]) {
        // No particles in either frame. The actual texture must animate.
        final first = await _frame(surface, size, 1.75);
        final later = await _frame(surface, size, 4.25);
        expect(surface.animated, isTrue);
        expect(
          _differentPixels(first, later),
          greaterThan(100),
          reason: 'frozen $size',
        );
        final decor = await _frame(surface, size, 1.75, overlay: renderer);
        final changed = _differentPixels(first, decor);
        expect(
          changed,
          greaterThan(6),
          reason: 'atmosphere cropped out at $size',
        );
        expect(changed, lessThan(size.width * size.height * .18));
        if (profile.panel) {
          final edge = (size.height * .9).ceil() * size.width.toInt() * 4;
          expect(
            _differentPixels(
              Uint8List.sublistView(later, edge),
              Uint8List.sublistView(decor, edge),
            ),
            0,
            reason: 'overlap must remain clear',
          );
        }
      }
      surface.dispose();
      expect(surface.animated, isFalse);
      final samples = await mask.image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      // Exercise the non-fragment-program backend directly.
      final fallback = EnvironmentRenderer(
        art,
        image,
        clearing: tile,
        focusX: profile.focusX,
        focusY: profile.focusY,
      );
      addTearDown(fallback.dispose);
      fallback.setMesh(MotionMesh(art, image, mask.image, samples!));
      const size = Size(280, 232);
      final a = await _frame(fallback, size, 1);
      final b = await _frame(fallback, size, 3.4);
      expect(fallback.usingMesh, isTrue);
      expect(_differentPixels(a, b), greaterThan(8));
      expect(a[4 * (280 * 116 + 140) + 3], 255);
      final still = await _frame(surface, const Size(246, 200), 2);
      expect(
        still,
        await _frame(surface, const Size(246, 200), 14, still: true),
      );
      expect(still[4 * (246 * 100 + 123) + 3], 255);
    });
  }
}
