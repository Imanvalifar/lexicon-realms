import 'package:lexicon_realms/core/result/result.dart';

import '../entities/billing_models.dart';

abstract interface class BillingRepository {
  Future<Result<bool>> initialize();

  Future<Result<List<StoreOffer>>> loadOffers();

  Future<Result<BillingPurchase>> purchase(
    BillingProduct product, {
    String? payload,
  });

  Future<Result<List<BillingPurchase>>> restorePurchases();

  Future<Result<Entitlement>> redeemCode(String code);

  bool hasEntitlement(String entitlementId);

  List<Entitlement> activeEntitlements();

  Stream<BillingReward> get rewards;

  Future<void> dispose();
}
