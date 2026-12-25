import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/repositories/progression_repository.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';

class _MemoryProgressionRepo implements ProgressionRepository {
  PlayerProfile stored = PlayerProfile.initial().copyWith(coins: 1000);

  @override
  Future<Result<PlayerProfile>> loadProfile() async => Success(stored);

  @override
  Future<Result<void>> saveProfile(PlayerProfile profile) async {
    stored = profile;
    return const Success(null);
  }
}

void main() {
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
