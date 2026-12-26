import 'dart:convert';
import 'dart:typed_data';

abstract final class BillingConfig {
  static const String channelName = 'lexicon_realms/billing';
  static const String packageName = 'com.lexiconrealms.lexicon_realms';

  static const String _mask = 'LexiconRealms-2026-Bazaar-Key-Mask!';

  static const List<String> _rsaParts = [
    'fOS1WW5pZ3jjKeqafiwzMTc2LsPaelHgxS_KynmHDZ9QhYYLmhXVbONgowEaHFlIZIAIjj',
    'nYvIM1iBKBQ2_VbEia06PO-8I_Pc0U14AIKmd5DOdc9rSAQWAVO1mek44326MSjlebmTAs',
    'RXQCxbA5MjUMQiDDDvQ63zlCD8ZO6D2awvM_KAqcVHH-e0ft48H8CuxZ0ggaTcUC5vR8wp',
    'KBl4zFJo7EmD3JYk6BWckX-zBpFIE3lZjfckQVEvGMMzsEfCk_RKrFKm-wykZ7Lkxhcg',
  ];

  static const List<String> _redeemParts = [
    'Qi0EkFEJMFsuhAkEFvMJvj',
    'aS6zRGkFp-IfJ5UiYTbk0',
  ];

  static String get rsaPublicKey => base64.encode(_decodeBytes(_rsaParts));

  static Uint8List get redeemCodeKey => _decodeBytes(_redeemParts);

  static Uint8List _decodeBytes(List<String> parts) {
    final raw = parts.join();
    final padded = raw.padRight((raw.length + 3) ~/ 4 * 4, '=');
    final encoded = base64Url.decode(padded);
    final mask = utf8.encode(_mask);
    final decoded = Uint8List(encoded.length);
    for (var i = 0; i < encoded.length; i++) {
      decoded[i] = encoded[i] ^ mask[i % mask.length];
    }
    return decoded;
  }
}
