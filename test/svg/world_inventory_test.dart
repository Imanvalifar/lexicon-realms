import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/domain/services/wardrobe_sets.g.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_scenery.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
import 'package:lexicon_realms/features/library/domain/reviewed_edition.dart';

import '../helpers/test_fixtures.dart';

void main() {
  test('only reachable artwork ships, with no duplicate images', () {
    final campaign = loadBundleFromDisk();
    final contents = <String, String>{};
    final paths = <String>{};
    final scenes = <String>{};
    for (final mode in WorldMode.values) {
      final art = GameArt.forMode(mode);
      final kids = mode.isChildren;
      final panels = kids ? kidPanels : adultPanels;
      final expected = <String>{
        for (final scene in SanctuaryArt.forWorld(mode)) ...[
          scene.art(false).source,
          scene.art(true).source,
        ],
        for (final hero in CompanionCatalog.companionsFor(mode)) ...[
          ...HeroVisualCatalog.resolveLayers(hero.id, const {}).allPaths,
          // Headwear can also change the underlying hair layer.
          for (final look in wardrobeSets.where((s) => s.world == mode))
            ...HeroVisualCatalog.resolveLayers(
              hero.id,
              look.equipment,
            ).allPaths,
        ],
        for (final item in CompanionCatalog.itemsFor(mode))
          HeroVisualCatalog.itemAssetPath(item.id)!,
        for (final level in [1, 3, 6, 10])
          ...EnemyScaling.forEncounter(level, null, children: kids).assetPaths,
        for (final stage in campaign.stages.where((e) => e.id.endsWith('_10')))
          ...EnemyScaling.forEncounter(8, stage.id, children: kids).assetPaths,
        for (final map in campaign.maps) RealmArt.path(map.id, children: kids),
        for (final id in panels.keys) MapAssets.terrain(id, art),
        for (final occupied in [false, true])
          for (final completed in [false, true])
            MapAssets.marker(
              children: kids,
              occupied: occupied,
              completed: completed,
            ),
        for (final id in [
          GameIcon.bolt,
          GameIcon.cape,
          GameIcon.chest,
          GameIcon.coin,
          GameIcon.crown,
          if (kids) ...[
            GameIcon.heart,
            GameIcon.gem,
            GameIcon.star,
          ] else ...[
            GameIcon.armor,
            GameIcon.helmet,
            GameIcon.shield,
            GameIcon.sword,
          ],
        ])
          art.icon(id),
        ...art.gems,
        art.rockPeak,
        art.chestClosed,
        art.chestOpen,
        art.magicAnvil,
        art.prismAtlas,
        art.orchardAtlas,
        art.crateMystery,
        art.crateDanger,
        art.trophyGold,
        art.trophySilver,
        art.trophyBronze,
      };
      for (final path in expected) {
        expect(path, startsWith('${art.root}/'));
        expect(File(path).existsSync(), isTrue, reason: path);
        final data = String.fromCharCodes(File(path).readAsBytesSync());
        expect(
          contents[data],
          isNull,
          reason: 'Identical art at $path and ${contents[data]}',
        );
        contents[data] = path;
      }
      paths.addAll(expected);
      expect(
        panels.keys.toSet(),
        MapArtStyle.values.expand((s) => s.landmarks).toSet(),
      );
      for (final stage in campaign.stages) {
        final id = RealmArt.resolve(stage.id, children: kids);
        expect(realmProfiles, contains(id));
        scenes.add(id);
      }
    }
    expect(realmProfiles.keys.toSet(), scenes);
    // Catalog illustrations are reachable through reviewed edition metadata.
    // A publisher may intentionally reuse an image on multiple pages, but
    // those pages must resolve to one identical bundled file, not duplicates.
    final editions = ReviewedEdition.parse(
      File('assets/data/reading_editions.json').readAsStringSync(),
    );
    final readingArt = <String>{
      for (final edition in editions.values)
        for (
          var page = 1;
          page <= (edition.children ? edition.summary.sectionCount + 1 : 1);
          page++
        )
          edition.illustration(page),
    };
    for (final path in readingArt) {
      expect(path, startsWith('assets/images/library/'));
      expect(File(path).existsSync(), isTrue, reason: path);
      final data = String.fromCharCodes(File(path).readAsBytesSync());
      expect(
        contents[data],
        isNull,
        reason: 'Identical art at $path and ${contents[data]}',
      );
      contents[data] = path;
    }
    paths.addAll(readingArt);
    final bundled = Directory('assets/images')
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => f.path.replaceAll('\\', '/'))
        .toSet();
    expect(bundled.difference(paths), isEmpty);
  });
}
