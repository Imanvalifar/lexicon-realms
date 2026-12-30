import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/environment/environment_image.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/stage_marker.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/treasure_map_layout.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('each island has a distinct route and the art stays within budget', () {
    final routes = <String>{};
    final paths = <String>{};
    final clearings = <String>{};
    for (final style in MapArtStyle.values) {
      expect(style.landmarks.toSet(), hasLength(3));
      expect(routes.add(style.landmarks.join('/')), isTrue, reason: style.name);
      for (final art in GameArt.values) {
        final banks = <String>{};
        for (final name in style.landmarks) {
          final panel = MapAssets.panel(name, art);
          expect(
            paths.add(panel.source),
            isTrue,
            reason: '${style.name} repeats ${panel.source}',
          );
          banks.add(panel.clearing);
        }
        expect(
          banks,
          hasLength(1),
          reason: '${style.name} changes ground mid-route',
        );
        expect(
          clearings.add(banks.single),
          isTrue,
          reason: '${style.name} repeats ${banks.single}',
        );
        expect(File(banks.single).existsSync(), isTrue, reason: banks.single);
      }
    }
    expect(routes, hasLength(28));
    expect(paths, hasLength(168));
    expect(clearings, hasLength(56));
    for (final path in paths) {
      expect(path, endsWith('.avif'));
      expect(
        String.fromCharCodes(File(path).readAsBytesSync(), 4, 12),
        'ftypavif',
      );
    }
    for (final children in [false, true]) {
      for (final occupied in [false, true]) {
        for (final completed in [false, true]) {
          paths.add(
            MapAssets.marker(
              children: children,
              occupied: occupied,
              completed: completed,
            ),
          );
        }
      }
    }
    expect(paths, hasLength(174));
    var totalBytes = 0;
    for (final path in paths) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      totalBytes += file.lengthSync();
    }
    // Keep the original 3.5 MB / 54 file budget per asset as the atlas grows.
    expect(totalBytes, lessThan(3500000 * paths.length / 54));
  });

  test('Narrow routes clear the props and merge into the wide road', () {
    for (final theme in TreasureMapThemes.byKey.values) {
      final paths = theme.portraitTrail;
      if (paths == null) continue;
      for (final trail in [paths.adult, paths.kid]) {
        expect(trail, hasLength(10));
        for (final width in [320.0, 390.0, 512.0, 844.0]) {
          final size = Size(
            width,
            TreasureMapLayout.mapHeightFor(Size(width, 844), 10),
          );
          final geometry = TreasureMapGeometry.build(
            size: size,
            mirrored: false,
            count: 10,
            portraitTrail: trail,
          );
          final plain = TreasureMapLayout.stageGroundsPx(
            size,
            mirrored: false,
            count: 10,
          );
          for (final (i, point) in geometry.grounds.indexed) {
            expect(point.dy, plain[i].dy);
            expect(
              point.dx,
              inInclusiveRange(
                StageMarker.width / 2,
                width - StageMarker.width / 2,
              ),
            );
            expect(
              (geometry.pointAtDistance(geometry.stageOffsets[i]) - point)
                  .distance,
              lessThan(1),
            );
            if (width <= 390) expect(point.dx, closeTo(trail[i] * width, .01));
            if (width >= 844) expect(point.dx, closeTo(plain[i].dx, .01));
          }
        }
      }
    }
  });

  test('the camera, hero and marker agree at all ten stops', () {
    for (final viewport in [
      const Size(320, 568),
      const Size(390, 844),
      const Size(430, 932),
      const Size(844, 390),
      const Size(932, 430),
      const Size(768, 1024),
      const Size(1024, 768),
      const Size(1920, 1080),
      const Size(2560, 1440),
      const Size(3440, 1440),
      const Size(5120, 1440),
      const Size(740, 360),
      const Size(1024, 1366),
      const Size(1366, 768),
    ]) {
      final size = Size(
        viewport.width,
        TreasureMapLayout.mapHeightFor(viewport, 10),
      );
      final panel = Size(
        size.width,
        size.height / 3 * PanelSpace.height / PanelSpace.step,
      );
      final span = PanelSpace.widthFor(panel);
      for (final dpr in [1.0, 1.5, 2.0, 3.0]) {
        final scale = dpr * panel.height / PanelSpace.height;
        expect(span * scale, greaterThanOrEqualTo(dpr * size.width - 1e-6));
        expect(
          span - PanelSpace.width + 2 * PanelSpace.feather,
          lessThanOrEqualTo(PanelSpace.height),
        );
        expect(
          PanelSpace.bankX(.9, span) - PanelSpace.bankX(.8, span),
          closeTo(PanelSpace.width * .1, 1e-5),
        );
      }
      for (final mirrored in [true, false]) {
        final geometry = TreasureMapGeometry.build(
          size: size,
          mirrored: mirrored,
          count: 10,
        );
        var previous = 0.0;
        for (var i = 0; i < 10; i++) {
          final distance = geometry.stageOffsets[i];
          final ground = geometry.grounds[i];
          expect(distance, greaterThan(previous));
          expect(
            (geometry.pointAtDistance(distance) - ground).distance,
            lessThan(1),
          );
          expect(
            ground.dx,
            inInclusiveRange(
              StageMarker.width / 2,
              size.width - StageMarker.width / 2,
            ),
          );
          previous = distance;
        }
      }
    }
  });

  testWidgets('wide terrain uses just the three active paintings', (
    tester,
  ) async {
    const size = Size(844, 390);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = TreasureMapThemes.resolve('feast');
    await tester.pumpWidget(const SizedBox.shrink());
    final context = tester.element(find.byType(SizedBox));
    await tester.runAsync(() async {
      for (final name in theme.style.landmarks) {
        await precacheImage(
          AvifAsset(MapAssets.terrain(name, GameArt.adult)),
          context,
        );
      }
    });
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          child: SizedBox(
            height: 2068,
            child: IllustratedTerrain(
              theme: theme,
              size: const Size(844, 2068),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(EnvironmentImage), findsNWidgets(3));
    final sources = tester.widgetList<Image>(find.byType(Image));
    expect(
      sources.where(
        (w) =>
            w.image is AvifAsset &&
            (w.image as AvifAsset).path.contains('/maps/'),
      ),
      hasLength(3),
    );
    for (final image in sources) {
      expect(image.centerSlice, isNull);
      expect(image.fit, isNot(BoxFit.fill));
    }
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -600),
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull);
  });
}
