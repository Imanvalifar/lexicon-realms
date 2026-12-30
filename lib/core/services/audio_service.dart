import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../utils/app_logger.dart';
import 'ambient_music.dart';
import 'narration_audio.dart';
import 'sfx_data.dart';

export 'ambient_music.dart' show MusicBlock;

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
  Future<void> blockMusic(MusicBlock reason, {required bool blocked});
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

  AmbientMusic? _music;
  final _blocks = <MusicBlock>{};
  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;
  bool _requested = false;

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
        if (NarrationAudio.context != null) {
          await player.setAudioContext(
            AudioContext(android: NarrationAudio.effect),
          );
        }
      }
      // On web the looping WAV is never loaded over HTTP (download managers
      // hijack .wav asset URLs), so skip creating the music player there.
      if (!kIsWeb) {
        final music = _music = AmbientMusic(AudioPlayer());
        for (final reason in _blocks.toList()) {
          await music.block(reason, blocked: true);
        }
        await music.request(_musicEnabled && _requested);
      }
      _initialized = true;
      AppLogger.info('Audio service initialized with $_poolSize SFX channels.');
    } catch (e, st) {
      AppLogger.error(
        'Failed to initialize audio service',
        error: e,
        stackTrace: st,
      );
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
        final name = effect.fileName;
        final bytes = _webSfxCache[name] ?? await getBundledSfxBytes(name);
        if (bytes == null || bytes.isEmpty) return;
        _webSfxCache[name] = bytes;
        if (!_initialized || !_sfxEnabled) return;
        await player.play(BytesSource(bytes), volume: vol);
        return;
      }
      await player.stop();
      await player.setVolume(vol);
      await player.play(AssetSource('sfx/${effect.fileName}'), volume: vol);
    } catch (e, st) {
      AppLogger.error(
        'Error playing SFX ${effect.name}',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> startMusic() async {
    _requested = true;
    await _music?.request(_musicEnabled);
  }

  @override
  Future<void> stopMusic() async {
    _requested = false;
    await _music?.request(false);
  }

  @override
  Future<void> blockMusic(MusicBlock reason, {required bool blocked}) async {
    if (blocked) {
      _blocks.add(reason);
    } else {
      _blocks.remove(reason);
    }
    await _music?.block(reason, blocked: blocked);
  }

  @override
  void setSfxEnabled({required bool enabled}) {
    _sfxEnabled = enabled;
  }

  @override
  void setMusicEnabled({required bool enabled}) {
    if (_musicEnabled == enabled) return;
    _musicEnabled = enabled;
    if (!enabled) {
      unawaited(stopMusic());
    } else {
      unawaited(startMusic());
    }
  }

  @override
  Future<void> dispose() async {
    _initialized = false;
    await _music?.dispose();
    for (final p in _sfxPool) {
      await p.dispose();
    }
  }
}
