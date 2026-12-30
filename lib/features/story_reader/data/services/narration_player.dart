import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:lexicon_realms/core/services/narration_audio.dart';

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

/// Production reader sessions only send a digest-verified clip, never an
/// unbounded URL. The initial offset must be applied before playback starts.
abstract interface class ClipPlayback {
  Future<void> playClip(Uint8List bytes, Duration position, double rate);
}

final class AudioplayersNarrationPlayer
    implements NarrationPlayer, ClipPlayback {
  AudioplayersNarrationPlayer() : _player = NarrationAudio.createPlayer() {
    _player.audioCache = AudioCache(prefix: 'assets/');
  }

  final AudioPlayer _player;
  int _revision = 0;

  @override
  Future<void> playClip(Uint8List bytes, Duration position, double rate) async {
    final revision = ++_revision;
    final context = NarrationAudio.context;
    if (context != null) await _player.setAudioContext(context);
    if (revision != _revision) return;
    await _player.setSource(BytesSource(bytes, mimeType: 'audio/mpeg'));
    if (revision != _revision) return;
    await _player.setPlaybackRate(rate);
    if (revision != _revision) return;
    if (position > Duration.zero) await _player.seek(position);
    if (revision == _revision) await _player.resume();
  }

  @override
  Stream<Duration> get onPosition => _player.onPositionChanged;

  @override
  Stream<Duration?> get onDuration => _player.onDurationChanged;

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Stream<bool> get onPlaying => playbackChanges(_player.onPlayerStateChanged);

  /// Completion and release have their own lifecycle. In particular, Android
  /// can report completed before the listener that advances the book runs.
  static Stream<bool> playbackChanges(Stream<PlayerState> states) => states
      .where((s) => s == PlayerState.playing || s == PlayerState.paused)
      .map((s) => s == PlayerState.playing);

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
  Future<void> stop() {
    ++_revision;
    return _player.stop();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setPlaybackRate(double rate) => _player.setPlaybackRate(rate);

  @override
  Future<void> dispose() {
    ++_revision;
    return _player.dispose();
  }
}
