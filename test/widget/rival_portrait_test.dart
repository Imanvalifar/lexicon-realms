import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/hero_character_painter.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a new rival never shows shared eyes without its own face', (
    tester,
  ) async {
    const size = Size(66, 50);
    const crop = Rect.fromLTWH(14, 0, 332, 248);
    final eyes = EnemyScaling.forEncounter(
      8,
      'moonfen_crossing_10',
      children: true,
    ).eyesPath!;
    await tester.runAsync(() => HeroPartCache.preload([eyes]));
    final portrait = find.byType(HeroSvgCrop);
    final layers = find.descendant(
      of: portrait,
      matching: find.byType(CustomPaint),
    );

    for (final id in ['moonfen_crossing_10', 'kitewind_bluffs_10']) {
      final rival = EnemyScaling.forEncounter(8, id, children: true);
      expect(rival.eyesPath, eyes);
      final paths = [rival.headPath, eyes, rival.hatPath!];
      expect(HeroPartCache.peek(paths).keys, [eyes]);
      await tester.pumpWidget(
        Center(
          child: HeroSvgCrop(
            assetPaths: paths,
            cropRect: crop,
            width: size.width,
            height: size.height,
          ),
        ),
      );
      expect(tester.getSize(portrait), size);
      expect(layers, findsNothing);
      await tester.runAsync(() => HeroPartCache.preload(paths));
      await tester.pump();
      expect(layers, findsOneWidget);
      expect(tester.getSize(portrait), size);
    }
  });

  testWidgets('a late hat load cannot replace the selected rival portrait', (
    tester,
  ) async {
    final rival = EnemyScaling.forEncounter(
      8,
      'moonfen_crossing_10',
      children: true,
    );
    final other = EnemyScaling.forEncounter(
      8,
      'jade_highlands_10',
      children: true,
    );
    final current = [rival.headPath, rival.eyesPath!, rival.hatPath!];
    final switched = [rival.headPath, rival.eyesPath!, other.hatPath!];
    const size = Size(66, 50);

    Future<void> show(List<String> paths) => tester.pumpWidget(
      Center(
        child: HeroSvgCrop(
          assetPaths: paths,
          cropRect: const Rect.fromLTWH(14, 0, 332, 248),
          width: size.width,
          height: size.height,
        ),
      ),
    );
    final paint = find.descendant(
      of: find.byType(HeroSvgCrop),
      matching: find.byType(CustomPaint),
    );
    Future<List<int>> snapshot() async {
      final painter = tester.widget<CustomPaint>(paint).painter!;
      final recorder = ui.PictureRecorder();
      painter.paint(ui.Canvas(recorder), size);
      final picture = recorder.endRecording();
      try {
        final image = await picture.toImage(66, 50);
        try {
          return (await image.toByteData())!.buffer.asUint8List();
        } finally {
          image.dispose();
        }
      } finally {
        picture.dispose();
      }
    }

    // The eyes may already have been loaded in another widget test.
    final ready = HeroPartCache.peek(current);
    await tester.runAsync(
      () => HeroPartCache.preload(
        current.where((key) => !ready.containsKey(key)),
      ),
    );
    final hatData = await tester.runAsync(
      () => rootBundle.load(other.hatPath!),
    );
    final pending = Completer<ByteData?>();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (_) => pending.future);
    addTearDown(() => messenger.setMockMessageHandler('flutter/assets', null));
    await show(current);
    final original = (await tester.runAsync(snapshot))!;
    expect(original.any((byte) => byte != 0), isTrue);
    await show(switched);
    expect(paint, findsNothing);
    await show(current);
    pending.complete(hatData);
    await tester.pump();
    expect(HeroPartCache.peek(switched), hasLength(3));
    expect(await tester.runAsync(snapshot), orderedEquals(original));
    // Both hats are warm now. A deliberate switch must repaint immediately.
    await show(switched);
    expect(await tester.runAsync(snapshot), isNot(orderedEquals(original)));
  });
}
