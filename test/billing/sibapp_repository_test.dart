import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/billing/data/config/store_distribution.dart';
import 'package:lexicon_realms/features/billing/data/services/verified_catalog.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_state.dart';

import 'sibapp_fakes.dart';

void main() {
  test('the distribution selects exactly one compatible provider', () {
    for (final platform in TargetPlatform.values) {
      for (final distribution in ['', 'sibapp', 'bazaar', 'other']) {
        final selected = providerFor(
          platform,
          web: false,
          distribution: distribution,
        );
        expect(
          selected == StoreProvider.sibApp,
          platform == TargetPlatform.iOS && distribution == 'sibapp',
        );
        expect(
          selected == StoreProvider.cafeBazaar,
          platform == TargetPlatform.android &&
              ['', 'bazaar'].contains(distribution),
        );
        expect(
          providerFor(platform, web: true, distribution: distribution),
          StoreProvider.none,
        );
      }
    }
  });

  test(
    'guest browsing never prompts, and invalid or duplicate offers fail closed',
    () async {
      final test = TestBilling();
      final repo = test.build();
      addTearDown(repo.dispose);
      await repo.initialize();
      for (var i = 2; i < 12; i++) {
        test.offers.add(fixture('tier$i', months: i));
      }
      expect((await repo.loadOffers()).dataOrNull, hasLength(14));
      expect(test.events, isEmpty);
      for (final invalid in <Json>[
        {'months': 13},
        {'amount': 0},
        {'currency': 'USD'},
        {'kind': 'unknown'},
        {'coins': 20},
        {'sku': 'gem_pack_50'},
      ]) {
        test.offers.add({
          ...test.offers.first,
          'package': 'new',
          'sku': 'new',
          ...invalid,
        });
        expect((await repo.loadOffers()).isSuccess, isFalse);
        test.offers.removeLast();
      }
      test.offers.add(test.offers.first);
      expect((await repo.loadOffers()).isSuccess, isFalse);
    },
  );

  test('external launch requires durable intent, account and an exact catalog quote', () async {
    final test = TestBilling();
    final repo = test.build();
    addTearDown(repo.dispose);
    await repo.initialize();
    final pack = (await repo.loadOffers()).dataOrNull!.last.product;
    expect((await repo.purchase(pack, payload: 'invented')).isSuccess, isFalse);
    test.failWrite = true;
    expect((await repo.purchase(pack)).isSuccess, isFalse);
    expect(test.events.where((e) => e.startsWith('open')), isEmpty);
    test.failWrite = false;
    expect((await repo.purchase(pack)).dataOrNull, CheckoutState.pending);
    expect(test.events, containsAllInOrder(['save', 'open:package_Coins']));
    expect(test.coins, 0);
    test.grant(0, 'wrong');
    expect((await repo.reconcile()).isSuccess, isFalse);
    test.grants.clear();
    test.wrongSubject = 'someoneElse';
    expect((await repo.reconcile()).isSuccess, isFalse);
    expect(repo.pending, isTrue);
    expect(repo.activeEntitlements(), isEmpty);
  });

  test('relaunch, late return, repeated callbacks and consume timeout deliver once', () async {
    final test = TestBilling();
    var repo = test.build();
    await repo.initialize();
    final offers = (await repo.loadOffers()).dataOrNull!;
    await repo.purchase(offers.last.product);
    final old = test.nonce;
    await repo.stopWaiting();
    await repo.purchase(offers.first.product);
    await repo.dispose();
    test.grant(3, 'pack', payload: old);
    test.failAck = true;
    repo = test.build();
    expect((await repo.initialize()).isSuccess, isFalse);
    expect(repo.pending, isTrue);
    expect(test.coins, 7);
    expect(test.events, containsAllInOrder(['credit', 'ack']));
    await repo.dispose();
    test.failAck = false;
    repo = test.build();
    addTearDown(repo.dispose);
    final cubit = BillingCubit(repository: repo);
    addTearDown(cubit.close);
    await cubit.initialize();
    expect(cubit.state.pending, isTrue);
    test.grant(0, 'subscription');
    test.callbacks
      ..add(null)
      ..add(null);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(cubit.state.pending, isFalse);
    expect(cubit.state.plans, hasLength(1));
    expect(cubit.state.notice, isNot(BillingNotice.purchaseSuccess));
    expect(test.coins, 7);
  });

  test('overlap, renewal, expiry, revocation, offline bounds and account isolation', () async {
    final test = TestBilling()..currentSubject = 'buyer';
    test.grant(0, 'first', payload: 'first', seconds: 10);
    test.grant(1, 'second', payload: 'second', seconds: 20);
    var repo = test.build();
    await repo.initialize();
    expect(repo.activeEntitlements(), hasLength(2));
    test.now = test.now.add(const Duration(seconds: 10));
    expect(repo.activeEntitlements(), hasLength(1));
    test.grants.last['end'] = test.epoch + 60;
    test.grants.last['state'] = 'nonrenewing';
    await repo.reconcile();
    test.now = test.now.add(const Duration(seconds: 10));
    expect(repo.activeEntitlements().single.nonRenewing, isTrue);
    test.grants.clear();
    await repo.reconcile();
    expect(repo.activeEntitlements(), isEmpty);
    test.grant(2, 'permanent');
    await repo.restorePurchases();
    expect(repo.hasEntitlement(BillingCatalog.premiumEntitlement), isTrue);
    await repo.dispose();
    test.offline = true;
    repo = test.build();
    addTearDown(repo.dispose);
    expect((await repo.initialize()).isSuccess, isFalse);
    expect(repo.hasEntitlement(BillingCatalog.premiumEntitlement), isTrue);
    test.currentSubject = 'other';
    expect(repo.activeEntitlements(), isEmpty);
    test.currentSubject = 'buyer';
    test.now = test.now.add(const Duration(days: 1));
    expect(repo.activeEntitlements(), isEmpty);
  });
}
