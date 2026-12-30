import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/data/services/hmac_redeem_code_codec.dart';
import 'package:lexicon_realms/features/billing/data/services/platform_purchase_verifier.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_state.dart';

import 'fakes.dart';

void main() {
  ({FakeBillingPlatform platform, BillingRepositoryImpl repository}) build({
    bool available = true,
  }) {
    final platform = FakeBillingPlatform(available: available);
    final store = EntitlementStore(InMemoryStorage());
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
    return (platform: platform, repository: repository);
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 60));

  Future<BillingCubit> started(BillingRepositoryImpl repository) async {
    final cubit = BillingCubit(repository: repository);
    await cubit.initialize();
    await settle();
    return cubit;
  }

  test(
    'reports unavailable when Bazaar is missing and still lists catalog',
    () async {
      final cubit = await started(build(available: false).repository);
      expect(cubit.state.status, BillingStatus.unavailable);
      expect(cubit.state.offers.length, BillingCatalog.products.length);
      expect(cubit.state.offers.every((o) => o.priceLabel == null), isTrue);
      await cubit.close();
    },
  );

  test('purchase updates entitlements and notice', () async {
    final env = build();
    final product = BillingCatalog.products.first;
    env.platform.nextPurchase = makePurchase(productId: product.id);
    final cubit = await started(env.repository);

    await cubit.purchase(product);
    await settle();

    expect(cubit.state.notice, BillingNotice.purchaseSuccess);
    expect(
      cubit.state.entitlementIds.contains(BillingCatalog.premiumEntitlement),
      isTrue,
    );
    expect(cubit.state.offers.first.owned, isTrue);
    await cubit.close();
  });

  test('redeem invalid code reports redeemInvalid', () async {
    final cubit = await started(build().repository);

    await cubit.redeem('LR1.bad.sig');
    expect(cubit.state.notice, BillingNotice.redeemInvalid);
    await cubit.close();
  });

  test('redeem maps used and expired codes to distinct notices', () async {
    final cubit = await started(build().repository);
    final codec = HmacRedeemCodeCodec(BillingConfig.redeemCodeKey);
    final code = codec.encode(
      const RedeemCodePayload(
        codeId: 'GIFT-1',
        entitlementId: BillingCatalog.premiumEntitlement,
        version: 1,
      ),
    );
    await cubit.redeem(code);
    expect(cubit.state.notice, BillingNotice.redeemSuccess);

    await cubit.redeem(code);
    expect(cubit.state.notice, BillingNotice.redeemUsed);

    final expired = codec.encode(
      const RedeemCodePayload(
        codeId: 'GIFT-2',
        entitlementId: BillingCatalog.premiumEntitlement,
        version: 1,
        expiresAt: 1,
      ),
    );
    await cubit.redeem(expired);
    expect(cubit.state.notice, BillingNotice.redeemExpired);
    await cubit.close();
  });

  test('reconnects after an unavailable failure during purchase', () async {
    final env = build();
    final product = BillingCatalog.products.first;
    final cubit = await started(env.repository);
    expect(cubit.state.status, BillingStatus.ready);

    env.platform.purchaseFailure = const BillingUnavailableFailure(
      'Lost connection',
    );
    await cubit.purchase(product);
    await settle();

    expect(cubit.state.notice, BillingNotice.error);
    expect(cubit.state.status, BillingStatus.ready);
    expect(env.platform.callLog.where((c) => c == 'connect').length, 2);
    await cubit.close();
  });

  test('reconnects once when restore loses its Bazaar connection', () async {
    final env = build();
    final cubit = await started(env.repository);
    env.platform.restoreFailure = const BillingUnavailableFailure(
      'Disconnected',
    );
    await cubit.restore();
    expect(cubit.state.notice, BillingNotice.error);
    expect(
      env.platform.callLog.where((call) => call == 'connect'),
      hasLength(2),
    );
    await cubit.close();
  });
}
