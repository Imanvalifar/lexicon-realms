import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart' as media;
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' hide WordBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/features/library/data/media_art.dart';
import 'package:lexicon_realms/features/library/data/recording_transport.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/listening_title.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/domain/reviewed_edition.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_state.dart';
import 'package:lexicon_realms/features/library/presentation/media_session.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_tokenizer.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:mocktail/mocktail.dart' show Mock, when;

import '../helpers/test_fixtures.dart';

class _Focus extends Mock implements AudioSession {}

class _Game extends FakeAudioService {
  bool blocked = false;
  @override
  Future<void> blockMusic(MusicBlock reason, {required bool blocked}) async {
    this.blocked = blocked;
  }
}

class _Art extends Fake implements MediaArt {
  final ready = Completer<Uri>();
  @override
  Future<Uri> resolve(String asset) => ready.future;
}

class _Voice extends Fake implements VoiceProvider {
  Completer<void>? active;
  final spoken = <VoiceLanguage>[];
  @override
  Future<bool> supports(VoiceLanguage language) async => language != missing;
  VoiceLanguage? missing;
  @override
  Future<void> speak({
    required String text,
    required VoiceLanguage language,
    required VoiceStyle style,
    WordBoundary? onWord,
  }) async {
    spoken.add(language);
    active = Completer<void>();
    await active!.future;
  }

  @override
  Future<void> stop() async {
    if (active?.isCompleted == false) active!.complete();
  }
}

