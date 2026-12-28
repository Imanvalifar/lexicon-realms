import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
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
    for (final style in MapArtStyle.values) {
      expect(style.landmarks.toSet(), hasLength(3));
      expect(routes.add(style.landmarks.join('/')), isTrue, reason: style.name);
      for (final art in GameArt.values) {
        paths.addAll(style.landmarks.map((name) => MapAssets.terrain(name, art)));
      }
    }
    expect(routes, hasLength(22));
    expect(paths, hasLength(48));
    for (final path in paths) {
      expect(path, endsWith('.avif'));
      expect(String.fromCharCodes(File(path).readAsBytesSync(), 4, 12), 'ftypavif');
    }
    for (final children in [false, true]) {
      for (final occupied in [false, true]) {
        for (final completed in [false, true]) {
          paths.add(MapAssets.marker(
            children: children, occupied: occupied, completed: completed,
          ));
        }
      }
    }
    expect(paths, hasLength(54));
    var totalBytes = 0;
    for (final path in paths) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      totalBytes += file.lengthSync();
    }
    expect(totalBytes, lessThan(3500000));
  });

  test('the camera, hero and marker agree at all ten stops', () {
    for (final viewport in [
      const Size(320, 568),
      const Size(430, 932),
      const Size(740, 360),
      const Size(1024, 1366),
      const Size(1366, 768),
    ]) {
      final size = Size(
        viewport.width,
        TreasureMapLayout.mapHeightFor(viewport, 10),
      );
      for (final mirrored in [true, false]) {
        final geometry = TreasureMapGeometry.build(
          size: size, mirrored: mirrored, count: 10,
        );
        var previous = 0.0;
        for (var i = 0; i < 10; i++) {
          final distance = geometry.stageOffsets[i];
          final ground = geometry.grounds[i];
          expect(distance, greaterThan(previous));
          expect((geometry.pointAtDistance(distance) - ground).distance, lessThan(1));
          expect(ground.dx, inInclusiveRange(
            StageMarker.width / 2, size.width - StageMarker.width / 2,
          ));
          previous = distance;
        }
      }
    }
  });

  testWidgets('wide terrain uses just the three active paintings', (tester) async {
    const size = Size(844, 390);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final theme = TreasureMapThemes.resolve('feast');
    await tester.pumpWidget(const SizedBox.shrink());
    final context = tester.element(find.byType(SizedBox));
    await tester.runAsync(() async {
      for (final name in theme.style.landmarks) {
        await precacheImage(AvifAsset(MapAssets.terrain(name, GameArt.adult)), context);
      }
    });
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          child: SizedBox(
            height: 2068,
            child: IllustratedTerrain(theme: theme, size: const Size(844, 2068)),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsNWidgets(3));
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.takeException(), isNull);
  });
}
