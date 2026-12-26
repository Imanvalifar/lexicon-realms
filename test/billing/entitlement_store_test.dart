import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';

import 'fakes.dart';

void main() {
  test('rolls back in-memory state when persistence fails', () async {
    final storage = InMemoryStorage();
    final store = EntitlementStore(storage);
    storage.failWrites = true;

    await expectLater(
      store.grantEntitlement(
        Entitlement(
          id: 'premium_lifetime',
          grantedAt: DateTime.fromMillisecondsSinceEpoch(1),
          source: BillingSource.redeemCode,
        ),
      ),
      throwsStateError,
    );

    expect(store.hasEntitlement('premium_lifetime'), isFalse);
    expect(store.activeEntitlements(), isEmpty);

    storage.failWrites = false;
    final granted = await store.grantEntitlement(
      Entitlement(
        id: 'premium_lifetime',
        grantedAt: DateTime.fromMillisecondsSinceEpoch(1),
        source: BillingSource.redeemCode,
      ),
    );
    expect(granted, isTrue);
    expect(store.hasEntitlement('premium_lifetime'), isTrue);
  });

  test('grantEntitlement reports false for an already owned entitlement',
      () async {
    final store = EntitlementStore(InMemoryStorage());
    final entitlement = Entitlement(
      id: 'premium_lifetime',
      grantedAt: DateTime.fromMillisecondsSinceEpoch(1),
      source: BillingSource.cafeBazaar,
    );
    expect(await store.grantEntitlement(entitlement), isTrue);
    expect(await store.grantEntitlement(entitlement), isFalse);
  });

  test('tolerates a corrupt field without losing the rest of the state',
      () async {
    final storage = InMemoryStorage();
    storage.values['billing_entitlements_v1'] = jsonEncode({
      'installationId': 'device-9',
      'entitlements': [
        {
          'id': 'premium_lifetime',
          'grantedAt': 1700000000000,
          'source': 'redeemCode',
        },
      ],
      'processedTokens': 'not-a-list',
      'usedCodes': null,
      'pendingConsumables': [
        {'orderId': 'o1', 'productId': 'gem_pack_50', 'purchaseToken': 't1'},
      ],
    });

    final store = EntitlementStore(storage);

    expect(store.installationId, 'device-9');
    expect(store.hasEntitlement('premium_lifetime'), isTrue);
    expect(store.isTokenProcessed('anything'), isFalse);
    expect(store.pendingConsumables().single.purchaseToken, 't1');
    await store.markTokenProcessed('t2');
    expect(store.isTokenProcessed('t2'), isTrue);
  });
}