class _Source extends Fake implements RecordingTransport {
  int starts = 0;
  late void Function(int) tick;
  late void Function() end;
  late void Function() fail;
  final seeks = <int>[];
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
    tick = onPosition;
    end = onComplete;
    fail = onError;
    ready = true;
  }

  @override
  Future<void> pause() async {}
  @override
  Future<void> resume() async {}
  @override
  Future<void> seek(int ms) async => seeks.add(ms);
  @override
  Future<void> speed(double value) async {}
  @override
  Future<void> stop() async {
    await stopping?.future;
    ready = false;
  }

  Completer<void>? stopping;
  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final edition = ReviewedEdition.parse(
    File('assets/data/reading_editions.json').readAsStringSync(),
  )['global_storybooks:0087']!;
  final title = ListeningTitle(LibraryItem.story(edition), [
    for (var i = 0; i < 3; i++)
      ListeningPart(
        number: i,
        durationMs: 20000,
        audio: (_) async => Uint8List(1),
        persian: 'سلام. دوباره.',
        tokens: () async =>
            const StoryTokenizer().tokenize('Hello. Again.', sectionId: 's$i'),
      ),
  ]);
  late _Source source;
  late _Game game;
  late _Voice voice;
  late _Art art;
  late _Focus focus;
  late StreamController<AudioInterruptionEvent> interruptions;
  late StreamController<void> noisy;
  late PlaybackCubit player;
  late LibraryMediaSession session;
  final labels = lookupAppLocalizations(const Locale('fa'));
  Future<void> settle() => Future<void>.delayed(Duration.zero);
  setUp(() async {
    source = _Source();
    game = _Game();
    voice = _Voice();
    art = _Art();
    focus = _Focus();
    interruptions = StreamController.broadcast();
    noisy = StreamController.broadcast();
    when(() => focus.becomingNoisyEventStream).thenAnswer((_) => noisy.stream);
    when(() => focus.interruptionEventStream)
        .thenAnswer((_) => interruptions.stream);
    when(() => focus.configure(const AudioSessionConfiguration.speech()))
        .thenAnswer((_) async {});
    for (final active in [true, false]) {
      when(() => focus.setActive(active)).thenAnswer((_) async => true);
    }
    session = LibraryMediaSession(
      game,
      labels: () => labels,
      junior: () => true,
      art: art,
      focus: focus,
    );
    player = PlaybackCubit(
      transport: source,
      voice: voice,
      activate: session.activate,
    );
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await session.connect(player);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await session.dispose();
    await player.close();
    await interruptions.close();
    await noisy.close();
  });
  test('recording clock, 15s jumps, native compact slots, boundaries and paused chapters', () async {
    await player.open(title);
    source.tick(10000);
    await settle();
    expect(game.blocked, isTrue);
    expect(session.mediaItem.value!.duration, const Duration(minutes: 1));
    expect(session.mediaItem.value!.artist, edition.summary.author);
    final state = session.playbackState.value;
    expect(state.systemActions, contains(media.MediaAction.seek));
    expect(
      state.androidCompactActionIndices!.map((i) => state.controls[i].action),
      [
        media.MediaAction.rewind,
        media.MediaAction.pause,
        media.MediaAction.fastForward,
      ],
    );
    expect(state.controls.first.action, media.MediaAction.stop);
    expect(state.controls.map((c) => c.label), contains(labels.libraryRewind));
    await session.fastForward();
    await settle();
    expect(player.state.index, 1);
    expect(player.positionMs.value, 5000);
    expect(session.playbackState.value.updatePosition.inSeconds, 25);
    expect(session.playbackState.value.controls.length, lessThanOrEqualTo(5));
    expect(
      session.playbackState.value.systemActions,
      containsAll([
        media.MediaAction.skipToPrevious,
        media.MediaAction.skipToNext,
      ]),
    );
    await session.pause();
    final count = source.starts;
    await session.skipToNext();
    await session.skipToNext();
    expect(player.state.index, 2);
    expect(player.state.status, PlayerStatus.paused);
    await session.rewind();
    expect(player.elapsedMs, 25000);
    await session.seek(const Duration(seconds: -2));
    expect(player.elapsedMs, 0);
    expect(source.starts, count);
    await session.setSpeed(1.5);
    await session.play();
    expect(source.starts, count + 1);
    expect(player.state.rate, 1.5);
    await session.seek(const Duration(minutes: 2));
    await settle();
    expect(player.state.status, PlayerStatus.complete);
    expect(session.mediaItem.value, isNull);
    expect(game.blocked, isFalse);
  });
  test('speech uses sentence boundaries, no seek clock, no stale start after close', () async {
    await player.open(title, mode: NarrationMode.persianFirst);
    await settle();
    expect(voice.spoken, [VoiceLanguage.persian]);
    expect(session.mediaItem.value!.duration, isNull);
    expect(
      session.playbackState.value.systemActions,
      isNot(contains(media.MediaAction.seek)),
    );
    expect(
      session.playbackState.value.controls.map((c) => c.label),
      contains(labels.libraryNextSentence),
    );
    await session.seek(const Duration(seconds: 20));
    expect(player.state.unit, 0);
    await session.fastForward();
    await settle();
    expect(voice.spoken, [VoiceLanguage.persian, VoiceLanguage.english]);
    expect(session.mediaItem.value!.album, contains(labels.librarySentence(2)));
    await GameSpeechService(voice, () => const VoiceStyle()).stop();
    expect(voice.active!.isCompleted, isFalse);
    await session.pause();
    await session.skipToNext();
    expect(player.state.status, PlayerStatus.paused);
    expect(voice.spoken, hasLength(2));
    await session.play();
    expect(voice.spoken.last, VoiceLanguage.persian);
    final jumping = session.fastForward();
    await session.stop();
    await jumping;
    await settle();
    expect(voice.active!.isCompleted, isTrue);
    expect(session.mediaItem.value, isNull);
    expect(player.state.uid, isNull);
  });
  test('inactive and task removal keep the book, focus loss and unplug require deliberate play', () async {
    await player.open(title);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      session.didChangeAppLifecycleState(state);
    }
    await session.onTaskRemoved();
    expect(player.state.playing, isTrue);
    interruptions.add(
      AudioInterruptionEvent(true, AudioInterruptionType.pause),
    );
    await settle();
    expect(player.state.status, PlayerStatus.paused);
    interruptions.add(
      AudioInterruptionEvent(false, AudioInterruptionType.pause),
    );
    session.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await settle();
    expect(player.state.status, PlayerStatus.paused);
    await session.play();
    noisy.add(null);
    await settle();
    expect(player.state.status, PlayerStatus.paused);
    await session.onTaskRemoved();
    expect(game.blocked, isFalse);
    expect(player.state.uid, isNull);
  });
  test('rapid scrubs, late decoder callbacks, art and headset play cannot undo Stop', () async {
    await player.open(title);
    final staleEnd = source.end;
    final stalePosition = source.tick;
    final staleError = source.fail;
    await Future.wait([
      for (var i = 1; i <= 9; i++) session.seek(Duration(seconds: i)),
    ]);
    expect(player.elapsedMs, 9000);
    expect(source.seeks, [9000]);
    player.sleepAfter(const Duration(minutes: 15));
    final stop = session.stop();
    expect(player.state.uid, isNull);
    staleEnd();
    stalePosition(8000);
    staleError();
    art.ready.complete(Uri.file('/late.jpg'));
    await stop;
    await session.play();
    await settle();
    expect(player.state.hasTimer, isFalse);
    expect(source.starts, 1);
    expect(session.mediaItem.value, isNull);
    expect(
      session.playbackState.value.processingState,
      media.AudioProcessingState.idle,
    );
    expect(game.blocked, isFalse);
  });
  test('denied focus or decoder failure leaves retry in app and no live system player', () async {
    when(() => focus.setActive(true)).thenAnswer((_) async => false);
    await player.open(title);
    await settle();
    expect(player.state.status, PlayerStatus.failed);
    expect(source.starts, 0);
    expect(game.blocked, isFalse);
    when(() => focus.setActive(true)).thenAnswer((_) async => true);
    await player.toggle();
    source.fail();
    await settle();
    expect(player.state.issue, PlaybackIssue.recording);
    expect(session.mediaItem.value, isNull);
    expect(game.blocked, isFalse);
  });

  test('Play can be interrupted while a paused sentence drains', () async {
    await player.open(title, mode: NarrationMode.english);
    await session.pause();
    final pending = session.play();
    await session.play();
    await session.pause();
    await pending;
    await settle();
    expect(player.state.status, PlayerStatus.paused);
    expect(voice.spoken, hasLength(1));
    final selection = player.beginSelection();
    await session.stop();
    expect(player.selectionIsCurrent(selection), isFalse);
    expect(game.blocked, isFalse);
  });
  test(
    'Stop while focus is pending releases the late grant without starting',
    () async {
      final active = Completer<bool>();
      final waiting = Completer<void>();
      when(() => focus.setActive(true)).thenAnswer((_) {
        waiting.complete();
        return active.future;
      });
      final opening = player.open(title);
      await waiting.future;
      final stopping = session.stop();
      active.complete(true);
      await Future.wait([opening, stopping]);
      await settle();
      expect(source.starts, 0);
      expect(session.mediaItem.value, isNull);
      expect(game.blocked, isFalse);
    },
  );
  test(
    'buffering disables seeks until actual progress and sleep pauses',
    () async {
      await player.open(title);
      await Future<void>.delayed(const Duration(milliseconds: 4100));
      source.tick(0);
      await settle();
      expect(
        session.playbackState.value.processingState,
        media.AudioProcessingState.buffering,
      );
      await session.seek(const Duration(seconds: 8));
      expect(source.seeks, isEmpty);
      source.tick(750);
      await settle();
      expect(
        session.playbackState.value.processingState,
        media.AudioProcessingState.ready,
      );
      player.sleepAfter(Duration.zero);
      await settle();
      await settle();
      expect(player.state.status, PlayerStatus.paused);
      expect(player.positionMs.value, 750);
    },
  );
  test('offline fallback caches square PNG art for both Worlds', () async {
    final folder = await Directory.systemTemp.createTemp('reader-scenes');
    addTearDown(() => folder.delete(recursive: true));
    final cache = MediaArt(directory: () async => folder);
    for (final scene in ['adult/realms/archive', 'kid/realms/storybook']) {
      final asset = 'assets/images/$scene.avif';
      final uri = await cache.resolve(asset);
      final file = File.fromUri(uri);
      final content = await file.readAsBytes();
      expect(content.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      final bytes = ByteData.sublistView(content);
      expect(bytes.getUint32(16), bytes.getUint32(20));
      final written = await file.lastModified();
      expect(await cache.resolve(asset), uri);
      expect(await file.lastModified(), written);
    }
  });

  test('sentence buttons skip unavailable voices in both directions', () async {
    voice.missing = VoiceLanguage.persian;
    await player.open(title, mode: NarrationMode.bilingual);
    await settle();
    expect(player.state.issue, PlaybackIssue.noPersian);
    await session.fastForward();
    await settle();
    expect(player.state.unit, 2);
    expect(player.canJump(1), isFalse);
    await session.rewind();
    await settle();
    expect(player.state.unit, 0);
    expect(voice.spoken, List.filled(3, VoiceLanguage.english));
  });
  test('game loop stays blocked until the decoder has stopped', () async {
    await player.open(title);
    source.stopping = Completer<void>();
    final stopping = session.stop();
    await settle();
    expect(session.mediaItem.value, isNull);
    expect(game.blocked, isTrue);
    source.stopping!.complete();
    await stopping;
    expect(game.blocked, isFalse);
  });
  test(
    'Apple speech does not advertise timed skips or rate, recordings do',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await player.open(title, mode: NarrationMode.english);
      await settle();
      Iterable<media.MediaAction> actions() =>
          session.playbackState.value.controls.map((c) => c.action);
      expect(actions(), isNot(contains(media.MediaAction.fastForward)));
      expect(
        session.playbackState.value.systemActions,
        isNot(contains(media.MediaAction.setSpeed)),
      );
      await player.switchMode(NarrationMode.recording);
      await settle();
      expect(actions(), contains(media.MediaAction.fastForward));
      expect(
        session.playbackState.value.systemActions,
        contains(media.MediaAction.setSpeed),
      );
    },
  );
}
