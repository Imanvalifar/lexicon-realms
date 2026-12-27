import 'package:equatable/equatable.dart';

enum AuthIdentifierKind { email, phone }

final class AuthIdentifier extends Equatable {
  const AuthIdentifier._(this.kind, this.value);

  factory AuthIdentifier.email(String raw) => AuthIdentifier._(
        AuthIdentifierKind.email,
        raw.trim().toLowerCase(),
      );

  factory AuthIdentifier.phone(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (digits.startsWith('98') && digits.length == 12) {
      return AuthIdentifier._(AuthIdentifierKind.phone, '+$digits');
    }
    if (digits.startsWith('0')) digits = digits.substring(1);
    return AuthIdentifier._(AuthIdentifierKind.phone, '+98$digits');
  }

  static AuthIdentifier? tryParse(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    if (text.contains('@')) {
      final at = text.indexOf('@');
      if (at <= 0 || at >= text.length - 1 || !text.contains('.', at + 1)) {
        return null;
      }
      return AuthIdentifier.email(text);
    }
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('989') && digits.length == 12) {
      return AuthIdentifier.phone(digits);
    }
    if (digits.startsWith('09') && digits.length == 11) {
      return AuthIdentifier.phone(digits);
    }
    return null;
  }

  final AuthIdentifierKind kind;
  final String value;

  bool get isEmail => kind == AuthIdentifierKind.email;
  bool get isPhone => kind == AuthIdentifierKind.phone;
  String get field => isEmail ? 'email' : 'phone';
  Map<String, String> get payload => {field: value};

  String get resendType => isEmail ? 'signup' : 'sms';
  String get verificationType => isEmail ? 'email' : 'sms';

  @override
  List<Object?> get props => [kind, value];
}
