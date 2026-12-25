import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';

import '../../domain/repositories/progression_repository.dart';
import '../../domain/services/progression_domain_service.dart';
import 'progression_event.dart';
import 'progression_state.dart';

class ProgressionBloc extends Bloc<ProgressionEvent, ProgressionState> {
  ProgressionBloc({
    required ProgressionRepository repository,
    required ProgressionDomainService domainService,
  })  : _repository = repository,
        _domainService = domainService,
        super(ProgressionState.initial()) {
    on<ProgressionStarted>(_onStarted);
    on<ProgressionSessionCompleted>(_onSessionCompleted);
    on<ProgressionOutcomeConsumed>(_onOutcomeConsumed);
    on<PlayerNameChanged>(_onPlayerNameChanged);
    on<CompanionSelected>(_onCompanionSelected);
    on<CompanionUnlocked>(_onCompanionUnlocked);
    on<CompanionUpgraded>(_onCompanionUpgraded);
    on<ShopItemPurchasedOrEquipped>(_onShopItemPurchasedOrEquipped);
    on<DailyWordStudied>(_onDailyWordStudied);
  }

  final ProgressionRepository _repository;
  final ProgressionDomainService _domainService;

  Future<void> _onStarted(ProgressionStarted event, Emitter<ProgressionState> emit) async {
    emit(state.copyWith(status: ProgressionStatus.loading));
    final result = await _repository.loadProfile();
    final loaded = result.dataOrNull ?? state.profile;
    final reconciled = _domainService.reconcileAchievements(loaded);
    if (reconciled.coinsGained > 0) {
      await _repository.saveProfile(reconciled.profile);
    }
    emit(ProgressionState(
      profile: reconciled.profile,
      status: ProgressionStatus.ready,
    ));
  }

  Future<void> _onSessionCompleted(
    ProgressionSessionCompleted event,
    Emitter<ProgressionState> emit,
  ) async {
    final update = _domainService.applySessionReward(state.profile, event.input);
    await _repository.saveProfile(update.profile);
    emit(ProgressionState(
      profile: update.profile,
      status: ProgressionStatus.ready,
      lastUpdateResult: update,
    ));
  }

  void _onOutcomeConsumed(ProgressionOutcomeConsumed event, Emitter<ProgressionState> emit) {
    emit(state.copyWith(clearLastUpdate: true));
  }

  Future<void> _onPlayerNameChanged(PlayerNameChanged event, Emitter<ProgressionState> emit) async {
    final clean = event.name.trim();
    if (clean.isEmpty) return;
    final updated = state.profile.copyWith(name: clean.length > 20 ? clean.substring(0, 20) : clean);
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, status: ProgressionStatus.ready));
  }

  Future<void> _onCompanionSelected(CompanionSelected event, Emitter<ProgressionState> emit) async {
    final p = state.profile;
    if (!p.unlockedCompanionIds.contains(event.companionId)) return;
    final spec = CompanionCatalog.byId(event.companionId);
    final updated = spec.worldMode.isAdult
        ? p.copyWith(activeAdultCompanionId: event.companionId)
        : p.copyWith(activeChildCompanionId: event.companionId);
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, status: ProgressionStatus.ready));
  }

  Future<void> _onCompanionUnlocked(CompanionUnlocked event, Emitter<ProgressionState> emit) async {
    final p = state.profile;
    if (p.unlockedCompanionIds.contains(event.companionId)) return;
    final spec = CompanionCatalog.byId(event.companionId);
    if (p.coins < spec.unlockCostCoins) return;
    final updatedUnlocked = {...p.unlockedCompanionIds, event.companionId};
    final updatedLevels = {...p.companionLevels, event.companionId: 1};
    final updated = p.copyWith(
      coins: p.coins - spec.unlockCostCoins,
      unlockedCompanionIds: updatedUnlocked,
      companionLevels: updatedLevels,
      activeAdultCompanionId: spec.worldMode.isAdult ? event.companionId : p.activeAdultCompanionId,
      activeChildCompanionId: spec.worldMode.isChildren ? event.companionId : p.activeChildCompanionId,
    );
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, status: ProgressionStatus.ready));
  }

  Future<void> _onCompanionUpgraded(CompanionUpgraded event, Emitter<ProgressionState> emit) async {
    final p = state.profile;
    if (!p.unlockedCompanionIds.contains(event.companionId)) return;
    final currentLevel = p.companionLevel(event.companionId);
    if (currentLevel >= 10) return;
    final cost = CompanionSpec.upgradeCostCoins(currentLevel);
    if (p.coins < cost) return;
    final updatedLevels = {...p.companionLevels, event.companionId: currentLevel + 1};
    final updated = p.copyWith(
      coins: p.coins - cost,
      companionLevels: updatedLevels,
    );
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, status: ProgressionStatus.ready));
  }

  Future<void> _onShopItemPurchasedOrEquipped(
    ShopItemPurchasedOrEquipped event,
    Emitter<ProgressionState> emit,
  ) async {
    final p = state.profile;
    final item = CompanionCatalog.itemById(event.itemId);
    if (item == null) return;

    var coins = p.coins;
    final owned = {...p.ownedShopItemIds};
    if (!owned.contains(item.id)) {
      if (coins < item.costCoins) return;
      coins -= item.costCoins;
      owned.add(item.id);
    }

    final currentForComp = Map<String, String>.from(p.equippedItemsFor(event.companionId));
    if (currentForComp[item.slot.storageKey] == item.id) {
      currentForComp.remove(item.slot.storageKey);
    } else {
      currentForComp[item.slot.storageKey] = item.id;
    }

    final updatedMap = Map<String, Map<String, String>>.from(p.equippedItemsByCompanion)
      ..[event.companionId] = currentForComp;

    final updated = p.copyWith(
      coins: coins,
      ownedShopItemIds: owned,
      equippedItemsByCompanion: updatedMap,
    );
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, status: ProgressionStatus.ready));
  }

  Future<void> _onDailyWordStudied(DailyWordStudied event, Emitter<ProgressionState> emit) async {
    final p = state.profile;
    if (p.claimedDailyWordDate == event.dateKey) return;
    final updated = p.copyWith(
      coins: p.coins + 15,
      xp: p.xp + 20,
      totalXp: p.totalXp + 20,
      encounteredWordIds: {...p.encounteredWordIds, event.wordId},
      claimedDailyWordDate: event.dateKey,
    );
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, status: ProgressionStatus.ready));
  }
}
