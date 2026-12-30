import 'package:lexicon_realms/core/result/result.dart';

import '../entities/billing_models.dart';

abstract interface class BillingRepository {
  StoreProvider get provider;
  bool get pending;
  Future<Result<bool>> initialize();

  Future<Result<List<StoreOffer>>> loadOffers();

  Future<Result<CheckoutState>> purchase(
    BillingProduct product, {
    String? payload,
  });

  Future<Result<int>> restorePurchases();

  Future<Result<Entitlement>> redeemCode(String code);

  bool hasEntitlement(String entitlementId);

  List<Entitlement> activeEntitlements();

  Stream<BillingReward> get rewards;

  Future<void> dispose();
}

/// External checkouts return asynchronously, possibly in a new process.
abstract interface class ExternalCheckout {
  Stream<void> get returns;
  Future<Result<int>> reconcile();
  Future<void> stopWaiting();
  DateTime? get nextChange;
  bool get canLaunch;
  bool get canDismiss;
}
