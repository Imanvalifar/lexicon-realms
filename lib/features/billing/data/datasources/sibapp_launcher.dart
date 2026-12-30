import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'billing_backend.dart';

final class SecureBillingCache implements BillingCache {
  const SecureBillingCache();
  static const _storage = FlutterSecureStorage();
  @override
  Future<String?> read(String key) => _storage.read(key: key);
  @override
  Future<void> write(String key, String json) =>
      _storage.write(key: key, value: json);
}

final class SibAppLauncher implements CheckoutLauncher {
  static const _channel = MethodChannel('lexicon_realms/sibapp');
  final _returns = StreamController<void>.broadcast();

  SibAppLauncher() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'returned') _returns.add(null);
    });
  }

  @override
  Stream<void> get returns => _returns.stream;

  @override
  Future<bool> available() async =>
      await _channel.invokeMethod<bool>('available') == true;

  @override
  Future<bool> launch(String package, String nonce) async =>
      await _channel.invokeMethod<bool>('open', {
        'package': package,
        'nonce': nonce,
      }) ==
      true;

  Future<void> dispose() async {
    _channel.setMethodCallHandler(null);
    await _returns.close();
  }
}
