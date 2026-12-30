import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/library/presentation/pages/reader_settings_page.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Android setup refreshes only after return and previews the newly installed Persian voice on demand',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(450, 1600);
      addTearDown(tester.view.reset);
      final db = AppDatabase.memory();
      await initServiceLocator(databaseOverride: db);
      final messenger = tester.binding.defaultBinaryMessenger;
      const tts = MethodChannel('flutter_tts');
      const actions = MethodChannel('lexicon_realms/speech_setup');
      var installed = false;
      var queries = 0;
      final requests = <String>[];
      final speech = <Object?>[];
      messenger.setMockMethodCallHandler(actions, (call) async {
        requests.add(call.method);
        return true;
      });
      messenger.setMockMethodCallHandler(tts, (call) async {
        switch (call.method) {
          case 'getDefaultEngine':
            return 'local-engine';
          case 'getLanguages':
            return ['en-US', if (installed) 'fa-IR'];
          case 'getVoices':
            queries++;
            return [
              {'name': 'english', 'locale': 'en-US', 'network_required': '0'},
              if (installed)
                {'name': 'persian', 'locale': 'fa-IR', 'network_required': '0'},
            ];
          case 'speak':
            speech.add(call.arguments);
        }
        return 1;
      });
      addTearDown(() async {
        messenger.setMockMethodCallHandler(tts, null);
        messenger.setMockMethodCallHandler(actions, null);
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fa'),
          theme: ThemeData(extensions: const [WorldPalette.childrenLight]),
          home: const ReadingTheme(child: ReaderSettingsPage()),
        ),
      );
      await tester.pumpAndSettle();
      final l = tester.element(find.byType(ReaderSettingsPage)).l10n;
      expect(find.text(l.libraryPersianUnavailable), findsOneWidget);
      Future<void> setup(String label) async {
        final button = find.text(label);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pump();
        final before = queries;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(queries, before + 1);
      }

      await setup(l.libraryInstallVoices);
      expect(find.text(l.libraryPersianUnavailable), findsOneWidget);
      installed = true;
      await setup(l.librarySpeechSettings);
      expect(requests, ['install', 'settings']);
      expect(find.text(l.libraryPersianUnavailable), findsNothing);
      expect(speech, isEmpty);
      final preview = find.byTooltip(l.libraryPreview).last;
      await tester.pumpAndSettle();
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(speech.single, l.librarySampleFa);
      await tester.pumpWidget(const SizedBox.shrink());
      await sl.reset();
      await db.close();
    },
  );
}
