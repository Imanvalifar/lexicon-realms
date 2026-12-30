import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lexicon_realms/features/books/data/datasources/book_local_data_source.dart';
import 'package:lexicon_realms/features/books/data/datasources/gutenberg_api.dart';
import 'package:lexicon_realms/features/books/data/datasources/librivox_api.dart';
import 'package:lexicon_realms/features/books/data/repositories/book_repository_impl.dart';
import 'package:lexicon_realms/features/books/domain/services/reviewed_classic.dart';
import 'package:lexicon_realms/features/library/data/edition_store.dart';
import 'package:lexicon_realms/features/library/data/library_repository.dart';
import 'package:lexicon_realms/features/library/domain/download_control.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reviewed_edition.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/download_cubit.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_markdown_parser.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/story_models.dart';
import 'package:lexicon_realms/features/story_reader/domain/repositories/story_repository.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_tokenizer.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

class _Artwork extends CachingAssetBundle {
  bool offline = false;
  @override
  Future<ByteData> load(String key) async {
    if (offline) throw const SocketException('offline');
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

class _Library extends Fake implements LibraryRepository {
  @override
  final _Stories stories = _Stories();
}

class _Stories extends Fake implements StoryRepository {
  int attempts = 0;
  late final StorySummary summary;
  @override
  Future<StorySummary> downloadStory(
    String uid, {
    void Function(double)? onProgress,
    DownloadControl? control,
  }) async {
    if (++attempts == 1) {
      await control!.aborted;
      control.check();
    }
    if (attempts == 2) throw const SocketException('offline');
    return summary;
  }
}

void main() {
  final raw = File('assets/data/reading_editions.json').readAsStringSync();
  final editions = ReviewedEdition.parse(raw);
  final sample = editions['global_storybooks:0087']!;
  final items = editions.values.map(LibraryItem.story).toList();
  const kids = CatalogPolicy(children: true);
  const adult = CatalogPolicy(children: false);

  test('world priorities, child allowlist, deduplication and exact license version', () {
    expect(adult.order, [
      CatalogSource.gutenberg,
      CatalogSource.librivox,
      CatalogSource.standard,
      CatalogSource.lida,
      CatalogSource.canada,
    ]);
    expect(kids.order, [
      CatalogSource.canada,
      CatalogSource.lida,
      CatalogSource.global,
      CatalogSource.gutenberg,
      CatalogSource.librivox,
    ]);
    expect(adult.rank(items.reversed).first.source, CatalogSource.lida);
    final corporate = items.firstWhere(
      (item) => item.story!.author.startsWith('LIDA '),
    );
    expect(corporate.author, isEmpty);
    expect(
      corporate.story!.attributionSummary,
      contains(corporate.story!.author),
    );
    final children = kids.rank([
      ...items.reversed,
      LibraryItem.story(sample, sourceOverride: CatalogSource.global),
    ]);
    expect(children.first.source, CatalogSource.canada);
    expect(children.length, editions.values.where((e) => e.children).length);
    expect(children.every((e) => e.edition!.children), isTrue);
    expect(
      editions['global_storybooks:0089']!.summary.license.code,
      'CC BY 4.0',
    );
    expect(sample.summary.license.code, 'CC BY 3.0');
    final input = jsonDecode(raw) as Map;
    for (final row in input['editions'] as List) {
      row['license'] = 'CC BY-NC';
    }
    expect(ReviewedEdition.parse(jsonEncode(input)), isEmpty);
  });

  test(
    'manager coalesces edition aliases and permits cancellation and retry',
    () async {
      final repo = _Library();
      repo.stories.summary = sample.summary;
      final manager = DownloadCubit(repo);
      addTearDown(manager.close);
      final item = LibraryItem.story(sample);
      final transfer = manager.start(item, DownloadKind.text);
      expect(
        await manager.start(
          LibraryItem.story(sample, sourceOverride: CatalogSource.global),
          DownloadKind.text,
        ),
        isFalse,
      );
      expect(repo.stories.attempts, 1);
      manager.cancel(manager.state[item.uid]!);
      expect(await transfer, isFalse);
      expect(manager.state[item.uid]!.status, TransferStatus.cancelled);
      expect(await manager.retry(manager.state[item.uid]!), isFalse);
      expect(manager.state[item.uid]!.status, TransferStatus.failed);
      expect(await manager.retry(manager.state[item.uid]!), isTrue);
      expect(manager.state[item.uid]!.progress, 1);
    },
  );

  test('an unverified recording never reaches a player', () {
    final clip = sample.clips.first;
    expect(clip.matches('${sample.opening} extra'), isFalse);
    expect(
      () => clip.extract(Uint8List(clip.bytes), sample.opening),
      throwsFormatException,
    );
  });

  test(
    'reviewed US classic needs territory opt-in and rejects changed bytes',
    () {
      const item = LibraryItem.book(ReviewedClassic.book);
      expect(kids.permits(item), isFalse);
      expect(adult.permits(item), isFalse);
      expect(
        const CatalogPolicy(children: true, usPublicDomain: true).permits(item),
        isTrue,
      );
      expect(
        () => ReviewedClassic.section(Uint8List(5)),
        throwsFormatException,
      );
      expect(CatalogPolicy.isUnbranded('visit https://example.org'), isFalse);
    },
  );

  test(
    'downloaded picture book pages reopen offline and are removable',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final source = _Artwork();
      final bundle = IllustrationBundle(db, assets: source);
      await bundle.save(sample, DownloadControl());
      source.offline = true;
      final restored = IllustrationBundle(db, assets: source);
      for (var page = 1; page <= sample.summary.sectionCount + 1; page++) {
        final path = sample.illustration(page);
        expect(
          (await restored.load(path)).lengthInBytes,
          File(path).lengthSync(),
        );
      }
      await restored.remove(sample.summary.uid);
      await expectLater(
        restored.load(sample.illustration(2)),
        throwsA(isA<SocketException>()),
      );
    },
  );
  test(
    'concurrent classic lookups complete and share one cached result',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final calls = <Uri>[];
      final client = MockClient((request) async {
        calls.add(request.url);
        if (request.url.host == 'librivox.org') {
          return http.Response('{"books":[]}', 200);
        }
        return http.Response(
          '{"results":[{"id":11,"title":"Alice", "languages":["en"],"copyright":false}]}',
          200,
        );
      });
      final repo = BookRepositoryImpl(
        local: BookLocalDataSource(db),
        librivox: LibriVoxApi(client: client),
        gutendex: GutendexClient(client: client),
        opds: GutenbergOpdsClient(client: client),
        resolverProvider: () => throw UnimplementedError(),
        audioDirectoryProvider: () => throw UnimplementedError(),
        httpClient: client,
      );
      final result = await Future.wait([repo.discover(), repo.discover()])
          .timeout(const Duration(seconds: 4));
      expect(result.first.single.gutenbergId, '11');
      expect(result.last.single.uid, result.first.single.uid);
      expect((await repo.discover()).single.uid, result.first.single.uid);
      expect(calls, hasLength(2));
    },
  );

