import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';

void main() {
  test('parses email identifiers', () {
    final id = AuthIdentifier.tryParse('  Hero@Example.COM ');
    expect(id, isNotNull);
    expect(id!.isEmail, isTrue);
    expect(id.value, 'hero@example.com');
    expect(id.payload, {'email': 'hero@example.com'});
    expect(id.resendType, 'signup');
    expect(id.verificationType, 'email');
  });

  test('parses Iranian phone identifiers in local and international form', () {
    final local = AuthIdentifier.tryParse('0912 123 4567');
    final international = AuthIdentifier.tryParse('+989121234567');
    expect(local, isNotNull);
    expect(international, isNotNull);
    expect(local!.kind, AuthIdentifierKind.phone);
    expect(local.value, '+989121234567');
    expect(international!.value, '+989121234567');
    expect(local.payload, {'phone': '+989121234567'});
    expect(local.resendType, 'sms');
    expect(local.verificationType, 'sms');
  });

  test('rejects invalid identifiers', () {
    for (final raw in ['', 'abc', '12345', '0912123456', 'a@b', '@b.com']) {
      expect(AuthIdentifier.tryParse(raw), isNull, reason: raw);
    }
  });
}
