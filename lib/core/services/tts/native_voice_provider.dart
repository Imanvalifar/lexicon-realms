import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'browser_voice_stub.dart'
    if (dart.library.js_interop) 'browser_voice_web.dart';
import 'voice_provider.dart';

class NativeVoiceProvider implements VoiceProvider, SpeechStart {
  void Function()? _start;
  @override
  void onNextStart(void Function() callback) => _start = callback;

  NativeVoiceProvider({FlutterTts? engine}) : _engine = engine ?? FlutterTts();
  final FlutterTts _engine;
  int _generation = 0;
  Completer<void>? _cancel;
  Future<List<Voice>>? _pending;
  List<Voice>? _cached;
  String? _androidEngine;
  static const _probe = Duration(seconds: 2);
  bool _disposed = false;
  final _system = <VoiceLanguage, bool>{};
  @override
  String get id => 'device';
  bool get _supported =>
      kIsWeb ||
      {
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }.contains(defaultTargetPlatform);
  bool get _apple =>
      !kIsWeb &&
      {
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }.contains(defaultTargetPlatform);
  @override
  VoiceCapabilities get capabilities => VoiceCapabilities(
    selection: _supported,
    rate: _supported,
    pitch: kIsWeb || _apple || defaultTargetPlatform == TargetPlatform.android,
    boundaries:
        kIsWeb || _apple || defaultTargetPlatform == TargetPlatform.android,
  );

  static List<Voice> parseVoices(Iterable<dynamic> data) {
    final result = <String, Voice>{};
    for (final entry in data.whereType<Map>()) {
      final name = entry['name']?.toString().trim() ?? '';
      final locale = entry['locale']?.toString().trim() ?? '';
      if (name.isEmpty || !VoiceLanguage.values.any((l) => l.matches(locale))) {
        continue;
      }
      final features = entry['features']?.toString().split('\t') ?? const [];
      if (features.contains('notInstalled')) continue;
      final network = entry['network_required']?.toString();
      final key = 'device|$locale|${entry['identifier'] ?? name}';
      result[key] = Voice(
        id: key,
        name: name,
        locale: locale,
        requiresNetwork: switch (network) {
          'true' || '1' => true,
          'false' || '0' => false,
          _ => null,
        },
      );
    }
    return result.values.toList()..sort(
      (a, b) => a.locale == b.locale
          ? a.name.compareTo(b.name)
          : a.locale.compareTo(b.locale),
    );
  }

  @override
  Future<List<Voice>> voices({bool refresh = false}) async {
    if (!_supported || _disposed) return const [];
    if (refresh) {
      // A request made before returning from system setup may still be pending.
      await _pending;
      if (_disposed) return const [];
      _cached = null;
      _system.clear();
    }
    if (_cached != null) return _cached!;
    return _pending ??= _read().whenComplete(() => _pending = null);
  }

