import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/tts/voice_provider.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/recording_transport.dart';
import '../../domain/download_control.dart';
import '../../domain/listening_title.dart';
import '../../domain/reader_preferences.dart';
import '../../domain/reading_position.dart';
import 'playback_state.dart';

/// One app-scoped session owns narration. Generation checks isolate slow
/// source loads, interruptions, saved cursors and language changes.
class PlaybackCubit extends Cubit<PlaybackState> {
  PlaybackCubit({
    required RecordingTransport transport,
    VoiceProvider? voice,
    ProgressStore? progress,
    ReaderPreferences Function()? preferences,
    bool Function()? enabled,
    Future<bool> Function()? activate,
  }) : _transport = transport,
       _voice = voice,
       _progress = progress,
       _preferences = preferences,
       _enabled = enabled,
       _activate = activate,
       super(const PlaybackState());

  final RecordingTransport _transport;
  final VoiceProvider? _voice;
  final ProgressStore? _progress;
  final ReaderPreferences Function()? _preferences;
  final bool Function()? _enabled;
  final Future<bool> Function()? _activate;
  ReaderPreferences get _prefs =>
      _preferences?.call() ?? const ReaderPreferences();
  final positionMs = ValueNotifier<int>(0);
  int get durationMs => state.speaking ? 0 : state.part?.durationMs ?? 0;
  int _version = 0;
  // A tap on Listen can also be waiting on a text download or a catalog
  // lookup, before it reaches open(). Stop invalidates those requests too.
  int _selection = 0;
  int beginSelection() => ++_selection;
  bool selectionIsCurrent(int id) => !_closing && !isClosed && id == _selection;

  bool get _lastPart => state.index == (state.title?.parts.length ?? 0) - 1;
  int _seekRequest = 0;
  Future<void> _seeking = Future.value();
  static const jumpInterval = Duration(seconds: 15);
  bool get canSeek =>
      !state.speaking &&
      totalMs > 0 &&
      (state.status == PlayerStatus.playing ||
          state.status == PlayerStatus.paused);
  int? _adjacentUnit(int direction) {
    if (direction != -1 && direction != 1) return null;
    for (
      var i = state.unit + direction;
      i >= 0 && i < _units.length;
      i += direction
    ) {
      if (!_skipped.contains(_units[i].language)) return i;
    }
    return null;
  }

  bool canJump(int direction) {
    if (state.busy || state.title == null) return false;
    if (state.speaking) {
      return (state.playing || state.status == PlayerStatus.paused) &&
          _adjacentUnit(direction) != null;
    }
    return canSeek && (direction < 0 ? elapsedMs > 0 : elapsedMs < totalMs);
  }

  bool _closing = false;
  bool _auto = true;
  final _skipped = <VoiceLanguage>{};
  PlaybackIssue? _notice;
  bool _repeatPart = false;
  bool get repeating => _repeatPart;
  void repeatPart(bool value) {
    _repeatPart = value;
  }

  List<Utterance> _units = const [];
  Timer? _sleep;
  Timer? _stall;
  Timer? _gap;
  Completer<void>? _gapDone;
  Future<void> _writes = Future.value();
  Future<void> _stopping = Future.value();
  Future<void> get pendingStop => _stopping;
  final _lastSave = Stopwatch()..start();

  bool _current(int generation) =>
      !_closing && !isClosed && generation == _version;
  ReadingPosition? get checkpoint {
    final part = state.part;
    if (part == null) return null;
    return ReadingPosition(
      uid: state.uid!,
      activity: Activity.listen,
      part: part.number,
      mode: state.mode,
      milliseconds: positionMs.value,
      durationMs: durationMs,
      sentence: state.unit,
      scroll: state.unitCount > 0 ? state.unit / state.unitCount : 0,
      completed: state.status == PlayerStatus.complete && _lastPart,
    );
  }

  Future<void> flush() {
    final value = checkpoint;
    if (value == null ||
        (state.status == PlayerStatus.loading && state.unitCount == 0) ||
        state.status == PlayerStatus.failed) {
      return _writes;
    }
    _lastSave.reset();
    _writes = _writes.then((_) async => _progress?.save(value)).catchError((
      Object _,
    ) {
      if (!isClosed && !_closing && value.uid == state.uid) {
        emit(state.copyWith(issue: PlaybackIssue.storage));
      }
    });
    return _writes;
  }

