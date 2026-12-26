import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/services/redeem_code_codec.dart';

final class HmacRedeemCodeCodec implements RedeemCodeCodec {
  HmacRedeemCodeCodec(this._key);

  static const String prefix = 'LR1';
  static const int currentVersion = 1;

  final Uint8List _key;

  @override
  String encode(RedeemCodePayload payload) {
    final body = <String, dynamic>{
      'i': payload.codeId,
      'e': payload.entitlementId,
      'v': payload.version,
      if (payload.expiresAt != null) 'x': payload.expiresAt,
    };
    final encodedPayload = _encode(utf8.encode(jsonEncode(body)));
    final mac = _mac('$prefix.$encodedPayload');
    return '$prefix.$encodedPayload.$mac';
  }

  @override
  RedeemCodePayload? decode(String code) {
    final parts = code.trim().split('.');
    if (parts.length != 3 || parts[0] != prefix) return null;

    final expectedMac = _mac('${parts[0]}.${parts[1]}');
    if (!_constantTimeEquals(parts[2], expectedMac)) return null;

    try {
      final decoded = utf8.decode(_decode(parts[1]));
      final body = jsonDecode(decoded) as Map<String, dynamic>;
      final codeId = body['i'] as String?;
      final entitlementId = body['e'] as String?;
      final version = (body['v'] as num?)?.toInt() ?? 0;
      final expiresAt = (body['x'] as num?)?.toInt();
      if (codeId == null ||
          codeId.isEmpty ||
          entitlementId == null ||
          entitlementId.isEmpty ||
          version != currentVersion) {
        return null;
      }
      return RedeemCodePayload(
        codeId: codeId,
        entitlementId: entitlementId,
        version: version,
        expiresAt: expiresAt,
      );
    } catch (_) {
      return null;
    }
  }

  String _encode(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  Uint8List _decode(String text) {
    final padded = text.padRight((text.length + 3) ~/ 4 * 4, '=');
    return base64Url.decode(padded);
  }

  String _mac(String message) =>
      _encode(Hmac(sha256, _key).convert(utf8.encode(message)).bytes);

  bool _constantTimeEquals(String a, String b) {
    final bytesA = utf8.encode(a);
    final bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) return false;
    var diff = 0;
    for (var i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }
}
