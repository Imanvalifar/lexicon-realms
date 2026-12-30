import 'dart:async';

import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/repositories/billing_repository.dart';
import 'package:lexicon_realms/features/billing/domain/services/redeem_code_codec.dart';

/// Gifts and previously saved access remain available on every distribution.
class LocalBillingRepository implements BillingRepository {
  LocalBillingRepository({
    required this.redeemCodec,
    required this.store,
    this.provider = StoreProvider.none,
  });

  final EntitlementStore store;
  final RedeemCodeCodec redeemCodec;
  @override
  final StoreProvider provider;
  @override
  bool get pending => false;
  @override
  Future<Result<bool>> initialize() async => const Success(false);
  @override
  Future<Result<List<StoreOffer>>> loadOffers() async => const Success([]);
  @override
  Future<Result<CheckoutState>> purchase(
    BillingProduct product, {
    String? payload,
  }) async => const ErrorResult(BillingUnavailableFailure('Store unavailable'));
  @override
  Future<Result<int>> restorePurchases() async =>
      const ErrorResult(BillingUnavailableFailure('Store unavailable'));
  @override
  Future<void> dispose() => _rewardController.close();
  static const String _redeemInvalid = 'invalid';
  static const String _redeemExpired = 'expired';
  static const String _redeemUsed = 'used';

  final StreamController<BillingReward> _rewardController =
      StreamController<BillingReward>.broadcast();

  @override
  Stream<BillingReward> get rewards => _rewardController.stream;

  @override
  Future<Result<Entitlement>> redeemCode(String code) async {
    try {
      return await _redeem(code);
    } catch (_) {
      return const ErrorResult(StorageFailure('Unable to save code'));
    }
  }

  Future<Result<Entitlement>> _redeem(String code) async {
    final payload = redeemCodec.decode(code);
    if (payload == null) {
      return const ErrorResult(
        BillingRedeemFailure('Invalid redeem code', code: _redeemInvalid),
      );
    }
    if (payload.isExpired(DateTime.now())) {
      return const ErrorResult(
        BillingRedeemFailure('Redeem code expired', code: _redeemExpired),
      );
    }
    if (store.isCodeUsed(payload.codeId)) {
      return const ErrorResult(
        BillingRedeemFailure(
          'This redeem code was already used',
          code: _redeemUsed,
        ),
      );
    }
    final entitlement = Entitlement(
      id: payload.entitlementId,
      grantedAt: DateTime.now(),
      source: BillingSource.redeemCode,
    );
    final granted = await store.grantEntitlement(entitlement);
    await store.markCodeUsed(payload.codeId);
    if (granted) {
      notifyReward(BillingReward(entitlementId: entitlement.id));
    }
    return Success(entitlement);
  }

  @override
  bool hasEntitlement(String entitlementId) =>
      store.hasEntitlement(entitlementId);

  @override
  List<Entitlement> activeEntitlements() => store.activeEntitlements();

  void notifyReward(BillingReward reward) {
    if (!reward.isEmpty && !_rewardController.isClosed) {
      _rewardController.add(reward);
    }
  }
}