  DownloadControl? _ahead;
  ListeningPart? _preparing;

  void _cancelAhead() {
    _ahead?.cancel();
    _ahead = null;
    _preparing = null;
  }

  Future<void> _prepareNext() async {
    if (!_auto || !canMove(1) || state.sleepAtEnd || _repeatPart) return;
    final next = state.title!.parts[state.index + 1];
    final prepare = next.prepareAudio;
    if (prepare == null || identical(_preparing, next)) return;
    _cancelAhead();
    final control = _ahead = DownloadControl();
    _preparing = next;
    try {
      await prepare(control);
    } catch (_) {
      // A foreground request always gets an independent retry.
    } finally {
      if (identical(_ahead, control)) {
        _ahead = null;
        _preparing = null;
      }
    }
  }

  Future<void> _stop() {
    _stall?.cancel();
    _seekRequest++;
    _gap?.cancel();
    if (_gapDone?.isCompleted == false) _gapDone!.complete();
    final speaking = state.speaking;
    return _stopping = _stopping
        .then((_) async {
          await _transport.stop();
          if (speaking) await _voice?.stop();
        })
        .catchError((Object _) {});
  }

  Future<void> open(
    ListeningTitle title, {
    int? part,
    ReadingPosition? resume,
    NarrationMode? mode,
    bool restore = true,
    bool autoAdvance = true,
    bool startPaused = false,
    double? rate,
    PlaybackIssue? notice,
  }) async {
    if (_closing || isClosed || title.parts.isEmpty) return;
    final version = ++_version;
    if (part == null ||
        !identical(state.title, title) ||
        _preparing?.number != part ||
        mode != NarrationMode.recording) {
      _cancelAhead();
    }
    if (state.uid != title.item.uid) {
      clearTimer();
      _repeatPart = false;
    }
    _skipped.clear();
    _notice = null;
    final draining = Future.wait([flush(), _stop()]);
    // A paused sentence or unloaded chapter needs a fresh source. Make
    // Play immediately interruptible even while the old source drains.
    if (!startPaused &&
        state.status == PlayerStatus.paused &&
        identical(state.title, title)) {
      emit(state.copyWith(status: PlayerStatus.loading, clearWord: true));
    }
    await draining;
    if (!_current(version)) return;
    var saved = resume;
    if (saved == null && restore && part == null) {
      try {
        saved = await _progress?.find(title.item.uid, Activity.listen);
      } catch (_) {}
    }
    if (!_current(version)) return;
    if (saved?.completed == true ||
        saved?.uid != title.item.uid ||
        saved?.activity != Activity.listen) {
      saved = null;
    }
    final index = title.indexOf(
      part ?? saved?.part ?? title.parts.first.number,
    );
    final track = title.parts[index < 0 ? 0 : index];
    final preferred = resume != null
        ? saved?.mode
        : switch (_prefs.language) {
            ReadingMode.persian when track.persian != null =>
              NarrationMode.persian,
            ReadingMode.bilingual when track.persian != null =>
              _prefs.persianFirst
                  ? NarrationMode.persianFirst
                  : NarrationMode.bilingual,
            _ =>
              saved?.mode == NarrationMode.english
                  ? NarrationMode.english
                  : null,
          };
    final chosen =
        mode ??
        (preferred != null && track.supports(preferred)
            ? preferred
            : track.supports(NarrationMode.recording)
            ? NarrationMode.recording
            : NarrationMode.english);
    final same = saved?.part == track.number && saved?.mode == chosen;
    final ms =
        same &&
            chosen == NarrationMode.recording &&
            saved!.milliseconds < track.durationMs
        ? saved.milliseconds.clamp(0, track.durationMs)
        : 0;
    final sentence = same ? saved!.sentence : 0;
    _auto = autoAdvance;
    _units = const [];
    emit(
      PlaybackState(
        title: title,
        index: index < 0 ? 0 : index,
        mode: chosen,
        issue: notice,
        status: PlayerStatus.loading,
        unit: sentence,
        rate:
            rate ??
            (chosen == NarrationMode.recording ? _prefs.recordingRate : 1.0),
        sleepUntil: state.sleepUntil,
        sleepAtEnd: state.sleepAtEnd,
      ),
    );
    positionMs.value = ms;
    if (!track.supports(chosen)) {
      return _fail(version, PlaybackIssue.unavailable);
    }
    if (startPaused && !state.speaking) {
      emit(state.copyWith(status: PlayerStatus.paused));
      await flush();
      return;
    }
    try {
      if (!startPaused && _activate != null && !await _activate()) {
        return _fail(version, PlaybackIssue.unavailable);
      }
      if (!_current(version)) return;
      if (state.speaking) {
        if (_enabled?.call() == false) throw VoiceFailure.disabled;
        if (_voice == null) throw VoiceFailure.unavailable;
        final units = await track.script(chosen);
        if (!_current(version)) return;
        if (units.isEmpty) throw VoiceFailure.unavailable;
        final languages = units.map((u) => u.language).toSet();
        if (chosen.paired && languages.length != 2) {
          _notice = PlaybackIssue.noPair;
        }
        for (final language in languages) {
          final available = await _voice.supports(language);
          if (!_current(version)) return;
          if (!available) _skip(language);
        }
        if (_skipped.length == languages.length) {
          if (chosen.paired && track.supports(NarrationMode.recording)) {
            return await open(
              title,
              part: track.number,
              mode: NarrationMode.recording,
              resume: saved,
              restore: false,
              autoAdvance: _auto,
              startPaused: startPaused,
              notice: PlaybackIssue.noPersian,
            );
          }
          throw VoiceFailure.unavailable;
        }
        _units = units;
        final start = sentence.clamp(0, units.length - 1);
        if (startPaused) {
          emit(
            state.copyWith(
              status: PlayerStatus.paused,
              unit: start,
              unitCount: units.length,
              utterance: units[start],
            ),
          );
          await flush();
        } else {
          unawaited(_speak(version, start));
        }
      } else {
        await _transport
            .start(
              track,
              position: ms,
              rate: state.rate,
              onPosition: (ms) => _tick(version, ms),
              onComplete: () => unawaited(_completed(version)),
              onPause: () {
                if (_current(version) && state.playing) {
                  _cancelAhead();
                  _stall?.cancel();
                  emit(
                    state.copyWith(
                      status: PlayerStatus.paused,
                      clearWord: true,
                    ),
                  );
                  unawaited(flush());
                }
              },
              onError: () => _fail(version, PlaybackIssue.recording),
            )
            .timeout(const Duration(seconds: 35));
        if (!_current(version)) return;
        emit(state.copyWith(status: PlayerStatus.playing));
        _watch(version);
        unawaited(_prepareNext());
        unawaited(flush());
      }
    } catch (error) {
      // No decoder started and no recording cursor would be lost.
      if (_current(version) &&
          chosen == NarrationMode.recording &&
          ms == 0 &&
          !_transport.ready &&
          _voice != null &&
          _enabled?.call() != false &&
          mode == null) {
        return open(
          title,
          part: track.number,
          mode: NarrationMode.english,
          restore: false,
          autoAdvance: autoAdvance,
        );
      }
      _fail(version, _issue(error));
    }
  }

