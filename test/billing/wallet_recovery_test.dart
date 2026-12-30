import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/repositories/billing_repository_impl.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/data/services/hmac_redeem_code_codec.dart';
import 'package:lexicon_realms/features/billing/data/services/platform_purchase_verifier.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/progression/data/repositories/progression_repository_impl.dart';
import 'package:lexicon_realms/features/progression/data/repositories/wallet_storage.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_state.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import 'fakes.dart';

void main() {
  for (final fault in ['marker', 'ack', 'consume', 'finalize']) {
    test('durable credit survives $fault failure, restart and repeated restore', () async {
      final dir = await Directory.systemTemp.createTemp('wallet_test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/save.sqlite');
      final legacy = InMemoryStorage()
        ..values[AppConstants.kPlayerProfileKey] =
            '{"name":"Sam","coins":701,"gems":12}';
      final product = BillingCatalog.productForSku(
        fault == 'marker' || fault == 'consume'
            ? 'coin_pack_500'
            : 'gem_pack_50',
      )!;
      final receipt = makePurchase(productId: product.id);
      final platform = FakeBillingPlatform()..nextPurchase = receipt;
      var inject = true;
      late AppDatabase db;
      late ProgressionBloc progress;
      late BillingRepositoryImpl repo;
      late EntitlementStore store;
      Future<void> start() async {
        db = AppDatabase.openFile(file);
        final storage = await WalletStorage.open(
          legacy,
          db,
          EntitlementStore.storageKey,
        );
        store = EntitlementStore(storage);
        progress = ProgressionBloc(
          repository: ProgressionRepositoryImpl(storage),
          domainService: const ProgressionDomainService(),
          commitCredit: storage.commitCredit,
        )..add(const ProgressionStarted());
        await progress.stream.firstWhere(
          (s) => s.status == ProgressionStatus.ready,
        );
        repo = BillingRepositoryImpl(
          platform: platform,
          verifier: PlatformPurchaseVerifier(
            platform: platform,
            expectedPackageName: BillingConfig.packageName,
          ),
          redeemCodec: HmacRedeemCodeCodec(BillingConfig.redeemCodeKey),
          store: store,
          credit: (key, coins, gems) async {
            final applied = await progress.creditPurchase(key, coins, gems);
            if (inject && fault == 'ack') {
              throw StateError('lost acknowledgement');
            }
            return applied;
          },
          isSupportedPlatform: true,
        );
        await repo.initialize();
      }

      Future<void> stop() async {
        await repo.dispose();
        await progress.close();
        await db.close();
      }

      await start();
      platform.ownedPurchases = [receipt];
      platform.consumeFails = fault == 'consume';
      if (fault == 'marker' || fault == 'finalize') {
        final condition = fault == 'marker'
            ? "new.key LIKE 'wallet.credit.%'"
            : "new.key='billing_entitlements_v1' AND new.value LIKE '%processedTokens\":[\"token-1\"%'";
        await db.customStatement('''
          CREATE TEMP TRIGGER fail_write BEFORE INSERT ON app_meta
          WHEN $condition BEGIN SELECT RAISE(ABORT, 'disk full'); END
        ''');
      }
      void expectCredit() {
        expect(progress.state.profile.coins, 701 + product.rewardCoins);
        expect(progress.state.profile.gems, 12 + product.rewardGems);
        expect(progress.state.profile.name, 'Sam');
      }

      platform.onConsume = (_) => expectCredit();
      final result = await repo.purchase(product, payload: receipt.payload);
      expect(result.isSuccess, isFalse);
      expect(store.pendingConsumables(), hasLength(1));
      if (fault == 'marker') expect(progress.state.profile.coins, 701);
      if (fault == 'marker' || fault == 'ack') {
        expect(platform.callLog, isNot(contains('consume:token-1')));
      }
      await stop();
      inject = false;
      platform.consumeFails = false;
      if (fault == 'finalize') platform.ownedPurchases = [];
      await start();
      expectCredit();
      expect(store.pendingConsumables(), isEmpty);
      expect(store.isTokenProcessed(receipt.purchaseToken), isTrue);
      platform.ownedPurchases = [receipt];
      await repo.restorePurchases();
      expectCredit();
      expect(await progress.creditPurchase('bazaar:token-1', 42, 0), isFalse);
      expect(await progress.creditPurchase('sibapp:token-1', 42, 0), isTrue);
      expect(progress.state.profile.coins, 701 + product.rewardCoins + 42);
      await stop();
    });
  }
}
