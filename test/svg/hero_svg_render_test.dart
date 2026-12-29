import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('All layered hero, enemy and icon SVGs parse with non-empty paths', () {
    final dirs = [
      Directory('assets/images/adult'),
      Directory('assets/images/kid'),
    ];
    var count = 0;
    for (final dir in dirs) {
      for (final entity in dir.listSync(recursive: true).whereType<File>()) {
        if (!entity.path.endsWith('.svg')) continue;
        final parsed = SvgPictureCache.parseString(entity.readAsStringSync());
        expect(parsed.paths, isNotEmpty, reason: entity.path);
        for (final item in parsed.paths) {
          final bounds = item.path.getBounds();
          expect(
            bounds.width > 0 || bounds.height > 0,
            isTrue,
            reason: entity.path,
          );
        }
        count++;
      }
    }
    expect(count, greaterThan(60));
  });

  testWidgets('Bundled companion and enemy SVGs load via rootBundle', (
    tester,
  ) async {
    final head = await SvgPictureCache.load(
      'assets/images/adult/companions/heads/head_aldric.svg',
    );
    final icon = await SvgPictureCache.load(
      'assets/images/adult/icons/icon_sword.svg',
    );
    final enemy = await SvgPictureCache.load(
      'assets/images/adult/enemies/bodies/enemy_body_t1.svg',
    );
    expect(head.paths, isNotEmpty);
    expect(icon.paths, isNotEmpty);
    expect(enemy.paths, isNotEmpty);
  });

  testWidgets('Heroes and every gear icon render cleanly', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final heroes = CompanionCatalog.companionsFor(WorldMode.adult)
        .map((c) => c.id)
        .toList();
    final gearIds = CompanionCatalog.itemsFor(WorldMode.adult)
        .map((i) => i.id)
        .toList();

    tester.view.physicalSize = Size(
      1500,
      230.0 + 200 * (gearIds.length / 8).ceil(),
    );
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: ColoredBox(
            color: const Color(0xFF121028),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final id in heroes)
                      CompanionFigure(
                        companionId: id,
                        level: 1,
                        size: 172,
                        animate: false,
                      ),
                  ],
                ),
                Expanded(
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 8,
                          childAspectRatio: 1.0,
                        ),
                    itemCount: gearIds.length,
                    itemBuilder: (_, i) =>
                        HeroGearIcon(itemId: gearIds[i], size: 120),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 1200));
    });
    await tester.pump(const Duration(milliseconds: 200));

    expect(tester.takeException(), isNull);
    expect(find.byType(CompanionFigure), findsNWidgets(heroes.length));
    expect(find.byType(HeroGearIcon), findsNWidgets(gearIds.length));

    for (final level in [1, 3, 6, 12]) {
      final enemy = EnemyScaling.forLevel(level);
      expect(enemy.tier, inInclusiveRange(1, 4));
      expect(enemy.assetPaths, isNotEmpty);
    }

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
