import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/progression/data/models/player_profile_model.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';

void main() {
  group('Expedition roster', () {
    test('Each roster has two starters and keeps distinct save IDs', () {
      final heroes = CompanionCatalog.companionsFor(WorldMode.adult);
      expect(heroes, hasLength(8));
      expect(CompanionCatalog.companionsFor(WorldMode.children), hasLength(8));
      expect(heroes.map((c) => c.id).toSet(), hasLength(8));
      for (final hero in CompanionCatalog.allCompanions) {
        expect(
          hero.unlockCostCoins,
          CompanionCatalog.starters.contains(hero.id)
              ? 0
              : CompanionCatalog.recruitCostCoins,
        );
      }
      for (final hero in heroes) {
        expect(CompanionCatalog.byId(hero.id), hero);
      }
      expect(CompanionCatalog.byId('animal_bear').id, 'animal_bear');
      expect(CompanionCatalog.byId('hero_ranger_sylva').id, 'knight_lyra');
      expect(CompanionCatalog.byId('knight_lyra').name, 'Lady Lyra');
      final male = CompanionCatalog.byId('knight_aldric');
      final female = CompanionCatalog.byId('knight_lyra');
      expect(female.baseXpBonusPercent, male.baseXpBonusPercent);
      expect(female.baseCoinBonusPercent, male.baseCoinBonusPercent);
      expect(CompanionCatalog.progressionKey, 'knight_aldric');
    });

    test('Gender switches never change level, bonuses or equipped gear', () {
      final profile = PlayerProfileModel.fromJson({
        'level': 5,
        'activeAdultCompanionId': 'knight_lyra',
        'companionLevels': {'knight_aldric': 2, 'knight_lyra': 6},
        'equippedItemsByCompanion': {
          'knight_lyra': {'outfit': 'outfit_dawn_regalia'},
          'knight_aldric': {'headgear': 'head_steel_helm'},
        },
      });
      expect(profile.level, 5);
      expect(profile.companionLevel('knight_aldric'), 6);
      expect(profile.companionLevel('knight_lyra'), 6);
      expect(
        profile.equippedItemsFor('knight_aldric'),
        profile.equippedItemsFor('knight_lyra'),
      );
      expect(
        profile.equippedItemsFor('knight_aldric')['outfit'],
        'outfit_dawn_regalia',
      );
      final xp = profile.totalXpBonusPercent(WorldMode.adult);
      final coins = profile.totalCoinBonusPercent(WorldMode.adult);
      final switched = profile.copyWith(
        activeAdultCompanionId: 'knight_aldric',
      );
      expect(switched.companionLevel('knight_aldric'), 6);
      expect(
        switched.equippedItemsFor('knight_aldric'),
        profile.equippedItemsFor('knight_lyra'),
      );
      expect(switched.totalXpBonusPercent(WorldMode.adult), xp);
      expect(switched.totalCoinBonusPercent(WorldMode.adult), coins);
    });

    test('Shop exposes only purchasable gear items in every mode', () {
      for (final mode in WorldMode.values) {
        final items = CompanionCatalog.itemsFor(mode);
        expect(items, hasLength(mode.isAdult ? 207 : 175));
        expect(items.every((i) => i.costCoins > 0), isTrue);
        expect(items.every((i) => i.worldMode == mode), isTrue);
      }
    });
  });

  group('Enemy suit and strength scaling by player level', () {
    test(
      'Enemies progress from weak plain clothes to armored warlord suits',
      () {
        final t1 = EnemyScaling.forLevel(1);
        final t2 = EnemyScaling.forLevel(4);
        final t3 = EnemyScaling.forLevel(7);
        final t4 = EnemyScaling.forLevel(12);

        expect(t1.tier, 1);
        expect(t2.tier, 2);
        expect(t3.tier, 3);
        expect(t4.tier, 4);

        expect(t1.suitLabel.toLowerCase(), contains('plain'));
        expect(t2.suitLabel.toLowerCase(), contains('leather'));
        expect(t3.suitLabel.toLowerCase(), contains('plate'));
        expect(t4.suitLabel.toLowerCase(), contains('warlord'));

        // Visual suits change at each tier.
        expect({
          t1.bodyPath,
          t2.bodyPath,
          t3.bodyPath,
          t4.bodyPath,
        }, hasLength(4));

        // Weak early enemy gives more turn time and slower waves than higher tiers.
        expect(t1.turnTimeFactor, greaterThan(1.0));
        expect(t1.speedFactor, lessThan(1.0));
        expect(t4.turnTimeFactor, lessThan(t3.turnTimeFactor));
        expect(t4.speedFactor, greaterThan(t3.speedFactor));
        expect(t4.power, greaterThan(t1.power));

        final base = DifficultyProfile.normal();
        final scaled = t4.applyToDifficulty(base);
        expect(scaled.turnSeconds, lessThan(base.turnSeconds));
        expect(scaled.speedMultiplier, greaterThan(base.speedMultiplier));
      },
    );
  });
}
