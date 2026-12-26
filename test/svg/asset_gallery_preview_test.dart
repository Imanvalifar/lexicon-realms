import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Render asset gallery preview', (tester) async {
    tester.view.physicalSize = const Size(1500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const heroes = <String, List<String>>{
      'ALDRIC': ['back_blue', 'weapon_steel_sword', 'outfit_knight', 'head_aldric', 'eyes_aldric'],
      'SYLVA': ['back_emerald', 'weapon_elven_bow', 'outfit_ranger', 'head_sylva', 'eyes_sylva'],
      'ORIN': ['back_violet', 'weapon_blue_staff', 'outfit_mage', 'head_orin', 'eyes_orin', 'hat_wizard_hat'],
      'KAEL': ['weapon_twin_daggers', 'outfit_rogue', 'head_kael', 'eyes_kael', 'hat_shadow_cowl'],
      'LYRA': ['back_ivory', 'weapon_gold_staff', 'outfit_paladin', 'head_lyra', 'eyes_lyra', 'hat_gold_tiara'],
      'MALAKOR': ['back_crimson', 'weapon_crimson_greatsword', 'outfit_darklord', 'head_malakor', 'eyes_malakor', 'hat_horned_helm'],
    };
    const gear = [
      'hat_steel_helm', 'hat_ranger_hood', 'hat_wizard_hat', 'hat_shadow_cowl', 'hat_horned_helm',
      'weapon_steel_sword', 'weapon_elven_bow', 'weapon_blue_staff', 'weapon_gold_staff', 'weapon_crimson_greatsword',
      'offhand_citadel_shield', 'offhand_aegis_shield', 'offhand_wooden_buckler', 'offhand_arcane_tome', 'offhand_lantern',
    ];
    const gameAssets = [
      GameSvgAssets.gemBlue, GameSvgAssets.gemGreen, GameSvgAssets.gemOrange, GameSvgAssets.gemRed,
      GameSvgAssets.coin, GameSvgAssets.heart, GameSvgAssets.star, GameSvgAssets.coinBag,
      GameSvgAssets.chestClosed, GameSvgAssets.chestOpen, GameSvgAssets.crateWood, GameSvgAssets.crateDanger,
      GameSvgAssets.trophyGold, GameSvgAssets.magicAnvil, GameSvgAssets.tree1, GameSvgAssets.moonFull,
    ];

    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: const Key('gallery'),
            child: ColoredBox(
              color: const Color(0xFF121028),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final entry in heroes.entries)
                        Column(
                          children: [
                            HeroSvgCrop(
                              assetPaths: [
                                for (final stem in entry.value)
                                  HeroVisualCatalog.assetForStem(stem),
                              ],
                              cropRect: const Rect.fromLTWH(0, 0, 360, 460),
                              width: 220,
                              height: 280,
                            ),
                            Text(entry.key, style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 16)),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 10,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        for (final stem in gear)
                          HeroSvgCrop(
                            assetPaths: [HeroVisualCatalog.assetForStem(stem)],
                            cropRect: const Rect.fromLTWH(0, 0, 360, 460),
                            width: 130,
                            height: 130,
                          ),
                        for (final asset in gameAssets)
                          SvgAsset(asset, width: 110, height: 110),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const Key('gallery')));
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      const output = String.fromEnvironment('ASSET_PREVIEW_PATH');
      if (output.isNotEmpty && bytes != null) {
        File(output).writeAsBytesSync(bytes.buffer.asUint8List());
      }
    });
  });
}
