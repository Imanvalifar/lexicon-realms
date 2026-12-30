import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/wardrobe_sets.g.dart';

import '../../domain/entities/player_profile.dart';
import '../../domain/repositories/progression_repository.dart';
import '../../domain/services/progression_domain_service.dart';
import 'progression_event.dart';
import 'progression_state.dart';

class ProgressionBloc extends Bloc<ProgressionEvent, ProgressionState> {
  ProgressionBloc({
    required ProgressionRepository repository,
    required ProgressionDomainService domainService,
    this.commitCredit,
    this.canChooseFirstHero,
  }) : _repository = repository,
       _domainService = domainService,
       super(ProgressionState.initial()) {
    // Purchases, rewards and changes of hero all mutate the same save file.
    // A single queue serializes *different* event types as well as rapid taps.
    on<ProgressionEvent>(
      _handleEvent,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  Future<void> _handleEvent(
    ProgressionEvent event,
    Emitter<ProgressionState> emit,
  ) async {
    switch (event) {
      case ProgressionStarted():
        await _onStarted(event, emit);
      case ProgressionSessionCompleted():
        await _onSessionCompleted(event, emit);
      case ProgressionOutcomeConsumed():
        _onOutcomeConsumed(event, emit);
      case PlayerNameChanged():
        await _onPlayerNameChanged(event, emit);
      case FirstHeroChosen():
        await _chooseFirstHero(event, emit);
      case CompanionSelected():
        await _onCompanionSelected(event, emit);
      case CompanionUnlocked():
        await _onCompanionUnlocked(event, emit);
      case CompanionUpgraded():
        await _onCompanionUpgraded(event, emit);
      case SanctuaryBackdropPurchased():
        await _onSanctuaryBackdropPurchased(event, emit);
      case ShopItemPurchasedOrEquipped():
        await _onShopItemPurchasedOrEquipped(event, emit);
      case WardrobeSetEquipped():
        await _equipLook(event, emit);
      case CompanionSlotOverridden():
        await _onCompanionSlotOverridden(event, emit);
      case DailyWordStudied():
        await _onDailyWordStudied(event, emit);
      case PurchaseCreditRequested():
        await _onCurrencyGranted(event, emit);
    }
  }

  final bool Function(String)? canChooseFirstHero;
  final ProgressionRepository _repository;
  final ProgressionDomainService _domainService;

  Future<void> _saveChange(
    PlayerProfile updated,
    Emitter<ProgressionState> emit,
  ) async {
    final result = await _repository.saveProfile(updated);
    emit(
      state.copyWith(
        profile: result.isSuccess ? updated : state.profile,
        status: ProgressionStatus.ready,
        saveFailures: state.saveFailures + (result.isSuccess ? 0 : 1),
      ),
    );
  }

  Future<void> _onStarted(
    ProgressionStarted event,
    Emitter<ProgressionState> emit,
  ) async {
    emit(state.copyWith(status: ProgressionStatus.loading));
    final result = await _repository.loadProfile();
    final loaded = result.dataOrNull ?? state.profile;
    final reconciled = _domainService.reconcileAchievements(loaded);
    if (reconciled.coinsGained > 0) {
      await _repository.saveProfile(reconciled.profile);
    }
    emit(
      ProgressionState(
        profile: reconciled.profile,
        status: ProgressionStatus.ready,
      ),
    );
  }

  Future<void> _onSessionCompleted(
    ProgressionSessionCompleted event,
    Emitter<ProgressionState> emit,
  ) async {
    final update = _domainService.applySessionReward(
      state.profile,
      event.input,
    );
    final saved = await _repository.saveProfile(update.profile);
    emit(
      ProgressionState(
        profile: update.profile,
        status: ProgressionStatus.ready,
        lastUpdateResult: update,
        saveFailures: state.saveFailures + (saved.isSuccess ? 0 : 1),
      ),
    );
  }

  void _onOutcomeConsumed(
    ProgressionOutcomeConsumed event,
    Emitter<ProgressionState> emit,
  ) {
    emit(state.copyWith(clearLastUpdate: true));
  }

  Future<void> _onPlayerNameChanged(
    PlayerNameChanged event,
    Emitter<ProgressionState> emit,
  ) async {
    final clean = event.name.trim();
    if (clean.isEmpty) return;
    final updated = state.profile.copyWith(
      name: clean.length > 20 ? clean.substring(0, 20) : clean,
    );
    await _saveChange(updated, emit);
  }

  Future<void> _chooseFirstHero(
    FirstHeroChosen event,
    Emitter<ProgressionState> emit,
  ) async {
    final hero = CompanionCatalog.byId(event.companionId);
    final name = event.name.trim();
    if (hero.id != event.companionId ||
        canChooseFirstHero?.call(hero.id) != true ||
        name.characters.length < 2 ||
        name.characters.length > 20 ||
        state.status != ProgressionStatus.ready) {
      event.completion.complete(false);
      return;
    }
    final profile = state.profile;
    final failures = state.saveFailures;
    await _saveChange(
      profile.copyWith(
        name: name,
        activeAdultCompanionId: hero.worldMode.isAdult ? hero.id : null,
        activeChildCompanionId: hero.worldMode.isChildren ? hero.id : null,
        unlockedCompanionIds: {...profile.unlockedCompanionIds, hero.id},
      ),
      emit,
    );
    event.completion.complete(state.saveFailures == failures);
  }

  Future<void> _onCompanionSelected(
    CompanionSelected event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    final spec = CompanionCatalog.byId(event.companionId);
    if (!p.unlockedCompanionIds.contains(spec.id)) return;
    final updated = p.copyWith(
      activeAdultCompanionId: spec.worldMode.isAdult
          ? spec.id
          : p.activeAdultCompanionId,
      activeChildCompanionId: spec.worldMode.isChildren
          ? spec.id
          : p.activeChildCompanionId,
    );
    await _saveChange(updated, emit);
  }

  Future<void> _onCompanionUnlocked(
    CompanionUnlocked event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    final spec = CompanionCatalog.byId(event.companionId);
    final alreadyOwned = p.unlockedCompanionIds.contains(spec.id);
    if (!alreadyOwned && p.coins < spec.unlockCostCoins) return;
    final updated = p.copyWith(
      coins: alreadyOwned ? p.coins : p.coins - spec.unlockCostCoins,
      unlockedCompanionIds: {...p.unlockedCompanionIds, spec.id},
      activeAdultCompanionId: spec.worldMode.isAdult
          ? spec.id
          : p.activeAdultCompanionId,
      activeChildCompanionId: spec.worldMode.isChildren
          ? spec.id
          : p.activeChildCompanionId,
    );
    await _saveChange(updated, emit);
  }

  Future<void> _onCompanionUpgraded(
    CompanionUpgraded event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    const bucket = CompanionCatalog.progressionKey;
    if (!p.unlockedCompanionIds.contains(bucket)) return;
    final currentLevel = p.companionLevel(bucket);
    if (currentLevel >= 10) return;
    final cost = CompanionSpec.upgradeCostCoins(currentLevel);
    if (p.coins < cost) return;
    final updatedLevels = {...p.companionLevels, bucket: currentLevel + 1};
    final updated = p.copyWith(
      coins: p.coins - cost,
      companionLevels: updatedLevels,
    );
    await _saveChange(updated, emit);
  }

  Future<void> _onSanctuaryBackdropPurchased(
    SanctuaryBackdropPurchased event,
    Emitter<ProgressionState> emit,
  ) async {
    final profile = state.profile;
    final backdrop = event.backdrop;
    final cost = backdrop.costCoins;
    if (cost == 0 ||
        profile.coins < cost ||
        profile.ownedShopItemIds.contains(backdrop.ownershipKey)) {
      return;
    }
    await _saveChange(
      profile.copyWith(
        coins: profile.coins - cost,
        ownedShopItemIds: {...profile.ownedShopItemIds, backdrop.ownershipKey},
      ),
      emit,
    );
  }

  Future<void> _onShopItemPurchasedOrEquipped(
    ShopItemPurchasedOrEquipped event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    final item = CompanionCatalog.itemById(event.itemId);
    final hero = CompanionCatalog.byId(event.companionId);
    if (item == null ||
        item.worldMode != hero.worldMode ||
        !p.unlockedCompanionIds.contains(hero.id)) {
      return;
    }

    var coins = p.coins;
    final owned = {...p.ownedShopItemIds};
    if (!owned.contains(item.id)) {
      if (coins < item.costCoins) return;
      coins -= item.costCoins;
      owned.add(item.id);
    }

    final bucket = CompanionCatalog.wardrobeFor(event.companionId);
    final currentForComp = Map<String, String>.from(p.equippedItemsFor(bucket));
    if (currentForComp[item.slot.storageKey] == item.id) {
      currentForComp.remove(item.slot.storageKey);
    } else {
      currentForComp[item.slot.storageKey] = item.id;
    }

    final updatedMap = Map<String, Map<String, String>>.from(
      p.equippedItemsByCompanion,
    )..[bucket] = currentForComp;

    final updated = p.copyWith(
      coins: coins,
      ownedShopItemIds: owned,
      equippedItemsByCompanion: updatedMap,
    );
    await _saveChange(updated, emit);
  }

  Future<void> _equipLook(
    WardrobeSetEquipped event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    final hero = CompanionCatalog.byId(event.companionId);
    if (hero.id != event.companionId ||
        !p.unlockedCompanionIds.contains(hero.id)) {
      return;
    }
    final look = wardrobeSets
        .where((s) => s.world == hero.worldMode && s.key == event.setKey)
        .firstOrNull;
    if (look == null) return;
    final equipment = look.equipment;
    if (!p.ownedShopItemIds.containsAll(equipment.values)) return;

    final bucket = CompanionCatalog.wardrobeFor(hero.id);
    await _saveChange(
      p.copyWith(
        equippedItemsByCompanion: {
          ...p.equippedItemsByCompanion,
          bucket: {...p.equippedItemsFor(bucket), ...equipment},
        },
      ),
      emit,
    );
  }

  Future<void> _onCompanionSlotOverridden(
    CompanionSlotOverridden event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    final hero = CompanionCatalog.byId(event.companionId);
    if (!p.unlockedCompanionIds.contains(hero.id)) return;
    if (!CompanionItemSlot.values.any(
      (slot) => slot.storageKey == event.slotKey,
    )) {
      return;
    }
    if (event.itemId != null && event.itemId != 'none') {
      final item = CompanionCatalog.itemById(event.itemId!);
      if (item == null ||
          item.worldMode != hero.worldMode ||
          item.slot.storageKey != event.slotKey ||
          !p.ownedShopItemIds.contains(item.id)) {
        return;
      }
    }

    final bucket = CompanionCatalog.wardrobeFor(event.companionId);
    final currentForComp = Map<String, String>.from(p.equippedItemsFor(bucket));
    if (event.itemId == null) {
      currentForComp.remove(event.slotKey);
    } else {
      currentForComp[event.slotKey] = event.itemId!;
    }

    final updatedMap = Map<String, Map<String, String>>.from(
      p.equippedItemsByCompanion,
    )..[bucket] = currentForComp;
    final updated = p.copyWith(equippedItemsByCompanion: updatedMap);
    await _saveChange(updated, emit);
  }

  Future<void> _onDailyWordStudied(
    DailyWordStudied event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    if (p.claimedDailyWordDate == event.dateKey) return;
    final gain = _domainService.awardXp(p, 20);
    final updated = gain.copyWith(
      coins: gain.coins + 15,
      encounteredWordIds: {...p.encounteredWordIds, event.wordId},
      claimedDailyWordDate: event.dateKey,
    );
    await _saveChange(updated, emit);
  }

  final Future<bool> Function(String, PlayerProfile)? commitCredit;

  Future<bool> creditPurchase(String transaction, int coins, int gems) {
    final request = PurchaseCreditRequested(transaction, coins, gems);
    add(request);
    return request.completion.future;
  }

  Future<void> _onCurrencyGranted(
    PurchaseCreditRequested event,
    Emitter<ProgressionState> emit,
  ) async {
    try {
      final commit = commitCredit;
      if (commit == null ||
          state.status != ProgressionStatus.ready ||
          event.transaction.isEmpty ||
          event.coins < 0 ||
          event.gems < 0 ||
          event.coins + event.gems == 0) {
        throw StateError('Wallet unavailable');
      }
      final saved = await _repository.loadProfile();
      final current = state.profile;
      // Do not overwrite an unreadable or concurrently replaced save.
      if (saved.dataOrNull == null ||
          saved.dataOrNull!.coins != current.coins ||
          saved.dataOrNull!.gems != current.gems) {
        throw StateError('Wallet changed');
      }
      final updated = current.copyWith(
        coins: current.coins + event.coins,
        gems: current.gems + event.gems,
      );
      final applied = await commit(event.transaction, updated);
      if (applied) emit(state.copyWith(profile: updated));
      event.completion.complete(applied);
    } catch (error, stack) {
      event.completion.completeError(error, stack);
    }
  }
}
