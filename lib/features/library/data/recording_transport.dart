import 'dart:async';

import '../../story_reader/data/services/narration_player.dart';
import '../../story_reader/data/services/narration_player_factory.dart';
import '../domain/download_control.dart';
import '../domain/listening_title.dart';

/// Buffer only the currently selected section. An abort invalidates all old
/// callbacks, including late completions from a superseded remote fetch.
class RecordingTransport {
  RecordingTransport({NarrationPlayer Function()? factory})
    : _factory = factory ?? createNarrationPlayer;
  final NarrationPlayer Function() _factory;
  NarrationPlayer? _player;
  DownloadControl? _control;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  bool _ready = false;
  bool get ready => _ready;

  Future<void> start(
    ListeningPart part, {
    required int position,
    required double rate,
    required void Function(int) onPosition,
    required void Function() onComplete,
    required void Function() onPause,
    required void Function() onError,
  }) async {
    final control = _control = DownloadControl();
    final bytes = await part.audio?.call(control);
    control.check();
    final player = _player ??= _factory();
    bool current() => !control.cancelled && identical(_control, control);
    void fail(Object _) {
      if (current()) onError();
    }

    _subscriptions.addAll([
      player.onPosition.listen((p) {
        if (current() && ready) onPosition(p.inMilliseconds);
      }, onError: fail),
      player.onComplete.listen((_) {
        if (current()) {
          _ready = false;
          onComplete();
        }
      }, onError: fail),
      player.onPlaying.listen((playing) {
        if (current() && ready && !playing) onPause();
      }, onError: fail),
    ]);
    if (bytes != null && player is ClipPlayback) {
      await (player as ClipPlayback).playClip(
        bytes,
        Duration(milliseconds: position),
        rate,
      );
    } else if (part.verifiedAsset != null) {
      await player.playAsset(part.verifiedAsset!);
      if (current()) await player.setPlaybackRate(rate);
      if (current() && position > 0) {
        await player.seek(Duration(milliseconds: position));
      }
    } else {
      throw StateError('Missing aligned audio');
    }
    if (current()) _ready = true;
  }

  Future<void> pause() async => _player?.pause();
  Future<void> resume() async => _player?.resume();
  Future<void> seek(int ms) async => _player?.seek(Duration(milliseconds: ms));
  Future<void> speed(double value) async => _player?.setPlaybackRate(value);
  Future<void> stop() async {
    _control?.cancel();
    _ready = false;
    final old = _subscriptions.toList();
    _subscriptions.clear();
    for (final s in old) {
      await s.cancel();
    }
    try {
      await _player?.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stop();
    await _player?.dispose();
    _player = null;
  }
}
