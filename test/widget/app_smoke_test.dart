import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart' show NativeDatabase;
import 'package:flutter/foundation.dart' as foundation;
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/platform_database.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/lexicon_book_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/library_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/treasure_map_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/trophies_tab.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/guest_first_play.dart';
import 'package:lexicon_realms/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'First launch walks through onboarding, enters the Citadel, switches all 5 tabs, and opens Settings',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await sl.reset();
      // Keep the delayed connection, probe and their deadlines on real time.
      const deadline = Duration(seconds: 5);
      late final GuestFirstPlay firstPlay;
      late final Future<int> probe;
      var opens = 0;
      await tester.runAsync(() async {
        firstPlay = (await GuestFirstPlay.begin(
          devOptIn: true,
          probeFreshOrigin: () async => true,
        ))!;
        final handle = PlatformDatabaseHandle.deferredGuest(
          guest: firstPlay,
          connectFull: () async {
            opens++;
            return DatabaseConnection(NativeDatabase.memory());
          },
        );
        probe = handle.database
            .customSelect('SELECT 1 AS n')
            .getSingle()
            .then((row) => row.read<int>('n'));
        addTearDown(() async {
          firstPlay.cancel();
          try {
            await probe.timeout(deadline);
          } finally {
            await handle.database.close().timeout(deadline);
          }
        });

        // Match web preference storage during DI only. Android's wallet
        // reads SQLite before the user can release the onboarding gate.
        final previous = foundation.debugDefaultTargetPlatformOverride;
        try {
          foundation.debugDefaultTargetPlatformOverride =
              foundation.TargetPlatform.linux;
          await initServiceLocator(databaseOverride: handle.database).timeout(
            deadline,
            onTimeout: () => throw StateError(
              'DI must finish while the guest database is still pending',
            ),
          );
        } finally {
          foundation.debugDefaultTargetPlatformOverride = previous;
        }
      });
      expect(tester.takeException(), isNull);
      expect(sl<StorageService>(), isA<SharedPreferencesStorageService>());
      expect(opens, 0);

      Future<void> pumpFrames(int n) async {
        for (var i = 0; i < n; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.runAsync(() async {
        await tester.pumpWidget(LexiconRealmsApp(guestFirstPlay: firstPlay));
        await Future<void>.delayed(const Duration(milliseconds: 500));
        await tester.pump();
      });
      await pumpFrames(2);

      expect(tester.takeException(), isNull);
      expect(find.byType(OnboardingPage), findsOneWidget);
      expect(find.text('با بازی انگلیسی یاد بگیر'), findsOneWidget);

      // Step 1 — Persian → English is preselected by default, so Continue is
      // ready immediately and the flow opens in Persian RTL.
      final defaultSettings = sl<SettingsCubit>().state;
      expect(defaultSettings.localeCode, 'fa');
      expect(defaultSettings.nativeLanguageCode, 'fa');
      expect(defaultSettings.learningLanguageCode, 'en');
      for (final (role, code) in [('native', 'fa'), ('learning', 'en')]) {
        await tester.tap(find.byKey(ValueKey('onboarding-$role-picker')));
        await pumpFrames(5);
        expect(find.text('به‌زودی'), findsWidgets);
        final choices = tester.widgetList<ListTile>(find.byType(ListTile));
        expect(
          choices.where((tile) => tile.enabled).single.key,
          ValueKey('onboarding-$role-$code'),
        );
        await tester.tap(find.byKey(ValueKey('onboarding-$role-$code')));
        await pumpFrames(5);
      }
      await tester.ensureVisible(
        find.byKey(const ValueKey('onboarding-continue')),
      );
      await pumpFrames(2);
      await tester.tap(find.byKey(const ValueKey('onboarding-continue')));
      await pumpFrames(7);

      // Step 2 — Adult world.
      expect(
        find.byKey(const ValueKey('onboarding-world-adult')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-world-adult')));
      await pumpFrames(5);
      expect(sl<SettingsCubit>().state.worldMode, WorldMode.adult);
      await tester.ensureVisible(
        find.byKey(const ValueKey('onboarding-continue')),
      );
      await pumpFrames(2);
      await tester.tap(find.byKey(const ValueKey('onboarding-continue')));
      await pumpFrames(7);

      // Step 3 — name + any free character.
      await tester.enterText(
        find.byKey(const ValueKey('onboarding-name-field')),
        'Aria',
      );
      await pumpFrames(2);
      await tester.ensureVisible(
        find.byKey(const ValueKey('onboarding-character-knight_lyra')),
      );
      await tester.tap(
        find.byKey(const ValueKey('onboarding-character-knight_lyra')),
      );
      await pumpFrames(4);
      await tester.ensureVisible(
        find.byKey(const ValueKey('onboarding-continue')),
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-continue')));
      await pumpFrames(7);

      // Step 4 — placement exam is optional and can be skipped.
      expect(
        find.byKey(const ValueKey('onboarding-placement-skip')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('onboarding-placement-skip')),
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-placement-skip')));
      await pumpFrames(8);

      expect(firstPlay.guestChoiceSaved, isFalse);
      expect(opens, 0);
      // Step 5 — account is optional and can be skipped.
      expect(
        find.byKey(const ValueKey('onboarding-account-skip')),
        findsOneWidget,
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('onboarding-account-skip')),
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-account-skip')));
      // The bloc was booted in runAsync. Let the real profile write finish
      // before advancing the app gate's animation in the test clock.
      for (
        var i = 0;
        i < 30 &&
            (!sl<SettingsCubit>().state.hasCompletedOnboarding ||
                !firstPlay.guestChoiceSaved);
        i++
      ) {
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      await pumpFrames(10);

      final settings = sl<SettingsCubit>().state;
      expect(settings.hasCompletedOnboarding, isTrue);
      expect(firstPlay.guestChoiceSaved, isTrue);
      expect(opens, 1);
      expect(await tester.runAsync(() => probe.timeout(deadline)), 1);
      expect(settings.hasSelectedWorld, isTrue);
      expect(settings.hasCompletedPlacement, isTrue);
      expect(settings.userCefrLevel, 'A1');
      expect(settings.nativeLanguageCode, 'fa');
      expect(settings.learningLanguageCode, 'en');
      expect(settings.worldMode, WorldMode.adult);

      // Switch the interface back to English for the existing home assertions.
      await tester.runAsync(() => sl<SettingsCubit>().setLocale('en'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await pumpFrames(10);

      expect(find.byType(OnboardingPage), findsNothing);
      expect(find.text('Aria'), findsOneWidget);
      expect(find.text('Continue Adventure'), findsOneWidget);

      // Switch to Treasure Map tab (active category map + authored game labels)
      await tester.tap(find.byIcon(Icons.map_outlined));
      await pumpFrames(6);
      expect(find.byType(TreasureMapTab), findsOneWidget);
      expect(find.text('Wildpaw Isle'), findsOneWidget);
      expect(find.text('Orchard Rush'), findsWidgets);
      expect(find.text('Boss Battle'), findsWidgets);

      // Switch to Library tab (merged Stories & Books)
      await tester.tap(find.byIcon(Icons.local_library_outlined));
      await pumpFrames(6);
      expect(find.byType(LibraryTab), findsOneWidget);

      // Switch to Lexicon tab
      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await pumpFrames(6);
      expect(find.byType(LexiconBookTab), findsOneWidget);
      expect(find.text('Vocabulary Mastery'), findsOneWidget);

      // Switch to Trophies tab
      await tester.tap(find.byIcon(Icons.emoji_events_outlined));
      await pumpFrames(6);
      expect(find.byType(TrophiesTab), findsOneWidget);
      expect(find.text('Hall of Honor'), findsOneWidget);

      // Open Settings dialog & verify World Theme switcher
      await tester.tap(find.byTooltip('Settings'));
      await pumpFrames(6);
      expect(find.text('World Theme'), findsOneWidget);
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(opens, 1);
      expect(find.text('Sound Effects'), findsOneWidget);
    },
  );
}
