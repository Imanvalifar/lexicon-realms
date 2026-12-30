import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/data/services/hmac_redeem_code_codec.dart';
import 'package:lexicon_realms/features/billing/data/services/platform_purchase_verifier.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';

import 'fakes.dart';

void main() {
  ({
    FakeBillingPlatform platform,
    EntitlementStore store,
    BillingRepositoryImpl repository,
    InMemoryStorage storage,
  })
  build({
    bool available = true,
    bool signatureValid = true,
    bool consumeFails = false,
    InMemoryStorage? existingStorage,
  }) {
    final platform = FakeBillingPlatform(
      available: available,
      signatureValid: signatureValid,
      consumeFails: consumeFails,
    );
    final storage = existingStorage ?? InMemoryStorage();
    final store = EntitlementStore(storage);
    final repository = BillingRepositoryImpl(
      platform: platform,
      verifier: PlatformPurchaseVerifier(
        platform: platform,
        expectedPackageName: BillingConfig.packageName,
      ),
      redeemCodec: HmacRedeemCodeCodec(BillingConfig.redeemCodeKey),
      store: store,
      credit: (id, coins, gems) async => true,
      isSupportedPlatform: true,
    );
    return (
      platform: platform,
      store: store,
      repository: repository,
      storage: storage,
    );
  }

  test('initialize reports unavailable when Bazaar is not installed', () async {
    final env = build(available: false);
    final result = await env.repository.initialize();
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull, isFalse);
    expect(env.platform.callLog, isEmpty);
  });

  test(
    'non-consumable purchase grants entitlement once and is idempotent',
    () async {
      final env = build();
      await env.repository.initialize();
      final rewards = <BillingReward>[];
      env.repository.rewards.listen(rewards.add);

      final purchase = makePurchase();
      env.platform.nextPurchase = purchase;
      final product = BillingCatalog.products.first;

      final first = await env.repository.purchase(
        product,
        payload: purchase.payload,
      );
      expect(first.isSuccess, isTrue);
      expect(
        env.repository.hasEntitlement(BillingCatalog.premiumEntitlement),
        isTrue,
      );
      expect(env.platform.callLog.contains('consume:token-1'), isFalse);
      expect(rewards.length, 1);
      expect(rewards.first.entitlementId, BillingCatalog.premiumEntitlement);

      final second = await env.repository.purchase(
        product,
        payload: purchase.payload,
      );
      expect(second.isSuccess, isTrue);
      expect(rewards.length, 1);
      await Future<void>.delayed(Duration.zero);
      await env.repository.dispose();
    },
  );

  test(
    'consumable purchase consumes before notifying and protects replay',
    () async {
      final env = build();
      await env.repository.initialize();
      final events = <String>[];
      env.repository.rewards.listen((_) => events.add('reward'));
      env.platform.onConsume = (_) => events.add('consume');

      final product = BillingCatalog.productForSku('gem_pack_50')!;
      final purchase = makePurchase(productId: product.id, token: 'gem-token');
      env.platform.nextPurchase = purchase;

      final result = await env.repository.purchase(
        product,
        payload: purchase.payload,
      );
      expect(result.isSuccess, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(events, ['consume', 'reward']);

      final repeated = await env.repository.purchase(
        product,
        payload: purchase.payload,
      );
      expect(repeated.isSuccess, isTrue);
      expect(events, ['consume', 'reward']);
      await env.repository.dispose();
    },
  );

  test('rejects payload mismatch and invalid signature', () async {
    final env = build();
    await env.repository.initialize();
    final purchase = makePurchase(payload: 'expected-nonce');
    env.platform.echoPayload = false;
    env.platform.nextPurchase = purchase;
    final product = BillingCatalog.products.first;

    final mismatch = await env.repository.purchase(
      product,
      payload: 'different',
    );
    expect(mismatch.failureOrNull, isA<BillingVerificationFailure>());
    expect(
      env.repository.hasEntitlement(BillingCatalog.premiumEntitlement),
      isFalse,
    );

    final badSignatureEnv = build(signatureValid: false);
    await badSignatureEnv.repository.initialize();
    final badPurchase = makePurchase(payload: 'other');
    badSignatureEnv.platform.nextPurchase = badPurchase;
    final failed = await badSignatureEnv.repository.purchase(
      product,
      payload: 'other',
    );
    expect(failed.failureOrNull, isA<BillingVerificationFailure>());
    await env.repository.dispose();
    await badSignatureEnv.repository.dispose();
  });

  test('failed consume keeps pending consumable for later recovery', () async {
    final env = build(consumeFails: true);
    await env.repository.initialize();
    final product = BillingCatalog.productForSku('coin_pack_500')!;
    final purchase = makePurchase(productId: product.id, token: 'coin-token');
    env.platform.nextPurchase = purchase;
    env.platform.ownedPurchases = [purchase];

    final failed = await env.repository.purchase(
      product,
      payload: purchase.payload,
    );
    expect(failed.failureOrNull, isA<BillingPlatformFailure>());
    expect(env.store.pendingConsumables().length, 1);

    env.platform.consumeFails = false;
    final rewards = <BillingReward>[];
    env.repository.rewards.listen(rewards.add);
    final restored = await env.repository.restorePurchases();
    await Future<void>.delayed(Duration.zero);
    expect(restored.isSuccess, isTrue);
    expect(env.store.pendingConsumables(), isEmpty);
    expect(rewards.length, 1);
    expect(rewards.first.coins, 500);
    await env.repository.dispose();
  });

  test('redeem code grants entitlement exactly once', () async {
    final env = build();
    final codec = HmacRedeemCodeCodec(BillingConfig.redeemCodeKey);
    final code = codec.encode(
      const RedeemCodePayload(
        codeId: 'GIFT-42',
        entitlementId: BillingCatalog.premiumEntitlement,
        version: 1,
      ),
    );

    final first = await env.repository.redeemCode(code);
    expect(first.isSuccess, isTrue);
    expect(
      env.repository.hasEntitlement(BillingCatalog.premiumEntitlement),
      isTrue,
    );

    final reused = await env.repository.redeemCode(code);
    expect(reused.failureOrNull, isA<BillingRedeemFailure>());
    expect(reused.failureOrNull?.message, contains('already'));

    final invalid = await env.repository.redeemCode('LR1.bad.sig');
    expect(invalid.failureOrNull, isA<BillingRedeemFailure>());
    expect((invalid.failureOrNull as BillingFailure?)?.code, 'invalid');
  });

  test('recovers pending consumable that Bazaar already consumed', () async {
    final env = build(consumeFails: true);
    await env.repository.initialize();
    final product = BillingCatalog.productForSku('gem_pack_50')!;
    final purchase = makePurchase(productId: product.id, token: 'gem-crash');
    env.platform.nextPurchase = purchase;
    env.platform.ownedPurchases = [purchase];

    final failed = await env.repository.purchase(
      product,
      payload: purchase.payload,
    );
    expect(failed.isSuccess, isFalse);
    expect(env.store.pendingConsumables().length, 1);

    env.platform.ownedPurchases = [];
    final rewards = <BillingReward>[];
    env.repository.rewards.listen(rewards.add);
    await env.repository.restorePurchases();
    await Future<void>.delayed(Duration.zero);

    expect(env.store.pendingConsumables(), isEmpty);
    expect(env.store.isTokenProcessed('gem-crash'), isTrue);
    expect(rewards.length, 1);
    expect(rewards.first.gems, 50);
    await env.repository.dispose();
  });

  test('restore does not re-reward an already granted entitlement', () async {
    final storage = InMemoryStorage();
    storage.values['billing_entitlements_v1'] = jsonEncode({
      'installationId': 'device-1',
      'entitlements': [
        {
          'id': BillingCatalog.premiumEntitlement,
          'grantedAt': 1700000000000,
          'source': 'cafeBazaar',
          'purchaseToken': 'token-1',
        },
      ],
      'processedTokens': [],
      'usedCodes': [],
      'pendingConsumables': [],
    });
    final env = build(existingStorage: storage);
    env.platform.ownedPurchases = [makePurchase()];
    final rewards = <BillingReward>[];
    env.repository.rewards.listen(rewards.add);

    final initialized = await env.repository.initialize();
    await Future<void>.delayed(Duration.zero);

    expect(initialized.isSuccess, isTrue);
    expect(rewards, isEmpty);
    expect(env.store.activeEntitlements().length, 1);
    expect(env.store.isTokenProcessed('token-1'), isTrue);
    await env.repository.dispose();
  });

  test(
    'redeeming another code for an owned entitlement does not re-reward',
    () async {
      final env = build();
      final codec = HmacRedeemCodeCodec(BillingConfig.redeemCodeKey);
      String codeFor(String id) => codec.encode(
        RedeemCodePayload(
          codeId: id,
          entitlementId: BillingCatalog.premiumEntitlement,
          version: 1,
        ),
      );
      final rewards = <BillingReward>[];
      env.repository.rewards.listen(rewards.add);

      expect((await env.repository.redeemCode(codeFor('A'))).isSuccess, isTrue);
      expect((await env.repository.redeemCode(codeFor('B'))).isSuccess, isTrue);
      await Future<void>.delayed(Duration.zero);

      expect(rewards.length, 1);
      expect(env.store.isCodeUsed('A'), isTrue);
      expect(env.store.isCodeUsed('B'), isTrue);
    },
  );
}
