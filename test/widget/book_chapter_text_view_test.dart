import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:lexicon_realms/features/books/domain/repositories/book_repository.dart';
import 'package:lexicon_realms/features/books/presentation/cubit/book_reader_cubit.dart';
import 'package:lexicon_realms/features/books/presentation/widgets/book_chapter_text_view.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/local_story_data_source.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_knowledge_store.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_word_lookup.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/story_models.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_tokenizer.dart';
import 'package:lexicon_realms/features/story_reader/presentation/theme/story_reader_theme.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart'
    hide WordSense, ExpressionSense;
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSpeech extends Fake implements SpeechService {
  @override
  Future<void> stop() async {}
  @override
  Future<void> speak(String text, {double? rate}) async {}
}

class _FakeBookRepo extends Fake implements BookRepository {
  _FakeBookRepo(this.tokens);
  final List<StoryToken> tokens;

  @override
  Future<List<StoryToken>> getChapterTokens(
    String uid,
    int chapterNumber,
  ) async => tokens;

  @override
  Future<MatchedBook?> getBook(String uid) async => const MatchedBook(
    uid: 'g:11|l:200',
    score: 100,
    matchReasons: [],
    chapters: [],
    textDownloaded: true,
    legal: BookLegalMetadata(
      sourceProviders: [],
      originalTitle: 'Test',
      author: 'Author',
      reader: '',
      recordingUrl: '',
      sourceTextUrl: '',
      copyrightStatus: '',
      attribution: '',
      licenseVerificationStatus: BookLicenseStatus.verifiedPublicDomain,
    ),
  );

  @override
  Future<void> savePlaybackPosition(
    String uid,
    int chapterNumber,
    int positionMs,
  ) async {}
}

class _FakeVocabRepo extends Fake implements VocabularyRepository {
  @override
  Future<VocabularyEntry?> lookup(
    String query, {
    bool allowRemote = true,
  }) async => _entry();

  @override
  Future<VocabularyEntry?> getById(String id) async => _entry();

  VocabularyEntry _entry() => const VocabularyEntry(
    id: 'go',
    dictionaryId: 'l_begin',
    english: 'begin',
    ipa: 'bɪˈɡɪn',
    level: 'A1',
    senses: [
      WordSense(
        id: 's1',
        wordId: 'l_begin',
        partOfSpeech: 'verb',
        senseOrder: 1,
        definitionEn: 'to start',
        exampleEn: 'Begin now.',
        translationFa: 'شروع کردن',
      ),
    ],
  );
}

void main() {
  testWidgets(
    'renders large chapter with tiny semantics tree and resolves pixel taps to exact word',
    (tester) async {
      await sl.reset();
      final db = AppDatabase.memory();
      addTearDown(() async {
        await sl.reset();
        await db.close();
      });
      final store = StoryKnowledgeStore(local: LocalStoryDataSource(db));
      final vocabRepo = _FakeVocabRepo();
      sl.registerLazySingleton<StoryKnowledgeStore>(() => store);
      sl.registerLazySingleton<StoryWordLookup>(
        () => StoryWordLookup(
          repository: vocabRepo,
          local: LocalVocabularyDataSource(db),
        ),
      );

      // Build ~1,800-word chapter with a target word at the end.
      const unit = 'Alice was very happy and Alice was very happy and. ';
      final textBuf = StringBuffer();
      for (var i = 0; i < 220; i++) {
        textBuf.write(unit);
      }
      textBuf.write('Finally Alice can begin');
      final chapterText = textBuf.toString();
      final tokens = const StoryTokenizer().tokenize(
        chapterText,
        sectionId: 'c1',
      );
      expect(tokens.where((t) => t.isWord).length, greaterThan(1500));

      final cubit = BookReaderCubit(
        repository: _FakeBookRepo(tokens),
        knowledge: store,
        speech: _FakeSpeech(),
      );
      addTearDown(cubit.close);
      await cubit.openBook('g:11|l:200');

      final scrollCtrl = ScrollController();
      addTearDown(scrollCtrl.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(extensions: const [StoryReaderTheme.defaults()]),
          home: Scaffold(
            body: SingleChildScrollView(
              controller: scrollCtrl,
              child: BookChapterTextView(cubit: cubit),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Semantics/perf regression: rich text has NO per-word recognizers.
      final paragraphWidget = tester.widget<RichText>(find.byType(RichText));
      var spanCount = 0;
      var recognizerCount = 0;
      void walk(InlineSpan sp) {
        spanCount++;
        if (sp is TextSpan) {
          if (sp.recognizer != null) recognizerCount++;
          final kids = sp.children;
          if (kids != null) {
            for (final k in kids) {
              walk(k);
            }
          }
        }
      }

      walk(paragraphWidget.text);
      expect(recognizerCount, equals(0));
      expect(spanCount, lessThan(6000));

      // 2. Jump to end of scroll so target word is on screen, then hit-test pixel center.
      scrollCtrl.jumpTo(scrollCtrl.position.maxScrollExtent);
      await tester.pumpAndSettle();

      final paragraph = tester.renderObject<RenderParagraph>(
        find.byType(RichText),
      );
      final fullText = tokens.map((t) => t.text).join();
      final targetCharOffset = fullText.lastIndexOf('begin');
      expect(targetCharOffset, greaterThan(0));
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(
          baseOffset: targetCharOffset,
          extentOffset: targetCharOffset + 5,
        ),
      );
      expect(boxes, isNotEmpty);
      final globalPoint = paragraph.localToGlobal(boxes.first.toRect().center);
      await tester.tapAt(globalPoint);
      await tester.pumpAndSettle();

      // Bottom sheet for "begin" opened with Persian meaning.
      expect(find.text('begin'), findsWidgets);
      expect(find.textContaining('شروع کردن'), findsWidgets);
    },
  );
}
