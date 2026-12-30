import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:lexicon_realms/core/services/narration_audio.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';

import 'narration_cache.dart';
import 'voice_pack_store.dart';

typedef InstalledVoice = ({
  Voice voice,
  String pack,
  String engine,
  String frontend,
});
typedef RenderJob = ({
  String engine,
  String voice,
  String directory,
  String text,
  double rate,
});

abstract interface class SpeechWorker {
  Future<Uint8List> generate(RenderJob job);
  Future<void> release();
}

abstract interface class ClipOutput {
  Future<void> play(Uint8List wav, void Function() started);
  Future<void> stop();
  Future<void> dispose();
}

class WavOutput implements ClipOutput {
  WavOutput({AudioPlayer? player}) : _player = player;
  AudioPlayer? _player;
  Completer<void>? _playing;
  int _revision = 0;
  @override
  Future<void> play(Uint8List wav, void Function() started) async {
    final revision = ++_revision;
    final player = _player ??= NarrationAudio.createPlayer();
    final end = _playing = Completer<void>();
    final first = Completer<void>();
    var began = false;
    var failed = false;
    void finish() {
      if (!end.isCompleted) end.complete();
    }

    void error(Object _) {
      failed = true;
      finish();
    }

    final positions = player.onPositionChanged.listen((position) {
      if (position > Duration.zero &&
          revision == _revision &&
          !end.isCompleted &&
          !began) {
        began = true;
        first.complete();
        started();
      }
    }, onError: error);
    final completion = player.onPlayerComplete.listen(
      (_) => finish(),
      onError: error,
    );
    try {
      await player.play(
        BytesSource(wav, mimeType: 'audio/wav'),
        ctx: NarrationAudio.context,
      );
      await Future.any([first.future, end.future])
          .timeout(const Duration(seconds: 4));
      await end.future.timeout(const Duration(minutes: 2));
      if (revision != _revision) throw VoiceFailure.cancelled;
      if (failed) throw began ? VoiceFailure.interrupted : VoiceFailure.failed;
      // Very short clips may finish before the first position sample.
      if (!began) started();
    } on VoiceFailure {
      rethrow;
    } catch (_) {
      if (revision != _revision) throw VoiceFailure.cancelled;
      throw began ? VoiceFailure.interrupted : VoiceFailure.failed;
    } finally {
      await positions.cancel();
      await completion.cancel();
      if (identical(_playing, end)) _playing = null;
    }
  }

  @override
  Future<void> stop() async {
    ++_revision;
    final current = _playing;
    if (current != null && !current.isCompleted) current.complete();
    await _player?.stop();
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _player?.dispose();
    _player = null;
  }
}

/// A single worker and output are shared by cache, primary and fallback.
/// Only the current request and one speculative next phrase can be in flight.
class LocalSpeech {
  LocalSpeech(this.store, this.worker, this.voices, {ClipOutput? output})
    : output = output ?? WavOutput() {
    store.releaseEngines = release;
  }
  final VoicePackStore store;
  final SpeechWorker worker;
  final List<InstalledVoice> voices;
  final ClipOutput output;
  int _revision = 0;
  String? _rendering;
  Future<Uint8List>? _job;
  bool _disposed = false;

  OfflineSpeech routes({required String primary, String? secondary}) =>
      OfflineSpeech(
        primary: _GeneratedVoice(this, primary),
        secondary: secondary == null ? null : _GeneratedVoice(this, secondary),
        cache: _GeneratedVoice(this, null),
        storage: store,
      );

  Iterable<InstalledVoice> _choices(String? engine, VoiceLanguage language) =>
      voices.where(
        (v) =>
            (engine == null || engine == v.engine) &&
            language.matches(v.voice.locale) &&
            store.installedPath(v.pack) != null,
      );

  String _digest(InstalledVoice v, SpeechRequest request) => NarrationCache.key(
    request,
    engine: v.engine,
    version: store.catalog.singleWhere((p) => p.id == v.pack).treeHash,
    voice: v.voice.id,
    normalization: v.frontend,
  );

