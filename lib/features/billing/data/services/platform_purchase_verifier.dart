import 'dart:convert';

import 'package:lexicon_realms/features/billing/data/datasources/billing_platform_datasource.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/billing_catalog.dart';
import 'package:lexicon_realms/features/billing/domain/services/purchase_verifier.dart';

final class PlatformPurchaseVerifier implements PurchaseVerifier {
  PlatformPurchaseVerifier({
    required BillingPlatformDataSource platform,
    required String expectedPackageName,
  }) : _platform = platform,
       _expectedPackageName = expectedPackageName;

  final BillingPlatformDataSource _platform;
  final String _expectedPackageName;

  @override
  Future<bool> verify(BillingPurchase purchase) async {
    if (purchase.source != BillingSource.cafeBazaar || !purchase.isPurchased) {
      return false;
    }
    if (purchase.packageName != _expectedPackageName) return false;
    if (purchase.purchaseToken.isEmpty || purchase.orderId.isEmpty) {
      return false;
    }
    if (purchase.originalJson.isEmpty || purchase.dataSignature.isEmpty) {
      return false;
    }
    if (BillingCatalog.productForSku(purchase.productId) == null) return false;

    Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(purchase.originalJson) as Map<String, dynamic>;
    } catch (_) {
      return false;
    }
    if (parsed['purchaseState'] != 0 ||
        parsed['orderId'] != purchase.orderId ||
        (parsed['developerPayload'] ?? '') != purchase.payload) {
      return false;
    }
    if (parsed['productId'] != purchase.productId) return false;
    if (parsed['packageName'] != _expectedPackageName) return false;
    if (parsed['purchaseToken'] != purchase.purchaseToken) return false;

    final result = await _platform.verifySignature(
      signedData: purchase.originalJson,
      signature: purchase.dataSignature,
    );
    return result.fold(onSuccess: (valid) => valid, onFailure: (_) => false);
  }
}
