import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';

import '../../data/services/narration_player.dart';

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
       _bundled = narrationFactory,
       super(const StoryReaderState());

  final StoryRepository _repository;
  final StoryKnowledgeStore _knowledge;
  final SpeechService _speech;
  @override
  Future<void> pronounce(String word) => _speech.speak(word);
  // Optional, explicitly injected packaged content only. Catalog playback
  // belongs to the application session and never trusts a stored media URL.
  final NarrationPlayer Function()? _bundled;
  NarrationPlayer? _player;
  StreamSubscription<Duration>? _position;
  StreamSubscription<String>? _knowledgeSub;

  final Map<String, Set<String>> _sectionLemmas = {};
  Future<void> loadStory(String uid) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      var local = await _repository.getLocalStory(uid);
      if (isClosed) return;
      if (local == null) {
        // Story chosen from online catalog: download text now, then cache locally.
        await _repository.downloadStory(uid);
        local = await _repository.getLocalStory(uid);
      }
      if (isClosed) return;
      if (local == null) {
        emit(
          state.copyWith(loading: false, error: 'Story could not be loaded.'),
        );
        return;
      }

      final tokenized = local.tokenized;
      _sectionLemmas.clear();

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
        }
        _sectionLemmas[ts.section.id] = set;
      }
      await _knowledge.preload(
        lemmaIds: lemmaIds,
        lemmaEnglishById: lemmaNames,
      );

      await _knowledgeSub?.cancel();
      if (isClosed) return;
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
      if (!isClosed) emit(state.copyWith(loading: false, error: '$e'));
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

  Future<void> playSection(int index) async {
    final section = state.sections.elementAtOrNull(index)?.section;
    final asset = section?.bundledAudioAsset;
    if (section == null || asset == null || _bundled == null) return;
    try {
      final player = _player ??= _bundled();
      await player.playAsset(asset);
      if (isClosed) return;
      emit(
        state.copyWith(
          isPlaying: true,
          activeSectionId: section.id,
          clearActiveToken: true,
        ),
      );
      _position ??= player.onPosition.listen((position) {
        if (isClosed) return;
        final ms = position.inMilliseconds;
        final active = state.sections
            .where((t) => t.section.id == state.activeSectionId)
            .firstOrNull;
        final token = active?.section.timings
            ?.where((t) => t.startMs <= ms && t.endMs > ms)
            .firstOrNull
            ?.tokenId;
        emit(
          state.copyWith(activeTokenId: token, clearActiveToken: token == null),
        );
      });
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isPlaying: false,
            clearActiveToken: true,
            audioNotice: 'unavailable',
          ),
        );
      }
      try {
        await _player?.stop();
      } catch (_) {}
    }
  }

  void clearAudioNotice() => emit(state.copyWith(clearAudioNotice: true));
  bool _closing = false;
  @override
  Future<void> close() async {
    if (_closing || isClosed) return;
    _closing = true;
    await _position?.cancel();
    await _knowledgeSub?.cancel();
    await _player?.dispose();
    return super.close();
  }
}
