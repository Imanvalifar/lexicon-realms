import 'package:flutter_bloc/flutter_bloc.dart';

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
}
