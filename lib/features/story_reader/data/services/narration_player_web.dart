import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'narration_player.dart';

/// Web narration player backed by a plain HTML `<audio>` element.
///
/// Why not `audioplayers`? `audioplayers_web` attaches the element to WebAudio
/// (`createMediaElementSource`), which sets `crossOrigin="anonymous"`. Story
/// MP3 hosts (lidastories.net, gitlab.com raw) do not send
/// `Access-Control-Allow-Origin`, so the browser refuses to play them and Web
/// Audio outputs silence. A plain `<audio>` element without `crossOrigin`
/// streams cross-origin MP3s directly.
class HtmlAudioNarrationPlayer implements NarrationPlayer, ClipPlayback {
  HtmlAudioNarrationPlayer() {
    _el = web.HTMLAudioElement()..preload = 'auto';
    // Keep the element in the document (hidden) for iOS/Safari compatibility.
    _el.style.display = 'none';
    web.document.body?.appendChild(_el);
    _attachListeners();
  }

  late final web.HTMLAudioElement _el;
  double _rate = 1.0;
  bool _hasSource = false;
  String? _objectUrl;
  Timer? _clock;

  void _releaseClip() {
    _clock?.cancel();
    if (_objectUrl != null) {
      _el.removeAttribute('src');
      _el.load();
      web.URL.revokeObjectURL(_objectUrl!);
      _objectUrl = null;
    }
  }

  @override
  Future<void> playClip(Uint8List bytes, Duration position, double rate) async {
    await stop();
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: 'audio/mpeg'),
    );
    final url = _objectUrl = web.URL.createObjectURL(blob);
    _rate = rate;
    _el.src = url;
    _el.playbackRate = rate;
    _el.load();
    if (position > Duration.zero) {
      _el.currentTime = position.inMilliseconds / 1000;
    }
    await _el.play().toDart.timeout(const Duration(seconds: 20));
    if (url != _objectUrl) return;
    _hasSource = true;
    _clock = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!_el.paused && !_position.isClosed) _position.add(_positionValue);
    });
  }

  final _position = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  final _complete = StreamController<void>.broadcast();
  final _playing = StreamController<bool>.broadcast();

  Duration get _positionValue =>
      Duration(milliseconds: (safeFinite(_el.currentTime) * 1000).round());

  static double safeFinite(double v) => v.isFinite ? v : 0;

  void _attachListeners() {
    _el.addEventListener(
      'timeupdate',
      ((web.Event _) {
        if (!_position.isClosed) _position.add(_positionValue);
      }).toJS,
    );
    for (final type in ['loadedmetadata', 'durationchange']) {
      _el.addEventListener(
        type,
        ((web.Event _) {
          final d = _el.duration;
          if (d.isFinite && !_duration.isClosed) {
            _duration.add(Duration(milliseconds: (d * 1000).round()));
          }
        }).toJS,
      );
    }
    _el.addEventListener(
      'ended',
      ((web.Event _) {
        if (!_el.ended) return;
        _clock?.cancel();
        if (!_complete.isClosed) _complete.add(null);
      }).toJS,
    );
    _el.addEventListener(
      'play',
      ((web.Event _) {
        if (!_playing.isClosed) _playing.add(true);
      }).toJS,
    );
    _el.addEventListener(
      'pause',
      ((web.Event _) {
        // The HTML media specification dispatches pause before ended.
        // A late event from a retired source must not pause the next clip.
        if (!_el.ended && _el.paused && !_playing.isClosed) _playing.add(false);
      }).toJS,
    );
  }

  Future<void> _startSource(String url) async {
    final el = _el;
    el.pause();
    el.src = url;
    el.playbackRate = _rate;
    el.load();
    try {
      await el.play().toDart.timeout(const Duration(seconds: 25));
      _hasSource = true;
    } catch (e) {
      // Rapid tap-to-skip interrupts play(); that is not a playback failure.
      final msg = e.toString();
      if (msg.contains('interrupted') || msg.contains('AbortError')) return;
      rethrow;
    }
  }

  @override
  Stream<Duration> get onPosition => _position.stream;

  @override
  Stream<Duration?> get onDuration => _duration.stream;

  @override
  Stream<void> get onComplete => _complete.stream;

  @override
  Stream<bool> get onPlaying => _playing.stream;

  @override
  Future<void> playAsset(String assetKey) =>
      _startSource(Uri.base.resolve('assets/$assetKey').toString());

  @override
  Future<void> playFile(String path) async {
    throw UnsupportedError('Local file playback is not supported on web.');
  }

  @override
  Future<void> playUrl(String url) => _startSource(url);

  @override
  Future<void> pause() async => _el.pause();

  @override
  Future<void> resume() async {
    // Must throw when nothing is loaded so the cubit falls back to playSection.
    if (!_hasSource) {
      throw StateError('No narration track loaded');
    }
    await _el.play().toDart;
  }

  @override
  Future<void> stop() async {
    _el.pause();
    _hasSource = false;
    _releaseClip();
    try {
      _el.currentTime = 0;
    } catch (_) {}
  }

  @override
  Future<void> seek(Duration position) async {
    _el.currentTime = position.inMilliseconds / 1000;
  }

  @override
  Future<void> setPlaybackRate(double rate) async {
    _rate = rate;
    _el.playbackRate = rate;
  }

  @override
  Future<void> dispose() async {
    _releaseClip();
    try {
      _el.pause();
      _el.removeAttribute('src');
      _el.remove();
    } catch (_) {}
    await Future.wait([
      _position.close(),
      _duration.close(),
      _complete.close(),
      _playing.close(),
    ]);
  }
}

/// Creates a stream-capable [NarrationPlayer] on web.
NarrationPlayer createPlatformNarrationPlayer() => HtmlAudioNarrationPlayer();

web.HTMLAudioElement? _wordPlayer;

/// Plays a single pronunciation MP3 URL on web without CORS restrictions.
/// Returns false when the element fails to start so callers can use TTS.
Future<bool> playWebUrlAudio(String url) async {
  try {
    final el = _wordPlayer ??= (web.HTMLAudioElement()..preload = 'auto');
    if (el.parentElement == null) {
      el.style.display = 'none';
      web.document.body?.appendChild(el);
    }
    el.pause();
    el.src = url;
    el.load();
    await el.play().toDart.timeout(const Duration(seconds: 15));
    return true;
  } catch (_) {
    return false;
  }
}
