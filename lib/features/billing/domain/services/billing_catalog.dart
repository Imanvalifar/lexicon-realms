import '../entities/billing_models.dart';

abstract final class BillingCatalog {
  static const String packageName = 'com.lexiconrealms.lexicon_realms';

  static const String premiumEntitlement = 'premium_lifetime';
  static const String subscriptionEntitlement = 'premium_subscription';

  static const List<BillingProduct> products = [
    BillingProduct(
      id: 'premium_lifetime',
      title: 'Premium Pass',
      description: 'Lifetime access to every premium reward and future unlockable content.',
      type: BillingProductType.nonConsumable,
      entitlementId: premiumEntitlement,
    ),
    BillingProduct(
      id: 'gem_pack_50',
      title: 'Gem Pouch',
      description: '50 gems to spend on companions and wardrobe.',
      type: BillingProductType.consumable,
      rewardGems: 50,
    ),
    BillingProduct(
      id: 'coin_pack_500',
      title: 'Coin Chest',
      description: '500 coins for upgrades and shop items.',
      type: BillingProductType.consumable,
      rewardCoins: 500,
    ),
  ];

  static BillingProduct? productForSku(String sku) {
    for (final product in products) {
      if (product.id == sku) return product;
    }
    return null;
  }
}
