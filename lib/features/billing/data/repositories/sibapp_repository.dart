import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';

import '../../domain/entities/billing_models.dart';
import '../../domain/repositories/billing_repository.dart';
import '../../domain/services/billing_catalog.dart';
import '../../domain/services/purchase_credit.dart';
import '../datasources/billing_backend.dart';
import '../services/verified_catalog.dart';
import 'local_billing_repository.dart';

final class SibAppRepository extends LocalBillingRepository
    implements ExternalCheckout {
  SibAppRepository({
    required super.store,
    required super.redeemCodec,
    required this.backend,
    required this.launcher,
    required this.cache,
    required this.credit,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(provider: StoreProvider.sibApp) {
    _subscriptions.add(launcher.returns.listen(_wake));
    _subscriptions.add(
      backend.accountChanges.listen((_) {
        _forget();
        _wake(null);
      }),
    );
  }

  final BillingBackend backend;
  final CheckoutLauncher launcher;
  final BillingCache cache;
  final PurchaseCredit credit;
  final DateTime Function() _clock;
  final _wakeups = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<void>>[];
  static const _timeout = Duration(seconds: 20);
  static const _offlineLimit = Duration(hours: 24);
  static const _skew = Duration(minutes: 5);
  static const _failure = BillingPlatformFailure('Verification unavailable');
  static const _canceled = BillingCanceledFailure('Checkout closed');
  Map<String, VerifiedOffer> _catalog = {};
  String? _subject;
  Json? _waiting;
  Json? _raw;
  VerifiedSnapshot? _snapshot;
  bool _busy = false;
  bool _retry = false;
  bool _canLaunch = false;

  @override
  bool get canLaunch => _canLaunch;
  @override
  bool get canDismiss => _current && _waiting != null && !_retry;
  @override
  Stream<void> get returns => _wakeups.stream;
  void _wake(void _) {
    if (!_wakeups.isClosed) _wakeups.add(null);
  }

  bool get _current => _subject != null && backend.currentSubject == _subject;
  @override
  bool get pending => _current && (_waiting != null || _retry);

  void _forget() {
    _subject = null;
    _waiting = null;
    _raw = null;
    _snapshot = null;
    _retry = false;
  }

  String _key(String subject) =>
      'billing.sibapp.v1.${sha256.convert(utf8.encode('${store.installationId}:$subject'))}';

  Future<String?> _session(bool interactive) async {
    await store.ensureInstallationId();
    final subject = await backend.session(
      wallet: store.installationId,
      interactive: interactive,
    );
    if (subject == null) {
      if (!_current) _forget();
      return null;
    }
    requireValid(identifier(subject) == backend.currentSubject);
    if (_subject == subject) return subject;
    _forget();
    final saved = await cache.read(_key(subject));
    requireValid(subject == backend.currentSubject);
    final data = saved == null
        ? <String, dynamic>{}
        : jsonDecode(saved) as Json;
    final raw = data['snapshot'] as Json?;
    final snapshot = raw == null ? null : VerifiedSnapshot.parse(raw, subject);
    _waiting = data['waiting'] as Json?;
    _retry = data['retry'] == true;
    _snapshot = snapshot;
    _raw = raw;
    _subject = subject;
    return subject;
  }

  Future<void> _save(
    String subject,
    Json? waiting,
    Json? raw,
    bool retry,
  ) async {
    requireValid(_current && subject == _subject);
    final next = raw == null ? null : VerifiedSnapshot.parse(raw, subject);
    await cache.write(
      _key(subject),
      jsonEncode({'waiting': waiting, 'snapshot': raw, 'retry': retry}),
    );
    requireValid(_current && subject == _subject);
    _waiting = waiting;
    _raw = raw;
    _snapshot = next;
    _retry = retry;
  }

  @override
  Future<Result<bool>> initialize() async {
    try {
      final result = await reconcile();
      if (result case ErrorResult(:final failure)) return ErrorResult(failure);
      _canLaunch = await launcher.available().timeout(_timeout);
      return const Success(true);
    } catch (_) {
      return const ErrorResult(_failure);
    }
  }

  @override
  Future<Result<List<StoreOffer>>> loadOffers() async {
    try {
      final rows = await backend.catalog().timeout(_timeout);
      final offers = rows.cast<Json>().map(VerifiedOffer.parse).toList();
      requireValid(
        offers.map((o) => o.package).toSet().length == rows.length &&
            offers.map((o) => o.product.id).toSet().length == rows.length,
      );
      _catalog = {for (final offer in offers) offer.product.id: offer};
      return Success([
        for (final offer in offers)
          StoreOffer(
            product: offer.product,
            priceLabel: offer.price,
            owned: _owned(offer.product),
          ),
      ]);
    } catch (_) {
      _catalog = {};
      return const ErrorResult(_failure);
    }
  }

  bool _owned(BillingProduct product) =>
      !product.isConsumable &&
      (hasEntitlement(BillingCatalog.premiumEntitlement) ||
          activeEntitlements().any((e) => e.product?.id == product.id));

  @override
  Future<Result<CheckoutState>> purchase(
    BillingProduct product, {
    String? payload,
  }) async {
    if (_busy || !canLaunch || payload != null) {
      return const ErrorResult(_failure);
    }
    _busy = true;
    try {
      final offer = _catalog[product.id];
      requireValid(offer != null && offer.product == product);
      final subject = await _session(true);
      if (subject == null) return const ErrorResult(_canceled);
      await _sync(subject);
      requireValid(
        !pending && !_owned(product) && _catalog[product.id] == offer,
      );
      final order = await backend
          .checkout(subject, product.id, product.quote!)
          .timeout(_timeout);
      final nonce = identifier(order['nonce']);
      requireValid(
        nonce.length >= 32 &&
            order['subject'] == subject &&
            order['sku'] == product.id &&
            order['quote'] == product.quote &&
            order['package'] == offer!.package,
      );
      await _save(subject, order, _raw, false);
      if (!await launcher.launch(offer!.package, nonce).timeout(_timeout)) {
        await _save(subject, null, _raw, false);
        _canLaunch = false;
        return const ErrorResult(_failure);
      }
      return const Success(CheckoutState.pending);
    } catch (_) {
      return const ErrorResult(_failure);
    } finally {
      _busy = false;
    }
  }

  @override
  Future<Result<int>> restorePurchases() => _restore(true);
  @override
  Future<Result<int>> reconcile() => _restore(false);

  Future<Result<int>> _restore(bool interactive) async {
    if (_busy) return const ErrorResult(_failure);
    _busy = true;
    try {
      final subject = await _session(interactive);
      if (subject == null) {
        return interactive ? const ErrorResult(_canceled) : const Success(0);
      }
      return Success(await _sync(subject));
    } catch (_) {
      return const ErrorResult(_failure);
    } finally {
      _busy = false;
    }
  }

  Future<int> _sync(String subject) async {
    final raw = await backend.reconcile(subject).timeout(_timeout);
    final next = VerifiedSnapshot.parse(raw, subject);
    requireValid(
      next.revision > (_snapshot?.revision ?? 0) &&
          _clock().difference(next.asOf).abs() <= _skew,
    );
    final waiting = _waiting;
    final deliveries = <VerifiedGrant>[];
    for (final grant in next.grants) {
      if (grant.nonce == waiting?['nonce']) {
        requireValid(
          grant.offer.package == waiting!['package'] &&
              grant.offer.product.id == waiting['sku'] &&
              grant.offer.product.quote == waiting['quote'],
        );
      }
      if (grant.offer.product.isConsumable) {
        requireValid(next.settled.contains(grant.nonce));
        deliveries.add(grant);
      }
    }
    // Never replay cached monetary grants offline. Redelivery requires a
    // fresh, authenticated full snapshot and an unacknowledged server row.
    await _save(subject, waiting, raw, deliveries.isNotEmpty);
    for (final grant in deliveries) {
      requireValid(_current && _subject == subject);
      final product = grant.offer.product;
      await credit(
        'sibapp:${grant.id}',
        product.rewardCoins,
        product.rewardGems,
      );
      requireValid(_current && _subject == subject);
      await backend.acknowledge(subject, grant.id).timeout(_timeout);
    }
    final resolved = waiting != null && next.settled.contains(waiting['nonce']);
    if (resolved || deliveries.isNotEmpty) {
      await _save(subject, resolved ? null : waiting, raw, false);
    }
    return next.grants.length;
  }

  @override
  Future<void> stopWaiting() async {
    if (_busy || !_current || _waiting == null || _retry) return;
    // Local dismissal only. A late payment can still be recovered from history.
    await _save(_subject!, null, _raw, false);
  }

  @override
  bool hasEntitlement(String entitlementId) =>
      activeEntitlements().any((e) => e.id == entitlementId);

  @override
  List<Entitlement> activeEntitlements() {
    final local = super.activeEntitlements();
    final snapshot = _snapshot;
    final now = _clock();
    if (!_current ||
        snapshot == null ||
        now.isBefore(snapshot.asOf.subtract(_skew)) ||
        !now.isBefore(snapshot.asOf.add(_offlineLimit))) {
      return local;
    }
    return [
      ...local,
      for (final grant in snapshot.grants)
        if (!grant.offer.product.isConsumable &&
            (grant.start == null || !now.isBefore(grant.start!)) &&
            (grant.end == null || now.isBefore(grant.end!)))
          Entitlement(
            id: grant.offer.product.entitlementId!,
            source: BillingSource.sibApp,
            grantedAt: grant.start ?? snapshot.asOf,
            expiresAt: grant.end,
            product: grant.offer.product,
            nonRenewing: grant.nonRenewing,
          ),
    ];
  }

  @override
  DateTime? get nextChange {
    final snapshot = _snapshot;
    if (!_current || snapshot == null) return null;
    final now = _clock();
    final changes = [
      snapshot.asOf.add(_offlineLimit),
      for (final g in snapshot.grants) ...[?g.start, ?g.end],
    ].where((t) => t.isAfter(now)).toList()..sort();
    return changes.firstOrNull;
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _wakeups.close();
    await super.dispose();
  }
}
