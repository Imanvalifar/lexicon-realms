import '../entities/billing_models.dart';

abstract interface class PurchaseVerifier {
  Future<bool> verify(BillingPurchase purchase);
}