  Future<List<Voice>> _read() async {
    try {
      final android =
          !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
      if (android) {
        final selected = await _engine.getDefaultEngine.timeout(_probe);
        if (selected is String && selected.isNotEmpty) {
          if (_androidEngine != null && _androidEngine != selected) {
            // The plugin keeps a connection to the old service across resumes.
            await _engine.setEngine(selected).timeout(_probe);
          }
          _androidEngine = selected;
        }
      }
      final raw = await _engine.getVoices.timeout(const Duration(seconds: 6));
      final entries = raw is Iterable ? parseVoices(raw) : <Voice>[];
      // Do not send reading text to a network-backed Android voice.
      if (kIsWeb) {
        entries.removeWhere((v) => !isLocalBrowserVoice(v.name, v.locale));
      } else if (android) {
        entries.removeWhere((v) => v.requiresNetwork != false);
        // Some OEMs return an empty language list even with working voices.
        // Never promote a language without an installed, local voice.
        try {
          final languages = await _engine.getLanguages.timeout(_probe);
          if (languages is Iterable && languages.isNotEmpty) {
            final supported = languages.whereType<String>().toList();
            for (final lang in VoiceLanguage.values) {
              if (!supported.any(lang.matches) &&
                  entries.any((v) => lang.matches(v.locale))) {
                final locale = entries
                    .firstWhere((v) => lang.matches(v.locale))
                    .locale;
                final available = await _engine
                    .isLanguageAvailable(locale)
                    .timeout(_probe);
                if (available == false || available == 0) {
                  entries.removeWhere((v) => lang.matches(v.locale));
                }
              }
            }
          }
        } catch (_) {
          // setLanguage and setVoice still check the exact selection at playback.
        }
      } else {
        entries.removeWhere((v) => v.requiresNetwork == true);
      }
      _cached = entries;
      return entries;
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> supports(VoiceLanguage language) async {
    if (!_supported || _disposed) return false;
    if ((await voices()).any((v) => language.matches(v.locale))) return true;
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.android) return false;
    if (_system.containsKey(language)) return _system[language]!;
    try {
      final result = await _engine
          .isLanguageAvailable(language.locale)
          .timeout(const Duration(seconds: 4));
      return _system[language] = result == true || result == 1;
    } catch (_) {
      return false;
    }
  }

  void _check(int generation) {
    if (generation != _generation || _disposed) throw VoiceFailure.cancelled;
  }

  @override
  Future<void> speak({
    required String text,
    required VoiceLanguage language,
    required VoiceStyle style,
    WordBoundary? onWord,
  }) async {
    if (text.trim().isEmpty) return;
    if (!_supported || _disposed) throw VoiceFailure.unavailable;
    final generation = ++_generation;
    final start = _start;
    _start = null;
    await _interrupt();
    _check(generation);
    final cancel = _cancel = Completer<void>();
    try {
      final list = (await voices()).where(
        (voice) => language.matches(voice.locale),
      );
      _check(generation);
      final chosen = style.id == null
          ? null
          : list.where((v) => v.id == style.id).firstOrNull;
      final voice =
          chosen ??
          list.where((v) => v.locale == language.locale).firstOrNull ??
          list.firstOrNull;
      if (list.isEmpty && !await supports(language)) {
        throw VoiceFailure.unavailable;
      }
      _check(generation);
      final locale =
          voice?.locale ??
          list.where((v) => v.locale == language.locale).firstOrNull?.locale ??
          list.firstOrNull?.locale ??
          language.locale;
      final engine = _engine;
      await engine.awaitSpeakCompletion(true);
      _check(generation);
      if (_apple && voice == null) await engine.clearVoice();
      final selected = await engine.setLanguage(locale);
      _check(generation);
      if (selected == false || selected == 0) throw VoiceFailure.unavailable;
      if (voice != null) {
        if (kIsWeb && !isLocalBrowserVoice(voice.name, voice.locale)) {
          _cached = null;
          throw VoiceFailure.missing;
        }
        final result = await engine.setVoice({
          'name': voice.name,
          'locale': voice.locale,
          if (_apple && voice.id.split('|').last != voice.name)
            'identifier': voice.id.split('|').last,
        });
        if (result == false || result == 0) throw VoiceFailure.missing;
      }
      _check(generation);
      if (capabilities.rate) {
        await engine.setSpeechRate((style.rate * .45).clamp(.1, 1.0));
      }
      _check(generation);
      if (capabilities.pitch) await engine.setPitch(style.pitch.clamp(.5, 2.0));
      _check(generation);
      engine.setProgressHandler((current, start, end, word) {
        if (generation == _generation &&
            current == text &&
            start >= 0 &&
            end <= text.length &&
            end > start &&
            text.substring(start, end).trim() == word.trim()) {
          onWord?.call(start, end);
        }
      });
      engine.setStartHandler(() {
        if (generation == _generation) start?.call();
      });
      final completion = engine.speak(text).then<void>((value) {
        if (value == false || value == 0) throw VoiceFailure.failed;
      });
      await Future.any([completion, cancel.future])
          .timeout(Duration(seconds: 20 + text.length ~/ 3));
      _check(generation);
    } on VoiceFailure {
      rethrow;
    } catch (_) {
      _check(generation);
      await _interrupt();
      throw VoiceFailure.failed;
    } finally {
      if (identical(_cancel, cancel)) {
        _cancel = null;
        _engine.setProgressHandler((_, _, _, _) {});
      }
    }
  }

  Future<void> _interrupt() async {
    final pending = _cancel;
    if (pending == null) return;
    _cancel = null;
    if (!pending.isCompleted) pending.complete();
    try {
      await _engine.stop().timeout(const Duration(seconds: 2));
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    _generation++;
    await _interrupt();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await stop();
  }
}
