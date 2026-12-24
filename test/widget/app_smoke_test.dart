import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/lexicon_book_tab.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/realms_map_tab.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App boots into Journey dashboard, switches Realms and Lexicon tabs, opens Settings',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await sl.reset();
    // In-memory database keeps widget tests fast and independent of the 19 MB seed asset.
    await initServiceLocator(databaseOverride: AppDatabase.memory());

    // Run initial load entirely in real-async zone so rootBundle JSON loading completes.
    await tester.runAsync(() async {
      await tester.pumpWidget(const LexiconRealmsApp());
      await Future<void>.delayed(const Duration(milliseconds: 500));
      await tester.pump();
    });
    await tester.pump(const Duration(milliseconds: 150));

    expect(tester.takeException(), isNull);
    expect(find.text('Smart Review Dojo'), findsWidgets);
    expect(find.text('Continue Adventure'), findsOneWidget);

    // Switch to Realms tab
    await tester.tap(find.byIcon(Icons.map_outlined));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(RealmsMapTab), findsOneWidget);
    expect(find.text('Verdant Woods'), findsWidgets);

    // Switch to Lexicon tab
    await tester.tap(find.byIcon(Icons.menu_book_outlined));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(LexiconBookTab), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(7));

    // Open Settings dialog
    await tester.tap(find.byTooltip('Settings'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Persian Hints (فارسی)'), findsOneWidget);
  });
}
