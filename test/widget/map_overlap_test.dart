import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/environment/environment_renderer.dart';
import 'package:lexicon_realms/core/environment/motion_mesh.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
import 'package:material_ui/material_ui.dart';

// The engine and AVIF isolate execute on real time. Use this only in runAsync.
Future<T> _waitForMapImage<T>(Future<T> future, String operation) {
  const deadline = Duration(seconds: 30);
  return future.timeout(
    deadline,
    onTimeout: () => throw TimeoutException(operation, deadline),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'every route seam is narrow and both banks agree on the opening',
    () async {
      for (final art in GameArt.values) {
        for (final style in MapArtStyle.values) {
          final names = style.landmarks;
          for (var i = 1; i < names.length; i++) {
            final above = MapAssets.panel(names[i - 1], art);
            final below = MapAssets.panel(names[i], art);
            final image = await AvifAsset(above.source).decodeImage();
            try {
              final pixels = (await image.toByteData())!;
              // A lossy alpha encoder can bleed the first antialiased row
              // into the solid bank even when the visible cut looks correct.
              final edge = PanelSpace.step.toInt() * image.width * 4;
              for (var a = 3; a < edge; a += 4) {
                if (pixels.getUint8(a) != 255) {
                  fail('${above.key} lost opacity at pixel ${a ~/ 4}');
                }
              }
              var partial = 0;
              for (var y = PanelSpace.step.toInt(); y < image.height; y++) {
                expect(
                  above.splitAt(y.toDouble()),
                  below.splitAt(y - PanelSpace.step),
                  reason: above.key,
                );
                for (var x = 0; x < image.width; x++) {
                  final a = pixels.getUint8(4 * (y * image.width + x) + 3);
                  if (a > 12 && a < 243) partial++;
                }
              }
              // Allow a winding antialiased edge and a few extra samples over
              // similar ground textures. An opacity ramp affected ~80 rows.
              expect(partial, lessThan(10 * image.width), reason: above.key);
            } finally {
              image.dispose();
            }
          }
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  for (final (art, upper, lower, rightBank, regions) in [
    (
      GameArt.adult,
      'guardian',
      'canopy',
      false,
      const [
        Rect.fromLTRB(68, 83, 118, 110), // tiled roof
        Rect.fromLTRB(183, 64, 232, 92), // hanging flowers
        Rect.fromLTRB(255, 40, 292, 60), // branch beyond the old split
      ],
    ),
    (
      GameArt.adult,
      'canopy',
      'brook',
      true,
      const [
        Rect.fromLTRB(352, 40, 384, 77), // rock face
        Rect.fromLTRB(394, 39, 431, 98), // waterfall
      ],
    ),
    (
      GameArt.adult,
      'heron',
      'goldprow',
      false,
      const [Rect.fromLTRB(56, 92, 88, 116)], // Gilded prow
    ),
    (
      GameArt.adult,
      'haycart',
      'windrose',
      true,
      const [Rect.fromLTRB(423, 88, 457, 143)], // Windmill sail
    ),
    (
      GameArt.kid,
      'moonroot',
      'heron',
      true,
      const [Rect.fromLTRB(357, 26, 415, 91)], // Willow bough
    ),
    (
      GameArt.kid,
      'windrose',
      'kestrel',
      false,
      const [Rect.fromLTRB(54, 86, 144, 123)], // Windsock
    ),
    (
      GameArt.adult,
      'frill',
      'digsite',
      false,
      const [Rect.fromLTRB(53, 62, 70, 110)], // Tent peak
    ),
    (
      GameArt.adult,
      'digsite',
      'amberlift',
      true,
      const [Rect.fromLTRB(306, 58, 337, 112)], // Crane beam
    ),
    (
      GameArt.kid,
      'digsite',
      'amberlift',
      true,
      const [Rect.fromLTRB(380, 124, 437, 153)], // Dinosaur's forehead
    ),
  ]) {
    test(
      '$art $lower stays opaque under $upper at every motion tier and bank width',
      () async {
        final above = MapAssets.panel(upper, art);
        final below = MapAssets.panel(lower, art);
        final image = await AvifAsset(above.source).decodeImage();
        final source = await AvifAsset(below.source).decodeImage();
        final tile = await AvifAsset(above.clearing).decodeImage();
        final mask = await SceneryCache.texture(above.mask);
        final renderer = EnvironmentRenderer(above, image, clearing: tile);
        final loading = EnvironmentRenderer(above, image);
        addTearDown(() {
          renderer.dispose();
          loading.dispose();
          mask.dispose();
          image.dispose();
          source.dispose();
          tile.dispose();
        });
        final original = (await source.toByteData())!;
        renderer.setMesh(
          MotionMesh(
            above,
            image,
            mask.image,
            (await mask.image.toByteData())!,
          ),
        );
        renderer.bind((await EnvironmentRenderer.program)!, mask.image);
        expect(renderer.hasShader, isTrue);
        for (final width in [388, 492, 844, 1404]) {
          final dx = width < source.width
              ? (width - source.width) ~/ 2
              : rightBank
              ? width - source.width
              : 0;
          for (final (mode, time, detail) in [
            ('loading', 0.0, 1.0),
            ('still', 0.0, 1.0),
            ('shader', .33, 1.0),
            ('shader', 4.25, 1.0),
            ('mesh', .78, .5),
            ('mesh', 3.64, .5),
          ]) {
            final recorder = ui.PictureRecorder();
            final canvas = Canvas(recorder);
            // Isolate the neighbour's contribution over the original AVIF.
            canvas.drawImage(source, Offset(dx.toDouble(), 0), Paint());
            canvas.translate(0, -PanelSpace.step);
            (mode == 'loading' ? loading : renderer).paint(
              canvas,
              Size(width.toDouble(), PanelSpace.height),
              time,
              detail,
              still: mode == 'still',
            );
            if (mode == 'mesh' || mode == 'shader') {
              expect(renderer.usingMesh, mode == 'mesh');
            }
            final picture = recorder.endRecording();
            final frame = await picture.toImage(
              width,
              (PanelSpace.height - PanelSpace.step).toInt(),
            );
            picture.dispose();
            final actual = (await frame.toByteData())!;
            frame.dispose();
            for (final rect in regions) {
              var samples = 0;
              var differences = 0;
              for (var y = rect.top.toInt(); y < rect.bottom; y++) {
                for (var x = rect.left.toInt(); x < rect.right; x++) {
                  if (dx + x < 0 || dx + x >= width) continue;
                  samples++;
                  if (actual.getUint32(4 * (y * width + dx + x)) !=
                      original.getUint32(4 * (y * source.width + x))) {
                    differences++;
                  }
                }
              }
              expect(samples, greaterThan(0));
              expect(
                differences,
                0,
                reason: '$lower $mode $time at $width in $rect',
              );
            }
          }
        }
      },
    );
  }

  testWidgets('the canopy fringe never paints through the brook hedgehog', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const art = GameArt.kid;
    final brook = MapAssets.panel('brook', art);
    Future<ByteData?> readBrookPixels() async {
      final image = await AvifAsset(brook.source).decodeImage();
      try {
        return await image.toByteData();
      } finally {
        image.dispose();
      }
    }
    final source = await tester.runAsync(
      () => _waitForMapImage(
        readBrookPixels(),
        'Decode and read source pixels: ${brook.source}',
      ),
    );
    expect(source, isNotNull);
    final key = GlobalKey();
    // Preserve 1:1 source pixels while cropping and separating the banks.
    for (final (name, width) in [
      ('jungle', 388),
      ('jungle', 492),
      ('jungle', 844),
      ('jungle', 1404),
    ]) {
      final theme = TreasureMapThemes.resolve(name);
      final panels = theme.style.landmarks;
      final size = Size(width.toDouble(), panels.length * PanelSpace.step);
      tester.view.physicalSize = size;
      await tester.pumpWidget(const SizedBox.shrink());
      final context = tester.element(find.byType(SizedBox));
      // Keep these streams live through paint. The shared cache can evict
      // earlier panels when precaching more than its budget for a wide map.
      final releaseImages = <void Function()>[];
      addTearDown(() {
        for (final release in releaseImages) {
          release();
        }
      });
      final ready = await tester.runAsync(() async {
        Future<void> pin(String path) async {
          final stream = AvifAsset(path).resolve(
            createLocalImageConfiguration(context),
          );
          final decoded = Completer<void>();
          final listener = ImageStreamListener(
            (info, _) {
              info.dispose();
              if (!decoded.isCompleted) decoded.complete();
            },
            onError: (error, stack) {
              if (!decoded.isCompleted) decoded.completeError(error, stack);
            },
          );
          stream.addListener(listener);
          releaseImages.add(() => stream.removeListener(listener));
          await _waitForMapImage(decoded.future, 'Load $path at width $width');
        }

        for (final id in panels) {
          final panel = MapAssets.panel(id, art);
          await pin(panel.source);
          if (width > PanelSpace.width) await pin(panel.clearing);
        }
        return true;
      });
      expect(ready, isTrue, reason: 'AVIF panels at width $width');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Theme(
            data: ThemeData(extensions: [WorldPalette.childrenLight]),
            child: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: RepaintBoundary(
                key: key,
                child: IllustratedTerrain(theme: theme, size: size),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      Future<ByteData?> readMapPixels() async {
        final image = await boundary.toImage();
        try {
          return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        } finally {
          image.dispose();
        }
      }

      final pixels = await tester.runAsync(
        () => _waitForMapImage(
          readMapPixels(),
          'Rasterize and read map pixels at width $width',
        ),
      );
      expect(pixels, isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
      for (final release in releaseImages) {
        release();
      }
      releaseImages.clear();
      final dy = panels.indexOf('brook') * PanelSpace.step.toInt();
      final dx = width < brook.width
          ? (width - brook.width) ~/ 2
          : width - brook.width;
      // The face is inside the upper painting's original 160 px alpha ramp.
      // Compare against the actual AVIF, independently of the clip outline.
      for (int y = 71; y <= 96; y += 5) {
        for (int x = 404; x <= 440 && x + dx < width; x += 4) {
          expect(
            pixels!.getUint32(4 * ((dy + y) * width + dx + x)),
            source!.getUint32(4 * (y * brook.width + x)),
            reason: '$name at width $width, source pixel ($x, $y)',
          );
        }
      }
    }
  });
}
