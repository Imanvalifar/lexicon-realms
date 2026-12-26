import 'package:flutter/services.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';

abstract interface class BillingPlatformDataSource {
  Future<Result<bool>> isAvailable();

  Future<Result<void>> connect({required String rsaPublicKey});

  Future<Result<void>> disconnect();

  Future<Result<List<SkuPriceInfo>>> getSkuDetails(List<String> skuIds);

  Future<Result<List<BillingPurchase>>> getPurchases();

  Future<Result<BillingPurchase>> purchase({
    required String productId,
    required String payload,
  });

  Future<Result<void>> consume(String purchaseToken);

  Future<Result<bool>> verifySignature({
    required String signedData,
    required String signature,
  });
}

final class CafeBazaarMethodChannelDataSource
    implements BillingPlatformDataSource {
  CafeBazaarMethodChannelDataSource({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(BillingConfig.channelName);

  final MethodChannel _channel;

  @override
  Future<Result<bool>> isAvailable() => _invoke<bool>(
        'isAvailable',
        onSuccess: (dynamic value) => value == true,
      );

  @override
  Future<Result<void>> connect({required String rsaPublicKey}) => _invoke<void>(
        'connect',
        arguments: {'rsaPublicKey': rsaPublicKey},
        onSuccess: (dynamic value) {},
      );

  @override
  Future<Result<void>> disconnect() => _invoke<void>(
        'disconnect',
        onSuccess: (dynamic value) {},
      );

  @override
  Future<Result<List<SkuPriceInfo>>> getSkuDetails(List<String> skuIds) =>
      _invoke<List<SkuPriceInfo>>(
        'getSkuDetails',
        arguments: {'skuIds': skuIds},
        onSuccess: (dynamic value) => (value as List<dynamic>? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map(
              (map) => SkuPriceInfo(
                sku: '${map['sku'] ?? ''}',
                price: '${map['price'] ?? ''}',
                title: '${map['title'] ?? ''}',
                description: '${map['description'] ?? ''}',
                type: '${map['type'] ?? ''}',
              ),
            )
            .toList(growable: false),
      );

  @override
  Future<Result<List<BillingPurchase>>> getPurchases() =>
      _invoke<List<BillingPurchase>>(
        'getPurchases',
        onSuccess: (dynamic value) => (value as List<dynamic>? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map(_purchaseFromMap)
            .toList(growable: false),
      );

  @override
  Future<Result<BillingPurchase>> purchase({
    required String productId,
    required String payload,
  }) =>
      _invoke<BillingPurchase>(
        'purchase',
        arguments: {
          'productId': productId,
          'payload': payload,
        },
        onSuccess: (dynamic value) =>
            _purchaseFromMap(value as Map<dynamic, dynamic>),
      );

  @override
  Future<Result<void>> consume(String purchaseToken) => _invoke<void>(
        'consume',
        arguments: {'purchaseToken': purchaseToken},
        onSuccess: (dynamic value) {},
      );

  @override
  Future<Result<bool>> verifySignature({
    required String signedData,
    required String signature,
  }) =>
      _invoke<bool>(
        'verifySignature',
        arguments: {
          'signedData': signedData,
          'signature': signature,
          'rsaPublicKey': BillingConfig.rsaPublicKey,
        },
        onSuccess: (dynamic value) => value == true,
      );

  Future<Result<T>> _invoke<T>(
    String method, {
    Map<String, dynamic>? arguments,
    required T Function(dynamic value) onSuccess,
  }) async {
    try {
      final raw = await _channel.invokeMethod<dynamic>(method, arguments);
      return Success(onSuccess(raw));
    } on PlatformException catch (e) {
      return ErrorResult(_mapPlatformException(e));
    } on MissingPluginException {
      if (method == 'isAvailable') return Success<T>(false as T);
      return const ErrorResult(
        BillingUnavailableFailure('Billing is not supported on this platform'),
      );
    } catch (e) {
      return ErrorResult(BillingPlatformFailure('Billing call failed: $e'));
    }
  }

  BillingFailure _mapPlatformException(PlatformException e) {
    return switch (e.code) {
      'USER_CANCELED' => BillingCanceledFailure(
          e.message ?? 'Purchase canceled',
          code: e.code,
        ),
      'BILLING_UNAVAILABLE' || 'DISCONNECTED' => BillingUnavailableFailure(
          e.message ?? 'Bazaar billing is unavailable',
          code: e.code,
        ),
      'PURCHASE_HIJACKED' => BillingVerificationFailure(
          e.message ?? 'Purchase signature verification failed',
          code: e.code,
        ),
      'DEVELOPER_ERROR' => BillingPlatformFailure(
          e.message ?? 'Billing is not configured correctly',
          code: e.code,
        ),
      _ => BillingPlatformFailure(
          e.message ?? 'Billing error',
          code: e.code,
        ),
    };
  }

  BillingPurchase _purchaseFromMap(Map<dynamic, dynamic> map) => BillingPurchase(
        orderId: '${map['orderId'] ?? ''}',
        productId: '${map['productId'] ?? ''}',
        purchaseToken: '${map['purchaseToken'] ?? ''}',
        payload: '${map['payload'] ?? ''}',
        packageName: '${map['packageName'] ?? ''}',
        purchaseTime: (map['purchaseTime'] as num?)?.toInt() ?? 0,
        purchaseState: _purchaseState('${map['purchaseState'] ?? ''}'),
        originalJson: '${map['originalJson'] ?? ''}',
        dataSignature: '${map['dataSignature'] ?? ''}',
      );

  BillingPurchaseState _purchaseState(String value) {
    return switch (value) {
      'PURCHASED' || '0' => BillingPurchaseState.purchased,
      'REFUNDED' || '1' => BillingPurchaseState.refunded,
      'CANCELED' || '2' => BillingPurchaseState.canceled,
      _ => BillingPurchaseState.canceled,
    };
  }
}
