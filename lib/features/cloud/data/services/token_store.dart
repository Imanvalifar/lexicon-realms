import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lexicon_realms/features/cloud/data/config/cloud_config.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

abstract interface class TokenStore {
  Future<CloudSession?> read();

  Future<void> write(CloudSession session);

  Future<void> clear();
}

final class SecureTokenStore implements TokenStore {
  SecureTokenStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<CloudSession?> read() async {
    try {
      final raw = await _storage.read(key: CloudConfig.sessionStorageKey);
      if (raw == null || raw.isEmpty) return null;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final accessToken = json['accessToken'];
      final refreshToken = json['refreshToken'];
      final expiresAt = json['expiresAt'];
      final user = json['user'];
      if (accessToken is! String ||
          refreshToken is! String ||
          expiresAt is! int ||
          user is! Map) {
        return null;
      }
      return CloudSession(
        accessToken: accessToken,
        refreshToken: refreshToken,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresAt, isUtc: true),
        user: CloudUser(
          id: '${user['id']}',
          email: '${user['email']}',
          phone: '${user['phone'] ?? ''}',
        ),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(CloudSession session) async {
    await _storage.write(
      key: CloudConfig.sessionStorageKey,
      value: jsonEncode({
        'accessToken': session.accessToken,
        'refreshToken': session.refreshToken,
        'expiresAt': session.expiresAt.millisecondsSinceEpoch,
        'user': {
          'id': session.user.id,
          'email': session.user.email,
          'phone': session.user.phone,
        },
      }),
    );
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(key: CloudConfig.sessionStorageKey);
    } catch (_) {
      // Clearing a missing or unreadable entry must never break sign-out.
    }
  }
}
