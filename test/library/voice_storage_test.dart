import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/features/library/data/speech/narration_cache.dart';
import 'package:lexicon_realms/features/library/data/speech/voice_pack_store.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

void main() {
  late Directory root;
  late AppDatabase db;
  late NarrationCache cache;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('lexicon-voices-');
    db = AppDatabase.memory();
    cache = NarrationCache(db, root);
  });
  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  final bytes = List.generate(256, (i) => i);
  final digest = sha256.convert(bytes).toString();
  PackSpec spec({String name = 'model.bin'}) => PackSpec(
    id: 'example',
    version: '1',
    title: 'Local voice',
    installedBytes: bytes.length,
    files: [(name: name, size: bytes.length, sha256: digest)],
    treeHash: sha256.convert(utf8.encode('$name\u0000$digest\n')).toString(),
  );
  VoicePackStore packs(OpenPackFile open, {int free = 50000000}) =>
      VoicePackStore(
        root,
        cache,
        [spec()],
        open: open,
        freeBytes: (_) async => free,
      );
  test(
    'low disk and unsafe manifests fail before reading a single byte',
    () async {
      var opened = false;
      final store = packs((f, offset, c) async {
        opened = true;
        return const Stream.empty();
      }, free: 40);
      addTearDown(store.dispose);
      await store.install('example');
      expect(store.packs.single.status, PackStatus.lowSpace);
      expect(opened, isFalse);
      expect(() => spec(name: '../outside').validate(), throwsFormatException);
    },
  );
  test(
    'a failed device probe never promotes a pack, retry reuses verified bytes',
    () async {
      var downloads = 0, probes = 0;
      final store = VoicePackStore(
        root,
        cache,
        [spec()],
        open: (file, offset, control) async {
          downloads++;
          return Stream.value(bytes);
        },
        freeBytes: (_) async => 50000000,
        verifyRuntime: (dir, control) async {
          expect(await File('${dir.path}/model.bin').readAsBytes(), bytes);
          if (++probes == 1) throw VoiceFailure.failed;
        },
      );
      addTearDown(store.dispose);
      await store.install('example');
      expect(store.installedPath('example'), isNull);
      expect(store.packs.single.status, PackStatus.failed);
      await store.install('example');
      expect(store.packs.single.status, PackStatus.installed);
      expect(downloads, 1);
      expect(probes, 2);
    },
  );

  test('discarding a paused installation clears its partial data', () async {
    final store = packs(
      (_, offset, control) async => Stream.value(bytes.sublist(0, 128)),
    );
    addTearDown(store.dispose);
    await store.install('example');
    expect(store.installedPath('example'), isNull);
    final reopened = packs(
      (_, offset, control) async => throw StateError('unexpected download'),
    );
    addTearDown(reopened.dispose);
    await reopened.refresh();
    expect(reopened.packs.single.status, PackStatus.interrupted);
    await reopened.remove('example');
    expect(reopened.packs.single.status, PackStatus.available);
    expect(await Directory('${root.path}/voices/example').exists(), isFalse);
  });

  test('cancel, restart, resume and deduplicate one atomic install', () async {
    final starts = <int>[];
    final started = Completer<void>();
    final hold = Completer<void>();
    Stream<List<int>> data(int offset) async* {
      yield bytes.sublist(offset, 128);
      if (offset == 0) {
        started.complete();
        await hold.future;
      }
      yield bytes.sublist(128);
    }

    Future<Stream<List<int>>> source(
      PackFile f,
      int offset,
      dynamic control,
    ) async {
      starts.add(offset);
      return data(offset);
    }

    final store = packs(source);
    addTearDown(store.dispose);
    final first = store.install('example');
    await started.future;
    await store.install('example');
    expect(store.installedPath('example'), isNull);
    store.cancel('example');
    hold.complete();
    await first;
    expect(store.packs.single.status, PackStatus.interrupted);
    // Resuming needs only the remainder and safety margin on disk.
    final reopened = packs(source, free: 8 * 1024 * 1024 + 128);
    addTearDown(reopened.dispose);
    await reopened.refresh();
    expect(reopened.packs.single.status, PackStatus.interrupted);
    await reopened.install('example');
    await reopened.install('example');
    expect(starts, [0, 128]);
    expect(reopened.packs.single.status, PackStatus.installed);
    final model = File('${reopened.installedPath("example")}/model.bin');
    expect(await model.readAsBytes(), bytes);
    await model.writeAsBytes(bytes.reversed.toList());
    final verify = packs(source);
    addTearDown(verify.dispose);
    await verify.refresh();
    expect(verify.packs.single.status, PackStatus.damaged);
    expect(verify.installedPath('example'), isNull);
    await verify.remove('example');
    expect(await model.exists(), isFalse);
  });

  test(
    'a wrong digest cannot activate a model and a retry can recover',
    () async {
      var bad = true;
      final store = packs(
        (f, offset, c) async =>
            Stream.value(bad ? bytes.reversed.toList() : bytes),
      );
      addTearDown(store.dispose);
      await store.install('example');
      expect(store.packs.single.status, PackStatus.damaged);
      bad = false;
      await store.install('example');
      expect(store.packs.single.status, PackStatus.installed);
    },
  );

  test(
    'cache key, persistence, integrity and downloaded book isolation',
    () async {
      String key({
        String voice = 'a',
        double speed = 1,
        String version = '1',
        String normalization = '1',
        String text = 'read',
      }) => NarrationCache.key(
        (
          text: text,
          language: VoiceLanguage.english,
          style: VoiceStyle(rate: speed),
        ),
        engine: 'local',
        version: version,
        voice: voice,
        normalization: normalization,
      );
      expect({
        key(),
        key(speed: 1.2),
        key(voice: 'b'),
        key(version: '2'),
        key(normalization: '2'),
        key(text: 'Read'),
      }, hasLength(6));
      final original = File('${root.path}/recording.mp3');
      await original.writeAsBytes(bytes);
      await cache.write(key(), Uint8List.fromList(bytes));
      final reopened = NarrationCache(db, root);
      expect(await reopened.read(key()), bytes);
      await File('${root.path}/utterances/${key()}.wav')
          .writeAsBytes(bytes.reversed.toList());
      expect(await reopened.read(key()), isNull);
      await reopened.setLimit(0);
      await reopened.write(key(), Uint8List.fromList(bytes));
      expect(reopened.bytes, 0);
      await reopened.clear();
      expect(await original.readAsBytes(), bytes);
      final other = NarrationCache(db, root);
      await other.refresh();
      expect(other.limitMiB, 0);
    },
  );
}
