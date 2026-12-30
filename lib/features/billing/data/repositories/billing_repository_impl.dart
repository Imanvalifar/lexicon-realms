import 'dart:async';
import 'dart:math';

import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/datasources/billing_platform_datasource.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/repositories/billing_repository.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/billing/domain/services/purchase_credit.dart';
import 'package:lexicon_realms/features/billing/domain/services/purchase_verifier.dart';
import 'package:lexicon_realms/features/billing/domain/services/redeem_code_codec.dart';

final class BillingRepositoryImpl implements BillingRepository {
  BillingRepositoryImpl({
    required BillingPlatformDataSource platform,
    required PurchaseVerifier verifier,
    required RedeemCodeCodec redeemCodec,
    required EntitlementStore store,
    required PurchaseCredit credit,
    bool isSupportedPlatform = false,
  }) : _platform = platform,
       _verifier = verifier,
       _redeemCodec = redeemCodec,
       _store = store,
       _credit = credit,
       _isSupportedPlatform = isSupportedPlatform;

  static const String _redeemInvalid = 'invalid';
  static const String _redeemExpired = 'expired';
  static const String _redeemUsed = 'used';

  final BillingPlatformDataSource _platform;
  final PurchaseVerifier _verifier;
  final RedeemCodeCodec _redeemCodec;
  final EntitlementStore _store;
  final bool _isSupportedPlatform;
  final PurchaseCredit _credit;
  bool _connected = false;
  final StreamController<BillingReward> _rewardController =
      StreamController<BillingReward>.broadcast();

  @override
  Stream<BillingReward> get rewards => _rewardController.stream;

  @override
  Future<Result<bool>> initialize() async {
    if (!_isSupportedPlatform) return const Success(false);
    await _store.ensureInstallationId();
    final availability = await _platform.isAvailable();
    if (availability case ErrorResult(:final failure)) {
      _connected = false;
      return ErrorResult(failure);
    }
    if (availability.dataOrNull != true) {
      _connected = false;
      return const Success(false);
    }

    final connected = await _platform.connect(
      rsaPublicKey: BillingConfig.rsaPublicKey,
    );
    if (connected case ErrorResult(:final failure)) {
      _connected = false;
      return ErrorResult(failure);
    }
    _connected = true;
    await restorePurchases();
    return const Success(true);
  }

  @override
  Future<Result<List<StoreOffer>>> loadOffers() async {
    final prices = <String, String>{};
    if (_connected) {
      final details = await _platform.getSkuDetails(
        BillingCatalog.products.map((p) => p.id).toList(growable: false),
      );
      if (details case Success(:final data)) {
        for (final info in data) {
          if (info.price.isNotEmpty) prices[info.sku] = info.price;
        }
      }
    }

    final offers = BillingCatalog.products
        .map(
          (product) => StoreOffer(
            product: product,
            owned:
                product.entitlementId != null &&
                hasEntitlement(product.entitlementId!),
            priceLabel: prices[product.id],
          ),
        )
        .toList(growable: false);
    return Success(offers);
  }

  @override
  Future<Result<BillingPurchase>> purchase(
    BillingProduct product, {
    String? payload,
  }) async {
    if (!_connected || BillingCatalog.productForSku(product.id) != product) {
      return const ErrorResult(BillingUnavailableFailure('Store unavailable'));
    }
    await _store.ensureInstallationId();
    final expectedPayload = (payload ?? '').isNotEmpty
        ? payload!
        : _generatePayload();
    final result = await _platform.purchase(
      productId: product.id,
      payload: expectedPayload,
    );
    if (result case ErrorResult(:final failure)) return ErrorResult(failure);
    final received = result.dataOrNull;
    if (received == null) {
      return const ErrorResult(
        BillingPlatformFailure('Empty purchase response'),
      );
    }
    if (received.payload != expectedPayload ||
        received.productId != product.id) {
      return const ErrorResult(
        BillingVerificationFailure('Purchase payload or product mismatch'),
      );
    }
    return _provision(received);
  }

