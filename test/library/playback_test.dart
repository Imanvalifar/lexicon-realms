import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart' show PlayerState;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/core/services/tts/native_voice_provider.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/features/library/data/recording_transport.dart';
import 'package:lexicon_realms/features/library/data/segment_buffer.dart';
import 'package:lexicon_realms/features/library/data/sqlite_progress_store.dart';
import 'package:lexicon_realms/features/library/domain/download_control.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/listening_title.dart';
import 'package:lexicon_realms/features/library/domain/reader_preferences.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/domain/reviewed_edition.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_state.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/reader_preferences_cubit.dart';
import 'package:lexicon_realms/features/story_reader/data/services/narration_player.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/story_models.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_tokenizer.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Transport extends Fake implements RecordingTransport {
  late void Function(int) tick;
  late void Function() ended;
  late void Function() interrupt;
  int starts = 0;
  int offset = 0;
  @override
  bool ready = false;
  @override
  Future<void> start(
    ListeningPart part, {
    required int position,
    required double rate,
    required void Function(int) onPosition,
    required void Function() onComplete,
    required void Function() onPause,
    required void Function() onError,
  }) async {
    starts++;
    offset = position;
    tick = onPosition;
    ended = onComplete;
    interrupt = onPause;
    ready = true;
  }

  @override
  Future<void> stop() async {
    ready = false;
  }

  @override
  Future<void> dispose() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> pause() async {}
  @override
  Future<void> seek(int ms) async {
    offset = ms;
  }
}

class _Voice extends Fake implements VoiceProvider {
  final calls = <(String, String?)>[];
  bool available = true;
  VoiceLanguage? missing;
  VoiceLanguage? failing;
  VoiceLanguage? interrupted;
  @override
  Future<bool> supports(VoiceLanguage language) async =>
      available && language != missing;
  @override
  Future<void> speak({
    required String text,
    required VoiceLanguage language,
    required VoiceStyle style,
    WordBoundary? onWord,
  }) async {
    if (language == failing) throw VoiceFailure.failed;
    calls.add((text, style.id));
    onWord?.call(0, 1);
    if (language == interrupted) throw VoiceFailure.interrupted;
  }

  @override
  Future<void> stop() async {}
}

class _Device extends Fake implements FlutterTts {
  @override
  Future<dynamic> get getDefaultEngine async => selected;
  String selected = 'first';
  String connected = 'first';
  bool installed = false;

  @override
  Future<dynamic> setEngine(String engine) async {
    connected = engine;
  }

  @override
  Future<dynamic> get getLanguages async => ['en-US', if (installed) 'fa-IR'];

  @override
  Future<dynamic> get getVoices async => [
    if (connected == 'second' && installed)
      {'locale': 'fa-IR', 'name': 'offline', 'network_required': '0'},
    {
      'locale': 'fa-IR',
      'name': 'not ready',
      'features': 'notInstalled',
      'network_required': '0',
    },
    {'locale': 'fa-IR', 'name': 'cloud', 'network_required': '1'},
    {'locale': 'fa-IR', 'name': 'unknown', 'network_required': '?'},
    {'locale': 'en-US', 'name': 'local', 'network_required': '0'},
  ];
}

