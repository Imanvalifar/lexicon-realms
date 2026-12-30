import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/repositories/billing_repository.dart';

import 'billing_state.dart';

class BillingCubit extends Cubit<BillingState> {
  BillingCubit({required BillingRepository repository})
    : _repository = repository,
      super(const BillingState()) {
    _rewards = repository.rewards.listen((_) => _update(state));
    _returns = _external?.returns.listen((_) => resume());
  }

  final BillingRepository _repository;
  ExternalCheckout? get _external =>
      _repository is ExternalCheckout ? _repository as ExternalCheckout : null;
  StoreProvider get provider => _repository.provider;
  late final StreamSubscription<BillingReward> _rewards;
  StreamSubscription<void>? _returns;
  Timer? _boundary;
  bool _queued = false;
  int _offersRequest = 0;

  void _update(BillingState next) {
    if (isClosed) return;
    final active = _repository.activeEntitlements();
    final external = _external;
    _boundary?.cancel();
    if (external?.nextChange case final DateTime change) {
      _boundary = Timer(change.difference(DateTime.now()), resume);
    }
    emit(
      next.copyWith(
        entitlementIds: {for (final e in active) e.id},
        plans: active.where((e) => e.expiresAt != null).toList(),
        pending: _repository.pending,
        canDismiss: external?.canDismiss ?? false,
        canLaunch: external?.canLaunch ?? provider == StoreProvider.cafeBazaar,
      ),
    );
    if (_queued && !state.isBusy) {
      _queued = false;
      scheduleMicrotask(resume);
    }
  }

  Future<Result<T>> _guard<T>(Future<Result<T>> Function() action) async {
    try {
      return await action();
    } catch (_) {
      return const ErrorResult(StorageFailure('Store unavailable'));
    }
  }

  Future<void> initialize({bool force = false, bool keepNotice = false}) async {
    if (state.isBusy || isClosed) return;
    if (!force && state.status == BillingStatus.ready) return loadOffers();
    _update(
      state.copyWith(status: BillingStatus.loading, clearNotice: !keepNotice),
    );
    final result = await _guard(_repository.initialize);
    if (isClosed) return;
    if (!result.isSuccess) {
      _update(state.copyWith(status: BillingStatus.failure, offers: const []));
      return;
    }
    await loadOffers(
      status: result.dataOrNull == true
          ? BillingStatus.ready
          : BillingStatus.unavailable,
    );
  }

  Future<void> loadOffers({BillingStatus? status}) async {
    final request = ++_offersRequest;
    final result = await _guard(_repository.loadOffers);
    if (isClosed || request != _offersRequest) return;
    _update(
      state.copyWith(
        offers: result.dataOrNull ?? const [],
        status: result.isSuccess ? status : BillingStatus.failure,
      ),
    );
  }

  void resume() {
    if (_external == null || isClosed) return;
    if (state.isBusy) {
      _queued = true;
      _update(state);
      return;
    }
    unawaited(initialize(force: true));
  }

  Future<void> stopWaiting() async {
    if (state.isBusy || !state.canDismiss) return;
    try {
      await _external!.stopWaiting();
      _update(state.copyWith(clearNotice: true));
    } catch (_) {
      _update(state.copyWith(notice: BillingNotice.error));
    }
  }

  Future<void> purchase(BillingProduct product) async {
    if (state.isBusy ||
        state.pending ||
        !state.canLaunch ||
        state.status != BillingStatus.ready) {
      return;
    }
    _update(state.copyWith(busyProductId: product.id, clearNotice: true));
    final result = await _guard(() => _repository.purchase(product));
    if (isClosed) return;
    final failure = result.failureOrNull;
    _update(
      state.copyWith(
        clearBusyProduct: true,
        notice: failure != null
            ? _failureNotice(failure)
            : result.dataOrNull == CheckoutState.pending
            ? BillingNotice.none
            : BillingNotice.purchaseSuccess,
      ),
    );
    if (failure is BillingUnavailableFailure) {
      await initialize(force: true, keepNotice: true);
    } else if (result.dataOrNull != CheckoutState.pending && !state.isBusy) {
      await loadOffers();
    }
  }

  Future<void> restore() async {
    if (state.isBusy || state.status != BillingStatus.ready) return;
    _update(state.copyWith(isRestoring: true, clearNotice: true));
    final result = await _guard(_repository.restorePurchases);
    if (isClosed) return;
    _update(
      state.copyWith(
        isRestoring: false,
        notice: result.fold(
          onSuccess: (count) =>
              count == 0 ||
                  _repository.pending ||
                  provider == StoreProvider.sibApp
              ? BillingNotice.checked
              : BillingNotice.restoreComplete,
          onFailure: _failureNotice,
        ),
      ),
    );
    if (result.failureOrNull is BillingUnavailableFailure) {
      await initialize(force: true, keepNotice: true);
    } else if (result.isSuccess && !state.isBusy) {
      await loadOffers();
    }
  }

  Future<void> redeem(String code) async {
    if (state.isBusy) return;
    _update(state.copyWith(isRedeeming: true, clearNotice: true));
    final result = await _guard(() => _repository.redeemCode(code));
    if (isClosed) return;
    _update(
      state.copyWith(
        isRedeeming: false,
        notice: result.fold(
          onSuccess: (_) => BillingNotice.redeemSuccess,
          onFailure: _failureNotice,
        ),
      ),
    );
    if (result.isSuccess && state.status == BillingStatus.ready) {
      await loadOffers();
    }
  }

  void clearNotice() {
    if (isClosed || state.notice == BillingNotice.none) return;
    _update(state.copyWith(clearNotice: true));
  }

  BillingNotice _failureNotice(Failure failure) => switch (failure) {
    BillingCanceledFailure() => BillingNotice.canceled,
    BillingRedeemFailure(code: 'expired') => BillingNotice.redeemExpired,
    BillingRedeemFailure(code: 'used') => BillingNotice.redeemUsed,
    BillingRedeemFailure() => BillingNotice.redeemInvalid,
    _ => BillingNotice.error,
  };

  @override
  Future<void> close() async {
    _boundary?.cancel();
    await _returns?.cancel();
    await _rewards.cancel();
    await super.close();
  }
}
