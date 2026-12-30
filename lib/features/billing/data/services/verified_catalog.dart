import '../../domain/entities/billing_models.dart';
import '../../domain/services/billing_catalog.dart';

typedef Json = Map<String, dynamic>;

void requireValid(bool condition) {
  if (!condition) throw const FormatException('Invalid billing response');
}

String identifier(dynamic value) {
  requireValid(
    value is String && RegExp(r'^[a-zA-Z0-9_-]{1,128}$').hasMatch(value),
  );
  return value as String;
}

String _label(dynamic value) {
  requireValid(
    value is String &&
        value.trim().isNotEmpty &&
        value.length <= 120 &&
        !RegExp(r'[\x00-\x1f\u202a-\u202e\u2066-\u2069]').hasMatch(value),
  );
  return value as String;
}

DateTime instant(dynamic value) {
  requireValid(value is int && value > 0);
  return DateTime.fromMillisecondsSinceEpoch(
    (value as int) * 1000,
    isUtc: true,
  );
}

/// Decode only the verified service's normalized schema, never an iOS URL
/// or a vendor response. Merchant text cannot select entitlement IDs.
final class VerifiedOffer {
  VerifiedOffer(this.product, this.package, this.price);
  final BillingProduct product;
  final String package;
  final String price;

  factory VerifiedOffer.parse(Json row) {
    final type = switch (row['kind']) {
      'consumable' => BillingProductType.consumable,
      'lifetime' => BillingProductType.nonConsumable,
      'subscription' => BillingProductType.subscription,
      _ => throw const FormatException(),
    };
    final months = row['months'] as int;
    final coins = row['coins'] as int;
    final gems = row['gems'] as int;
    final sku = identifier(row['sku']);
    final quote = identifier(row['quote']);
    requireValid(
      (row['version'] as int) > 0 &&
          (row['amount'] as int) > 0 &&
          const {'IRR', 'IRT'}.contains(row['currency']) &&
          RegExp(r'^[a-f0-9]{64}$').hasMatch(quote) &&
          months >= 0 &&
          months <= 12 &&
          (months > 0) == (type == BillingProductType.subscription) &&
          coins >= 0 &&
          gems >= 0 &&
          (coins > 0 || gems > 0) == (type == BillingProductType.consumable),
    );
    final legacy = BillingCatalog.productForSku(sku);
    requireValid(
      legacy == null ||
          (legacy.type == type &&
              legacy.rewardCoins == coins &&
              legacy.rewardGems == gems),
    );
    return VerifiedOffer(
      BillingProduct(
        id: sku,
        title: _label(row['title_en']),
        titleFa: _label(row['title_fa']),
        description: '',
        type: type,
        rewardCoins: coins,
        rewardGems: gems,
        months: months,
        quote: quote,
        entitlementId: switch (type) {
          BillingProductType.consumable => null,
          BillingProductType.subscription =>
            BillingCatalog.subscriptionEntitlement,
          BillingProductType.nonConsumable => BillingCatalog.premiumEntitlement,
        },
      ),
      identifier(row['package']),
      _label(row['price']),
    );
  }
}

final class VerifiedGrant {
  VerifiedGrant(
    this.offer,
    this.id,
    this.nonce,
    this.start,
    this.end,
    this.nonRenewing,
  );
  final VerifiedOffer offer;
  final String id;
  final String nonce;
  final DateTime? start, end;
  final bool nonRenewing;

  factory VerifiedGrant.parse(Json row) {
    final offer = VerifiedOffer.parse(row['offer'] as Json);
    final plan = offer.product.type == BillingProductType.subscription;
    final start = plan ? instant(row['start']) : null;
    final end = plan ? instant(row['end']) : null;
    requireValid(
      plan ? start!.isBefore(end!) : row['start'] == null && row['end'] == null,
    );
    final stopped = row['state'] == 'nonrenewing';
    requireValid(row['state'] == 'paid' || (plan && stopped));
    return VerifiedGrant(
      offer,
      identifier(row['id']),
      identifier(row['nonce']),
      start,
      end,
      stopped,
    );
  }
}

final class VerifiedSnapshot {
  VerifiedSnapshot(this.revision, this.asOf, this.grants, this.settled);
  final int revision;
  final DateTime asOf;
  final List<VerifiedGrant> grants;
  final Set<String> settled;

  factory VerifiedSnapshot.parse(Json data, String subject) {
    requireValid(data['subject'] == subject && (data['revision'] as int) > 0);
    final grants = (data['grants'] as List)
        .cast<Json>()
        .map(VerifiedGrant.parse)
        .toList();
    requireValid(
      grants.map((g) => g.id).toSet().length == grants.length &&
          grants.map((g) => g.nonce).toSet().length == grants.length,
    );
    return VerifiedSnapshot(
      data['revision'] as int,
      instant(data['asOf']),
      grants,
      (data['settled'] as List).map(identifier).toSet(),
    );
  }
}