  const fixtures = String.fromEnvironment('LEXICON_FIXTURES');
  if (fixtures.isEmpty) return;
  test('approved mirror text omits license, imprint and illustration cues', () {
    final text = ReviewedClassic.section(
      File('$fixtures/pg.check').readAsBytesSync(),
    ).text;
    expect(text, startsWith('Once upon a time'));
    expect(text, endsWith('blackberries for supper.'));
    expect(text, isNot(contains('[Illustration]')));
    expect(CatalogPolicy.isUnbranded(text), isTrue);
  });
  String source(ReviewedEdition entry) =>
      entry.summary.provider == StoryProvider.lida ? 'lida' : 'sbc';
  List<StorySection> sections(ReviewedEdition entry, {bool fa = false}) {
    final file = fa ? entry.persian! : entry.english;
    final name = file.uri.pathSegments.last;
    final bytes = File(
      '$fixtures/${source(entry)}-source/${fa ? "fa" : "en"}/$name',
    ).readAsBytesSync();
    return const StoryMarkdownParser()
        .parse(
          markdown: file.decode(bytes),
          provider: entry.summary.provider,
          sourceId: entry.summary.sourceId,
          filename: name,
        )
        .sections;
  }

  Uint8List sampleBytes(ReviewedEdition e, int i) {
    final page = (i + 2).toString().padLeft(2, '0');
    return File(
      '$fixtures/samples/${e.summary.provider.wireName}-${e.summary.sourceId}-$page.mp3',
    ).readAsBytesSync();
  }

