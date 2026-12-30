import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Only launches system UI. A return value never implies installation.
class SystemVoiceSetup {
  static const _channel = MethodChannel('lexicon_realms/speech_setup');
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static Future<bool> open({required bool install}) async {
    if (!supported) return false;
    try {
      return await _channel
              .invokeMethod<bool>(install ? 'install' : 'settings')
              .timeout(const Duration(seconds: 4)) ??
          false;
    } catch (_) {
      return false;
    }
  }
}
