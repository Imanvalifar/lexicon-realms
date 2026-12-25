import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../utils/app_logger.dart';
import 'sfx_data.dart';

/// Every synthesized sound effect bundled in assets/audio/sfx/.
enum SoundEffect {
  tap('tap.wav'),
  pop('pop.wav'),
  correct('correct.wav'),
  wrong('wrong.wav'),
  coin('coin.wav'),
  levelUp('level_up.wav'),
  spellCast('spell_cast.wav'),
  bossHit('boss_hit.wav'),
  forge('forge.wav'),
  bridge('bridge.wav'),
  victory('victory.wav'),
  defeat('defeat.wav');

  const SoundEffect(this.fileName);
  final String fileName;
}

abstract interface class AudioService {
  Future<void> init();
  void playSfx(SoundEffect effect, {double volume});
  Future<void> startMusic();
  Future<void> stopMusic();
  void setSfxEnabled({required bool enabled});
  void setMusicEnabled({required bool enabled});
  bool get isSfxEnabled;
  bool get isMusicEnabled;
  Future<void> dispose();
}

/// Low-latency polyphonic SFX service using a round-robin pool of preloaded
/// AudioPlayers plus a dedicated looping music player.
///
/// All operations are fault-tolerant: missing audio hardware must never
/// interrupt gameplay.
final class AudioplayersAudioService implements AudioService {
  AudioplayersAudioService() {
    AudioCache.instance.prefix = 'assets/audio/';
  }

  static const int _poolSize = 8;

  final List<AudioPlayer> _sfxPool = [];
  int _roundRobin = 0;

  AudioPlayer? _musicPlayer;
  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _musicPlaying = false;

  @override
  bool get isSfxEnabled => _sfxEnabled;

  @override
  bool get isMusicEnabled => _musicEnabled;

  @override
  Future<void> init() async {
    if (_initialized) return;
    try {
      const poolSize = kIsWeb ? 4 : _poolSize;
      for (var i = 0; i < poolSize; i++) {
        final player = AudioPlayer();
        _sfxPool.add(player);
      }
      // On web the looping WAV is never loaded over HTTP (download managers
      // hijack .wav asset URLs), so skip creating the music player there.
      if (!kIsWeb) {
        _musicPlayer = AudioPlayer();
      }
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.setVolume(0.22);
      _initialized = true;
      AppLogger.info('Audio service initialized with $_poolSize SFX channels.');
    } catch (e, st) {
      AppLogger.error('Failed to initialize audio service', error: e, stackTrace: st);
    }
  }

  @override
  void playSfx(SoundEffect effect, {double volume = 1.0}) {
    if (!_sfxEnabled || !_initialized) return;
    unawaited(_playInternal(effect, volume));
  }

  final Map<String, Uint8List> _webSfxCache = {};

  Future<void> _playInternal(SoundEffect effect, double volume) async {
    try {
      final player = _sfxPool[_roundRobin % _sfxPool.length];
      _roundRobin++;
      final vol = volume.clamp(0.0, 1.0);
      if (kIsWeb) {
        // Play from in-memory bytes (blob URL) so no `.wav` network request is
        // made that download managers could intercept.
        final bytes = _webSfxCache.putIfAbsent(
          effect.fileName,
          () => Uint8List.fromList(getBundledSfxBytes(effect.fileName) ?? const []),
        );
        if (bytes.isEmpty) return;
        await player.play(BytesSource(bytes), volume: vol);
        return;
      }
      await player.stop();
      await player.setVolume(vol);
      await player.play(AssetSource('sfx/${effect.fileName}'), volume: vol);
    } catch (e, st) {
      AppLogger.error('Error playing SFX ${effect.name}', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> startMusic() async {
    if (_musicPlaying || _musicPlayer == null) return;
    try {
      await _musicPlayer!.setSource(AssetSource('music/ambient_loop.wav'));
      await _musicPlayer!.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer!.setVolume(0.22);
      if (_musicEnabled) {
        await _musicPlayer!.resume();
        _musicPlaying = true;
      }
    } catch (e, st) {
      AppLogger.error('Failed to start ambient music', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> stopMusic() async {
    _musicPlaying = false;
    try {
      await _musicPlayer?.stop();
    } catch (e) {
      AppLogger.error('Failed to stop music', error: e);
    }
  }

  @override
  void setSfxEnabled({required bool enabled}) {
    _sfxEnabled = enabled;
  }

  @override
  void setMusicEnabled({required bool enabled}) {
    _musicEnabled = enabled;
    if (!enabled) {
      unawaited(stopMusic());
    } else {
      unawaited(startMusic());
    }
  }

  @override
  Future<void> dispose() async {
    for (final p in _sfxPool) {
      await p.dispose();
    }
    await _musicPlayer?.dispose();
  }
}
