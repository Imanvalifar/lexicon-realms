import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/wardrobe_sets.g.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';
import 'package:lexicon_realms/features/home/domain/services/home_backdrop_access.dart';
import 'package:lexicon_realms/features/progression/data/models/player_profile_model.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/repositories/progression_repository.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';

class _MemoryProgressionRepo implements ProgressionRepository {
  int writes = 0;
  bool failWrites = false;
  PlayerProfile stored = PlayerProfile.initial().copyWith(coins: 1000);

  @override
  Future<Result<PlayerProfile>> loadProfile() async => Success(stored);

  @override
  Future<Result<void>> saveProfile(PlayerProfile profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 2));
    if (failWrites) return const ErrorResult(StorageFailure('Full'));
    writes++;
    stored = profile;
    return const Success(null);
  }
}

void main() {
  ProgressionBloc makeBloc(_MemoryProgressionRepo repo) => ProgressionBloc(
    repository: repo,
    domainService: const ProgressionDomainService(),
  );

  test(
    'Exactly the first choice is free for all 16 starter identities',
    () async {
      for (final hero in CompanionCatalog.allCompanions) {
        final repo = _MemoryProgressionRepo();
        final before = repo.stored;
        final bloc = ProgressionBloc(
          repository: repo,
          domainService: const ProgressionDomainService(),
          canChooseFirstHero: (id) => id == hero.id,
        );
        final choose = FirstHeroChosen(hero.id, ' Aria ');
        bloc
          ..add(const ProgressionStarted())
          ..add(choose);
        expect(await choose.completion.future, isTrue);
        await bloc.close();
        expect(repo.writes, 1);
        expect(
          repo.stored,
          before.copyWith(
            name: 'Aria',
            unlockedCompanionIds: {...before.unlockedCompanionIds, hero.id},
            activeAdultCompanionId: hero.worldMode.isAdult ? hero.id : null,
            activeChildCompanionId: hero.worldMode.isChildren ? hero.id : null,
          ),
        );
      }
    },
  );

  test('A closed onboarding gate or failed save grants nothing', () async {
    for (final allowed in [false, true]) {
      final repo = _MemoryProgressionRepo()..failWrites = allowed;
      final before = repo.stored;
      final bloc = ProgressionBloc(
        repository: repo,
        domainService: const ProgressionDomainService(),
        canChooseFirstHero: (_) => allowed,
      );
      final choose = FirstHeroChosen('warden_eira', 'Aria');
      bloc
        ..add(const ProgressionStarted())
        ..add(choose);
      expect(await choose.completion.future, isFalse);
      expect(bloc.state.profile, before);
      expect(repo.writes, 0);
      await bloc.close();
    }
  });

  test('Frost appears only after purchase and reverts on unequip', () async {
    final repo = _MemoryProgressionRepo();
    final bloc = makeBloc(repo);
    const hero = 'knight_aldric';
    const item = 'outfit_frost';
    const toggle = ShopItemPurchasedOrEquipped(companionId: hero, itemId: item);
    final cost = CompanionCatalog.itemById(item)!.costCoins;
    final paid = bloc.stream.firstWhere(
      (s) => s.profile.ownedShopItemIds.contains(item),
    );
    bloc
      ..add(const ProgressionStarted())
      ..add(toggle);
    final saved = (await paid).profile;
    expect(saved.coins, 1000 - cost);
    expect(
      LayeredCharacterRig.hero(saved).layer.bodyPath,
      endsWith('/outfit_frost.svg'),
    );
    final removed = bloc.stream.firstWhere(
      (s) => s.profile.equippedItemsFor(hero).isEmpty,
    );
    bloc.add(toggle);
    final plain = (await removed).profile;
    expect(plain.ownedShopItemIds, contains(item));
    expect(plain.coins, saved.coins);
    expect(
      LayeredCharacterRig.hero(plain).layer.bodyPath,
      endsWith('/outfit_rags_knight.svg'),
    );
    await bloc.close();
  });

  test('An owned look equips atomically, in its own world only', () async {
    for (final world in WorldMode.values) {
      final set = wardrobeSets.firstWhere((s) => s.world == world);
      final other = wardrobeSets.firstWhere((s) => s.world != world);
      for (final complete in [false, true]) {
        final repo = _MemoryProgressionRepo();
        final owned = {
          ...set.equipment.values.skip(complete ? 0 : 1),
          ...other.equipment.values,
        };
        final before = repo.stored = repo.stored.copyWith(
          ownedShopItemIds: owned,
        );
        final hero = before.activeCompanionIdFor(world);
        final otherHero = before.activeCompanionIdFor(other.world);
        final bloc = makeBloc(repo);
        final done = bloc.stream.firstWhere((s) => s.profile.name == 'Done');
        bloc
          ..add(const ProgressionStarted())
          ..add(WardrobeSetEquipped(companionId: hero, setKey: other.key))
          ..add(WardrobeSetEquipped(companionId: 'unknown', setKey: set.key))
          ..add(WardrobeSetEquipped(companionId: hero, setKey: set.key))
          ..add(const PlayerNameChanged('Done'));
        await done;
        await bloc.close();
        expect(repo.writes, complete ? 2 : 1);
        expect(repo.stored.coins, before.coins);
        expect(repo.stored.ownedShopItemIds, owned);
        expect(
          repo.stored.equippedItemsFor(otherHero),
          before.equippedItemsFor(otherHero),
        );
        expect(
          repo.stored.equippedItemsFor(hero),
          complete ? set.equipment : before.equippedItemsFor(hero),
        );
      }
    }
  });

  test('Each complete look charges once, restores bonuses and fits its whole roster', () async {
    for (final set in wardrobeSets) {
      final repo = _MemoryProgressionRepo();
      final cost = set.pieces.fold(0, (sum, item) => sum + item.costCoins);
      final blank = PlayerProfile.initial().copyWith(coins: cost);
      repo.stored = blank;
      final hero = blank.activeCompanionIdFor(set.world);
      final bloc = makeBloc(repo);
      final done = bloc.stream.firstWhere((s) => s.profile.name == 'Saved');
      bloc.add(const ProgressionStarted());
      for (final item in set.pieces) {
        // Buy and equip, put away, then equip it again with no second charge.
        for (var tap = 0; tap < 3; tap++) {
          bloc.add(
            ShopItemPurchasedOrEquipped(companionId: hero, itemId: item.id),
          );
        }
      }
      bloc.add(const PlayerNameChanged('Saved'));
      await done;
      await bloc.close();
      final saved = PlayerProfileModel.fromJson(
        PlayerProfileModel.fromEntity(repo.stored).toJson(),
      );
      expect(saved.coins, 0);
      expect(saved.ownedShopItemIds, containsAll(set.equipment.values));
      for (final recruit in CompanionCatalog.companionsFor(set.world)) {
        expect(saved.equippedItemsFor(recruit.id), set.equipment);
      }
      expect(
        saved.totalXpBonusPercent(set.world),
        set.pieces.fold(
          blank.totalXpBonusPercent(set.world),
          (sum, item) => sum + item.xpBonusPercent,
        ),
      );
      expect(
        saved.totalCoinBonusPercent(set.world),
        set.pieces.fold(
          blank.totalCoinBonusPercent(set.world),
          (sum, item) => sum + item.coinBonusPercent,
        ),
      );
    }
  });

  test(
    'Two wardrobes survive restart and reject cross-world purchases',
    () async {
      final repo = _MemoryProgressionRepo();
      final bloc = makeBloc(repo);
      final done = bloc.stream.firstWhere((s) => s.profile.name == 'Pals');
      bloc
        ..add(const ProgressionStarted())
        ..add(const CompanionSelected('knight_lyra'))
        ..add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'knight_lyra',
            itemId: 'armory_sunfire_blade',
          ),
        )
        ..add(const CompanionSelected('animal_fox'))
        ..add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'animal_fox',
            itemId: 'kid_toy_honey',
          ),
        )
        ..add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'animal_fox',
            itemId: 'weapon_frost_axe',
          ),
        )
        ..add(
          const CompanionSlotOverridden(
            companionId: 'animal_fox',
            slotKey: 'weaponOrToy',
            itemId: 'armory_sunfire_blade',
          ),
        )
        ..add(const PlayerNameChanged('Pals'));
      await done;
      final restored = PlayerProfileModel.fromJson(
        PlayerProfileModel.fromEntity(repo.stored).toJson(),
      );
      expect(restored.activeCompanionIdFor(WorldMode.children), 'animal_fox');
      expect(restored.activeCompanionIdFor(WorldMode.adult), 'knight_lyra');
      expect(restored.coins, 1000 - 140 - 210);
      expect(
        restored.equippedItemsFor('animal_bear')['weaponOrToy'],
        'kid_toy_honey',
      );
      expect(
        restored.equippedItemsFor('knight_lyra')['weaponOrToy'],
        'armory_sunfire_blade',
      );
      expect(restored.ownedShopItemIds, isNot(contains('weapon_frost_axe')));
      await bloc.close();
    },
  );

  test('Old mirrored hero saves keep their gear in the adult wardrobe', () {
    final profile = PlayerProfileModel.fromJson({
      'activeAdultCompanionId': 'knight_lyra',
      'activeChildCompanionId': 'knight_lyra',
      'equippedItemsByCompanion': {
        'knight_aldric': {'weaponOrToy': 'armory_sunfire_blade'},
        'animal_bear': {'weaponOrToy': 'weapon_frost_axe'},
      },
      'ownedShopItemIds': ['toy_star_wand'],
    });
    expect(profile.activeCompanionIdFor(WorldMode.children), 'animal_bear');
    expect(profile.equippedItemsFor('animal_bear'), isEmpty);
    expect(profile.ownedShopItemIds, contains('kid_toy_picnic'));
    expect(
      profile.equippedItemsFor('knight_lyra')['weaponOrToy'],
      'armory_sunfire_blade',
    );
  });

  test('A locked hero requires a purchase and charges once', () async {
    final repo = _MemoryProgressionRepo();
    final bloc = makeBloc(repo)..add(const ProgressionStarted());
    final checked = bloc.stream.firstWhere((s) => s.profile.name == 'Locked');
    bloc
      ..add(const CompanionSelected('warden_eira'))
      ..add(const PlayerNameChanged('Locked'));
    final locked = (await checked).profile;
    expect(locked.activeAdultCompanionId, CompanionCatalog.defaultAdultId);
    expect(locked.unlockedCompanionIds, CompanionCatalog.starters);
    expect(locked.coins, 1000);

    final done = bloc.stream.firstWhere((s) => s.profile.name == 'Scout');
    bloc
      ..add(const CompanionUnlocked('warden_eira'))
      ..add(const CompanionUnlocked('warden_eira'))
      ..add(const PlayerNameChanged('Scout'));
    final profile = (await done).profile;
    expect(profile.activeAdultCompanionId, 'warden_eira');
    expect(profile.unlockedCompanionIds, contains('warden_eira'));
    expect(profile.coins, 1000 - CompanionCatalog.recruitCostCoins);
    await bloc.close();
  });

  test('Buying scenery charges once and ownership survives reload', () async {
    const scene = SanctuaryBackdrop.skydock;
    final repo = _MemoryProgressionRepo();
    repo.stored = repo.stored.copyWith(coins: scene.costCoins);
    final bloc = makeBloc(repo);
    final done = bloc.stream.firstWhere((s) => s.profile.name == 'Scenery');
    bloc
      ..add(const ProgressionStarted())
      ..add(const SanctuaryBackdropPurchased(scene))
      ..add(const SanctuaryBackdropPurchased(scene))
      ..add(const SanctuaryBackdropPurchased(SanctuaryBackdrop.snowbell))
      ..add(const PlayerNameChanged('Scenery'));
    await done;
    final restored = PlayerProfileModel.fromJson(
      PlayerProfileModel.fromEntity(repo.stored).toJson(),
    );
    expect(restored.coins, 0);
    expect(
      HomeBackdropAccess(WorldMode.adult, restored, null).canUse(scene.id),
      isTrue,
    );
    expect(
      HomeBackdropAccess(
        WorldMode.children,
        restored,
        null,
      ).canUse(SanctuaryBackdrop.snowbell.id),
      isFalse,
    );
    await bloc.close();
  });

  test(
    'Concurrent taps preserve gear, charge once for gear and survive reload',
    () async {
      final repo = _MemoryProgressionRepo();
      repo.stored = repo.stored.copyWith(
        unlockedCompanionIds: {
          ...CompanionCatalog.starters,
          'ranger_sylva',
          'smith_azra',
        },
      );
      final bloc = makeBloc(repo);
      final done = bloc.stream.firstWhere((s) => s.profile.name == 'Moon');
      bloc
        ..add(const ProgressionStarted())
        ..add(const CompanionSelected('ranger_sylva'))
        ..add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'ranger_sylva',
            itemId: 'hat_frost',
          ),
        )
        ..add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'ranger_sylva',
            itemId: 'hat_frost',
          ),
        )
        ..add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'ranger_sylva',
            itemId: 'hat_frost',
          ),
        )
        ..add(const CompanionSelected('smith_azra'))
        ..add(const PlayerNameChanged('Moon'));
      await done;
      final json = PlayerProfileModel.fromEntity(repo.stored).toJson();
      final restored = PlayerProfileModel.fromJson(json);
      // The last owned hero selection wins; buying the same gear twice only
      // charges once and keeps it equipped.
      expect(restored.activeAdultCompanionId, 'smith_azra');
      expect(restored.coins, 1000 - 380);
      expect(restored.equippedItemsFor('smith_azra')['headgear'], 'hat_frost');
      expect(
        restored.unlockedCompanionIds,
        containsAll(<String>['ranger_sylva', 'smith_azra']),
      );
      await bloc.close();
    },
  );

  test(
    'Failed gear purchases leave the previous balance and wardrobe intact',
    () async {
      final repo = _MemoryProgressionRepo()..failWrites = true;
      final bloc = makeBloc(repo);
      final failed = bloc.stream.firstWhere((s) => s.saveFailures == 1);
      bloc
        ..add(const ProgressionStarted())
        ..add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'knight_aldric',
            itemId: 'armory_sunfire_blade',
          ),
        );
      final state = await failed;
      expect(state.profile.coins, 1000);
      expect(
        state.profile.ownedShopItemIds,
        isNot(contains('armory_sunfire_blade')),
      );
      await bloc.close();
    },
  );

  test('Daily word carries surplus XP forward only once per day', () async {
    final repo = _MemoryProgressionRepo();
    repo.stored = repo.stored.copyWith(xp: 95, totalXp: 95);
    final bloc = makeBloc(repo);
    const claim = DailyWordStudied(wordId: 'ice', dateKey: '2026-01-03');
    final done = bloc.stream.firstWhere((s) => s.profile.name == 'Ice');
    bloc
      ..add(const ProgressionStarted())
      ..add(claim)
      ..add(claim)
      ..add(const PlayerNameChanged('Ice'));
    final profile = (await done).profile;
    expect(profile.level, 2);
    expect(profile.xp, 15);
    expect(profile.totalXp, 115);
    expect(profile.coins, 1040);
    await bloc.close();
  });

  test('Companion upgrade, unlock, and armory item purchase/equip update profile and bonuses', () async {
    final repo = _MemoryProgressionRepo();
    final bloc = ProgressionBloc(
      repository: repo,
      domainService: const ProgressionDomainService(),
    );

    bloc.add(const ProgressionStarted());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(bloc.state.profile.coins, 1000);

    // Upgrade starter knight
    final upgradeCost = CompanionSpec.upgradeCostCoins(1);
    bloc.add(const CompanionUpgraded(CompanionCatalog.defaultAdultId));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(
      bloc.state.profile.companionLevel(CompanionCatalog.defaultAdultId),
      2,
    );
    expect(bloc.state.profile.coins, 1000 - upgradeCost);

    // Unlock Lady Lyra
    bloc.add(const CompanionUnlocked('knight_lyra'));
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(
      bloc.state.profile.unlockedCompanionIds.contains('knight_lyra'),
      isTrue,
    );
    expect(bloc.state.profile.activeAdultCompanionId, 'knight_lyra');

    // Purchase & equip Sunfire Greatsword
    bloc.add(
      const ShopItemPurchasedOrEquipped(
        companionId: 'knight_lyra',
        itemId: 'armory_sunfire_blade',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(
      bloc.state.profile.ownedShopItemIds.contains('armory_sunfire_blade'),
      isTrue,
    );
    expect(
      bloc.state.profile.equippedItemsFor(
        'knight_lyra',
      )[CompanionItemSlot.weaponOrToy.storageKey],
      'armory_sunfire_blade',
    );
    expect(
      bloc.state.profile.totalXpBonusPercent(WorldMode.adult),
      greaterThan(12),
    );
    // Gender is cosmetic: both avatars share the same level and equipped gear.
    expect(
      bloc.state.profile.companionLevel('knight_aldric'),
      bloc.state.profile.companionLevel('knight_lyra'),
    );
    expect(
      bloc.state.profile.equippedItemsFor(
        'knight_aldric',
      )[CompanionItemSlot.weaponOrToy.storageKey],
      'armory_sunfire_blade',
    );

    await bloc.close();
  });
}
