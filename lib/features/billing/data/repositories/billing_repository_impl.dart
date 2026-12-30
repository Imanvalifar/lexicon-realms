import 'dart:math';

import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/datasources/billing_platform_datasource.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/billing/domain/services/purchase_credit.dart';
import 'package:lexicon_realms/features/billing/domain/services/purchase_verifier.dart';

import 'local_billing_repository.dart';

final class BillingRepositoryImpl extends LocalBillingRepository {
  BillingRepositoryImpl({
    required BillingPlatformDataSource platform,
    required PurchaseVerifier verifier,
    required super.redeemCodec,
    required super.store,
    required PurchaseCredit credit,
    bool isSupportedPlatform = false,
  }) : _platform = platform,
       _verifier = verifier,
       _credit = credit,
       _isSupportedPlatform = isSupportedPlatform,
       super(provider: StoreProvider.cafeBazaar);

  final BillingPlatformDataSource _platform;
  final PurchaseVerifier _verifier;
  final bool _isSupportedPlatform;
  final PurchaseCredit _credit;
  bool _connected = false;
  @override
  bool get pending => store.pendingConsumables().isNotEmpty;

  @override
  Future<Result<bool>> initialize() async {
    if (!_isSupportedPlatform) return const Success(false);
    await store.ensureInstallationId();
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
  Future<Result<CheckoutState>> purchase(
    BillingProduct product, {
    String? payload,
  }) async {
    if (!_connected || BillingCatalog.productForSku(product.id) != product) {
      return const ErrorResult(BillingUnavailableFailure('Store unavailable'));
    }
    await store.ensureInstallationId();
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
    final provisioned = await _provision(received);
    return provisioned.isSuccess
        ? const Success(CheckoutState.credited)
        : ErrorResult(provisioned.failureOrNull!);
  }

  @override
  Future<Result<int>> restorePurchases() async {
    if (!_isSupportedPlatform) return const Success(0);
    final result = await _platform.getPurchases();
    if (result case ErrorResult(:final failure)) return ErrorResult(failure);
    final accepted = <BillingPurchase>[];
    final owned = {for (final p in result.dataOrNull!) p.purchaseToken: p};
    // A previous app version could consume before committing the credit.
    // Reverify the signed pending receipt even if Bazaar no longer lists it.
    final candidates = {
      for (final p in store.pendingConsumables()) p.purchaseToken: p,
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
    return failure == null ? Success(accepted.length) : ErrorResult(failure);
  }

  @override
  Future<void> dispose() async {
    _connected = false;
    await super.dispose();
    await _platform.disconnect();
  }

  String _generatePayload() {
    final nonce = Random.secure().nextInt(1 << 30);
    return '${store.installationId}:$nonce:${DateTime.now().millisecondsSinceEpoch}';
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
    if (store.isTokenProcessed(purchase.purchaseToken)) {
      await store.removePendingConsumable(purchase.purchaseToken);
      return Success(purchase);
    }
    final product = BillingCatalog.productForSku(purchase.productId);
    if (product == null) {
      return const ErrorResult(
        BillingVerificationFailure('Unknown product identifier'),
      );
    }

    if (product.isConsumable) {
      await store.addPendingConsumable(purchase);
      final token = purchase.purchaseToken;
      await _credit('bazaar:$token', product.rewardCoins, product.rewardGems);
      if (!alreadyConsumed) {
        final consumed = await _platform.consume(token);
        if (consumed case ErrorResult(:final failure)) {
          return ErrorResult(failure);
        }
      }
      await store.markTokenProcessed(token);
      await store.removePendingConsumable(token);
      // Notification only. Never apply currency from a broadcast stream.
      notifyReward(
        BillingReward(coins: product.rewardCoins, gems: product.rewardGems),
      );
    } else {
      if (product.entitlementId != null) {
        final granted = await store.grantEntitlement(
          Entitlement(
            id: product.entitlementId!,
            grantedAt: DateTime.now(),
            source: BillingSource.cafeBazaar,
            purchaseToken: purchase.purchaseToken,
          ),
        );
        if (granted) {
          notifyReward(BillingReward(entitlementId: product.entitlementId));
        }
      }
      await store.markTokenProcessed(purchase.purchaseToken);
    }
    return Success(purchase);
  }
}
