import 'package:equatable/equatable.dart';

import '../../domain/entities/billing_models.dart';

enum BillingStatus { initial, loading, ready, unavailable, failure }

enum BillingNotice {
  none,
  purchaseSuccess,
  canceled,
  checked,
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
    this.pending = false,
    this.canLaunch = false,
    this.canDismiss = false,
    this.plans = const [],
  });

  final BillingStatus status;
  final List<StoreOffer> offers;
  final Set<String> entitlementIds;
  final String? busyProductId;
  final bool isRedeeming;
  final bool isRestoring;
  final BillingNotice notice;
  final bool pending;
  final bool canLaunch;
  final bool canDismiss;
  final List<Entitlement> plans;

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
    bool? pending,
    bool? canLaunch,
    bool? canDismiss,
    List<Entitlement>? plans,
    bool clearNotice = false,
  }) {
    return BillingState(
      status: status ?? this.status,
      offers: offers ?? this.offers,
      entitlementIds: entitlementIds ?? this.entitlementIds,
      busyProductId: clearBusyProduct
          ? null
          : busyProductId ?? this.busyProductId,
      isRedeeming: isRedeeming ?? this.isRedeeming,
      isRestoring: isRestoring ?? this.isRestoring,
      notice: clearNotice ? BillingNotice.none : notice ?? this.notice,
      pending: pending ?? this.pending,
      canLaunch: canLaunch ?? this.canLaunch,
      canDismiss: canDismiss ?? this.canDismiss,
      plans: plans ?? this.plans,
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
    pending,
    canLaunch,
    canDismiss,
    plans,
  ];
}