  test(
    'real editions reproduce displayed text and all 23 approved audio windows',
    () {
      var clips = 0;
      for (final e in editions.values) {
        final en = sections(e);
        final fa = sections(e, fa: true);
        expect(en, hasLength(e.summary.sectionCount));
        expect(fa, hasLength(en.length));
        final tokens = [
          for (final part in en)
            TokenizedSection(
              section: part,
              tokens: const StoryTokenizer().tokenize(
                part.text,
                sectionId: part.id,
              ),
            ),
        ];
        expect(e.matchesText(tokens), isTrue, reason: e.summary.title);
        for (final (i, clip) in e.clips.indexed) {
          final original = sampleBytes(e, i);
          final bounded = clip.extract(original, en[i].text);
          expect(
            bounded,
            orderedEquals(original.sublist(clip.startByte, clip.endByte)),
          );
          expect(clip.timings(tokens[i]), hasLength(clip.cues.length));
          expect(clip.wordAt(clip.timings(tokens[i]), clip.durationMs), isNull);
          clips++;
        }
      }
      expect(clips, 23);
    },
  );

  test('interrupted media resumes per verified file and survives offline SQLite re-open', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final dir = await Directory.systemTemp.createTemp('lexicon-audio-');
    addTearDown(() => dir.delete(recursive: true));
    final content = StoryContent(
      summary: sample.summary,
      sections: sections(sample),
    );
    var network = true;
    var fail = true;
    final reads = <Uri>[];
    final client = MockClient((request) async {
      if (!network) throw StateError('unexpected network after download');
      reads.add(request.url);
      if (request.url == sample.persian!.uri) {
        final name = request.url.pathSegments.last;
        return http.Response.bytes(
          File('$fixtures/sbc-source/fa/$name').readAsBytesSync(),
          200,
        );
      }
      final index = sample.clips.indexWhere((clip) => clip.uri == request.url);
      if (index == 1 && fail) return http.Response('error', 503);
      return http.Response.bytes(sampleBytes(sample, index), 200);
    });
    final store = EditionStore(db, () async => dir, client: client);
    addTearDown(store.dispose);
    await store.downloadPersian(sample, DownloadControl());
    await expectLater(
      store.downloadAudio(sample, content, DownloadControl()),
      throwsA(isA<http.ClientException>()),
    );
    expect((await store.list())[sample.summary.uid]!.sections, 1);
    fail = false;
    await store.downloadAudio(sample, content, DownloadControl());
    expect(reads.where((u) => u == sample.clips.first.uri), hasLength(1));
    network = false;
    final restored = EditionStore(db, () async => dir, client: client);
    expect(
      await restored.translation(sample),
      sections(sample, fa: true).map((s) => s.text).toList(),
    );
    for (final section in content.sections) {
      final bytes = await restored.recording(
        sample,
        section,
        DownloadControl(),
      );
      final clip = sample.clips[section.index];
      expect(bytes.length, clip.endByte - clip.startByte);
    }
    await restored.remove(sample.summary.uid);
    expect(await restored.list(), isEmpty);
    expect(dir.listSync(), isEmpty);
  });
}
