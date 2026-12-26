import 'dart:convert';
import 'dart:math';

import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';

final class EntitlementStore {
  EntitlementStore(this._storage) : _cache = _load(_storage);

  static const String _storageKey = 'billing_entitlements_v1';

  final StorageService _storage;
  final _BillingState _cache;

  static _BillingState _load(StorageService storage) {
    final raw = storage.readString(_storageKey);
    if (raw == null) return _BillingState();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return _BillingState.fromJson(map);
    } catch (_) {
      return _BillingState();
    }
  }

  String get installationId => _cache.installationId;

  List<Entitlement> activeEntitlements() =>
      List<Entitlement>.unmodifiable(_cache.entitlements);

  bool hasEntitlement(String entitlementId) =>
      _cache.entitlements.any((e) => e.id == entitlementId);

  bool isTokenProcessed(String token) =>
      _cache.processedTokens.contains(token);

  bool isCodeUsed(String codeId) => _cache.usedCodes.contains(codeId);

  List<BillingPurchase> pendingConsumables() =>
      List<BillingPurchase>.unmodifiable(_cache.pendingConsumables);

  Future<void> ensureInstallationId() async {
    if (_cache.installationId.isNotEmpty) return;
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final generated =
        bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _mutate(() => _cache.installationId = generated);
  }

  Future<bool> grantEntitlement(Entitlement entitlement) async {
    if (hasEntitlement(entitlement.id)) return false;
    await _mutate(() => _cache.entitlements.add(entitlement));
    return true;
  }

  Future<void> markTokenProcessed(String token) async {
    if (token.isEmpty || isTokenProcessed(token)) return;
    await _mutate(() => _cache.processedTokens.add(token));
  }

  Future<void> markCodeUsed(String codeId) async {
    if (codeId.isEmpty || isCodeUsed(codeId)) return;
    await _mutate(() => _cache.usedCodes.add(codeId));
  }

  Future<void> addPendingConsumable(BillingPurchase purchase) async {
    await _mutate(() {
      final index = _cache.pendingConsumables
          .indexWhere((p) => p.purchaseToken == purchase.purchaseToken);
      if (index >= 0) {
        _cache.pendingConsumables[index] = purchase;
      } else {
        _cache.pendingConsumables.add(purchase);
      }
    });
  }

  Future<void> removePendingConsumable(String token) async {
    if (!_cache.pendingConsumables.any((p) => p.purchaseToken == token)) return;
    await _mutate(
      () => _cache.pendingConsumables.removeWhere((p) => p.purchaseToken == token),
    );
  }

  Future<void> _mutate(void Function() change) async {
    final snapshot = _cache.toJson();
    change();
    try {
      await _storage.writeString(_storageKey, jsonEncode(_cache.toJson()));
    } catch (_) {
      _cache.restore(snapshot);
      rethrow;
    }
  }
}

final class _BillingState {
  _BillingState({
    this.installationId = '',
    List<Entitlement>? entitlements,
    List<String>? processedTokens,
    List<String>? usedCodes,
    List<BillingPurchase>? pendingConsumables,
  })  : entitlements = entitlements ?? <Entitlement>[],
        processedTokens = processedTokens ?? <String>[],
        usedCodes = usedCodes ?? <String>[],
        pendingConsumables = pendingConsumables ?? <BillingPurchase>[];

  factory _BillingState.fromJson(Map<String, dynamic> map) {
    String str(Object? value) => value == null ? '' : '$value';
    return _BillingState(
      installationId: str(map['installationId']),
      entitlements: _list(map['entitlements'])
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (e) => Entitlement(
              id: str(e['id']),
              grantedAt: DateTime.fromMillisecondsSinceEpoch(
                (e['grantedAt'] as num?)?.toInt() ?? 0,
              ),
              source: e['source'] == 'redeemCode'
                  ? BillingSource.redeemCode
                  : BillingSource.cafeBazaar,
              purchaseToken:
                  e['purchaseToken'] == null ? null : str(e['purchaseToken']),
            ),
          )
          .toList(),
      processedTokens: _list(map['processedTokens']).map(str).toList(),
      usedCodes: _list(map['usedCodes']).map(str).toList(),
      pendingConsumables: _list(map['pendingConsumables'])
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (p) => BillingPurchase(
              orderId: str(p['orderId']),
              productId: str(p['productId']),
              purchaseToken: str(p['purchaseToken']),
              payload: str(p['payload']),
              packageName: str(p['packageName']),
              purchaseTime: (p['purchaseTime'] as num?)?.toInt() ?? 0,
              purchaseState: BillingPurchaseState.purchased,
              originalJson: str(p['originalJson']),
              dataSignature: str(p['dataSignature']),
            ),
          )
          .toList(),
    );
  }

  static List<dynamic> _list(Object? value) =>
      value is List ? value : const <dynamic>[];

  String installationId;
  final List<Entitlement> entitlements;
  final List<String> processedTokens;
  final List<String> usedCodes;
  final List<BillingPurchase> pendingConsumables;

  void restore(Map<String, dynamic> json) {
    final restored = _BillingState.fromJson(json);
    installationId = restored.installationId;
    entitlements
      ..clear()
      ..addAll(restored.entitlements);
    processedTokens
      ..clear()
      ..addAll(restored.processedTokens);
    usedCodes
      ..clear()
      ..addAll(restored.usedCodes);
    pendingConsumables
      ..clear()
      ..addAll(restored.pendingConsumables);
  }

  Map<String, dynamic> toJson() => {
        'installationId': installationId,
        'entitlements': entitlements
            .map(
              (e) => {
                'id': e.id,
                'grantedAt': e.grantedAt.millisecondsSinceEpoch,
                'source': e.source == BillingSource.redeemCode
                    ? 'redeemCode'
                    : 'cafeBazaar',
                if (e.purchaseToken != null) 'purchaseToken': e.purchaseToken,
              },
            )
            .toList(),
        'processedTokens': List<String>.of(processedTokens),
        'usedCodes': List<String>.of(usedCodes),
        'pendingConsumables': pendingConsumables
            .map(
              (p) => {
                'orderId': p.orderId,
                'productId': p.productId,
                'purchaseToken': p.purchaseToken,
                'payload': p.payload,
                'packageName': p.packageName,
                'purchaseTime': p.purchaseTime,
                'originalJson': p.originalJson,
                'dataSignature': p.dataSignature,
              },
            )
            .toList(),
      };
}
