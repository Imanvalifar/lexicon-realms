import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';

import '../../data/services/narration_player.dart';
import '../../data/services/narration_player_factory.dart';
import '../../data/services/story_knowledge_store.dart';
import '../../domain/entities/reader_word_status.dart';
import '../../domain/entities/story_models.dart';
import '../../domain/repositories/story_repository.dart';
import '../widgets/word_knowledge_actions.dart';
import 'story_reader_state.dart';

final class StoryReaderCubit extends Cubit<StoryReaderState>
    implements WordKnowledgeActions {
  StoryReaderCubit({
    required StoryRepository repository,
    required StoryKnowledgeStore knowledge,
    required SpeechService speech,
    NarrationPlayer Function()? narrationFactory,
  }) : _repository = repository,
       _knowledge = knowledge,
       _speech = speech,
       _narrationFactory =
           narrationFactory ?? (() => createNarrationPlayer()),
       super(const StoryReaderState());

  final StoryRepository _repository;
  final StoryKnowledgeStore _knowledge;
  final SpeechService _speech;
  final NarrationPlayer Function() _narrationFactory;

  NarrationPlayer? _player;
  NarrationPlayer get player => _player ??= _narrationFactory();

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<void>? _completeSub;
  StreamSubscription<bool>? _playingSub;
  StreamSubscription<String>? _knowledgeSub;

  final Map<String, Set<String>> _sectionLemmas = {};
  final Map<String, String> _tokenToSection = {};
  final Map<String, List<WordTiming>> _timingsBySection = {};

  /// High-frequency playback position listeners (progress bar/slider only).
  final ValueNotifier<int> positionMs = ValueNotifier<int>(0);
  final ValueNotifier<int> durationMs = ValueNotifier<int>(0);

  Future<void> loadStory(String uid) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      var local = await _repository.getLocalStory(uid);
      if (local == null) {
        // Story chosen from online catalog: download text now, then cache locally.
        await _repository.downloadStory(uid);
        local = await _repository.getLocalStory(uid);
      }
      if (local == null) {
        emit(
          state.copyWith(loading: false, error: 'Story could not be loaded.'),
        );
        return;
      }

      final tokenized = local.tokenized;
      _sectionLemmas.clear();
      _tokenToSection.clear();
      _timingsBySection.clear();
      final lemmaIds = <String>{};
      final lemmaNames = <String, String>{};
      for (final ts in tokenized) {
        final set = <String>{};
        for (final t in ts.tokens) {
          if (t.isWord && t.lemmaId != null) {
            lemmaIds.add(t.lemmaId!);
            set.add(t.lemmaId!);
            lemmaNames[t.lemmaId!] = t.lemma ?? '';
          }
          _tokenToSection[t.id] = ts.section.id;
        }
        _sectionLemmas[ts.section.id] = set;
        if (ts.section.hasVerifiedTimings) {
          final sorted = List<WordTiming>.of(ts.section.timings!)
            ..sort((a, b) => a.startMs.compareTo(b.startMs));
          _timingsBySection[ts.section.id] = sorted;
        }
      }
      await _knowledge.preload(
        lemmaIds: lemmaIds,
        lemmaEnglishById: lemmaNames,
      );

      await _knowledgeSub?.cancel();
      _knowledgeSub = _knowledge.changes.listen(_onKnowledgeChanged);

      emit(
        state.copyWith(
          loading: false,
          summary: local.content.summary,
          sections: tokenized,
          sectionVersions: {for (final ts in tokenized) ts.section.id: 0},
          clearActiveToken: true,
          clearActiveSection: true,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: '$e'));
    }
  }

  void _onKnowledgeChanged(String lemmaId) {
    if (isClosed) return;
    final nextVersions = Map<String, int>.of(state.sectionVersions);
    if (lemmaId == '*') {
      for (final id in nextVersions.keys.toList()) {
        nextVersions[id] = (nextVersions[id] ?? 0) + 1;
      }
    } else {
      for (final entry in _sectionLemmas.entries) {
        if (entry.value.contains(lemmaId)) {
          nextVersions[entry.key] = (nextVersions[entry.key] ?? 0) + 1;
        }
      }
    }
    emit(state.copyWith(sectionVersions: nextVersions));
  }

  /// Current effective status for a token (synchronous O(1) lookup).
  ReaderWordStatus statusForToken(StoryToken token) => statusFor(token.lemmaId);

  @override
  ReaderWordStatus statusFor(String? lemmaId) => _knowledge.statusFor(lemmaId);

  @override
  Future<void> clearOverride({
    required String lemmaId,
    required String lemmaEnglish,
  }) => _knowledge.clearOverride(lemmaId: lemmaId, lemmaEnglish: lemmaEnglish);

  @override
  Future<void> markLemmaStatus({
    required String lemmaId,
    required String lemmaEnglish,
    required ReaderWordStatus status,
  }) => _knowledge.setExplicitStatus(
    lemmaId: lemmaId,
    lemmaEnglish: lemmaEnglish,
    status: status,
  );

  @override
  Future<void> reviewLemma({
    required String lemmaId,
    required String lemmaEnglish,
    required bool knewIt,
  }) => _knowledge.recordReview(
    lemmaId: lemmaId,
    lemmaEnglish: lemmaEnglish,
    knewIt: knewIt,
  );

  @override
  Future<void> recordTokenEncounter(StoryToken token) async {
    final lid = token.lemmaId;
    if (lid == null || lid.isEmpty) return;
    await _knowledge.recordEncounter(
      lemmaId: lid,
      lemmaEnglish: token.lemma ?? lid,
    );
  }

  // ---------------------------------------------------------------------------
  // Narration playback (independent of vocabulary state)
  // ---------------------------------------------------------------------------

  Future<void> playSection(int index, {bool autoAdvance = false}) async {
    if (index < 0 || index >= state.sections.length) return;
    final player = this.player; // lazily create player + subscriptions once
    _ensurePlayerSubscriptions();

    final section = state.sections[index].section;
    emit(
      state.copyWith(
        audioLoading: true,
        playbackSectionIndex: index,
        playbackAll: autoAdvance,
        clearActiveToken: true,
        clearAudioNotice: true,
      ),
    );

    try {
      await player.stop();
      positionMs.value = 0;
      final localPath = section.localAudioPath;
      final asset = section.bundledAudioAsset;
      final remote = section.remoteAudioUrl;

      if (!kIsWeb &&
          localPath != null &&
          localPath.isNotEmpty &&
          File(localPath).existsSync()) {
        await player.playFile(localPath);
      } else if (asset != null && asset.isNotEmpty) {
        await player.playAsset(asset);
      } else if (remote != null && remote.isNotEmpty) {
        await player.playUrl(remote);
      } else {
        emit(
          state.copyWith(
            audioLoading: false,
            isPlaying: false,
            audioNotice: 'no_audio_source',
          ),
        );
        return;
      }

      try {
        await player.setPlaybackRate(state.playbackRate);
      } catch (_) {}
      if (isClosed) return;
      emit(
        state.copyWith(
          audioLoading: false,
          isPlaying: true,
          playbackSectionIndex: index,
          activeSectionId: section.id,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          audioLoading: false,
          isPlaying: false,
          clearActiveToken: true,
          audioNotice: 'audio_failed',
        ),
      );
    }
  }

  Future<void> playAllFromCurrent() =>
      playSection(state.playbackSectionIndex, autoAdvance: true);

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      try {
        await player.pause();
      } catch (_) {}
      final sec = state.activeSectionId;
      final versions = Map<String, int>.of(state.sectionVersions);
      if (sec != null && versions.containsKey(sec)) {
        versions[sec] = (versions[sec] ?? 0) + 1;
      }
      emit(
        state.copyWith(
          isPlaying: false,
          clearActiveToken: true,
          sectionVersions: versions,
        ),
      );
    } else {
      // Resume paused track if same player has one; otherwise start fresh section.
      try {
        await player.resume();
        if (state.activeSectionId != null) {
          emit(state.copyWith(isPlaying: true));
          return;
        }
      } catch (_) {}
      await playSection(
        state.playbackSectionIndex,
        autoAdvance: state.playbackAll,
      );
    }
  }

  Future<void> stopAudio() async {
    try {
      await player.stop();
    } catch (_) {}
    final prevSec = state.activeSectionId;
    final versions = Map<String, int>.of(state.sectionVersions);
    if (prevSec != null && versions.containsKey(prevSec)) {
      versions[prevSec] = (versions[prevSec] ?? 0) + 1;
    }
    positionMs.value = 0;
    if (!isClosed) {
      emit(
        state.copyWith(
          isPlaying: false,
          audioLoading: false,
          clearActiveToken: true,
          clearActiveSection: true,
          sectionVersions: versions,
        ),
      );
    }
  }

  Future<void> seekTo(int ms) async {
    try {
      await player.seek(Duration(milliseconds: ms));
    } catch (_) {}
  }

  Future<void> setPlaybackRate(double rate) async {
    try {
      await player.setPlaybackRate(rate);
    } catch (_) {}
    emit(state.copyWith(playbackRate: rate));
  }

  /// Offline TTS fallback when recorded MP3 audio is unavailable or failed.
  /// Deliberately never sets word highlight (no verified timestamps for TTS).
  Future<void> speakSectionTts(int index) async {
    if (index < 0 || index >= state.sections.length) return;
    await _speech.speak(state.sections[index].section.text);
  }

  void clearAudioNotice() {
    if (state.audioNotice != null) {
      emit(state.copyWith(clearAudioNotice: true));
    }
  }

  bool _subsAttached = false;
  void _ensurePlayerSubscriptions() {
    if (_subsAttached) return;
    _subsAttached = true;
    final p = player;
    _posSub = p.onPosition.listen(_onPosition);
    _durSub = p.onDuration.listen((d) {
      if (d != null) durationMs.value = d.inMilliseconds;
    });
    _completeSub = p.onComplete.listen((_) {
      unawaited(_onTrackCompleted());
    });
    _playingSub = p.onPlaying.listen((playing) {
      if (!isClosed && !playing && state.isPlaying && !state.audioLoading) {
        // Paused externally; clear transient spoken-word highlight.
        final sec = state.activeSectionId;
        final versions = Map<String, int>.of(state.sectionVersions);
        if (sec != null) {
          versions[sec] = (versions[sec] ?? 0) + 1;
        }
        emit(
          state.copyWith(
            isPlaying: false,
            clearActiveToken: true,
            sectionVersions: versions,
          ),
        );
      }
    });
  }

  void _onPosition(Duration position) {
    final ms = position.inMilliseconds;
    positionMs.value = ms;
    if (isClosed || !state.isPlaying) return;
    final secId = state.activeSectionId;
    String? candidate;
    if (secId != null && _timingsBySection.containsKey(secId)) {
      candidate = _lookupTokenAt(_timingsBySection[secId]!, ms);
    }
    if (candidate == state.activeTokenId) return;
    final versions = Map<String, int>.of(state.sectionVersions);
    if (state.activeTokenId != null) {
      final prevSec = _tokenToSection[state.activeTokenId];
      if (prevSec != null) {
        versions[prevSec] = (versions[prevSec] ?? 0) + 1;
      }
    }
    if (candidate != null) {
      final newSec = _tokenToSection[candidate];
      if (newSec != null) versions[newSec] = (versions[newSec] ?? 0) + 1;
    }
    emit(
      state.copyWith(
        activeTokenId: candidate,
        clearActiveToken: candidate == null,
        sectionVersions: versions,
      ),
    );
  }

  static String? _lookupTokenAt(List<WordTiming> sorted, int ms) {
    var lo = 0;
    var hi = sorted.length - 1;
    var best = -1;
    while (lo <= hi) {
      final mid = (lo + hi) ~/ 2;
      if (sorted[mid].startMs <= ms) {
        best = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    if (best < 0) return null;
    final t = sorted[best];
    return (ms >= t.startMs && ms < t.endMs) ? t.tokenId : null;
  }

  Future<void> _onTrackCompleted() async {
    if (isClosed) return;
    if (state.playbackAll &&
        state.playbackSectionIndex + 1 < state.sections.length) {
      await playSection(state.playbackSectionIndex + 1, autoAdvance: true);
      return;
    }
    final sec = state.activeSectionId;
    final versions = Map<String, int>.of(state.sectionVersions);
    if (sec != null) versions[sec] = (versions[sec] ?? 0) + 1;
    emit(
      state.copyWith(
        isPlaying: false,
        clearActiveToken: true,
        clearActiveSection: true,
        sectionVersions: versions,
      ),
    );
  }

  bool _closing = false;

  @override
  Future<void> close() async {
    if (_closing) return super.close();
    _closing = true;
    await _posSub?.cancel();
    await _durSub?.cancel();
    await _completeSub?.cancel();
    await _playingSub?.cancel();
    await _knowledgeSub?.cancel();
    positionMs.dispose();
    durationMs.dispose();
    try {
      await _player?.dispose();
    } catch (_) {}
    return super.close();
  }
}
