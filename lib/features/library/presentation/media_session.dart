import 'dart:async';

import 'package:audio_service/audio_service.dart' as media;
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/utils/app_logger.dart';
import '../data/media_art.dart'
    if (dart.library.js_interop) '../data/media_art_web.dart';
import '../domain/library_item.dart';
import 'cubit/playback_cubit.dart';
import 'cubit/playback_state.dart';
import 'media_controls.dart';
import 'widgets/edition_cover.dart';

/// Publishes the same queue used by the reader and mini player.
class LibraryMediaSession extends media.BaseAudioHandler
    with WidgetsBindingObserver {
  LibraryMediaSession(
    this.game, {
    required this.labels,
    required this.junior,
    MediaArt? art,
    AudioSession? focus,
  }) : _art = art ?? MediaArt(),
       _session = focus;

  final AudioService game;
  final AppLocalizations Function() labels;
  final bool Function() junior;
  final MediaArt _art;
  final _subscriptions = <StreamSubscription<dynamic>>[];
  AudioSession? _session;
  PlaybackCubit? _player;
  bool _active = false;
  Future<void> _focus = Future.value();
  Future<void>? _ready;
  int _focusRequest = 0;
  String? _asset;
  Uri? _cover;
  int _coverRequest = 0;

  static const config = media.AudioServiceConfig(
    androidNotificationChannelId: 'com.lexiconrealms.lexicon_realms.reader',
    androidNotificationChannelName: 'Books & Stories',
    androidNotificationIcon: 'drawable/ic_reading',
    notificationColor: Color(0xFF19766F),
    androidResumeOnClick: false,
    androidStopForegroundOnPause: true,
    androidNotificationOngoing: false,
    artDownscaleWidth: MediaArt.size,
    artDownscaleHeight: MediaArt.size,
    fastForwardInterval: PlaybackCubit.jumpInterval,
    rewindInterval: PlaybackCubit.jumpInterval,
  );

  bool get _native =>
      !kIsWeb &&
      [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ].contains(defaultTargetPlatform);

  Future<void> connect(PlaybackCubit player) async {
    if (_player != null) return;
    _player = player;
    WidgetsBinding.instance.addObserver(this);
    _subscriptions.add(
      player.stream
          .distinct(
            (a, b) =>
                a.title == b.title &&
                a.index == b.index &&
                a.mode == b.mode &&
                a.status == b.status &&
                a.unit == b.unit &&
                a.rate == b.rate,
          )
          .listen((_) => refresh()),
    );
    player.positionMs.addListener(_positionChanged);
    _ready = _bindFocus();
    if (!kIsWeb && !_native) return await _ready;
    try {
      await media.AudioService.init(builder: () => this, config: config);
    } catch (e, st) {
      AppLogger.error(
        'System media controls unavailable',
        error: e,
        stackTrace: st,
      );
    }
    await _ready;
  }

  Future<void> _bindFocus() async {
    if (!_native && _session == null) return;
    try {
      final session = _session ?? await AudioSession.instance;
      if (_player == null) return;
      _session = session;
      _subscriptions.add(
        session.becomingNoisyEventStream.listen((_) => unawaited(pause())),
      );
      _subscriptions.add(
        session.interruptionEventStream.listen((e) {
          if (e.begin) unawaited(pause());
        }),
      );
    } catch (e, st) {
      AppLogger.error(
        'Audio interruption events unavailable',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Serialize focus changes independently of playback. A late focus grant
  /// after Stop must be released before ambient audio is allowed back.
  Future<bool> activate() async {
    final request = ++_focusRequest;
    _active = true;
    var granted = false;
    await (_focus = _focus.then((_) async {
      if (request != _focusRequest) return;
      await game.blockMusic(MusicBlock.narration, blocked: true);
      await _ready;
      if (request != _focusRequest) return;
      final session = _session;
      if (session == null) {
        granted = true;
        return;
      }
      try {
        await session.configure(const AudioSessionConfiguration.speech());
        if (request == _focusRequest) granted = await session.setActive(true);
      } catch (_) {
        granted = false;
      }
    }));
    return granted && request == _focusRequest;
  }

  Future<void> _release() {
    if (!_active) return _focus;
    _active = false;
    ++_focusRequest;
    // Keep game music blocked until the retiring output has actually stopped.
    final stopped = _player?.pendingStop;
    return _focus = _focus.then((_) async {
      await stopped;
      try {
        await _session?.setActive(false);
      } catch (_) {}
      if (!_active) await game.blockMusic(MusicBlock.narration, blocked: false);
    });
  }

  void _positionChanged() {
    final player = _player;
    if (player == null || player.state.title == null || player.state.speaking) {
      return;
    }
    final previous = playbackState.value;
    final now = player.elapsedMs;
    // The OS extrapolates between updates. Correct discontinuities and
    // promptly expose rewind once the first frame has actually played.
    if (!player.state.playing ||
        previous.updatePosition == Duration.zero ||
        (now - previous.position.inMilliseconds).abs() >= 500) {
      refresh();
    }
  }

  Future<void> _loadCover(String asset, int request) async {
    try {
      final uri = await _art.resolve(asset);
      if (request != _coverRequest || _player?.state.title == null) return;
      _cover = uri;
      refresh();
    } catch (error) {
      AppLogger.info('Media art unavailable: ${error.runtimeType}');
    }
  }

  void _clear() {
    ++_coverRequest;
    _asset = null;
    _cover = null;
    if (mediaItem.value != null) mediaItem.add(null);
    if (playbackState.value.processingState !=
        media.AudioProcessingState.idle) {
      playbackState.add(media.PlaybackState());
    }
    unawaited(_release());
  }

  void refresh() {
    final player = _player;
    if (player == null) return;
    final state = player.state;
    final item = state.title?.item;
    if (item == null ||
        state.status == PlayerStatus.complete ||
        state.status == PlayerStatus.failed) {
      _clear();
      return;
    }
    final l = labels();
    final asset =
        item.edition?.illustration(1) ?? editionScene(item, junior: junior());
    if (_asset != asset) {
      _asset = asset;
      _cover = null;
      unawaited(_loadCover(asset, ++_coverRequest));
    }
    _metadata(player, item, l);
    playbackState.add(systemControls(player, l));
  }

  void _metadata(PlaybackCubit player, LibraryItem item, AppLocalizations l) {
    final state = player.state;
    final part = state.part!;
    final id = '${item.uid}/${part.number}/${state.mode.name}';
    final section = item.story != null
        ? l.librarySection(part.number + 1)
        : l.booksChapterLabel(part.number);
    final detail = [
      section,
      if (part.title?.trim().isNotEmpty == true && part.title != section)
        part.title!,
      if (state.speaking && state.unitCount > 0)
        '${l.librarySentence(state.unit + 1)} / ${state.unitCount}',
    ].join(' · ');
    final duration = player.totalMs > 0 ? player.totalMs : player.durationMs;
    final previous = mediaItem.value;
    if (previous?.id == id &&
        previous?.artUri == _cover &&
        previous?.album == detail &&
        previous?.duration?.inMilliseconds ==
            (duration > 0 ? duration : null)) {
      return;
    }
    final subtitle = [
      detail,
      if (item.author.isNotEmpty) '\u2068${item.author}\u2069',
    ].join('   ·   ');
    mediaItem.add(
      media.MediaItem(
        id: id,
        title: item.title,
        artist: item.author,
        album: detail,
        displayTitle: item.title,
        displaySubtitle: subtitle,
        artUri: _cover,
        duration: duration > 0 ? Duration(milliseconds: duration) : null,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final player = _player;
    if (player == null) return;
    if (state != AppLifecycleState.resumed) {
      unawaited(player.flush());
    } else if (player.state.sleepUntil?.isBefore(DateTime.now()) ?? false) {
      player.expireTimer();
    }
  }

  PlaybackCubit? get _current {
    final player = _player;
    if (player == null ||
        player.isClosed ||
        player.state.title == null ||
        player.state.status == PlayerStatus.failed ||
        player.state.status == PlayerStatus.complete) {
      return null;
    }
    return player;
  }

  @override
  Future<void> play() async {
    final player = _current;
    if (player != null && !player.state.playing && !player.state.busy) {
      await player.toggle();
    }
  }

  @override
  Future<void> pause() async => _current?.pause();
  @override
  Future<void> stop() async {
    await _player?.dismiss();
    await _focus;
  }

  @override
  Future<void> onNotificationDeleted() => stop();
  @override
  Future<void> onTaskRemoved() async {
    final player = _current;
    if (player == null) return;
    if (player.state.playing || player.state.busy) {
      await player.flush();
    } else {
      await stop();
    }
  }

  Future<void> _jump(int direction) async {
    final player = _current;
    if (player != null && player.canJump(direction)) {
      await player.jump(direction);
    }
  }

  @override
  Future<void> rewind() => _jump(-1);
  @override
  Future<void> fastForward() => _jump(1);
  Future<void> _move(int direction) async {
    final player = _current;
    if (player != null && !player.state.busy) {
      await player.move(direction, preservePause: true);
    }
  }

  @override
  Future<void> skipToNext() => _move(1);
  @override
  Future<void> skipToPrevious() => _move(-1);
  @override
  Future<void> seek(Duration position) async {
    final player = _current;
    if (player == null || !player.canSeek) return;
    await player.seekAcross(position.inMilliseconds);
    refresh();
  }

  @override
  Future<void> setSpeed(double speed) async {
    final player = _current;
    if (player != null &&
        speed.isFinite &&
        !player.state.busy &&
        !player.state.speaking) {
      await player.speed(speed);
    }
  }

  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    _player?.positionMs.removeListener(_positionChanged);
    _player = null;
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _clear();
    await _focus;
  }
}