  @override
  Future<Result<List<BillingPurchase>>> restorePurchases() async {
    if (!_isSupportedPlatform) return const Success([]);
    final result = await _platform.getPurchases();
    if (result case ErrorResult(:final failure)) return ErrorResult(failure);
    final accepted = <BillingPurchase>[];
    final owned = {for (final p in result.dataOrNull!) p.purchaseToken: p};
    // A previous app version could consume before committing the credit.
    // Reverify the signed pending receipt even if Bazaar no longer lists it.
    final candidates = {
      for (final p in _store.pendingConsumables()) p.purchaseToken: p,
      ...owned,
    };
    Failure? failure;
    for (final purchase in candidates.values) {
      final provisioned = await _provision(
        purchase,
        alreadyConsumed: !owned.containsKey(purchase.purchaseToken),
      );
      if (provisioned.isSuccess) {
        accepted.add(purchase);
      } else {
        failure ??= provisioned.failureOrNull;
      }
    }
    return failure == null ? Success(accepted) : ErrorResult(failure);
  }

  @override
  Future<Result<Entitlement>> redeemCode(String code) async {
    final payload = _redeemCodec.decode(code);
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
    if (_store.isCodeUsed(payload.codeId)) {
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
    final granted = await _store.grantEntitlement(entitlement);
    await _store.markCodeUsed(payload.codeId);
    if (granted) {
      _emitReward(BillingReward(entitlementId: entitlement.id));
    }
    return Success(entitlement);
  }

  @override
  bool hasEntitlement(String entitlementId) =>
      _store.hasEntitlement(entitlementId);

  @override
  List<Entitlement> activeEntitlements() => _store.activeEntitlements();

  @override
  Future<void> dispose() async {
    _connected = false;
    await _rewardController.close();
    await _platform.disconnect();
  }

  String _generatePayload() {
    final nonce = Random.secure().nextInt(1 << 30);
    return '${_store.installationId}:$nonce:${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<Result<BillingPurchase>> _provision(
    BillingPurchase purchase, {
    bool alreadyConsumed = false,
  }) async {
    try {
      return await _apply(purchase, alreadyConsumed);
    } catch (_) {
      return const ErrorResult(StorageFailure('Unable to save purchase'));
    }
  }

  Future<Result<BillingPurchase>> _apply(
    BillingPurchase purchase,
    bool alreadyConsumed,
  ) async {
    if (!await _verifier.verify(purchase)) {
      return const ErrorResult(
        BillingVerificationFailure('Purchase signature verification failed'),
      );
    }
    if (_store.isTokenProcessed(purchase.purchaseToken)) {
      await _store.removePendingConsumable(purchase.purchaseToken);
      return Success(purchase);
    }
    final product = BillingCatalog.productForSku(purchase.productId);
    if (product == null) {
      return const ErrorResult(
        BillingVerificationFailure('Unknown product identifier'),
      );
    }

    if (product.isConsumable) {
      await _store.addPendingConsumable(purchase);
      final token = purchase.purchaseToken;
      await _credit('bazaar:$token', product.rewardCoins, product.rewardGems);
      if (!alreadyConsumed) {
        final consumed = await _platform.consume(token);
        if (consumed case ErrorResult(:final failure)) {
          return ErrorResult(failure);
        }
      }
      await _store.markTokenProcessed(token);
      await _store.removePendingConsumable(token);
      // Notification only. Never apply currency from a broadcast stream.
      _emitReward(
        BillingReward(coins: product.rewardCoins, gems: product.rewardGems),
      );
    } else {
      if (product.entitlementId != null) {
        final granted = await _store.grantEntitlement(
          Entitlement(
            id: product.entitlementId!,
            grantedAt: DateTime.now(),
            source: BillingSource.cafeBazaar,
            purchaseToken: purchase.purchaseToken,
          ),
        );
        if (granted) {
          _emitReward(BillingReward(entitlementId: product.entitlementId));
        }
      }
      await _store.markTokenProcessed(purchase.purchaseToken);
    }
    return Success(purchase);
  }

  void _emitReward(BillingReward reward) {
    if (!reward.isEmpty && !_rewardController.isClosed) {
      _rewardController.add(reward);
    }
  }
}