  PlaybackIssue _issue(Object error) => switch (error) {
    VoiceFailure.disabled => PlaybackIssue.disabled,
    VoiceFailure.unavailable || VoiceFailure.missing => PlaybackIssue.noVoice,
    _ => state.speaking ? PlaybackIssue.voice : PlaybackIssue.recording,
  };
  void _fail(int version, PlaybackIssue issue) {
    if (!_current(version)) return;
    AppLogger.info('Narration failed ${state.mode.name} ${issue.name}');
    unawaited(flush());
    _version++;
    _cancelAhead();
    unawaited(_stop());
    emit(
      state.copyWith(
        status: PlayerStatus.failed,
        issue: issue,
        clearWord: true,
      ),
    );
  }

  void _skip(VoiceLanguage language) {
    _skipped.add(language);
    _notice = language == VoiceLanguage.persian
        ? PlaybackIssue.noPersian
        : PlaybackIssue.noEnglish;
  }

  Future<void> _wait(int milliseconds) async {
    if (milliseconds == 0) return;
    emit(state.copyWith(clearWord: true));
    final gap = _gapDone = Completer<void>();
    _gap = Timer(Duration(milliseconds: milliseconds), gap.complete);
    await gap.future;
  }

  Future<void> _speak(int version, int start) async {
    try {
      int? previous;
      for (var i = start; i < _units.length && _current(version); i++) {
        final phrase = _units[i];
        if (_skipped.contains(phrase.language)) continue;
        if (previous != null) {
          final samePair =
              state.mode.paired &&
              i.isOdd &&
              previous == i - 1 &&
              _units[previous].language != phrase.language;
          await _wait(samePair ? _prefs.pauseMs : _prefs.sentencePauseMs);
          if (!_current(version)) return;
        }
        if (_enabled?.call() == false) throw VoiceFailure.disabled;
        final voice = _voice!;
        final observed = voice is SpeechStart;
        emit(
          state.copyWith(
            status: observed ? PlayerStatus.loading : PlayerStatus.playing,
            unit: i,
            unitCount: _units.length,
            utterance: phrase,
            clearWord: true,
            issue: _notice,
            clearIssue: _notice == null,
          ),
        );
        void started() {
          if (!_current(version) || state.unit != i) return;
          if (state.busy) emit(state.copyWith(status: PlayerStatus.playing));
          if (i == start || _lastSave.elapsedMilliseconds > 2500) {
            unawaited(flush());
          }
        }

        if (voice case final SpeechStart signal) {
          signal.onNextStart(started);
        } else {
          started();
        }
        final style = _prefs.voice(phrase.language);
        try {
          if (_voice case final SpeechLookahead queue) {
            final next = _units.elementAtOrNull(i + 1);
            if (next != null && !_skipped.contains(next.language)) {
              final nextStyle = _prefs.voice(next.language);
              queue.nextPhrase((
                text: next.text,
                language: next.language,
                style: nextStyle.tune(
                  rate: (state.rate * nextStyle.rate).clamp(.5, 2.0),
                ),
              ));
            } else {
              queue.nextPhrase(null);
            }
          }
          await voice.speak(
            text: phrase.text,
            language: phrase.language,
            style: style.tune(rate: (state.rate * style.rate).clamp(.5, 2.0)),
            onWord: (lo, hi) {
              if (!_current(version) ||
                  state.unit != i ||
                  lo < 0 ||
                  hi > phrase.text.length ||
                  hi <= lo) {
                return;
              }
              if (phrase.language == VoiceLanguage.persian) {
                emit(
                  state.copyWith(
                    persianRange: (phrase.start + lo, phrase.start + hi),
                  ),
                );
              } else {
                final token = phrase.wordAt(lo, hi);
                emit(state.copyWith(tokenId: token, clearWord: token == null));
              }
            },
          );
          previous = i;
        } on VoiceFailure catch (error) {
          if (!_current(version)) return;
          // A partial sentence is still the retry point, even in paired mode.
          if (error == VoiceFailure.interrupted ||
              error == VoiceFailure.cancelled ||
              error == VoiceFailure.disabled ||
              !state.mode.paired) {
            rethrow;
          }
          _skip(phrase.language);
          if (_units.every((unit) => _skipped.contains(unit.language))) rethrow;
          emit(state.copyWith(issue: _notice, clearWord: true));
        }
      }
      if (_current(version)) await _completed(version);
    } catch (error) {
      if (error == VoiceFailure.cancelled && _current(version)) {
        emit(state.copyWith(status: PlayerStatus.paused, clearWord: true));
        unawaited(flush());
      } else {
        _fail(version, _issue(error));
      }
    }
  }

