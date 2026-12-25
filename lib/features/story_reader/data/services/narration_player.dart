import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

/// Audio playback abstraction for story narration so the reader cubit is
/// independent of audioplayers platform channels (easily unit-testable and
/// isolated from vocabulary state).
abstract interface class NarrationPlayer {
  Stream<Duration> get onPosition;
  Stream<Duration?> get onDuration;
  Stream<void> get onComplete;
  Stream<bool> get onPlaying;

  Future<void> playAsset(String assetKey);
  Future<void> playFile(String path);
  Future<void> playUrl(String url);
  Future<void> pause();
  Future<void> resume();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setPlaybackRate(double rate);
  Future<void> dispose();
}

final class AudioplayersNarrationPlayer implements NarrationPlayer {
  AudioplayersNarrationPlayer() : _player = AudioPlayer() {
    _player.audioCache = AudioCache(prefix: 'assets/');
  }

  final AudioPlayer _player;

  @override
  Stream<Duration> get onPosition => _player.onPositionChanged;

  @override
  Stream<Duration?> get onDuration => _player.onDurationChanged;

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Stream<bool> get onPlaying =>
      _player.onPlayerStateChanged.map((s) => s == PlayerState.playing);

  @override
  Future<void> playAsset(String assetKey) =>
      _player.play(AssetSource(assetKey)); // audioplayers prepends `assets/`

  @override
  Future<void> playFile(String path) => _player.play(DeviceFileSource(path));

  @override
  Future<void> playUrl(String url) => _player.play(UrlSource(url));

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setPlaybackRate(double rate) => _player.setPlaybackRate(rate);

  @override
  Future<void> dispose() => _player.dispose();
}
