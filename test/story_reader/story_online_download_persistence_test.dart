import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/local_story_data_source.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/story_lemma_data_source.dart';
import 'package:lexicon_realms/features/story_reader/data/repositories/story_repository_impl.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_knowledge_store.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/reader_word_status.dart';
import 'package:lexicon_realms/features/story_reader/domain/repositories/story_repository.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_lemma_resolver.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

const _mdText = '''# The weather

##
It is sunny.

##
The children went home.

##
* License: CC BY
* Text: Test Author
* Illustration: Test Illustrator
* Language: en
''';

void main() {
  late AppDatabase db;
  late Directory tempDir;

  setUp(() async {
    db = AppDatabase.memory();
    tempDir = Directory.systemTemp.createTempSync('story_test_');
    await db.customStatement(
      "INSERT INTO words (id, english, frequency_rank, source_list) VALUES ('w_go', 'go', 10, 'test')",
    );
    await db.customStatement(
      "INSERT INTO word_forms (form, word_id, form_type) VALUES ('went', 'w_go', 'past')",
    );
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  StoryRepositoryImpl makeRepo(
    bool online, {
    List<http.BaseRequest>? recorded,
  }) {
    final client = MockClient((request) async {
      recorded?.add(request);
      if (!online) throw http.ClientException('Offline');
      final url = request.url.toString();
      if (url.contains(
        'api.github.com/repos/global-asp/lida-source/contents',
      )) {
        return http.Response(
          '[{"name":"0023_the-weather.md"},{"name":"README.md"}]',
          200,
        );
      }
      if (url.contains('api.github.com/repos/global-asp/sbc-source/contents')) {
        return http.Response('[]', 200);
      }
      if (url.endsWith('0023_the-weather.md')) {
        return http.Response(_mdText, 200);
      }
      // Audio URLs: return genuine MP3 bytes unless query asks to simulate HTML challenge.
      final mp3 = List<int>.filled(3000, 0)
        ..[0] = 0xFF
        ..[1] = 0xFB
        ..[2] = 0x90;
      return http.Response.bytes(
        mp3,
        200,
        headers: {'content-type': 'audio/mpeg'},
      );
    });
    return StoryRepositoryImpl(
      local: LocalStoryDataSource(db),
      resolverProvider: () async =>
          StoryLemmaResolver(await StoryLemmaDataSource.load(db)),
      audioDirectoryProvider: () async => tempDir,
      httpClient: client,
    );
  }

  test('no bundled offline data; story persists after user download, survives offline restart, audio MP3 saved locally, deletion keeps vocabulary', () async {
    final onlineRepo = makeRepo(true);

    // Before any user download, local offline library is EMPTY.
    final initialOffline = await onlineRepo.getOfflineStories();
    expect(initialOffline, isEmpty);

    // Live catalog fetched from GitHub sources (not bundled assets).
    final catalog = await onlineRepo.getCatalog(refresh: true);
    expect(catalog.length, 1);
    expect(catalog.first.uid, 'lida:0023');
    expect(catalog.first.license.code, 'CC BY 4.0');
    expect(catalog.first.bundled, isFalse);

    // Download story text: saved to SQLite with canonical lemma mapping.
    final summary = await onlineRepo.downloadStory('lida:0023');
    expect(summary.sectionCount, 2);

    // Download audio: genuine MP3 files saved on device.
    await onlineRepo.downloadAudio('lida:0023');
    final localAfterAudio = await onlineRepo.getLocalStory('lida:0023');
    expect(localAfterAudio, isNotNull);
    final s0Path = localAfterAudio!.content.sections[0].localAudioPath;
    expect(s0Path, isNotNull);
    expect(File(s0Path!).existsSync(), isTrue);
    expect(File(s0Path).readAsBytesSync().sublist(0, 2), [0xFF, 0xFB]);

    // Set vocabulary knowledge (should survive deleting story downloads).
    final knowledge = StoryKnowledgeStore(local: LocalStoryDataSource(db));
    await knowledge.setExplicitStatus(
      lemmaId: 'w_go',
      lemmaEnglish: 'go',
      status: ReaderWordStatus.known,
    );

    // Simulate offline + full app restart (brand-new repository instance).
    final offlineRepo = makeRepo(false);
    final offlineList = await offlineRepo.getOfflineStories();
    expect(offlineList.length, 1);
    expect(offlineList.first.title, 'The weather');
    final reopened = await offlineRepo.getLocalStory('lida:0023');
    expect(reopened, isNotNull);
    expect(reopened!.content.sections[1].text, 'The children went home.');
    expect(
      reopened.tokenized[1].tokens.any(
        (t) => t.lemma == 'go' && t.text == 'went',
      ),
      isTrue,
    );
    // Downloaded MP3 still linked for offline playback.
    expect(reopened.content.sections[0].localAudioPath, s0Path);
    // Knowledge also still present.
    final k2 = StoryKnowledgeStore(local: LocalStoryDataSource(db));
    await k2.preload(lemmaIds: ['w_go'], lemmaEnglishById: {'w_go': 'go'});
    expect(k2.statusFor('w_go'), ReaderWordStatus.known);

    // User deletes all downloaded offline data -> text/audio gone, vocabulary kept.
    await offlineRepo.deleteAllDownloadedStories();
    expect(await offlineRepo.getOfflineStories(), isEmpty);
    expect(File(s0Path).existsSync(), isFalse);
    final k3 = StoryKnowledgeStore(local: LocalStoryDataSource(db));
    await k3.preload(lemmaIds: ['w_go'], lemmaEnglishById: {'w_go': 'go'});
    expect(k3.statusFor('w_go'), ReaderWordStatus.known);
  });

  test('audio download rejects HTML challenge pages and never corrupts offline story text', () async {
    final onlineRepo = makeRepo(true);
    await onlineRepo.getCatalog(refresh: true);
    await onlineRepo.downloadStory('lida:0023');

    // Mock client that returns HTML challenge page for audio URLs.
    final htmlClient = MockClient((request) async {
      final bytes = List<int>.generate(2000, (i) => i % 100);
      bytes[0] = 0x3c; // '<html...'
      return http.Response.bytes(
        bytes,
        200,
        headers: {'content-type': 'text/html'},
      );
    });
    final repoHtmlAudio = StoryRepositoryImpl(
      local: LocalStoryDataSource(db),
      resolverProvider: () async =>
          StoryLemmaResolver(await StoryLemmaDataSource.load(db)),
      audioDirectoryProvider: () async => tempDir,
      httpClient: htmlClient,
    );
    await expectLater(
      repoHtmlAudio.downloadAudio('lida:0023'),
      throwsA(isA<StoryAudioDownloadException>()),
    );
    final local = await onlineRepo.getLocalStory('lida:0023');
    expect(
      local!.content.sections.every((s) => s.localAudioPath == null),
      isTrue,
    );
    expect(local.content.sections[0].text, 'It is sunny.');
  });
}
