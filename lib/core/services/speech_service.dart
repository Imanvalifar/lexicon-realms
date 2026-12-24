import 'package:flutter_tts/flutter_tts.dart';

import '../utils/app_logger.dart';

/// Text-to-speech abstraction for reinforcing word & sentence pronunciation.
abstract interface class SpeechService {
  Future<void> init();
  void setEnabled({required bool enabled});
  Future<void> speak(String text, {double? rate});
  Future<void> stop();
}

final class FlutterTtsSpeechService implements SpeechService {
  FlutterTtsSpeechService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _initialized = false;
  bool _enabled = true;
  Future<void>? _initFuture;

  @override
  void setEnabled({required bool enabled}) {
    _enabled = enabled;
    if (!enabled) stop();
  }

  bool get isEnabled => _enabled;

  @override
  Future<void> init() => _initFuture ??= _doInit();

  Future<void> _doInit() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.44);
      await _tts.setPitch(1.05);
      await _tts.setVolume(1.0);
      _initialized = true;
    } catch (e, st) {
      AppLogger.error('Failed to initialize TTS', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> speak(String text, {double? rate}) async {
    if (!_enabled) return;
    try {
      if (!_initialized) await init();
      await _tts.setSpeechRate(
        rate ?? (text.split(' ').length > 3 ? 0.40 : 0.46),
      );
      await _tts.speak(text);
    } catch (e, st) {
      AppLogger.error('TTS speak failed for "$text"', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore platform stop errors
    }
  }
}
