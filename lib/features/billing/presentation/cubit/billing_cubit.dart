import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/repositories/billing_repository.dart';

import 'billing_state.dart';

class BillingCubit extends Cubit<BillingState> {
  BillingCubit({required BillingRepository repository})
      : _repository = repository,
        super(const BillingState()) {
    _rewardSubscription = _repository.rewards.listen((_) {
      emit(state.copyWith(entitlementIds: _entitlements()));
    });
  }

  final BillingRepository _repository;
  StreamSubscription<BillingReward>? _rewardSubscription;

  Stream<BillingReward> get rewards => _repository.rewards;

  Set<String> _entitlements() => {
        for (final entitlement in _repository.activeEntitlements())
          entitlement.id,
      };

  Future<void> initialize({bool force = false, bool keepNotice = false}) async {
    if (state.status == BillingStatus.loading) return;
    if (!force && state.status == BillingStatus.ready) {
      await loadOffers();
      return;
    }
    emit(state.copyWith(
      status: BillingStatus.loading,
      clearNotice: !keepNotice,
    ));
    final result = await _repository.initialize();
    result.fold(
      onSuccess: (available) {
        if (!available) {
          emit(state.copyWith(
            status: BillingStatus.unavailable,
            entitlementIds: _entitlements(),
          ));
          unawaited(loadOffers());
          return;
        }
        emit(state.copyWith(
          status: BillingStatus.ready,
          entitlementIds: _entitlements(),
        ));
        unawaited(loadOffers());
      },
      onFailure: (failure) => emit(
        state.copyWith(
          status: BillingStatus.failure,
          entitlementIds: _entitlements(),
          notice: BillingNotice.error,
          errorDetail: failure.message,
        ),
      ),
    );
  }

  Future<void> loadOffers() async {
    final result = await _repository.loadOffers();
    result.fold(
      onSuccess: (offers) => emit(state.copyWith(offers: offers)),
      onFailure: (failure) => emit(
        state.copyWith(
          notice: BillingNotice.error,
          errorDetail: failure.message,
        ),
      ),
    );
  }

  Future<void> purchase(BillingProduct product) async {
    if (state.isBusy) return;
    emit(state.copyWith(busyProductId: product.id, clearNotice: true));
    final result = await _repository.purchase(product);
    result.fold(
      onSuccess: (_) {
        emit(
          state.copyWith(
            clearBusyProduct: true,
            entitlementIds: _entitlements(),
            notice: BillingNotice.purchaseSuccess,
          ),
        );
        unawaited(loadOffers());
      },
      onFailure: (failure) => _handleActionFailure(failure, clearBusyProduct: true),
    );
  }

  Future<void> restore() async {
    if (state.isBusy) return;
    emit(state.copyWith(isRestoring: true, clearNotice: true));
    final result = await _repository.restorePurchases();
    result.fold(
      onSuccess: (_) {
        emit(
          state.copyWith(
            isRestoring: false,
            entitlementIds: _entitlements(),
            notice: BillingNotice.restoreComplete,
          ),
        );
        unawaited(loadOffers());
      },
      onFailure: (failure) => _handleActionFailure(failure, clearRestoring: true),
    );
  }

  Future<void> redeem(String code) async {
    if (state.isBusy) return;
    emit(state.copyWith(isRedeeming: true, clearNotice: true));
    final result = await _repository.redeemCode(code);
    result.fold(
      onSuccess: (_) {
        emit(
          state.copyWith(
            isRedeeming: false,
            entitlementIds: _entitlements(),
            notice: BillingNotice.redeemSuccess,
          ),
        );
        unawaited(loadOffers());
      },
      onFailure: (failure) => emit(
        state.copyWith(
          isRedeeming: false,
          notice: _redeemNotice(failure),
          errorDetail: failure is BillingRedeemFailure ? null : failure.message,
        ),
      ),
    );
  }

  void clearNotice() {
    if (isClosed || state.notice == BillingNotice.none) return;
    emit(state.copyWith(clearNotice: true));
  }

  void _handleActionFailure(
    Failure failure, {
    bool clearBusyProduct = false,
    bool clearRestoring = false,
  }) {
    final cleared = state.copyWith(
      clearBusyProduct: clearBusyProduct,
      isRestoring: clearRestoring ? false : null,
    );
    if (failure is BillingCanceledFailure) {
      emit(cleared);
      return;
    }
    emit(
      cleared.copyWith(
        notice: BillingNotice.error,
        errorDetail: failure.message,
      ),
    );
    if (failure is BillingUnavailableFailure &&
        state.status == BillingStatus.ready) {
      unawaited(initialize(force: true, keepNotice: true));
    }
  }

  BillingNotice _redeemNotice(Failure failure) {
    if (failure is! BillingRedeemFailure) return BillingNotice.error;
    return switch (failure.code) {
      'expired' => BillingNotice.redeemExpired,
      'used' => BillingNotice.redeemUsed,
      _ => BillingNotice.redeemInvalid,
    };
  }

  @override
  Future<void> close() async {
    await _rewardSubscription?.cancel();
    await super.close();
  }
}
