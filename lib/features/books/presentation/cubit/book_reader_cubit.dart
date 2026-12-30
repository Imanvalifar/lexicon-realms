import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';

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
  }) : _repository = repository,
       _knowledge = knowledge,
       _speech = speech,
       super(const BookReaderState());

  final BookRepository _repository;
  final StoryKnowledgeStore _knowledge;
  final SpeechService _speech;
  @override
  Future<void> pronounce(String word) => _speech.speak(word);
  StreamSubscription<String>? _knowledgeSub;
  bool _preloading = false;
  int _revision = 0;
  Set<String> _currentLemmas = {};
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
      if (isClosed) return;
      _knowledgeSub = _knowledge.changes.listen(_onKnowledgeChanged);
      emit(state.copyWith(loading: false, book: book, clearError: true));
      if (book.textDownloaded) {
        await _loadChapter(chapterNumber);
      }
    } catch (e) {
      if (!isClosed) emit(state.copyWith(loading: false, error: '$e'));
    }
  }

  Future<void> _loadChapter(int number) async {
    final uid = _uid;
    if (uid == null) return;
    final revision = ++_revision;
    if (isClosed) return;
    final tokens = await _repository.getChapterTokens(uid, number);
    if (isClosed || revision != _revision) return;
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
    if (isClosed || revision != _revision) return;
    _currentLemmas = lemmaIds;
    emit(
      state.copyWith(
        loading: false,
        chapterNumber: number,
        tokens: tokens,
        chapterVersion: state.chapterVersion + 1,

        clearActiveToken: true,
      ),
    );
  }

  Future<void> selectChapter(int number) async {
    if (_uid == null || number < 1) return;
    try {
      await _loadChapter(number);
    } catch (e) {
      if (!isClosed) emit(state.copyWith(loading: false, error: '$e'));
    }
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
    _revision++;
    await _knowledgeSub?.cancel();
    return super.close();
  }
}