  void _watch(int version) {
    _stall?.cancel();
    _stall = Timer(const Duration(seconds: 4), () {
      if (!_current(version) || !state.playing) return;
      emit(state.copyWith(status: PlayerStatus.buffering));
      _stall = Timer(
        const Duration(seconds: 20),
        () => _fail(version, PlaybackIssue.recording),
      );
    });
  }

  void _tick(int version, int ms) {
    if (!_current(version) || !state.playing || ms < 0) return;
    if (state.busy && ms == positionMs.value) return;
    if (ms != positionMs.value) _watch(version);
    positionMs.value = durationMs > 0 ? ms.clamp(0, durationMs) : ms;
    final token = state.part?.tokenAt(ms);
    if (token != state.tokenId || state.busy) {
      emit(
        state.copyWith(
          status: PlayerStatus.playing,
          tokenId: token,
          clearWord: token == null,
        ),
      );
    }
    if (_lastSave.elapsedMilliseconds > 3000) unawaited(flush());
  }

  Future<void> _completed(int version) async {
    if (!_current(version)) return;
    _stall?.cancel();
    if (_repeatPart && !state.sleepAtEnd && state.playing) {
      await select(state.index);
      return;
    }
    final advance = _auto && !state.sleepAtEnd && canMove(1);
    if (state.sleepAtEnd) clearTimer();
    if (advance) {
      await _wait(_prefs.sentencePauseMs);
      if (_current(version) && state.playing) await move(1);
    } else {
      if (!canMove(1)) clearTimer();
      _version++;
      _cancelAhead();
      emit(
        state.copyWith(status: PlayerStatus.complete, unit: 0, clearWord: true),
      );
      positionMs.value = 0;
      await flush();
    }
  }

