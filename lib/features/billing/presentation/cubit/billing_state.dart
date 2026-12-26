import 'package:equatable/equatable.dart';

import '../../domain/entities/billing_models.dart';

enum BillingStatus { initial, loading, ready, unavailable, failure }

enum BillingNotice {
  none,
  purchaseSuccess,
  restoreComplete,
  redeemSuccess,
  redeemInvalid,
  redeemExpired,
  redeemUsed,
  error;

  bool get isRedeem =>
      this == redeemSuccess ||
      this == redeemInvalid ||
      this == redeemExpired ||
      this == redeemUsed;
}

class BillingState extends Equatable {
  const BillingState({
    this.status = BillingStatus.initial,
    this.offers = const [],
    this.entitlementIds = const {},
    this.busyProductId,
    this.isRedeeming = false,
    this.isRestoring = false,
    this.notice = BillingNotice.none,
    this.errorDetail,
  });

  final BillingStatus status;
  final List<StoreOffer> offers;
  final Set<String> entitlementIds;
  final String? busyProductId;
  final bool isRedeeming;
  final bool isRestoring;
  final BillingNotice notice;
  final String? errorDetail;

  bool get isBusy =>
      busyProductId != null ||
      isRedeeming ||
      isRestoring ||
      status == BillingStatus.loading;

  BillingState copyWith({
    BillingStatus? status,
    List<StoreOffer>? offers,
    Set<String>? entitlementIds,
    String? busyProductId,
    bool clearBusyProduct = false,
    bool? isRedeeming,
    bool? isRestoring,
    BillingNotice? notice,
    String? errorDetail,
    bool clearNotice = false,
  }) {
    return BillingState(
      status: status ?? this.status,
      offers: offers ?? this.offers,
      entitlementIds: entitlementIds ?? this.entitlementIds,
      busyProductId:
          clearBusyProduct ? null : busyProductId ?? this.busyProductId,
      isRedeeming: isRedeeming ?? this.isRedeeming,
      isRestoring: isRestoring ?? this.isRestoring,
      notice: clearNotice ? BillingNotice.none : notice ?? this.notice,
      errorDetail: clearNotice ? null : errorDetail ?? this.errorDetail,
    );
  }

  @override
  List<Object?> get props => [
        status,
        offers,
        entitlementIds,
        busyProductId,
        isRedeeming,
        isRestoring,
        notice,
        errorDetail,
      ];
}
