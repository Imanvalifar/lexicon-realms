import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/environment_art.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the canopy fringe never paints through the brook hedgehog', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const art = GameArt.kid;
    final brook = MapAssets.panel('brook', art);
    final source = await tester.runAsync(() async {
      final image = await AvifAsset(brook.source).decodeImage();
      try {
        return await image.toByteData();
      } finally {
        image.dispose();
      }
    });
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
      await tester.runAsync(() async {
        for (final id in panels) {
          final panel = MapAssets.panel(id, art);
          await precacheImage(AvifAsset(panel.source), context);
          if (width > PanelSpace.width) {
            await precacheImage(AvifAsset(panel.clearing), context);
          }
        }
      });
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
      final pixels = await tester.runAsync(() async {
        final image = await boundary.toImage();
        try {
          return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        } finally {
          image.dispose();
        }
      });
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
