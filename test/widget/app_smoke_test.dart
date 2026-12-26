import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/home/presentation/pages/world_selection_page.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/lexicon_book_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/library_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/treasure_map_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/trophies_tab.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'App boots into World Selection, enters Citadel, switches all 5 tabs, and opens Settings',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await sl.reset();
    await initServiceLocator(databaseOverride: AppDatabase.memory());

    await tester.runAsync(() async {
      await tester.pumpWidget(const LexiconRealmsApp());
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await tester.pump();
    });
    await tester.pump(const Duration(milliseconds: 150));

    expect(tester.takeException(), isNull);
    expect(find.byType(WorldSelectionPage), findsOneWidget);
    expect(find.text('Choose Your World'), findsOneWidget);

    // Select Adult World (Knight's Citadel)
    await tester.tap(find.text('Enter Citadel'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // Placement Intro: choose Beginner (A1) to enter Home
    expect(find.text('Find Your English Level'), findsOneWidget);
    await tester.tap(find.text('I’m a Beginner (Start at A1)'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Explorer'), findsOneWidget);
    expect(find.text('Continue Adventure'), findsOneWidget);

    // Switch to Treasure Map tab (active category map + authored game labels)
    await tester.tap(find.byIcon(Icons.map_outlined));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(TreasureMapTab), findsOneWidget);
    expect(find.text('Wildpaw Isle'), findsOneWidget);
    expect(find.text('Word Catcher'), findsWidgets);
    expect(find.text('Boss Battle'), findsWidgets);

    // Switch to Library tab (merged Stories & Books)
    await tester.tap(find.byIcon(Icons.local_library_outlined));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(LibraryTab), findsOneWidget);

    // Switch to Lexicon tab
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(LexiconBookTab), findsOneWidget);
    expect(find.text('Vocabulary Mastery'), findsOneWidget);

    // Switch to Trophies tab
    await tester.tap(find.byIcon(Icons.emoji_events_outlined));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(TrophiesTab), findsOneWidget);
    expect(find.text('Hall of Honor'), findsOneWidget);

    // Open Settings dialog & verify World Theme switcher
    await tester.tap(find.byTooltip('Settings'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('World Theme'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Sound Effects'), findsOneWidget);
  });
}
