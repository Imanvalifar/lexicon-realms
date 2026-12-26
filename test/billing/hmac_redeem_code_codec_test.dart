import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/billing/data/config/billing_config.dart';
import 'package:lexicon_realms/features/billing/data/services/hmac_redeem_code_codec.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';

void main() {
  const expectedRsa =
      'MIHNMA0GCSqGSIb3DQEBAQUAA4G7ADCBtwKBrwCqQP4j7qdH/228D4wO8WR7cDQ7SbI4vA'
      '/1/uJP6XPzbiSwFWXXstCl2o5aRaR3uO5aTwYVYZRxxISyd01XWiP/8vwakMZroxr66lsN'
      'CRF6rNNWXGdpI0yufdkI7wt0IoQvklz7sN50TXOxGRCNEGahhrmVaYM3gG17Iahxy8ZM8K'
      'Ss1e2/R++2tXasG2PMOLp82nwMbOhU+vaNFyV5f4KhAQs2SgR9JdCkSx2dgSMCAwEAAQ==';

  test('decoded keys match the CafeBazaar key files', () {
    expect(BillingConfig.rsaPublicKey, expectedRsa);
    expect(BillingConfig.redeemCodeKey.length, 32);
  });

  group('HmacRedeemCodeCodec', () {
    final codec = HmacRedeemCodeCodec(BillingConfig.redeemCodeKey);

    test('roundtrips a valid payload', () {
      const payload = RedeemCodePayload(
        codeId: 'ABC-123',
        entitlementId: 'premium_lifetime',
        version: HmacRedeemCodeCodec.currentVersion,
        expiresAt: 1900000000000,
      );
      final code = codec.encode(payload);
      expect(code.startsWith('LR1.'), isTrue);
      expect(codec.decode(code), payload);
      expect(payload.isExpired(DateTime.fromMillisecondsSinceEpoch(1800000000000)),
          isFalse);
      expect(payload.isExpired(DateTime.fromMillisecondsSinceEpoch(2000000000000)),
          isTrue);
    });

    test('rejects tampered payload and signature', () {
      final code = codec.encode(
        const RedeemCodePayload(
          codeId: 'ABC-123',
          entitlementId: 'premium_lifetime',
          version: 1,
        ),
      );
      final parts = code.split('.');
      expect(codec.decode('${parts[0]}.${parts[1]}.badmac'), isNull);
      final alteredPayload = '${parts[0]}.${parts[1]}X.${parts[2]}';
      expect(codec.decode(alteredPayload), isNull);
      expect(codec.decode('LR2.${parts[1]}.${parts[2]}'), isNull);
      expect(codec.decode('garbage'), isNull);
    });

    test('rejects codes signed with a different key', () {
      final other = HmacRedeemCodeCodec(
        Uint8List.fromList(List<int>.filled(32, 7)),
      );
      final code = other.encode(
        const RedeemCodePayload(
          codeId: 'ABC-123',
          entitlementId: 'premium_lifetime',
          version: 1,
        ),
      );
      expect(codec.decode(code), isNull);
    });
  });
}
