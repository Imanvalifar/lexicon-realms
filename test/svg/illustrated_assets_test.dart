import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/hero_character_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Every illustration parses and uses a valid coordinate space', () {
    for (final file in Directory('assets/images')
        .listSync(recursive: true)
        .whereType<File>()) {
      if (!file.path.endsWith('.svg')) continue;
      final svg = SvgPictureCache.parseString(file.readAsStringSync());
      expect(svg.paths, isNotEmpty, reason: file.path);
      expect(svg.viewBox.isEmpty, isFalse, reason: file.path);
      final path = file.path.replaceAll('\\', '/');
      if (path.contains('/game_elements/')) continue;
      final expected = path.contains('/icons/')
          ? const Rect.fromLTWH(0, 0, 128, 128)
          : const Rect.fromLTWH(0, 0, 360, 460);
      expect(svg.viewBox, expected, reason: file.path);
    }
  });

  test('No gear shape falls entirely outside its shop crop', () {
    for (final item in CompanionCatalog.itemsFor(WorldMode.adult)) {
      final path = HeroVisualCatalog.itemAssetPath(item.id);
      expect(path, isNotNull, reason: item.id);
      final svg = SvgPictureCache.parseString(File(path!).readAsStringSync());
      final crop = HeroVisualCatalog.thumbRect(item.id);
      for (final shape in svg.paths) {
        final bounds = shape.path.getBounds().inflate(shape.strokeWidth / 2);
        expect(crop.overlaps(bounds), isTrue, reason: item.id);
      }
    }
  });

  test('Repeated rig paints keep the canvas balanced across gear swaps', () {
    final parts = <String, ParsedSvg>{};
    final rigs = <HeroLayerSpec>[
      for (final hero in CompanionCatalog.companionsFor(WorldMode.adult))
        HeroVisualCatalog.resolveLayers(hero.id, const {}),
      for (final level in [1, 3, 6, 10])
        EnemyScaling.forLevel(level).toLayerSpec(),
      for (final item in CompanionCatalog.itemsFor(WorldMode.adult))
        HeroVisualCatalog.resolveLayers('knight_lyra', {
          item.slot.storageKey: item.id,
        }),
    ];
    for (final rig in [...rigs, rigs.first]) {
      for (final path in rig.allPaths) {
        parts.putIfAbsent(
          path,
          () => SvgPictureCache.parseString(File(path).readAsStringSync()),
        );
      }
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final depth = canvas.getSaveCount();
      for (final time in [0.0, 2.45]) {
        HeroCharacterPainter(
          parts: parts,
          layer: rig,
          timeSec: time,
          level: 10,
          primaryColor: Colors.blue,
          secondaryColor: Colors.amber,
        ).paint(canvas, const Size(86, 104));
        expect(canvas.getSaveCount(), depth, reason: rig.allPaths.join(', '));
      }
      recorder.endRecording().dispose();
    }
  });
}
