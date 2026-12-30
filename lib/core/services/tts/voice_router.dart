import 'dart:async';

import 'package:flutter/foundation.dart';

import 'voice_provider.dart';

/// Ordered, per-language routing. A provider can fail in Persian while still
/// serving English. An unavailable engine won't delay every sentence.
class VoiceRouter implements VoiceProvider, SpeechLookahead, SpeechStart {
  void Function()? _start;
  @override
  void onNextStart(void Function() callback) => _start = callback;

  VoiceRouter({
    required VoiceProvider native,
    VoiceProvider? cached,
    VoiceProvider? primary,
    VoiceProvider? secondary,
    DateTime Function()? now,
  }) : _cached = cached,
       _providers = [?cached, ?primary, ?secondary, native],
       _now = now ?? DateTime.now;

  void _trace(String event, VoiceProvider provider, VoiceLanguage language) {
    if (!const bool.fromEnvironment('LEXICON_AUDIO_QA')) return;
    final route = provider == _cached
        ? 'cache'
        : provider == _providers.last
        ? 'native'
        : provider.id;
    debugPrint('BooksQA $event $route ${language.code}');
  }

  final List<VoiceProvider> _providers;
  final VoiceProvider? _cached;
  final _owner = <String, VoiceProvider>{};
  SpeechRequest? _next;

  @override
  void nextPhrase(SpeechRequest? request) => _next = request;

  VoiceCapabilities capabilitiesFor(Voice? voice, VoiceLanguage language) {
    final owner = _owner[voice?.id];
    if (owner != null) return owner.capabilities;
    for (final provider in _providers) {
      if (provider != _cached &&
          _catalog[provider]?.any((v) => language.matches(v.locale)) == true) {
        return provider.capabilities;
      }
    }
    return capabilities;
  }

  final _catalog = <VoiceProvider, List<Voice>>{};

  Iterable<VoiceProvider> _ordered(VoiceStyle style) sync* {
    final preferred = _owner[style.id];
    if (_cached != null) yield _cached;
    if (preferred != null && preferred != _cached) yield preferred;
    for (final provider in _providers) {
      if (provider != preferred && provider != _cached) yield provider;
    }
  }

  final DateTime Function() _now;
  final _retry = <(VoiceProvider, VoiceLanguage), DateTime>{};
  static const _cooldown = Duration(seconds: 45);
  static const _probe = Duration(seconds: 7);
  VoiceProvider? _active;
  VoiceProvider? _warming;
  int _revision = 0;
  bool _disposed = false;
  Future<void> _draining = Future.value();

  @override
  String get id => 'automatic';
  @override
  VoiceCapabilities get capabilities => _providers.last.capabilities;

  @override
  Future<List<Voice>> voices({bool refresh = false}) async {
    if (_disposed) return [];
    if (refresh) _retry.clear();
    final choices = <String, Voice>{};
    final catalogs = <VoiceProvider, List<Voice>>{};
    final owners = <String, VoiceProvider>{};
    for (final provider in _providers) {
      try {
        final available = await provider
            .voices(refresh: refresh)
            .timeout(_probe);
        catalogs[provider] = available;
        for (final voice in available) {
          owners.putIfAbsent(voice.id, () => provider);
          choices.putIfAbsent(voice.id, () => voice);
        }
      } catch (_) {
        // A broken voice catalog cannot hide the remaining providers.
      }
    }
    if (!_disposed) {
      _owner
        ..clear()
        ..addAll(owners);
      _catalog
        ..clear()
        ..addAll(catalogs);
    }
    return choices.values.toList();
  }

  bool _cooling(VoiceProvider provider, VoiceLanguage language) =>
      _retry[(provider, language)]?.isAfter(_now()) ?? false;

  Future<bool> _ready(VoiceProvider provider, VoiceLanguage language) async {
    if (_disposed || _cooling(provider, language)) return false;
    try {
      if (await provider.supports(language).timeout(_probe)) return true;
    } catch (_) {
      // A timed-out probe is treated like an unavailable language.
    }
    // Pack state is local and may change while the settings page is closed.
    if (provider == _providers.last) {
      _retry[(provider, language)] = _now().add(_cooldown);
    }
    return false;
  }

  @override
  Future<bool> supports(VoiceLanguage language) async {
    for (final provider in _providers) {
      if (await _ready(provider, language)) return true;
    }
    return false;
  }

  void _check(int ticket) {
    if (_disposed || ticket != _revision) throw VoiceFailure.cancelled;
  }

  Future<void> _drain() {
    final active = _active;
    _active = null;
    if (active == null) return _draining;
    return _draining = _draining.catchError((Object _) {}).then((_) async {
      try {
        await active.stop().timeout(const Duration(seconds: 3));
      } catch (_) {
        // Retry stopping that engine before accepting another request.
        _active = active;
        throw VoiceFailure.failed;
      }
    });
  }

  @override
  Future<void> speak({
    required String text,
    required VoiceLanguage language,
    required VoiceStyle style,
    WordBoundary? onWord,
  }) async {
    if (text.trim().isEmpty) return;
    final ticket = ++_revision;
    final next = _next;
    final onStart = _start;
    _start = null;
    var attempted = false;
    _next = null;
    await _drain();
    // Reopened books may have a saved voice before the settings page opens.
    if (style.id != null && !_owner.containsKey(style.id) && _catalog.isEmpty) {
      await voices();
    }
    for (final provider in _ordered(style)) {
      _check(ticket);
      if (!await _ready(provider, language)) continue;
      _check(ticket);
      _active = provider;
      if (provider case final SpeechLookahead queue) queue.nextPhrase(next);
      var started = false;
      void began() {
        if (started || _revision != ticket || !identical(provider, _active)) {
          return;
        }
        started = true;
        _trace('started', provider, language);
        onStart?.call();
      }

      if (provider case final SpeechStart signal) signal.onNextStart(began);
      try {
        await provider
            .speak(
              text: text,
              language: language,
              style: style,
              onWord: (a, b) {
                if (_revision != ticket || !identical(provider, _active)) {
                  return;
                }
                began();
                onWord?.call(a, b);
              },
            )
            .timeout(Duration(seconds: 22 + text.length ~/ 3));
        _check(ticket);
        began();
        // A generated voice can still be preparing the following phrase
        // during the gap between two otherwise completed utterances.
        _warming = provider is SpeechLookahead && next != null
            ? provider
            : null;
        _active = null;
        return;
      } catch (error) {
        _check(ticket);
        await _drain();
        if (error == VoiceFailure.cancelled || error == VoiceFailure.disabled) {
          rethrow;
        }
        if (started || error == VoiceFailure.interrupted) {
          _trace('interrupted', provider, language);
          throw VoiceFailure.interrupted;
        }
        if (provider != _cached) {
          attempted = true;
          _trace('fallback', provider, language);
        }
        if (error != VoiceFailure.miss) {
          _retry[(provider, language)] = _now().add(_cooldown);
        }
      }
    }
    _check(ticket);
    throw attempted ? VoiceFailure.failed : VoiceFailure.unavailable;
  }

  @override
  Future<void> stop() {
    ++_revision;
    _start = null;
    _next = null;
    _active ??= _warming;
    _warming = null;
    return _drain();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    try {
      await stop();
    } finally {
      await Future.wait(_providers.map((engine) => engine.dispose()));
    }
  }
}
