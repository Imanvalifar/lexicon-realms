import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/local_story_data_source.dart';
import 'package:lexicon_realms/features/story_reader/data/services/narration_player.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_knowledge_store.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_word_lookup.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/reader_word_status.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/story_models.dart';
import 'package:lexicon_realms/features/story_reader/domain/repositories/story_repository.dart';
import 'package:lexicon_realms/features/story_reader/presentation/cubit/story_reader_cubit.dart';
import 'package:lexicon_realms/features/story_reader/presentation/pages/story_reader_page.dart';
import 'package:lexicon_realms/features/story_reader/presentation/theme/story_reader_theme.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart'
    hide WordSense, ExpressionSense;
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart';
import 'package:lexicon_realms/features/vocabulary/domain/repositories/vocabulary_repository.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class _FakeSpeech implements SpeechService {
  final spoken = <String>[];
  @override
  Future<void> init() async {}
  @override
  void setEnabled({required bool enabled}) {}
  @override
  Future<void> speak(String text, {double? rate}) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

class _FakeNarration implements NarrationPlayer {
  final posCtrl = StreamController<Duration>.broadcast();
  final durCtrl = StreamController<Duration?>.broadcast();
  final compCtrl = StreamController<void>.broadcast();
  final playCtrl = StreamController<bool>.broadcast();

  bool failOnPlay = false;
  String? lastAsset;

  @override
  Stream<Duration> get onPosition => posCtrl.stream;
  @override
  Stream<Duration?> get onDuration => durCtrl.stream;
  @override
  Stream<void> get onComplete => compCtrl.stream;
  @override
  Stream<bool> get onPlaying => playCtrl.stream;

  @override
  Future<void> playAsset(String assetKey) async {
    if (failOnPlay) throw Exception('simulated audio failure');
    lastAsset = assetKey;
  }

  @override
  Future<void> playFile(String path) async {
    if (failOnPlay) throw Exception('simulated audio failure');
  }

  @override
  Future<void> playUrl(String url) async {
    if (failOnPlay) throw Exception('simulated audio failure');
  }

  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> setPlaybackRate(double rate) async {}

  @override
  Future<void> dispose() async {
    await posCtrl.close();
    await durCtrl.close();
    await compCtrl.close();
    await playCtrl.close();
  }
}

class _FakeStoryRepo extends Fake implements StoryRepository {
  _FakeStoryRepo(this.localData);

  final ({StoryContent content, List<TokenizedSection> tokenized}) localData;

  @override
  Future<({StoryContent content, List<TokenizedSection> tokenized})?>
  getLocalStory(String uid) async => localData;

  @override
  Future<List<StorySummary>> getOfflineStories() async => [
    localData.content.summary,
  ];

  @override
  Future<List<StorySummary>> getCatalog({bool refresh = false}) async => [
    localData.content.summary,
  ];
}

class _FakeVocabRepo extends Fake implements VocabularyRepository {
  final Map<String, VocabularyEntry> entries;
  _FakeVocabRepo(this.entries);

  @override
  Future<VocabularyEntry?> getById(String id) async => entries[id];

  @override
  Future<VocabularyEntry?> lookup(
    String query, {
    bool allowRemote = true,
  }) async {
    for (final e in entries.values) {
      if (e.english.toLowerCase() == query.toLowerCase()) return e;
    }
    return null;
  }
}

