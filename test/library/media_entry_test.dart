import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:audio_service/audio_service.dart' as media;
import 'package:audio_service_platform_interface/audio_service_platform_interface.dart';
import 'package:audio_service_platform_interface/method_channel_audio_service.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/library/data/recording_transport.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/media_session.dart';
import 'package:lexicon_realms/features/library/presentation/pages/details_page.dart';
import 'package:lexicon_realms/features/library/presentation/pages/player_page.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/shelf_sections.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/story_reader/data/services/narration_player.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The real catalog and RecordingTransport supply the approved clip. No
/// speaker or Android MediaSession is available in the Flutter test engine.
class _Decoder extends Fake implements NarrationPlayer, ClipPlayback {
  final positions = StreamController<Duration>.broadcast();
  final clips = <(int, Duration)>[];
  int get starts => clips.length;
  @override
  Stream<Duration> get onPosition => positions.stream;
  @override
  Stream<bool> get onPlaying => const Stream.empty();
  @override
  Stream<void> get onComplete => const Stream.empty();
  @override
  Future<void> playClip(Uint8List bytes, Duration position, double rate) async {
    clips.add((bytes.length, position));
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
  Future<void> dispose() => positions.close();
}

void main() {
  testWidgets(
    'App Library > Open > Listen, system channel > mini > full > dismiss in both Worlds',
    (t) async {
      final viewport = GlobalKey();
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(412, 878);
      addTearDown(t.view.reset);
      final output = Platform.environment['MEDIA_QA_DIR'];
      final cache = Directory.systemTemp.createTempSync('reading-art-test');
      addTearDown(() => cache.deleteSync(recursive: true));
      final messenger = t.binding.defaultBinaryMessenger;
      // Linux defaults to a no-op adapter. Exercise the mobile channel codec.
      final platform = AudioServicePlatform.instance;
      AudioServicePlatform.instance = MethodChannelAudioService();
      addTearDown(() => AudioServicePlatform.instance = platform);
      const client = MethodChannel(
        'com.ryanheise.audio_service.client.methods',
      );
      const handler = MethodChannel(
        'com.ryanheise.audio_service.handler.methods',
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => cache.path,
      );
      final sent = <MethodCall>[];
      final channelErrors = <Object>[];
      final errors = media.AudioService.asyncError.listen(channelErrors.add);
      addTearDown(errors.cancel);
      for (final channel in [handler, client]) {
        messenger.setMockMethodCallHandler(channel, (call) async {
          sent.add(call);
          return null;
        });
      }
      Future<void> frames([int count = 6]) async {
        for (var i = 0; i < count; i++) {
          await t.pump(const Duration(milliseconds: 100));
          if (i % 3 == 0) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 100)),
            );
          }
        }
        expect(t.takeException(), isNull);
      }

      // SQLite and the channel plugin run on the real clock. Advance frames
      // while the test binding and the engine exchange callbacks.
      Future<T> drain<T>(Future<T> task) async {
        var complete = false;
        final result = task.whenComplete(() {
          complete = true;
        });
        for (var i = 0; i < 15 && !complete; i++) {
          await frames(2);
        }
        expect(complete, isTrue, reason: 'Engine work did not finish');
        return result;
      }

      Future<void> command(
        String method, [
        Map<String, dynamic> args = const {},
      ]) async {
        final response = await drain(
          messenger.handlePlatformMessage(
            handler.name,
            handler.codec.encodeMethodCall(MethodCall(method, args)),
            null,
          ),
        );
        handler.codec.decodeEnvelope(response!);
        await frames();
      }

      Future<void> tap(Finder f) async {
        expect(f, findsWidgets);
        await t.ensureVisible(f.first);
        await frames(2);
        await t.tap(f.first);
        await frames(9);
      }

      Future<void> capture(String name) async {
        if (output == null) return;
        final boundary =
            viewport.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        await t.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1.5);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          image.dispose();
          await File('$output/Flutter-$name.png')
              .writeAsBytes(data!.buffer.asUint8List());
        });
      }

      SharedPreferences.setMockInitialValues({
        'app_settings_v1': jsonEncode(
          AppSettings.defaults()
              .copyWith(
                localeCode: 'en',
                hasSelectedWorld: true,
                hasCompletedPlacement: true,
                hasCompletedOnboarding: true,
                musicEnabled: false,
                sfxEnabled: false,
              )
              .toJson(),
        ),
      });
      final decoder = _Decoder();
      await t.runAsync(() async {
        await initServiceLocator(databaseOverride: AppDatabase.memory());
        await sl.unregister<PlaybackCubit>();
        final session = sl<LibraryMediaSession>();
        final player = PlaybackCubit(
          transport: RecordingTransport(factory: () => decoder),
          activate: session.activate,
          progress: sl(),
        );
        sl.registerSingleton<PlaybackCubit>(player, dispose: (p) => p.close());
        for (final font in [
          'Nunito',
          'Vazirmatn',
          'Fredoka',
          'NotoSansArabic',
          'Literata',
          'MaterialIcons',
        ]) {
          final path = font == 'MaterialIcons'
              ? '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'
              : 'assets/fonts/$font${font == "NotoSansArabic" ? "-Regular" : ""}.ttf';
          final loader = FontLoader(font)
            ..addFont(
              Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
            );
          await loader.load();
        }
        await t.pumpWidget(
          RepaintBoundary(key: viewport, child: const LexiconRealmsApp()),
        );
        await session.connect(player);
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await frames(9);
      await tap(find.byIcon(Icons.local_library_outlined));
      final l = t.element(find.byType(Spotlight)).l10n;
      await tap(find.text(l.libraryOpen));
      expect(find.byType(DetailsPage), findsOneWidget);
      await tap(find.text(l.listen));
      final session = sl<LibraryMediaSession>();
      final player = sl<PlaybackCubit>();
      bool published(String method, String value) => sent.any(
        (call) =>
            call.method == method && call.arguments.toString().contains(value),
      );
      for (
        var i = 0;
        i < 15 && !published('setState', 'drawable/ic_ahead_15');
        i++
      ) {
        await frames(2);
      }
      expect(find.byType(PlayerPage), findsOneWidget);
      expect(player.state.playing, isTrue);
      expect(session.mediaItem.value!.title, 'I like to read!');
      final art = File.fromUri(session.mediaItem.value!.artUri!);
      expect(
        art.readAsBytesSync(),
        File(player.state.title!.item.edition!.illustration(1))
            .readAsBytesSync(),
      );
      expect(published('setMediaItem', art.path), isTrue);
      expect(channelErrors, isEmpty);
      expect(published('setState', 'drawable/ic_ahead_15'), isTrue);
      decoder.positions.add(const Duration(milliseconds: 480));
      await frames(2);
      await capture('adult-playing');
      await tap(find.byTooltip(l.libraryNewBookmark));
      await command('pause');
      expect(player.state.playing, isFalse);
      await command('seek', {'position': player.totalMs * 500});
      expect(player.elapsedMs, player.totalMs ~/ 2);
      expect(
        player.state.title!.item.fraction(player.checkpoint!),
        closeTo(.5, .001),
      );
      await tap(find.byTooltip(l.libraryCollapse));
      expect(find.byType(PlayerPage), findsNothing);
      await t.pump(const Duration(seconds: 4));
      await frames();
      await capture('adult-mini');
      final starts = decoder.starts;
      await command('onNotificationClicked', {'clicked': true});
      await command('onNotificationClicked', {'clicked': true});
      expect(find.byType(PlayerPage, skipOffstage: false), findsOneWidget);
      expect(decoder.starts, starts);
      final settings = sl<SettingsCubit>();
      await t.runAsync(() async {
        await settings.selectWorld(WorldMode.children);
        await settings.setDarkMode(false);
        await settings.setLocale('fa');
      });
      await frames(10);
      final page = t.element(find.byType(PlayerPage));
      final close = page.l10n.libraryClose;
      expect(Directionality.of(page), TextDirection.rtl);
      expect(
        session.mediaItem.value!.album,
        contains(page.l10n.librarySection(player.state.index + 1)),
      );
      await capture('child-paused');
      final offset = player.positionMs.value;
      await command('play');
      expect(player.state.playing, isTrue);
      expect(decoder.clips, hasLength(2));
      expect(decoder.clips.every((c) => c.$1 > 0), isTrue);
      expect(decoder.clips.last.$2.inMilliseconds, offset);
      await tap(find.byTooltip(page.l10n.libraryCollapse));
      await capture('child-mini');
      await command('pause');
      final saved = player.checkpoint!;
      await command('onNotificationDeleted');
      expect(player.state.title, isNull);
      expect(session.mediaItem.value, isNull);
      expect(
        sent.lastWhere((c) => c.method == 'stopService').method,
        'stopService',
      );
      await command('onNotificationClicked', {'clicked': true});
      expect(find.byType(PlayerPage), findsNothing);
      expect(find.byTooltip(close), findsNothing);
      expect(channelErrors, isEmpty);
      await capture('child-dismissed');
      final store = sl<ProgressStore>();
      final restored = await drain(store.find(saved.uid, Activity.listen));
      expect(restored!.part, saved.part);
      expect(restored.milliseconds, saved.milliseconds);
      expect(await drain(store.bookmarks(saved.uid)), hasLength(1));
      await t.pumpWidget(const SizedBox.shrink());
      await frames(3);
      await drain(sl.reset());
    },
  );
}
