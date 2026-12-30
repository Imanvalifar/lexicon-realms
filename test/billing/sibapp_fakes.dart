import 'dart:async';

import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/datasources/billing_backend.dart';
import 'package:lexicon_realms/features/billing/data/repositories/sibapp_repository.dart';
import 'package:lexicon_realms/features/billing/data/services/entitlement_store.dart';
import 'package:lexicon_realms/features/billing/data/services/hmac_redeem_code_codec.dart';
import 'package:lexicon_realms/features/billing/data/services/verified_catalog.dart';

import 'fakes.dart';

Json fixture(String sku, {int months = 0, int coins = 0}) => {
  'sku': sku,
  'package': 'package_$sku',
  'amount': 10,
  'currency': 'IRR',
  'price': 'TEST ONLY',
  'version': 1,
  'quote': 'a' * 64,
  'title_en': 'Test · $sku',
  'title_fa': 'آزمایشی · $sku',
  'coins': coins,
  'gems': 0,
  'months': months,
  'kind': months > 0
      ? 'subscription'
      : coins > 0
      ? 'consumable'
      : 'lifetime',
};

class TestBilling implements BillingBackend, BillingCache, CheckoutLauncher {
  final legacy = InMemoryStorage();
  final saved = <String, String>{};
  final callbacks = StreamController<void>.broadcast();
  final accounts = StreamController<void>.broadcast();
  final events = <String>[];
  final wallet = <String>{};
  final offers = [
    fixture('Short', months: 1),
    fixture('Long', months: 12),
    fixture('Pass'),
    fixture('Coins', coins: 7),
  ];
  final grants = <Json>[];
  final settled = <String>{};
  DateTime now = DateTime.now().toUtc();
  int get epoch => now.millisecondsSinceEpoch ~/ 1000;
  bool offline = false,
      failWrite = false,
      failAck = false,
      installed = true,
      canceled = false;
  int revision = 0, serial = 0, coins = 0;
  String? wrongSubject;
  @override
  String? currentSubject;
  String get nonce => 'n' * 32 + '$serial';
  @override
  Stream<void> get accountChanges => accounts.stream;
  @override
  Stream<void> get returns => callbacks.stream;
  @override
  Future<bool> available() async => installed;
  @override
  Future<bool> launch(String package, String nonce) async {
    events.add('open:$package');
    return installed;
  }

  @override
  Future<String?> read(String key) async => saved[key];
  @override
  Future<void> write(String key, String json) async {
    if (failWrite) throw StateError('disk');
    saved[key] = json;
    events.add('save');
  }

  @override
  Future<List<dynamic>> catalog() async {
    if (offline) throw TimeoutException('offline');
    return offers;
  }

  @override
  Future<String?> session({
    required String wallet,
    required bool interactive,
  }) async {
    if (interactive) {
      events.add('consent');
      if (canceled) return null;
      currentSubject ??= 'buyer';
    }
    return currentSubject;
  }

  @override
  Future<Json> checkout(String subject, String sku, String quote) async {
    serial++;
    return {
      'subject': subject,
      'sku': sku,
      'quote': quote,
      'nonce': nonce,
      'package': 'package_$sku',
    };
  }

  @override
  Future<Json> reconcile(String subject) async {
    if (offline) throw TimeoutException('offline');
    return {
      'subject': wrongSubject ?? subject,
      'revision': ++revision,
      'asOf': epoch,
      'grants': grants,
      'settled': settled.toList(),
    };
  }

  @override
  Future<void> acknowledge(String subject, String purchaseId) async {
    events.add('ack');
    if (failAck) throw TimeoutException('uncertain');
    grants.removeWhere((g) => g['id'] == purchaseId);
  }

  void grant(int index, String id, {String? payload, int seconds = 100}) {
    final offer = offers[index];
    final subscription = offer['months'] != 0;
    final n = payload ?? nonce;
    settled.add(n);
    grants.add({
      'offer': offer,
      'id': id,
      'nonce': n,
      'state': 'paid',
      'start': subscription ? epoch - 1 : null,
      'end': subscription ? epoch + seconds : null,
    });
  }

  SibAppRepository build() => SibAppRepository(
    store: EntitlementStore(legacy),
    redeemCodec: HmacRedeemCodeCodec(BillingConfig.redeemCodeKey),
    backend: this,
    cache: this,
    launcher: this,
    clock: () => now,
    credit: (id, amount, gems) async {
      events.add('credit');
      if (!wallet.add(id)) return false;
      coins += amount;
      return true;
    },
  );
}