void main() {
  late AppDatabase db;

  setUp(() async {
    await sl.reset();
    db = AppDatabase.memory();
    final localVocab = LocalVocabularyDataSource(db);
    final store = StoryKnowledgeStore(local: LocalStoryDataSource(db));
    final vocabRepo = _FakeVocabRepo({
      'l_go': const VocabularyEntry(
        id: 'go',
        dictionaryId: 'l_go',
        english: 'go',
        ipa: 'ɡoʊ',
        level: 'A1',
        senses: [
          WordSense(
            id: 's1',
            wordId: 'l_go',
            partOfSpeech: 'verb',
            senseOrder: 1,
            definitionEn: 'to move or travel from one place to another',
            exampleEn: 'We go to school.',
            translationFa: 'رفتن / می‌رفت',
          ),
        ],
      ),
    });
    sl.registerLazySingleton<StoryKnowledgeStore>(() => store);
    sl.registerLazySingleton<StoryWordLookup>(
      () => StoryWordLookup(repository: vocabRepo, local: localVocab),
    );
    sl.registerLazySingleton<VocabularyRepository>(() => vocabRepo);
  });

  tearDown(() async {
    await sl.reset();
    await db.close();
  });

  ({StoryContent content, List<TokenizedSection> tokenized}) buildFakeStory({
    bool includeTimings = false,
  }) {
    const summary = StorySummary(
      uid: 'lida:9999',
      provider: StoryProvider.lida,
      sourceId: '9999',
      title: 'Test Story',
      level: 'Level 1',
      author: 'Test Author',
      illustrator: 'Test Artist',
      license: StoryLicense(
        code: 'CC BY 4.0',
        url: 'https://creativecommons.org/licenses/by/4.0/',
        isNonCommercial: false,
        shareAlike: false,
      ),
      sourceUrl: 'https://lidastories.net/uk/stories/en/9999/',
      markdownUrl: '',
      bundled: true,
      sectionCount: 2,
      sectionAudioBundled: true,
    );
    const s0Text = 'I went there. We went home.';
    const s1Text = 'They went away.';
    TokenizedSection buildSec(
      String id,
      int idx,
      String text,
      List<StoryToken> toks, {
      List<WordTiming>? timings,
    }) {
      return TokenizedSection(
        section: StorySection(
          id: id,
          index: idx,
          text: text,
          bundledAudioAsset: 'stories/audio/fake_$id.mp3',
          timings: timings,
        ),
        tokens: toks,
      );
    }

    const tok0 = StoryToken(
      id: 's0:t1',
      index: 1,
      text: 'went',
      isWord: true,
      sentenceIndex: 0,
      startChar: 2,
      endChar: 6,
      lemmaId: 'l_go',
      lemma: 'go',
    );
    const tok1 = StoryToken(
      id: 's0:t9',
      index: 9,
      text: 'went',
      isWord: true,
      sentenceIndex: 1,
      startChar: 16,
      endChar: 20,
      lemmaId: 'l_go',
      lemma: 'go',
    );
    final timings = includeTimings
        ? const [
            WordTiming(tokenId: 's0:t1', startMs: 0, endMs: 400),
            WordTiming(tokenId: 's0:t9', startMs: 600, endMs: 1000),
          ]
        : null;
    return (
      content: const StoryContent(
        summary: summary,
        sections: [
          StorySection(id: 's0', index: 0, text: s0Text),
          StorySection(id: 's1', index: 1, text: s1Text),
        ],
      ),
      tokenized: [
        buildSec('s0', 0, s0Text, [
          const StoryToken(
            id: 's0:t0',
            index: 0,
            text: 'I ',
            isWord: false,
            sentenceIndex: 0,
            startChar: 0,
            endChar: 2,
          ),
          tok0,
          const StoryToken(
            id: 's0:t2',
            index: 2,
            text: ' there. We ',
            isWord: false,
            sentenceIndex: 0,
            startChar: 6,
            endChar: 16,
          ),
          tok1,
          const StoryToken(
            id: 's0:t3',
            index: 3,
            text: ' home.',
            isWord: false,
            sentenceIndex: 1,
            startChar: 20,
            endChar: 26,
          ),
        ], timings: timings),
        buildSec('s1', 1, s1Text, [
          const StoryToken(
            id: 's1:t1',
            index: 1,
            text: 'went',
            isWord: true,
            sentenceIndex: 0,
            startChar: 6,
            endChar: 10,
            lemmaId: 'l_go',
            lemma: 'go',
          ),
        ]),
      ],
    );
  }

  Future<StoryReaderCubit> pumpReader(
    WidgetTester tester,
    ({StoryContent content, List<TokenizedSection> tokenized}) data, {
    required _FakeNarration player,
  }) async {
    final cubit = StoryReaderCubit(
      repository: _FakeStoryRepo(data),
      knowledge: sl<StoryKnowledgeStore>(),
      speech: _FakeSpeech(),
      narrationFactory: () => player,
    );
    sl.registerFactory<StoryReaderCubit>(() => cubit);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(useMaterial3: true)
            .copyWith(extensions: const [StoryReaderTheme.defaults()]),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const StoryReaderPage(storyUid: 'lida:9999'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    return cubit;
  }

  TextSpan findWordSpan(WidgetTester tester, String word) {
    final richTexts = tester
        .widgetList<RichText>(find.byType(RichText))
        .toList();
    for (final rt in richTexts) {
      final root = rt.text;
      if (root is TextSpan && root.children != null) {
        for (final child in root.children!) {
          if (child is TextSpan && child.text == word) return child;
        }
      }
    }
    throw StateError('Span "$word" not found');
  }

  testWidgets(
    'marking a word known recolors ALL its occurrences across sections without losing scroll position',
    (tester) async {
      final player = _FakeNarration();
      final data = buildFakeStory();
      final cubit = await pumpReader(tester, data, player: player);
      addTearDown(cubit.close);

      // Initial unknown highlight color on 'went' spans.
      expect(
        findWordSpan(tester, 'went').style?.color,
        isNot(AppColors.textPrimary),
      );

      // Trigger first 'went' span recognizer -> opens bottom sheet with Persian meaning.
      final span1 = findWordSpan(tester, 'went');
      expect(span1.recognizer, isA<TapGestureRecognizer>());
      (span1.recognizer as TapGestureRecognizer).onTap!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('رفتن / می‌رفت'), findsWidgets);
      expect(find.text('Mark as known'), findsOneWidget);

      // Capture scroll offset before status update.
      final listFinder = find.byType(ListView);
      final offsetBefore =
          (tester.widget<ListView>(listFinder).controller ?? ScrollController())
              .hasClients
          ? Scrollable.of(tester.element(find.text('Test Story')))
                .position
                .pixels
          : 0.0;

      await tester.tap(find.text('Mark as known'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Close bottom sheet.
      await tester.tapAt(const Offset(20, 40));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      // All 3 occurrences (in 2 different sections!) are now normal known color.
      for (final rt in tester.widgetList<RichText>(find.byType(RichText))) {
        final root = rt.text;
        if (root is TextSpan && root.children != null) {
          for (final child in root.children!) {
            if (child is TextSpan && child.text == 'went') {
              expect(child.style?.color, AppColors.textPrimary);
            }
          }
        }
      }
      final store = sl<StoryKnowledgeStore>();
      expect(store.statusFor('l_go'), ReaderWordStatus.known);
      final offsetAfter = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position
          .pixels;
      expect(offsetAfter, equals(offsetBefore));

      // Fresh store (simulating app restart) sees persisted known status.
      final fresh = StoryKnowledgeStore(local: LocalStoryDataSource(db));
      await fresh.preload(lemmaIds: ['l_go'], lemmaEnglishById: {'l_go': 'go'});
      expect(fresh.statusFor('l_go'), ReaderWordStatus.known);
    },
  );

  testWidgets(
    'audio failures do not affect reading and playback highlight only uses verified timings',
    (tester) async {
      final player = _FakeNarration()..failOnPlay = true;
      final data = buildFakeStory(includeTimings: true);
      final cubit = await pumpReader(tester, data, player: player);
      addTearDown(cubit.close);

      // Play with simulated audio failure -> reading state intact, error notice shown.
      await cubit.playSection(0);
      await tester.pump();
      // BlocListener consumed audioNotice and surfaced a non-blocking SnackBar.
      expect(find.byType(SnackBar), findsOneWidget);
      expect(cubit.state.audioNotice, isNull);
      expect(cubit.state.isPlaying, isFalse);
      expect(cubit.state.sections.length, 2); // reading unaffected
      // Word spans still present and interactive.
      expect(findWordSpan(tester, 'went').recognizer, isNotNull);

      // Simulate verified-timings playback.
      player.failOnPlay = false;
      await cubit.playSection(0);
      await tester.pump();
      expect(cubit.state.isPlaying, isTrue);
      player.posCtrl.add(const Duration(milliseconds: 200));
      await tester.pump();
      expect(cubit.state.activeTokenId, 's0:t1');
      // Gap between verified timings -> no spoken word highlight.
      player.posCtrl.add(const Duration(milliseconds: 500));
      await tester.pump();
      expect(cubit.state.activeTokenId, isNull);

      // Section without verified timings -> NEVER estimates highlight by position.
      expect(cubit.state.sections[1].section.hasVerifiedTimings, isFalse);
      await cubit.playSection(1);
      await tester.pump();
      expect(cubit.state.isPlaying, isTrue);
      player.posCtrl.add(const Duration(milliseconds: 200));
      await tester.pump();
      expect(cubit.state.activeTokenId, isNull);
    },
  );
}