  bool canMove(int d) =>
      state.index + d >= 0 &&
      state.index + d < (state.title?.parts.length ?? 0) &&
      state.title!.parts[state.index + d].supports(state.mode);
  Future<void> move(int d, {bool preservePause = false}) async {
    if (canMove(d)) {
      await select(
        state.index + d,
        startPaused: preservePause && state.status == PlayerStatus.paused,
      );
    }
  }

  Future<void> select(int index, {bool startPaused = false}) async {
    final title = state.title;
    if (title == null || index < 0 || index >= title.parts.length) return;
    await open(
      title,
      part: title.parts[index].number,
      startPaused: startPaused,
      mode: state.mode,
      rate: state.rate,
      restore: false,
      autoAdvance: _auto,
    );
  }

  Future<void> switchMode(NarrationMode mode) async {
    if (state.title != null) {
      await open(
        state.title!,
        part: state.part!.number,
        mode: mode,
        restore: false,
      );
    }
  }

  Future<void> pause() async {
    _cancelAhead();
    if (!state.playing && !state.busy) return;
    _stall?.cancel();
    final retire =
        state.speaking ||
        state.status == PlayerStatus.loading ||
        !_transport.ready;
    if (retire) _version++;
    emit(state.copyWith(status: PlayerStatus.paused, clearWord: true));
    try {
      if (retire) {
        await _stop();
      } else {
        await _transport.pause();
      }
    } catch (_) {
      await _stop();
    }
    await flush();
  }

  Future<void> toggle() async {
    if (state.playing || state.busy) return pause();
    final title = state.title;
    if (title == null) return;
    if (state.status == PlayerStatus.complete && _lastPart && _auto) {
      return open(title, mode: state.mode, restore: false, rate: state.rate);
    }
    final version = _version;
    if (!state.speaking &&
        state.status == PlayerStatus.paused &&
        _transport.ready) {
      emit(state.copyWith(status: PlayerStatus.loading));
      try {
        if (_activate != null && !await _activate()) {
          return _fail(version, PlaybackIssue.unavailable);
        }
        if (!_current(version)) return;
        await _transport.resume();
        if (!_current(version)) return;
        emit(state.copyWith(status: PlayerStatus.playing, clearIssue: true));
        _watch(version);
        unawaited(_prepareNext());
        return;
      } catch (_) {
        if (!_current(version)) return;
      }
    }
    await open(
      title,
      part: state.part!.number,
      mode: state.mode,
      resume: checkpoint,
      rate: state.rate,
      restore: false,
      autoAdvance: _auto,
    );
  }

  Future<void> seek(int milliseconds) async {
    if (!canSeek || !_transport.ready) return;
    final version = _version;
    final request = ++_seekRequest;
    final target = milliseconds.clamp(0, durationMs);
    positionMs.value = target;
    // Coalesce scrubs. Commands for a retired source must never reach the next.
    bool current() => _current(version) && request == _seekRequest;
    await (_seeking = _seeking.then((_) async {
      if (!current()) return;
      try {
        await _transport.seek(target);
        if (!current()) return;
        positionMs.value = target;
        if (state.playing) {
          _watch(version);
          _tick(version, target);
        }
        await flush();
      } catch (_) {
        if (current()) _fail(version, PlaybackIssue.recording);
      }
    }));
  }

  /// One continuous clock only if every section has verified timing.
  int get totalMs {
    final parts = state.title?.parts;
    if (state.speaking ||
        parts == null ||
        parts.any(
          (p) => p.durationMs <= 0 || !p.supports(NarrationMode.recording),
        )) {
      return 0;
    }
    return parts.fold<int>(0, (sum, p) => sum + p.durationMs);
  }

  int get elapsedMs {
    if (state.speaking || state.title == null) return 0;
    final before = state.title!.parts
        .take(state.index)
        .fold<int>(0, (sum, p) => sum + p.durationMs);
    return before +
        (state.status == PlayerStatus.complete ? durationMs : positionMs.value);
  }

