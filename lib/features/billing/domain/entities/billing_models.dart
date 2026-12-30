import 'package:equatable/equatable.dart';

enum BillingProductType { nonConsumable, consumable, subscription }

enum BillingSource { cafeBazaar, redeemCode, sibApp }

enum StoreProvider { none, cafeBazaar, sibApp }

enum CheckoutState { credited, pending }

enum BillingPurchaseState { purchased, refunded, canceled }

class BillingProduct extends Equatable {
  const BillingProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.titleFa,
    this.months = 0,
    this.quote,
    this.entitlementId,
    this.rewardCoins = 0,
    this.rewardGems = 0,
  });

  final String id;
  final String title;
  final String? titleFa;
  final int months;
  final String? quote;
  final String description;
  final BillingProductType type;
  final String? entitlementId;
  final int rewardCoins;
  final int rewardGems;

  bool get isConsumable => type == BillingProductType.consumable;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    titleFa,
    months,
    quote,
    type,
    entitlementId,
    rewardCoins,
    rewardGems,
  ];
}

class SkuPriceInfo extends Equatable {
  const SkuPriceInfo({
    required this.sku,
    required this.price,
    required this.title,
    required this.description,
    required this.type,
  });

  final String sku;
  final String price;
  final String title;
  final String description;
  final String type;

  @override
  List<Object?> get props => [sku, price, title, description, type];
}

class StoreOffer extends Equatable {
  const StoreOffer({
    required this.product,
    required this.owned,
    this.priceLabel,
  });

  final BillingProduct product;
  final bool owned;
  final String? priceLabel;

  @override
  List<Object?> get props => [product, owned, priceLabel];
}

class BillingPurchase extends Equatable {
  const BillingPurchase({
    required this.orderId,
    required this.productId,
    required this.purchaseToken,
    required this.payload,
    required this.packageName,
    required this.purchaseTime,
    required this.purchaseState,
    required this.originalJson,
    required this.dataSignature,
    this.source = BillingSource.cafeBazaar,
  });

  final String orderId;
  final String productId;
  final String purchaseToken;
  final String payload;
  final String packageName;
  final int purchaseTime;
  final BillingPurchaseState purchaseState;
  final String originalJson;
  final String dataSignature;
  final BillingSource source;

  bool get isPurchased => purchaseState == BillingPurchaseState.purchased;

  @override
  List<Object?> get props => [
    orderId,
    productId,
    purchaseToken,
    payload,
    packageName,
    purchaseTime,
    purchaseState,
    originalJson,
    dataSignature,
    source,
  ];
}

class Entitlement extends Equatable {
  const Entitlement({
    required this.id,
    required this.grantedAt,
    required this.source,
    this.purchaseToken,
    this.expiresAt,
    this.product,
    this.nonRenewing = false,
  });

  final String id;
  final DateTime grantedAt;
  final BillingSource source;
  final String? purchaseToken;
  final DateTime? expiresAt;
  final BillingProduct? product;
  final bool nonRenewing;

  @override
  List<Object?> get props => [
    id,
    grantedAt,
    source,
    purchaseToken,
    expiresAt,
    product,
    nonRenewing,
  ];
}

class BillingReward extends Equatable {
  const BillingReward({this.coins = 0, this.gems = 0, this.entitlementId});

  final int coins;
  final int gems;
  final String? entitlementId;

  bool get isEmpty => coins == 0 && gems == 0 && entitlementId == null;

  @override
  List<Object?> get props => [coins, gems, entitlementId];
}

class RedeemCodePayload extends Equatable {
  const RedeemCodePayload({
    required this.codeId,
    required this.entitlementId,
    required this.version,
    this.expiresAt,
  });

  final String codeId;
  final String entitlementId;
  final int version;
  final int? expiresAt;

  bool isExpired(DateTime now) =>
      expiresAt != null && now.millisecondsSinceEpoch > expiresAt!;

  @override
  List<Object?> get props => [codeId, entitlementId, version, expiresAt];
}
