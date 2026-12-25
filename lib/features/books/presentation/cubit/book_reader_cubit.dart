import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';

import '../../../story_reader/data/services/narration_player.dart';
import '../../../story_reader/data/services/narration_player_factory.dart';
import '../../../story_reader/data/services/story_knowledge_store.dart';
import '../../../story_reader/domain/entities/reader_word_status.dart';
import '../../../story_reader/domain/entities/story_models.dart';
import '../../../story_reader/presentation/widgets/word_knowledge_actions.dart';
import '../../domain/repositories/book_repository.dart';
import 'book_reader_state.dart';

final class BookReaderCubit extends Cubit<BookReaderState>
    implements WordKnowledgeActions {
  BookReaderCubit({
    required BookRepository repository,
    required StoryKnowledgeStore knowledge,
    required SpeechService speech,
    NarrationPlayer Function()? narrationFactory,
  }) : _repository = repository,
       _knowledge = knowledge,
       _speech = speech,
       _narrationFactory =
           narrationFactory ?? (() => createNarrationPlayer()),
       super(const BookReaderState());

  final BookRepository _repository;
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
  bool _subsAttached = false;
  bool _closing = false;
  bool _preloading = false;

  final ValueNotifier<int> positionMs = ValueNotifier<int>(0);
  final ValueNotifier<int> durationMs = ValueNotifier<int>(0);

  Set<String> _currentLemmas = <String>{};
  DateTime _lastPositionSave = DateTime.fromMillisecondsSinceEpoch(0);
  int _lastPositionMs = 0;

  String? get _uid => state.book?.uid;

  Future<void> openBook(String uid, {int chapterNumber = 1}) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final book = await _repository.getBook(uid);
      if (isClosed) return;
      if (book == null) {
        emit(state.copyWith(loading: false, error: 'Book not found.'));
        return;
      }
      await _knowledgeSub?.cancel();
      _knowledgeSub = _knowledge.changes.listen(_onKnowledgeChanged);
      emit(state.copyWith(loading: false, book: book, clearError: true));
      if (book.textDownloaded) {
        await _loadChapter(chapterNumber);
      }
    } catch (e) {
      emit(state.copyWith(loading: false, error: '$e'));
    }
  }

  Future<void> _loadChapter(int number) async {
    final uid = _uid;
    if (uid == null) return;
    await stopAudio();
    if (isClosed) return;
    final tokens = await _repository.getChapterTokens(uid, number);
    if (isClosed) return;
    final lemmaIds = <String>{};
    final names = <String, String>{};
    for (final t in tokens) {
      if (t.isWord && t.lemmaId != null) {
        lemmaIds.add(t.lemmaId!);
        names[t.lemmaId!] = t.lemma ?? '';
      }
    }
    _preloading = true;
    try {
      await _knowledge.preload(lemmaIds: lemmaIds, lemmaEnglishById: names);
    } finally {
      _preloading = false;
    }
    if (isClosed) return;
    _currentLemmas = lemmaIds;
    final chapterPosition =
        state.book?.chapters
            .where((c) => c.number == number)
            .firstOrNull
            ?.playbackPositionMs ??
        0;
    positionMs.value = chapterPosition;
    emit(
      state.copyWith(
        loading: false,
        chapterNumber: number,
        tokens: tokens,
        chapterVersion: state.chapterVersion + 1,
        positionMs: chapterPosition,
        clearActiveToken: true,
      ),
    );
  }

  Future<void> selectChapter(int number) async {
    if (_uid == null || number < 1) return;
    _savePositionNow();
    await _loadChapter(number);
  }

  Future<void> downloadText() async {
    final uid = _uid;
    if (uid == null || state.isDownloadingText) return;
    emit(
      state.copyWith(
        isDownloadingText: true,
        textProgress: 0,
        clearError: true,
      ),
    );
    try {
      final updated = await _repository.downloadBookText(
        uid,
        onProgress: (p) {
          if (!isClosed) emit(state.copyWith(textProgress: p));
        },
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          book: updated,
          isDownloadingText: false,
          textProgress: 1,
        ),
      );
      await _loadChapter(state.chapterNumber);
    } catch (_) {
      if (isClosed) return;
      // Do NOT set fatal `error` (which replaces the whole page): keep the
      // download prompt and chapter-audio bar usable and show a SnackBar.
      emit(
        state.copyWith(
          isDownloadingText: false,
          textDownloadNotice: state.textDownloadNotice + 1,
        ),
      );
    }
  }

  Future<void> downloadCurrentChapterAudio() =>
      downloadChapterAudio(state.chapterNumber);

  Future<void> downloadChapterAudio(int chapterNumber) async {
    final uid = _uid;
    if (uid == null || state.isDownloadingAudio) return;
    emit(
      state.copyWith(
        isDownloadingAudio: true,
        audioProgress: 0,
        clearAudioNotice: true,
      ),
    );
    try {
      await _repository.downloadChapterAudio(
        uid,
        chapterNumber,
        onProgress: (p) {
          if (!isClosed) emit(state.copyWith(audioProgress: p));
        },
      );
      final refreshed = await _repository.getBook(uid);
      if (isClosed) return;
      emit(
        state.copyWith(
          book: refreshed,
          isDownloadingAudio: false,
          audioProgress: 1,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      // Partial `.part` file is kept for resumption on retry.
      emit(
        state.copyWith(
          isDownloadingAudio: false,
          audioNotice: 'audio_download_failed',
          audioNoticeDetail: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Playback (chapter-by-chapter, never auto-downloads full audiobook)
  // ---------------------------------------------------------------------------

  Future<void> playChapter(int number) async {
    final book = state.book;
    if (book == null) return;
    final chapter = book.chapters.where((c) => c.number == number).firstOrNull;
    if (chapter == null) {
      emit(state.copyWith(audioNotice: 'no_audio_source'));
      return;
    }
    if (state.chapterNumber != number) {
      await _loadChapter(number);
    }
    _ensurePlayerSubscriptions();
    final p = player;
    emit(state.copyWith(audioLoading: true, clearAudioNotice: true));
    try {
      await p.stop();
      final local = chapter.localAudioPath;
      if (!kIsWeb &&
          local != null &&
          local.isNotEmpty &&
          File(local).existsSync()) {
        await p.playFile(local);
      } else if (chapter.listenUrl.isNotEmpty) {
        await p.playUrl(chapter.listenUrl);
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
        await p.setPlaybackRate(state.playbackRate);
      } catch (_) {}
      final saved = chapter.playbackPositionMs;
      if (saved > 0) {
        try {
          await p.seek(Duration(milliseconds: saved));
          positionMs.value = saved;
        } catch (_) {}
      }
      if (isClosed) return;
      emit(state.copyWith(audioLoading: false, isPlaying: true));
    } catch (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          audioLoading: false,
          isPlaying: false,
          audioNotice: 'audio_failed',
        ),
      );
    }
  }

  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await pauseAudio();
    } else {
      await playChapter(state.chapterNumber);
    }
  }

  Future<void> pauseAudio() async {
    final p = _player;
    if (p != null) {
      try {
        await p.pause();
      } catch (_) {}
    }
    _savePositionNow();
    if (!isClosed) emit(state.copyWith(isPlaying: false));
  }

  Future<void> stopAudio() async {
    _savePositionNow();
    final p = _player;
    if (p != null) {
      try {
        await p.stop();
      } catch (_) {}
    }
    positionMs.value = 0;
    if (!isClosed) {
      emit(state.copyWith(isPlaying: false, audioLoading: false));
    }
  }

  Future<void> seekTo(int ms) async {
    try {
      await player.seek(Duration(milliseconds: ms));
    } catch (_) {}
    positionMs.value = ms;
    _savePositionNow(ms);
  }

  Future<void> setPlaybackRate(double rate) async {
    try {
      await player.setPlaybackRate(rate);
    } catch (_) {}
    emit(state.copyWith(playbackRate: rate));
  }

  Future<void> speakChapterWithTts() async {
    await _speech.speak(state.tokens.map((t) => t.text).join());
  }

  void clearAudioNotice() {
    if (state.audioNotice != null) {
      emit(state.copyWith(clearAudioNotice: true));
    }
  }

  void _ensurePlayerSubscriptions() {
    if (_subsAttached) return;
    _subsAttached = true;
    final p = player;
    _posSub = p.onPosition.listen(_onPosition);
    _durSub = p.onDuration.listen((d) {
      if (d != null) durationMs.value = d.inMilliseconds;
    });
    _completeSub = p.onComplete.listen((_) {
      _savePositionNow();
      if (!isClosed) emit(state.copyWith(isPlaying: false));
    });
    _playingSub = p.onPlaying.listen((playing) {
      if (!isClosed && !playing && state.isPlaying && !state.audioLoading) {
        emit(state.copyWith(isPlaying: false));
      }
    });
  }

  void _onPosition(Duration pos) {
    final ms = pos.inMilliseconds;
    positionMs.value = ms;
    _lastPositionMs = ms;
    final now = DateTime.now();
    if (now.difference(_lastPositionSave) >= const Duration(seconds: 2)) {
      _lastPositionSave = now;
      unawaited(_savePositionSilently(ms));
    }
  }

  void _savePositionNow([int? ms]) {
    final value = ms ?? _lastPositionMs;
    final uid = _uid;
    if (uid == null || value <= 0) return;
    _lastPositionSave = DateTime.now();
    unawaited(_savePositionSilently(value));
  }

  Future<void> _savePositionSilently(int ms) async {
    final uid = _uid;
    if (uid == null || ms <= 0) return;
    try {
      await _repository.savePlaybackPosition(uid, state.chapterNumber, ms);
    } catch (_) {}
  }

  void _onKnowledgeChanged(String lemmaId) {
    if (isClosed || _preloading) return;
    if (lemmaId != '*' && !_currentLemmas.contains(lemmaId)) return;
    emit(state.copyWith(chapterVersion: state.chapterVersion + 1));
  }

  // WordKnowledgeActions
  @override
  ReaderWordStatus statusFor(String? lemmaId) => _knowledge.statusFor(lemmaId);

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
    if (lid == null) return;
    await _knowledge.recordEncounter(
      lemmaId: lid,
      lemmaEnglish: token.lemma ?? lid,
    );
  }

  @override
  Future<void> clearOverride({
    required String lemmaId,
    required String lemmaEnglish,
  }) => _knowledge.clearOverride(lemmaId: lemmaId, lemmaEnglish: lemmaEnglish);

  @override
  Future<void> close() async {
    if (_closing) return super.close();
    _closing = true;
    _savePositionNow();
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
