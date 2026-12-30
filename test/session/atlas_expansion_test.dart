import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/home/domain/services/home_backdrop_access.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_theme.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/entities/stage_record.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/challenge_factory.dart';

import '../helpers/test_fixtures.dart';

void main() {
  final bundle = loadBundleFromDisk();

  test('Home scenery is collected as the player reaches each island', () {
    final player = PlayerProfile.initial();
    final firstIsland = bundle.maps.first;
    final nextIsland = bundle.maps[1];
    final firstStages = bundle.stages.where(
      (stage) => stage.mapId == firstIsland.id,
    );
    HomeBackdropAccess access(Map<String, StageRecord> records) =>
        HomeBackdropAccess(
          WorldMode.adult,
          player.copyWith(stageRecords: records),
          bundle,
        );

    expect(access({}).reachedIslands, isEmpty);
    final firstStageId = firstStages.first.id;
    final arrival = access({
      firstStageId: StageRecord(stageId: firstStageId, attempts: 1),
    });
    expect(arrival.canUse(firstIsland.id), isTrue);
    expect(arrival.canUse(nextIsland.id), isFalse);
    expect(
      access({
        for (final stage in firstStages)
          stage.id: StageRecord(stageId: stage.id, stars: 1),
      }).reachedIslands,
      [firstIsland.id, nextIsland.id],
    );
  });

  test(
    'An Archive save continues through Stormglass, Lantern Opera and beyond',
    () {
      const policy = StageUnlockPolicy();
      for (final (completed, current, unlocked) in [
        (219, 'celestial_archive', 22),
        (220, 'stormglass_reach', 23),
        (229, 'stormglass_reach', 23),
        (230, 'lantern_opera', 24),
        (239, 'lantern_opera', 24),
        (240, 'amber_basin', 25),
        (249, 'amber_basin', 25),
        (250, 'jade_highlands', 26),
        (259, 'jade_highlands', 26),
        (260, 'moonfen_crossing', 27),
        (269, 'moonfen_crossing', 27),
        (270, 'kitewind_bluffs', 28),
        (280, 'kitewind_bluffs', 28),
      ]) {
        final player = PlayerProfile.initial().copyWith(
          stageRecords: {
            for (final stage in bundle.stages.take(completed))
              stage.id: StageRecord(stageId: stage.id, stars: 1, attempts: 1),
          },
        );
        final active = policy.activeMap(bundle.maps, bundle.stages, player)!;
        expect(active.id, current);
        for (final mode in WorldMode.values) {
          final access = HomeBackdropAccess(mode, player, bundle);
          expect(
            access.reachedIslands,
            bundle.maps.take(unlocked).map((m) => m.id),
          );
          expect(access.canUse(current), isTrue);
          expect(access.canUse('lantern_opera'), completed >= 230);
          expect(access.canUse('amber_basin'), completed >= 240);
          expect(access.canUse('jade_highlands'), completed >= 250);
          expect(access.canUse('moonfen_crossing'), completed >= 260);
          expect(access.canUse('kitewind_bluffs'), completed >= 270);
        }
        final route = policy.stagesForMap(active, bundle.stages);
        expect(
          policy.isStageUnlocked(
            route.first,
            active,
            bundle.maps,
            bundle.stages,
            player,
          ),
          isTrue,
        );
        if (completed == (unlocked - 1) * 10) {
          expect(
            policy.isStageUnlocked(
              route[1],
              active,
              bundle.maps,
              bundle.stages,
              player,
            ),
            isFalse,
          );
        }
      }
    },
  );

  test('Every stage has a usable question pool and matching landscape', () {
    final factory = ChallengeFactory();
    final ids = <String>{};
    final scenes = <String>{};
    for (final map in bundle.maps) {
      final stages = bundle.stages.where((stage) => stage.mapId == map.id);
      expect(stages, hasLength(10));
      expect(stages.last.mode, GameMode.bossBattle);
      expect(TreasureMapThemes.byKey, contains(map.theme));
      final scene = RealmArt.path(map.id);
      expect(File(scene).existsSync(), isTrue, reason: scene);
      scenes.add(scene);
      for (final stage in stages) {
        expect(ids.add(stage.id), isTrue);
        expect(RealmArt.path(stage.id), scene);
        final questions = factory.create(
          config: SessionConfig.fromStage(stage),
          bundle: bundle,
        );
        expect(
          questions.length,
          greaterThanOrEqualTo(stage.goalCount),
          reason: stage.id,
        );
      }
    }
    expect(scenes, hasLength(bundle.maps.length));
    final size = scenes.fold<int>(0, (n, path) => n + File(path).lengthSync());
    // Preserve the original 600 KiB for 8 landscapes per-image budget.
    expect(size, lessThan(scenes.length * 75 * 1024));
  });

  test(
    'Island addresses never alias across worlds or fall back to practice',
    () {
      expect(
        RealmArt.islands.keys.toSet(),
        bundle.maps.map((map) => map.id).toSet(),
      );
      final seen = <String>{};
      for (final map in bundle.maps) {
        for (final kids in [false, true]) {
          final image = RealmArt.path(map.id, children: kids);
          expect(seen.add(image), isTrue, reason: map.id);
          for (final stage in bundle.stages.where(
            (stage) => stage.mapId == map.id,
          )) {
            expect(RealmArt.path(stage.id, children: kids), image);
          }
        }
      }
      expect(seen, hasLength(56));
      expect(RealmArt.resolve('future_isle_5', fallback: 'forge'), 'forge');
      expect(
        RealmArt.resolve(null, children: true, fallback: 'forge'),
        'storybook',
      );
      expect(
        RealmArt.resolve(null, children: true, fallback: 'harbor'),
        'beach',
      );
    },
  );

  test(
    'All ten expedition bosses keep player scaling and load their gear',
    () {
      final heads = <String>{};
      final friends = <String>{};
      for (final map in bundle.maps.where((map) => map.order > 18)) {
        final stages = bundle.stages.where((stage) => stage.mapId == map.id);
        expect(stages.map((s) => s.mode).toSet(), GameMode.values.toSet());
        final friend = EnemyScaling.forEncounter(
          8,
          stages.last.id,
          children: true,
        );
        expect(friends.add(friend.headPath), isTrue);
        expect(friend.weaponPath, isNull);
        for (final path in friend.assetPaths) {
          expect(File(path).existsSync(), isTrue, reason: path);
        }
        if (map.order >= 25) {
          expect(friend.costumePath, isNotNull);
          expect(friend.toyPath, isNotNull);
          expect(friend.offhandPath, isNotNull);
        }
        expect(friend.power, EnemyScaling.forLevel(8).power);
        final boss = EnemyScaling.forEncounter(8, stages.last.id);
        expect(boss.name, stages.last.bossName);
        expect(boss.power, EnemyScaling.forLevel(8).power);
        expect(heads.add(boss.headPath), isTrue);
        for (final path in boss.assetPaths) {
          expect(File(path).existsSync(), isTrue, reason: path);
        }
      }
      expect(heads, hasLength(10));
    },
  );

  test('Play Box items, scenes and challengers use only animal artwork', () {
    final animals = CompanionCatalog.companionsFor(WorldMode.children);
    final items = CompanionCatalog.itemsFor(WorldMode.children);
    expect(animals, hasLength(8));
    expect(items.map((item) => item.id).toSet(), hasLength(175));
    expect(items.map((item) => item.slot).toSet(), hasLength(5));
    final sets = <String>{};
    void checkPaths(Iterable<String> paths) {
      for (final path in paths) {
        expect(path, matches(RegExp(r'/kid/companions/.+/(pet|kid)_')));
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }

    for (final pet in animals) {
      final clean = HeroVisualCatalog.resolveLayers(pet.id, {
        'weaponOrToy': 'armory_sunfire_blade',
        'outfit': 'outfit_obsidian_plate',
        'headgear': 'head_steel_helm',
      });
      expect(clean.weaponPath, isNull);
      expect(clean.toyPath, isNull);
      expect(clean.costumePath, isNull);
      expect(clean.hatPath, isNull);
      checkPaths(clean.allPaths);
      for (final item in items) {
        final rig = HeroVisualCatalog.resolveLayers(pet.id, {
          item.slot.storageKey: item.id,
        });
        expect(rig.weaponPath, isNull);
        expect(
          rig.allPaths,
          contains(HeroVisualCatalog.itemAssetPath(item.id)),
        );
        checkPaths(rig.allPaths);
      }
    }
    for (final stage in bundle.stages.where((s) => s.isBossStage)) {
      final friend = EnemyScaling.forEncounter(8, stage.id, children: true);
      expect(friend.weaponPath, isNull);
      checkPaths(friend.assetPaths);
      final scene = RealmArt.path(stage.id, children: true);
      expect(scene, isNot(RealmArt.path(stage.id)));
      expect(File(scene).existsSync(), isTrue);
      sets.add(scene);
    }
    expect(sets, hasLength(bundle.maps.length));
  });

  test('Every recruit can wear each shop item in its designated slot', () {
    final items = CompanionCatalog.itemsFor(WorldMode.adult);
    expect(items.map((item) => item.id).toSet(), hasLength(207));
    for (final hero in CompanionCatalog.companionsFor(WorldMode.adult)) {
      for (final item in items) {
        final layers = HeroVisualCatalog.resolveLayers(hero.id, {
          item.slot.storageKey: item.id,
        });
        expect(
          layers.allPaths,
          contains(HeroVisualCatalog.itemAssetPath(item.id)),
        );
        for (final path in layers.allPaths) {
          expect(File(path).existsSync(), isTrue, reason: path);
        }
      }
    }
  });
}