  Future<Uint8List?> _read(String id) async {
    try {
      return await store.cache.read(id);
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List> _generate(
    InstalledVoice voice,
    SpeechRequest phrase,
    int revision,
  ) async {
    final key = _digest(voice, phrase);
    if (_rendering == key && _job != null) return _job!;
    final previous = _job;
    if (previous != null) {
      try {
        await previous;
      } catch (_) {
        /* An obsolete generation failed. */
      }
    }
    _check(revision);
    final dir = store.installedPath(voice.pack);
    if (dir == null) throw VoiceFailure.unavailable;
    _rendering = key;
    final job = _job = worker.generate((
      engine: voice.engine,
      voice: voice.voice.id,
      directory: dir,
      text: phrase.text,
      rate: phrase.style.rate.clamp(.5, 2.0),
    ));
    try {
      final audio = await job;
      if (revision == _revision && !_disposed && store.cache.limitMiB > 0) {
        unawaited(store.cache.write(key, audio).catchError((Object _) {}));
      }
      return audio;
    } finally {
      if (identical(_job, job)) {
        _job = null;
        _rendering = null;
      }
    }
  }

  void _check(int ticket) {
    if (_disposed || ticket != _revision) throw VoiceFailure.cancelled;
  }

  Future<void> _prefetch(
    InstalledVoice current,
    SpeechRequest next,
    int ticket,
  ) async {
    if (store.cache.limitMiB == 0 || _job != null) return;
    final choices = _choices(current.engine, next.language);
    final voice =
        choices.where((v) => v.voice.id == next.style.id).firstOrNull ??
        choices.firstOrNull;
    if (voice == null ||
        voice.pack != current.pack ||
        next.style.id != null && next.style.id != voice.voice.id) {
      return;
    }
    try {
      final key = _digest(voice, next);
      if (await _read(key) != null || ticket != _revision || _job != null) {
        return;
      }
      await _generate(voice, next, ticket);
    } catch (_) {
      /* Foreground requests decide fallback at sentence boundaries. */
    }
  }

  Future<void> speak(
    String? engine,
    SpeechRequest phrase,
    SpeechRequest? next, [
    void Function()? started,
  ]) async {
    final ticket = ++_revision;
    final options = _choices(engine, phrase.language);
    final preferred = options
        .where((v) => v.voice.id == phrase.style.id)
        .firstOrNull;
    final candidates = engine == null
        ? (phrase.style.id == null
              ? options
              : options.where((v) => v == preferred))
        : [?preferred ?? options.firstOrNull];
    for (final voice in candidates) {
      final key = _digest(voice, phrase);
      final cached = await _read(key);
      _check(ticket);
      if (engine == null && cached == null) continue;
      final audio = cached ?? await _generate(voice, phrase, ticket);
      _check(ticket);
      await output.play(audio, () {
        if (ticket == _revision) started?.call();
        if (next != null && ticket == _revision) {
          unawaited(_prefetch(voice, next, ticket));
        }
      });
      _check(ticket);
      return;
    }
    throw VoiceFailure.miss;
  }

  Future<void> stop() async {
    ++_revision;
    await output.stop();
  }

  Future<void> release() async {
    await stop();
    await worker.release();
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await release();
    } finally {
      await output.dispose();
    }
  }
}

class _GeneratedVoice implements VoiceProvider, SpeechLookahead, SpeechStart {
  void Function()? _start;
  @override
  void onNextStart(void Function() callback) => _start = callback;

  _GeneratedVoice(this.pool, this.engine);
  final LocalSpeech pool;
  final String? engine;
  SpeechRequest? _next;
  @override
  String get id => engine ?? 'narration-cache';
  @override
  VoiceCapabilities get capabilities =>
      const VoiceCapabilities(selection: true, rate: true);
  @override
  void nextPhrase(SpeechRequest? request) => _next = request;
  @override
  Future<List<Voice>> voices({bool refresh = false}) async {
    if (engine == null) return const [];
    await pool.store.ensureReady();
    return [
      for (final lang in VoiceLanguage.values)
        for (final v in pool._choices(engine, lang)) v.voice,
    ];
  }

  @override
  Future<bool> supports(VoiceLanguage language) async {
    await pool.store.ensureReady();
    return pool._choices(engine, language).isNotEmpty;
  }

  @override
  Future<void> speak({
    required String text,
    required VoiceLanguage language,
    required VoiceStyle style,
    WordBoundary? onWord,
  }) {
    final next = _next;
    _next = null;
    final start = _start;
    _start = null;
    return pool.speak(
      engine,
      (text: text, language: language, style: style),
      next,
      start,
    );
  }

  @override
  Future<void> stop() => pool.stop();
  @override
  Future<void> dispose() async {
    if (engine == null) await pool.dispose();
  }
}
