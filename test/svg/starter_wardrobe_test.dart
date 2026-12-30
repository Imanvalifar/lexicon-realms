import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/data/models/player_profile_model.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';

void main() {
  test('All 16 empty wardrobes use only level-one starter art in Flutter and Flame', () {
    final paid = CompanionCatalog.allItems
        .map((e) => HeroVisualCatalog.itemAssetPath(e.id))
        .toSet();
    for (final world in WorldMode.values) {
      final heads = <String>{};
      for (final hero in CompanionCatalog.companionsFor(world)) {
        final profile = PlayerProfile.initial().copyWith(
          activeAdultCompanionId: world.isAdult ? hero.id : null,
          activeChildCompanionId: world.isChildren ? hero.id : null,
          unlockedCompanionIds: {...CompanionCatalog.starters, hero.id},
        );
        final rig = LayeredCharacterRig.hero(profile, worldMode: world);
        final figure = CompanionFigure(
          companionId: hero.id,
          level: HeroVisualCatalog.starterLevel,
          profile: profile,
        );
        final layers = HeroVisualCatalog.resolveLayers(
          hero.id,
          figure.equippedItems,
        );
        expect(rig.level, 1);
        expect(figure.level, rig.level);
        expect(rig.layer.allPaths, layers.allPaths);
        expect(heads.add(layers.headPath), isTrue);
        expect(layers.allPaths.where(paid.contains), isEmpty);
        expect(layers.accents, isEmpty);
        expect(layers.isHalo || layers.isWings, isFalse);
        expect(layers.allPaths, hasLength(world.isAdult ? 4 : 3));
        if (world.isAdult) {
          expect(layers.bodyPath, endsWith('/outfit_rags_knight.svg'));
          expect(layers.weaponPath, endsWith('/weapon_rusty_sword.svg'));
        } else {
          expect(layers.bodyPath, contains('pet_body_'));
          expect(layers.weaponPath, isNull);
          expect(layers.toyPath, isNull);
        }
      }
      expect(heads, hasLength(8));
    }
  });
  test('Unowned items are preview-only. Invalid items and none never render or mutate saves', () {
    const hero = 'warden_eira';
    final profile = PlayerProfileModel.fromJson({
      'activeAdultCompanionId': hero,
      'unlockedCompanionIds': [hero],
      'ownedShopItemIds': ['weapon_frost', 'kid_outfit_ocean'],
      'companionLevels': {hero: 6},
      'coins': 39,
      'xp': 12,
      'equippedItemsByCompanion': {
        hero: {
          'outfit': 'outfit_frost',
          'headgear': 'none',
          'weaponOrToy': 'weapon_frost',
        },
      },
    });
    final before = profile.toJson();
    final actual = LayeredCharacterRig.hero(profile);
    expect(actual.level, 6);
    expect(actual.layer.bodyPath, endsWith('outfit_rags_knight.svg'));
    expect(actual.layer.weaponPath, endsWith('weapon_frost.svg'));
    expect(actual.layer.hatPath, isNull);
    final preview = CompanionFigure.preview(
      companionId: hero,
      level: 6,
      equippedItems: profile.equippedItemsFor(hero),
    );
    expect(
      HeroVisualCatalog.resolveLayers(hero, preview.equippedItems).bodyPath,
      endsWith('outfit_frost.svg'),
    );
    expect(profile.visibleEquipmentFor(hero)['headgear'], 'none');
    expect(profile.toJson(), before);
    final malformed = profile.copyWith(
      equippedItemsByCompanion: {
        CompanionCatalog.wardrobeFor(hero): {
          'outfit': 'kid_outfit_ocean',
          'headgear': 'weapon_frost',
          'weaponOrToy': 'missing',
        },
      },
    );
    expect(malformed.visibleEquipmentFor(hero), isEmpty);
    final reloaded = PlayerProfileModel.fromJson(
      PlayerProfileModel.fromEntity(malformed).toJson(),
    );
    expect(reloaded.visibleEquipmentFor(hero), isEmpty);
    expect(reloaded.equippedItemsFor(hero)['headgear'], 'weapon_frost');
    expect(
      LayeredCharacterRig.hero(malformed).layer.allPaths,
      HeroVisualCatalog.resolveLayers(hero, const {}).allPaths,
    );
    expect(PlayerProfileModel.fromJson(before).toJson(), before);
  });
}
