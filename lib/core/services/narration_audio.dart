import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// LibraryMediaSession owns audio focus. A second Android focus request from
/// a decoder or a UI click can interrupt the session that just started it.
abstract final class NarrationAudio {
  static const speech = AudioContextAndroid(
    contentType: AndroidContentType.speech,
    audioFocus: AndroidAudioFocus.none,
  );
  static const effect = AudioContextAndroid(
    contentType: AndroidContentType.sonification,
    usageType: AndroidUsageType.assistanceSonification,
    audioFocus: AndroidAudioFocus.none,
  );

  static AudioContext? get context =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? AudioContext(android: speech)
      : null;

  static AudioPlayer createPlayer() {
    final player = AudioPlayer();
    // Keep observing the decoder when Flutter stops scheduling frames.
    player.positionUpdater = TimerPositionUpdater(
      getPosition: player.getCurrentPosition,
      interval: const Duration(milliseconds: 100),
    );
    return player;
  }
}
