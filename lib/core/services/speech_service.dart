import 'dart:async';

import 'tts/voice_provider.dart';

abstract interface class SpeechService {
  Future<void> init();
  void setEnabled({required bool enabled});
  Future<void> speak(String text, {double? rate});
  Future<void> stop();
}

/// Game pronunciation and narration share a single device engine. Starting a
/// short pronunciation interrupts any prior utterance without mixing voices.
class GameSpeechService implements SpeechService {
  GameSpeechService(this.provider, this.english);
  final VoiceProvider provider;
  final VoiceStyle Function() english;
  bool _enabled = true;
  Object? _utterance;
  @override
  void setEnabled({required bool enabled}) {
    _enabled = enabled;
    if (!enabled) unawaited(provider.stop());
  }

  @override
  Future<void> init() async {
    if (_enabled) await provider.voices();
  }

  @override
  Future<void> speak(String text, {double? rate}) async {
    if (!_enabled) return;
    final ticket = _utterance = Object();
    try {
      final style = english();
      await provider.speak(
        text: text,
        language: VoiceLanguage.english,
        style: rate == null
            ? style
            : style.tune(rate: (rate / .45).clamp(.5, 2.0)),
      );
    } on VoiceFailure {
      // Pronunciation is optional in the game. Reader controls expose errors.
    } finally {
      if (_utterance == ticket) _utterance = null;
    }
  }

  @override
  Future<void> stop() async {
    // A game route closing or pausing must not stop another caller's book.
    if (_utterance == null) return;
    _utterance = null;
    await provider.stop();
  }
}