void main() {
  test('Android refresh reconnects the changed engine and verifies installation after returning', () async {
    final engine = _Device();
    final native = NativeVoiceProvider(engine: engine);
    addTearDown(native.dispose);
    expect(await native.supports(VoiceLanguage.persian), isFalse);
    engine.selected = 'second';
    await native.voices(refresh: true);
    expect(engine.connected, 'second');
    expect(await native.supports(VoiceLanguage.persian), isFalse);
    engine.installed = true;
    await native.voices(refresh: true);
    expect(await native.supports(VoiceLanguage.persian), isTrue);
    expect(await native.supports(VoiceLanguage.english), isTrue);
  });

  test('Android only offers confirmed installed offline voices', () async {
    final native = NativeVoiceProvider(engine: _Device());
    addTearDown(native.dispose);
    expect((await native.voices()).single.name, 'local');
    expect(await native.supports(VoiceLanguage.persian), isFalse);
    expect(await native.supports(VoiceLanguage.english), isTrue);
  });
  test(
    'completion or release never sends pause before the next recording',
    () async {
      final events = AudioplayersNarrationPlayer.playbackChanges(
        Stream.fromIterable([
          PlayerState.playing,
          PlayerState.completed,
          PlayerState.stopped,
          PlayerState.playing,
          PlayerState.paused,
        ]),
      );
      expect(await events.toList(), [true, true, false]);
    },
  );
  final item = LibraryItem.story(
    ReviewedEdition.parse(
      File('assets/data/reading_editions.json').readAsStringSync(),
    )['global_storybooks:0087']!,
  );
  final title = ListeningTitle(item, [
    for (var i = 0; i < 2; i++)
      ListeningPart(
        number: i,
        durationMs: 1200,
        audio: (_) async => Uint8List(0),
        tokens: () async =>
            const StoryTokenizer().tokenize('Read.', sectionId: 's$i'),
        timings: const [WordTiming(tokenId: 't', startMs: 100, endMs: 300)],
      ),
  ]);
  test('the active consumer keeps the fetch when prefetch cancels, and failures are retryable', () async {
    final buffer = SegmentBuffer();
    final ahead = DownloadControl();
    final started = Completer<DownloadControl>();
    final bytes = Completer<Uint8List>();
    final warm = buffer.read('a', ahead, (source) {
      started.complete(source);
      return bytes.future;
    });
    final source = await started.future;
    final foreground = buffer.read(
      'a',
      DownloadControl(),
      (_) => throw StateError('duplicate request'),
    );
    ahead.cancel();
    await expectLater(warm, throwsA(isA<DownloadCancelled>()));
    expect(source.cancelled, isFalse);
    bytes.complete(Uint8List.fromList([5, 4]));
    expect(await foreground, [5, 4]);
    expect(
      await buffer.read(
        'a',
        DownloadControl(),
        (_) => throw StateError('missed cache'),
      ),
      [5, 4],
    );
    await expectLater(
      buffer.read('b', DownloadControl(), (_) => throw const FormatException()),
      throwsFormatException,
    );
    expect(
      await buffer.read('b', DownloadControl(), (_) async => Uint8List(4)),
      hasLength(4),
    );
    buffer.clear();
  });

  test('rolling preparation starts only after playback and cancels on seek and dismiss', () async {
    final transport = _Transport();
    final player = PlaybackCubit(transport: transport);
    addTearDown(player.close);
    final queued = <int, DownloadControl>{};
    final tracks = ListeningTitle(item, [
      for (var i = 0; i < 4; i++)
        ListeningPart(
          number: i,
          tokens: () async => [],
          durationMs: 1200,
          audio: (_) async => Uint8List(1),
          prepareAudio: (control) async {
            expect(transport.starts, greaterThan(0));
            queued[i] = control;
            await control.aborted;
          },
        ),
    ]);
    await player.open(tracks);
    expect(queued.keys, [1]);
    await player.select(2);
    expect(queued[1]!.cancelled, isTrue);
    expect(queued.keys, [1, 3]);
    await player.dismiss();
    expect(queued[3]!.cancelled, isTrue);
  });

  test(
    'SQLite keeps read, listen and bookmarks distinct across new sessions',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final progress = SqliteProgressStore(db);
      final read = ReadingPosition(
        uid: item.uid,
        activity: Activity.read,
        part: 1,
        scroll: .47,
      );
      await progress.save(read);
      await progress.bookmark(read);
      await progress.bookmark(read);
      final source = _Transport();
      final first = PlaybackCubit(transport: source, progress: progress);
      await first.open(title, part: 1);
      source.tick(320);
      source.interrupt();
      expect(first.state.status, PlayerStatus.paused);
      await first.close();
      final fresh = SqliteProgressStore(db);
      final restored = _Transport();
      final next = PlaybackCubit(transport: restored, progress: fresh);
      addTearDown(next.close);
      await next.open(title);
      expect(next.state.index, 1);
      expect(restored.offset, 320);
      expect((await fresh.find(item.uid, Activity.read))?.scroll, .47);
      final marks = await fresh.bookmarks(item.uid);
      expect(marks, hasLength(1));
      await fresh.removeBookmark(marks.single.bookmarkId!);
      expect(await fresh.bookmarks(item.uid), isEmpty);
    },
  );

  test('clip-relative seek crosses sections, drops stale callbacks and stops at the final frame', () async {
    final engine = _Transport();
    final player = PlaybackCubit(transport: engine);
    addTearDown(player.close);
    await player.open(title);
    final lateEnd = engine.ended;
    engine.tick(100);
    expect(player.state.tokenId, 't');
    engine.tick(300);
    expect(player.state.tokenId, isNull);
    await player.seekAcross(1250);
    expect(engine.offset, 50);
    expect(player.state.index, 1);
    lateEnd();
    expect(player.state.playing, isTrue);
    await player.pause();
    await player.seekAcross(400);
    expect(player.state.status, PlayerStatus.paused);
    expect(player.elapsedMs, 400);
    await player.toggle();
    expect(engine.offset, 400);
    await player.jump(1);
    expect(player.state.status, PlayerStatus.complete);
    expect(player.elapsedMs, 2400);
    expect(player.checkpoint!.completed, isTrue);
    await player.toggle();
    expect(player.state.index, 0);
    player.sleepAtEnd();
    engine.ended();
    expect(player.state.hasTimer, isFalse);
    expect(player.state.index, 0);
    expect(player.state.playing, isFalse);
  });

  test(
    'a superseded queue cannot take audio focus or restart after dismissal',
    () async {
      final gate = Completer<bool>();
      final engine = _Transport();
      final player = PlaybackCubit(
        transport: engine,
        activate: () => gate.future,
      );
      addTearDown(player.close);
      final opening = player.open(title);
      await player.stream.firstWhere((s) => s.busy);
      await player.dismiss();
      gate.complete(true);
      await opening;
      expect(engine.starts, 0);
      expect(player.state.uid, isNull);
    },
  );

  test('native selection keeps distinct accents, network hints and persisted per-language settings', () async {
    final voices = NativeVoiceProvider.parseVoices([
      {'locale': 'fa_IR', 'name': 'A', 'network_required': '1'},
      {'locale': 'en-GB', 'name': 'B'},
      {'locale': 'en-US', 'name': 'B'},
      {'locale': 'fr', 'name': 'C'},
      {'locale': 'fa-IR', 'name': 'D', 'features': 'x\tnotInstalled'},
      {'locale': 'fa_IR', 'name': 'A', 'network_required': '1'},
    ]);
    expect(voices, hasLength(3));
    expect(voices.last.requiresNetwork, isTrue);
    expect(voices[0].id, isNot(voices[1].id));
    SharedPreferences.setMockInitialValues({});
    final storage = SharedPreferencesStorageService(
      await SharedPreferences.getInstance(),
    );
    final prefs = ReaderPreferencesCubit(storage);
    await prefs.setVoice(
      VoiceLanguage.english,
      VoiceStyle(id: voices.first.id, pitch: 1.3),
    );
    await prefs.setVoice(
      VoiceLanguage.persian,
      VoiceStyle(id: voices.last.id, rate: .75),
    );
    await prefs.close();
    final restored = ReaderPreferencesCubit(storage);
    addTearDown(restored.close);
    expect(restored.state.persian.id, voices.last.id);
    expect(restored.state.english.pitch, 1.3);
    expect(restored.state.persian.rate, .75);
  });

  final paired = ListeningPart(
    number: 0,
    tokens: () async => const StoryTokenizer().tokenize(
      'Open the small blue box. Read!',
      sectionId: 's0',
    ),
    persian: 'جعبهٔ آبیِ کوچک را باز کن. بخوان!',
    durationMs: 1200,
    audio: (_) async => Uint8List(0),
  );
  final bilingual = ListeningTitle(item, [paired]);
  test('reverse order and language opt out retain original offsets', () async {
    final sequence = await paired.script(NarrationMode.persianFirst);
    expect(sequence.map((u) => u.text), [
      'جعبهٔ آبیِ کوچک را باز کن. ',
      'Open the small blue box. ',
      'بخوان!',
      'Read!',
    ]);
    expect(paired.persian!.substring(sequence[2].start), sequence[2].text);
    expect((await paired.script(NarrationMode.english)).map((u) => u.text), [
      'Open the small blue box. ',
      'Read!',
    ]);
    final mismatched = ListeningPart(
      number: 0,
      tokens: paired.tokens,
      persian: 'بخوان!',
    );
    expect(
      (await mismatched.script(NarrationMode.bilingual))
          .every((u) => u.language == VoiceLanguage.english),
      isTrue,
    );
    const settings = ReaderPreferences(
      persianFirst: true,
      sentencePauseMs: 300,
    );
    final restored = ReaderPreferences.fromJson(settings.toJson());
    expect(restored.persianFirst, isTrue);
    expect(restored.sentencePauseMs, 300);
  });
  test(
    'decoder interruption preserves the unfinished bilingual sentence',
    () async {
      final voice = _Voice()..interrupted = VoiceLanguage.persian;
      final player = PlaybackCubit(
        transport: _Transport(),
        voice: voice,
        preferences: () =>
            const ReaderPreferences(pauseMs: 0, sentencePauseMs: 0),
      );
      addTearDown(player.close);
      final stopped = player.stream.firstWhere(
        (s) =>
            s.status == PlayerStatus.failed ||
            s.status == PlayerStatus.complete,
      );
      await player.open(bilingual, mode: NarrationMode.bilingual);
      expect((await stopped).status, PlayerStatus.failed);
      expect(player.state.issue, PlaybackIssue.voice);
      expect(player.checkpoint?.sentence, 1);
      expect(voice.calls, hasLength(2));
      voice.interrupted = null;
      final done = player.stream.firstWhere(
        (s) => s.status == PlayerStatus.complete,
      );
      await player.toggle();
      await done;
      expect(voice.calls[2], voice.calls[1]);
      expect(voice.calls.last.$1, 'بخوان!');
    },
  );
  for (final failed in VoiceLanguage.values) {
    test(
      'a failed ${failed.code} sentence leaves the other language playing',
      () async {
        final voice = _Voice()..failing = failed;
        final player = PlaybackCubit(
          transport: _Transport(),
          voice: voice,
          preferences: () => const ReaderPreferences(pauseMs: 0),
        );
        addTearDown(player.close);
        final done = player.stream.firstWhere(
          (s) => s.status == PlayerStatus.complete,
        );
        await player.open(bilingual, mode: NarrationMode.bilingual);
        await done;
        expect(
          player.state.issue,
          failed == VoiceLanguage.persian
              ? PlaybackIssue.noPersian
              : PlaybackIssue.noEnglish,
        );
        expect(
          voice.calls.map((c) => c.$1),
          failed == VoiceLanguage.persian
              ? ['Open the small blue box. ', 'Read!']
              : ['جعبهٔ آبیِ کوچک را باز کن. ', 'بخوان!'],
        );
      },
    );
  }
  test(
    'a bilingual fallback resumes the verified clip at the stored offset',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final store = SqliteProgressStore(db);
      await store.save(
        ReadingPosition(
          uid: item.uid,
          activity: Activity.listen,
          part: 0,
          milliseconds: 430,
          durationMs: 1200,
        ),
      );
      final engine = _Transport();
      final player = PlaybackCubit(
        transport: engine,
        progress: store,
        voice: _Voice()..available = false,
        preferences: () =>
            const ReaderPreferences(language: ReadingMode.bilingual),
      );
      addTearDown(player.close);
      await player.open(bilingual);
      expect(engine.offset, 430);
      expect(player.state.issue, PlaybackIssue.noPersian);
    },
  );

  test(
    'a bilingual request with no device voices uses verified English audio',
    () async {
      final engine = _Transport();
      final player = PlaybackCubit(
        transport: engine,
        voice: _Voice()..available = false,
      );
      addTearDown(player.close);
      await player.open(bilingual, mode: NarrationMode.bilingual);
      expect(player.state.issue, PlaybackIssue.noPersian);
      expect(player.state.mode, NarrationMode.recording);
      expect(engine.starts, 1);
    },
  );
  test(
    'pause cancels a pending language switch and dismiss cancels auto advance',
    () async {
      final voice = _Voice();
      final player = PlaybackCubit(
        transport: _Transport(),
        voice: voice,
        preferences: () =>
            const ReaderPreferences(pauseMs: 900, sentencePauseMs: 200),
      );
      addTearDown(player.close);
      await player.open(bilingual, mode: NarrationMode.bilingual);
      await Future<void>.delayed(Duration.zero);
      await player.pause();
      await Future<void>.delayed(Duration.zero);
      expect(voice.calls, hasLength(1));
      expect(player.state.status, PlayerStatus.paused);
      await player.dismiss();
      expect(player.state.uid, isNull);
    },
  );

  test('bilingual speech uses the displayed sections in order and skips no final word', () async {
    final voice = _Voice();
    final player = PlaybackCubit(
      transport: _Transport(),
      voice: voice,
      preferences: () => const ReaderPreferences(
        english: VoiceStyle(id: 'en'),
        persian: VoiceStyle(id: 'fa'),
        pauseMs: 1,
      ),
    );
    addTearDown(player.close);
    final text = ListeningTitle(item, [
      ListeningPart(
        number: 0,
        tokens: () async =>
            const StoryTokenizer().tokenize('Read. Listen!', sectionId: 's0'),
        persian: 'بخوان. گوش کن!',
      ),
    ]);
    final done = player.stream.firstWhere(
      (s) => s.status == PlayerStatus.complete,
    );
    await player.open(text, mode: NarrationMode.bilingual);
    await done;
    expect(voice.calls, [
      ('Read. ', 'en'),
      ('بخوان. ', 'fa'),
      ('Listen!', 'en'),
      ('گوش کن!', 'fa'),
    ]);
    voice.available = false;
    await player.open(text, mode: NarrationMode.persian);
    expect(player.state.issue, PlaybackIssue.noVoice);
    expect(voice.calls, hasLength(4));
  });
}
