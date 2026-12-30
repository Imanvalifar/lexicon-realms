import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/pages/details_page.dart';
import 'package:lexicon_realms/features/library/presentation/pages/player_page.dart';
import 'package:lexicon_realms/features/library/presentation/pages/reader_settings_page.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/shelf_sections.dart';
import 'package:lexicon_realms/features/story_reader/presentation/pages/story_reader_page.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:local_speech/catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'runtime_test.dart' show SoftwareOutput, MeasuredWorker;

void main() {
  final kids = Platform.environment['KIDS'] == 'true';
  final family = kids ? 'Child' : 'Adult';
  testWidgets(
    'real app entry, $family library, voice settings, details and offline reading',
    (t) async {
      final viewport = GlobalKey();
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = kids ? const Size(375, 812) : const Size(412, 878);
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({
        'app_settings_v1': jsonEncode({
          'worldMode': kids ? 'children' : 'adult',
          'hasSelectedWorld': true,
          'hasCompletedPlacement': true,
          'hasCompletedOnboarding': true,
          'localeCode': kids ? 'fa' : 'en',
          'nativeLanguageCode': 'fa',
          'learningLanguageCode': 'en',
          'sfxEnabled': false,
          'musicEnabled': false,
          'ttsEnabled': true,
          'userCefrLevel': 'A1',
        }),
        'library.preferences.v1': jsonEncode({'language': 'bilingual'}),
      });
      final root = Directory(Platform.environment['SPEECH_TEST_HOME']!);
      final player = SoftwareOutput(root);
      final worker = MeasuredWorker();
      await t.runAsync(() async {
        await initServiceLocator(
          databaseOverride: AppDatabase.memory(),
          installSpeech: (db) => installLocalSpeech(
            db,
            root,
            Directory(Platform.environment['SPEECH_SOURCE']!),
            output: player,
            worker: worker,
          ),
        );
        stdout.writeln('Registered');
        await sl<VoiceStorage>().refresh().timeout(const Duration(seconds: 10));
        stdout.writeln('Verified private pack store');
      });
      expect(
        sl<VoiceStorage>().packs.where((e) => e.status == PackStatus.installed),
        hasLength(3),
      );
      Future<void> frames([int n = 10]) async {
        for (var i = 0; i < n; i++) {
          await t.pump(const Duration(milliseconds: 110));
          if (i % 4 == 0) {
            await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 130)),
            );
          }
        }
      }

      Future<void> capture(String name) async {
        await frames(5);
        final box =
            viewport.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        await t.runAsync(() async {
          final img = await box.toImage(pixelRatio: 1.5);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          await File(
            '${Platform.environment['SPEECH_RESULTS']}/Flutter-$family-$name.png',
          ).writeAsBytes(bytes!.buffer.asUint8List());
          img.dispose();
          stdout.writeln('Captured $family $name');
        });
      }

      Future<void> tap(Finder f) async {
        expect(f, findsWidgets);
        await t.ensureVisible(f.first);
        await frames(2);
        await t.tap(f.first);
        await frames(14);
      }

      await t.runAsync(() async {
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
              : 'assets/fonts/$font${font == 'NotoSansArabic' ? '-Regular' : ''}.ttf';
          final loader = FontLoader(font)
            ..addFont(
              Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
            );
          await loader.load();
        }
        await t.pumpWidget(
          RepaintBoundary(key: viewport, child: const LexiconRealmsApp()),
        );
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      await frames(12);
      stdout.writeln('Home loaded');
      await tap(find.byIcon(Icons.local_library_outlined));
      await capture('Library');
      expect(find.byType(Spotlight), findsOneWidget);
      final l = t.element(find.byType(Spotlight)).l10n;
      await tap(find.byTooltip(l.librarySettings));
      expect(find.byType(ReaderSettingsPage), findsOneWidget);
      await capture('Voice-settings');
      final menu = find.byType(DropdownButton<String>);
      await t.tap(menu.last);
      await frames(5);
      await capture('Voice-options');
      Navigator.of(t.element(find.byType(ReaderSettingsPage))).pop();
      await frames(6);
      await t.drag(find.byType(ListView).first, Offset(0, kids ? -710 : -620));
      await frames(8);
      await capture('Packs');
      Navigator.of(t.element(find.byType(ReaderSettingsPage))).pop();
      await frames();
      await tap(find.text(l.libraryOpen));
      expect(find.byType(DetailsPage), findsOneWidget);
      await capture('Details');
      await tap(find.text(l.storyOpenReader));
      await frames(10);
      await capture('Reader');
      expect(find.byType(StoryReaderPage), findsOneWidget);
      await tap(find.text(l.libraryEnglish));
      await tap(find.text(l.libraryPersian));
      await capture("Persian");
      await tap(find.text(l.libraryBilingual));
      Navigator.of(t.element(find.byType(StoryReaderPage))).pop();
      await frames();
      player.clock.start();
      await tap(find.text(l.listen));
      await frames(9);
      await capture('Player');
      expect(find.byType(PlayerPage), findsOneWidget);
      for (var i = 0; i < 70 && player.timings.length < 2; i++) {
        await frames(4);
      }
      expect(worker.requests.first.voice, 'tiny|maya');
      expect(worker.requests.any((v) => v.voice == 'tiny|parisa'), isTrue);
      expect(player.timings.length, greaterThanOrEqualTo(2));
      final pause = find.byIcon(Icons.pause_rounded);
      await t.tap(pause.first);
      await frames(5);
      expect(sl<PlaybackCubit>().state.playing, isFalse);
      await worker.release();
      await frames(6);
      await capture('Paused');
      await t.pumpWidget(const SizedBox.shrink());
      await frames(3);
    },
  );
}
