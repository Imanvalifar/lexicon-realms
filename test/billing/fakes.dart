import 'dart:convert';

import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/billing/data/datasources/billing_platform_datasource.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';

class InMemoryStorage implements StorageService {
  final Map<String, String> values = {};
  bool failWrites = false;

  @override
  String? readString(String key) => values[key];

  @override
  Future<void> writeString(String key, String value) async {
    if (failWrites) throw StateError('Storage write failed');
    values[key] = value;
  }

  @override
  bool containsKey(String key) => values.containsKey(key);

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

final class FakeBillingPlatform implements BillingPlatformDataSource {
  FakeBillingPlatform({
    this.available = true,
    this.skuDetails = const [],
    this.ownedPurchases = const [],
    this.signatureValid = true,
    this.consumeFails = false,
  });

  bool available;
  List<SkuPriceInfo> skuDetails;
  List<BillingPurchase> ownedPurchases;
  bool signatureValid;
  bool consumeFails;
  bool echoPayload = true;
  BillingFailure? purchaseFailure;
  BillingFailure? restoreFailure;

  final List<String> callLog = [];
  final List<BillingPurchase> consumedTokens = [];
  BillingPurchase? nextPurchase;
  void Function(String token)? onConsume;

  @override
  Future<Result<bool>> isAvailable() async => Success(available);

  @override
  Future<Result<void>> connect({required String rsaPublicKey}) async {
    callLog.add('connect');
    return const Success(null);
  }

  @override
  Future<Result<void>> disconnect() async {
    callLog.add('disconnect');
    return const Success(null);
  }

  @override
  Future<Result<List<SkuPriceInfo>>> getSkuDetails(List<String> skuIds) async =>
      Success(skuDetails);

  @override
  Future<Result<List<BillingPurchase>>> getPurchases() async =>
      restoreFailure == null
      ? Success(ownedPurchases)
      : ErrorResult(restoreFailure!);

  @override
  Future<Result<BillingPurchase>> purchase({
    required String productId,
    required String payload,
  }) async {
    callLog.add('purchase:$productId');
    final failure = purchaseFailure;
    if (failure != null) return ErrorResult(failure);
    final result = nextPurchase;
    if (result == null) {
      return const ErrorResult(
        BillingPlatformFailure('No purchase configured'),
      );
    }
    return Success(
      BillingPurchase(
        orderId: result.orderId,
        productId: productId,
        purchaseToken: result.purchaseToken,
        payload: echoPayload ? payload : result.payload,
        packageName: result.packageName,
        purchaseTime: result.purchaseTime,
        purchaseState: result.purchaseState,
        originalJson: echoPayload
            ? jsonEncode({
                ...jsonDecode(result.originalJson) as Map<String, dynamic>,
                'developerPayload': payload,
              })
            : result.originalJson,
        dataSignature: result.dataSignature,
      ),
    );
  }

  @override
  Future<Result<void>> consume(String purchaseToken) async {
    callLog.add('consume:$purchaseToken');
    onConsume?.call(purchaseToken);
    if (consumeFails) {
      return const ErrorResult(BillingPlatformFailure('Consume failed'));
    }
    consumedTokens.add(
      ownedPurchases.firstWhere(
        (p) => p.purchaseToken == purchaseToken,
        orElse: () => nextPurchase ?? _emptyPurchase(purchaseToken),
      ),
    );
    return const Success(null);
  }

  @override
  Future<Result<bool>> verifySignature({
    required String signedData,
    required String signature,
  }) async => Success(signatureValid);

  static BillingPurchase _emptyPurchase(String token) => BillingPurchase(
    orderId: 'order',
    productId: 'unknown',
    purchaseToken: token,
    payload: '',
    packageName: 'com.lexiconrealms.lexicon_realms',
    purchaseTime: 0,
    purchaseState: BillingPurchaseState.purchased,
    originalJson: '{}',
    dataSignature: 'sig',
  );
}

BillingPurchase makePurchase({
  String productId = 'premium_lifetime',
  String token = 'token-1',
  String payload = 'install:nonce',
  String orderId = 'order-1',
  BillingPurchaseState state = BillingPurchaseState.purchased,
}) {
  final originalJson =
      '{"orderId":"$orderId","productId":"$productId","purchaseToken":"$token",'
      '"developerPayload":"$payload","packageName":"com.lexiconrealms.lexicon_realms",'
      '"purchaseState":0,"purchaseTime":1700000000000}';
  return BillingPurchase(
    orderId: orderId,
    productId: productId,
    purchaseToken: token,
    payload: payload,
    packageName: 'com.lexiconrealms.lexicon_realms',
    purchaseTime: 1700000000000,
    purchaseState: state,
    originalJson: originalJson,
    dataSignature: 'c2lnbmF0dXJl',
  );
}