  Future<void> seekAcross(int milliseconds) async {
    final title = state.title;
    if (title == null || state.speaking || totalMs <= 0) return;
    var left = milliseconds.clamp(0, totalMs);
    if (left == totalMs) {
      await _stopAtEnd(title);
      return;
    }
    for (final (index, part) in title.parts.indexed) {
      if (left < part.durationMs) {
        if (index == state.index &&
            _transport.ready &&
            state.status != PlayerStatus.complete) {
          return seek(left);
        }
        return open(
          title,
          part: part.number,
          mode: NarrationMode.recording,
          resume: ReadingPosition(
            uid: title.item.uid,
            activity: Activity.listen,
            part: part.number,
            durationMs: part.durationMs,
            milliseconds: left,
          ),
          rate: state.rate,
          autoAdvance: _auto,
          startPaused: !state.playing && !state.busy,
          restore: false,
        );
      }
      left -= part.durationMs;
    }
  }

  Future<void> _stopAtEnd(ListeningTitle title) async {
    _cancelAhead();
    final version = ++_version;
    await _stop();
    if (!_current(version)) return;
    clearTimer();
    emit(
      PlaybackState(
        title: title,
        index: title.parts.length - 1,
        rate: state.rate,
        status: PlayerStatus.complete,
      ),
    );
    positionMs.value = 0;
    await flush();
  }

  Future<void> replaySentence() async {
    if (!state.speaking || state.busy || _units.isEmpty) return;
    final title = state.title;
    await seekUnit(state.unit);
    if (state.title == title && state.status == PlayerStatus.paused) {
      await toggle();
    }
  }

  Future<void> jump(int direction) async {
    if (state.speaking) {
      final target = _adjacentUnit(direction);
      if (target != null) await seekUnit(target);
    } else {
      await seekAcross(elapsedMs + jumpInterval.inMilliseconds * direction);
    }
  }

  Future<void> seekUnit(int index) async {
    if (!state.speaking || _units.isEmpty) return;
    final units = _units;
    final play = state.playing;
    final paused = pause();
    final version = _version;
    await paused;
    if (!_current(version) || !identical(units, _units) || !state.speaking) {
      return;
    }
    final target = index.clamp(0, units.length - 1);
    emit(
      state.copyWith(
        unit: target,
        utterance: units[target],
        clearWord: true,
        status: PlayerStatus.paused,
      ),
    );
    if (play) {
      unawaited(_speak(++_version, target));
    } else {
      await flush();
    }
  }

  Future<void> speed(double value) async {
    final rate = value.clamp(.5, 2.0);
    final part = state.part;
    final resume = state.speaking && state.playing;
    var version = _version;
    try {
      if (state.speaking) {
        final paused = pause();
        version = _version;
        await paused;
      } else if (_transport.ready) {
        await _transport.speed(rate);
      }
      if (!_current(version) || state.part != part) return;
      emit(state.copyWith(rate: rate));
      if (resume) await toggle();
    } catch (_) {
      if (_current(version) && state.part == part) {
        _fail(version, PlaybackIssue.recording);
      }
    }
  }

  void sleepAfter(Duration delay) {
    clearTimer();
    emit(state.copyWith(sleepUntil: DateTime.now().add(delay)));
    _sleep = Timer(delay, expireTimer);
  }

  void expireTimer() {
    clearTimer();
    unawaited(pause());
  }

  void sleepAtEnd() {
    _cancelAhead();
    clearTimer();
    emit(state.copyWith(sleepAtEnd: true));
  }

  void clearTimer() {
    _sleep?.cancel();
    if (state.hasTimer && !isClosed) emit(state.copyWith(clearTimer: true));
  }

  Future<void> dismiss() async {
    if (isClosed || _closing) return;
    _cancelAhead();
    _version++;
    _sleep?.cancel();
    _selection++;
    final draining = Future.wait([flush(), _stop()]);
    // Retire controls synchronously, before any engine or storage callback.
    _units = const [];
    emit(const PlaybackState());
    positionMs.value = 0;
    await draining;
  }

  @override
  Future<void> close() async {
    if (isClosed || _closing) return;
    _closing = true;
    _cancelAhead();
    _version++;
    _sleep?.cancel();
    await Future.wait([flush(), _stop()]);
    await _transport.dispose();
    positionMs.dispose();
    return super.close();
  }
}
