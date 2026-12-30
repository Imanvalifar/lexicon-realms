import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

import '../utils/app_logger.dart';

enum MusicBlock { narration, gamePaused }

/// The single game loop belongs to the foreground. A temporary block never
/// changes an explicit stop or the user's preference.
final class AmbientMusic with WidgetsBindingObserver {
  AmbientMusic(this._player) {
    final binding = WidgetsBinding.instance;
    _foreground = binding.lifecycleState == AppLifecycleState.resumed;
    binding.addObserver(this);
  }

  final AudioPlayer _player;
  final _blocks = <MusicBlock>{};
  late bool _foreground;
  bool _requested = false;
  bool _playing = false;
  bool _prepared = false;
  bool _disposed = false;
  Future<void> _pending = Future.value();

  bool get _allowed =>
      !_disposed && _foreground && _requested && _blocks.isEmpty;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    unawaited(_sync());
  }

  Future<void> request(bool enabled) {
    _requested = enabled;
    return _sync();
  }

  Future<void> block(MusicBlock reason, {required bool blocked}) {
    if (blocked) {
      _blocks.add(reason);
    } else {
      _blocks.remove(reason);
    }
    return _sync();
  }

  // Serialise platform commands but consult the latest intent after every
  // asynchronous load. Never resume from a stale foreground callback.
  Future<void> _sync() => _pending = _pending.then((_) async {
    try {
      if (_playing && !_allowed) {
        // Stop also abandons Android focus, including pending focus gains.
        await _player.stop();
        _playing = false;
      }
      if (!_playing && _allowed) {
        if (!_prepared) {
          await _player.setReleaseMode(ReleaseMode.loop);
          await _player.setVolume(.22);
          await _player.setSource(AssetSource('music/ambient_loop.wav'));
          _prepared = true;
        }
        if (!_allowed) return;
        await _player.resume();
        _playing = true;
      }
    } catch (error, stack) {
      AppLogger.error(
        'Ambient music transition failed',
        error: error,
        stackTrace: stack,
      );
    }
  });

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    await _sync();
    await _player.dispose();
  }
}
