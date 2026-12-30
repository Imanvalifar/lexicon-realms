import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> bootAtStep(
    WidgetTester tester, {
    required Size size,
    required int step,
    required String worldMode,
    bool placementDone = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'app_settings_v1': jsonEncode({
        'sfxEnabled': false,
        'musicEnabled': false,
        'ttsEnabled': false,
        'persianHintsEnabled': false,
        'localeCode': 'fa',
        'worldMode': worldMode,
        'darkMode': worldMode == 'adult',
        'hasSelectedWorld': placementDone,
        'hasCompletedPlacement': placementDone,
        'hasCompletedOnboarding': false,
        'onboardingStep': step,
        'nativeLanguageCode': 'fa',
        'learningLanguageCode': 'en',
        'userCefrLevel': placementDone ? 'A2' : 'A1',
      }),
      'player_profile_v1': jsonEncode({'name': 'Aria'}),
    });
    await tester.runAsync(() => sl.reset());
    final database = AppDatabase.memory();
    addTearDown(database.close);
    await initServiceLocator(databaseOverride: database);
    await tester.runAsync(() async {
      await tester.pumpWidget(const LexiconRealmsApp());
      await Future<void>.delayed(const Duration(milliseconds: 700));
      await tester.pump();
    });
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  const steps = [
    (0, 'Language', 'onboarding-continue'),
    (1, 'World', 'onboarding-continue'),
    (2, 'Hero', 'onboarding-continue'),
    (3, 'Placement', 'onboarding-placement-skip'),
    (4, 'Account', 'onboarding-account-skip'),
  ];

  for (final entry in const [
    ('phone', Size(390, 844)),
    ('small phone', Size(360, 740)),
    ('laptop', Size(1366, 768)),
    ('desktop', Size(1440, 900)),
  ]) {
    testWidgets(
      '${entry.$1} onboarding keeps every primary action reachable',
      (tester) async {
        for (final (step, name, actionKey) in steps) {
          await bootAtStep(
            tester,
            size: entry.$2,
            step: step,
            worldMode: step == 1 ? 'children' : 'adult',
            placementDone: step == 4,
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '$name on ${entry.$1}',
          );
          expect(
            find.byType(OnboardingPage),
            findsOneWidget,
            reason: '$name on ${entry.$1}',
          );
          final action = find.byKey(ValueKey(actionKey));
          expect(action, findsOneWidget, reason: '$name action on ${entry.$1}');
          // Keep the text readable even when the content needs to scroll.
          await tester.ensureVisible(action);
          await tester.pump();
          final rect = tester.getRect(action);
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.height, greaterThanOrEqualTo(48));
          expect(action.hitTestable(), findsOneWidget);
          expect(
            rect.bottom,
            lessThanOrEqualTo(entry.$2.height),
            reason: '$name action must stay on screen on ${entry.$1}',
          );
          expect(
            rect.left,
            greaterThanOrEqualTo(0),
            reason: '$name action must stay horizontally on screen',
          );
          expect(
            rect.right,
            lessThanOrEqualTo(entry.$2.width),
            reason: '$name action must stay horizontally on screen',
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.runAsync(() => sl.reset());
        }
      },
    );
  }
}
