import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/auth_page.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/home/presentation/pages/root_shell_page.dart';
import 'package:lexicon_realms/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:lexicon_realms/features/placement/presentation/pages/placement_exam_page.dart';
import 'package:lexicon_realms/features/placement/presentation/widgets/placement_option_tile.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_fixtures.dart';

void main() {
  Future<void> bootApp(
    WidgetTester tester, {
    required Map<String, dynamic> settings,
    Map<String, dynamic>? profile,
    Size size = const Size(1440, 900),
    bool useDiskCurriculum = false,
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
        ...settings,
      }),
      if (profile != null) 'player_profile_v1': jsonEncode(profile),
    });
    await sl.reset();
    await initServiceLocator(databaseOverride: AppDatabase.memory());
    if (useDiskCurriculum) {
      if (sl.isRegistered<LoadCurriculumUseCase>()) {
        await sl.unregister<LoadCurriculumUseCase>();
      }
      sl.registerSingleton<LoadCurriculumUseCase>(
        LoadCurriculumUseCase(FakeCurriculumRepository(loadBundleFromDisk())),
      );
    }
    await tester.runAsync(() async {
      await tester.pumpWidget(const LexiconRealmsApp());
      await Future<void>.delayed(const Duration(milliseconds: 700));
      await tester.pump();
    });
  }

  Future<void> pumpFrames(WidgetTester tester, int n) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'Children hero step lists all eight free characters on a phone and continues',
    (tester) async {
      await bootApp(
        tester,
        size: const Size(390, 844),
        settings: {
          'localeCode': 'fa',
          'worldMode': 'children',
          'darkMode': false,
          'hasSelectedWorld': false,
          'hasCompletedPlacement': false,
          'hasCompletedOnboarding': false,
          'onboardingStep': 2,
          'nativeLanguageCode': 'fa',
          'learningLanguageCode': 'en',
        },
        profile: {'name': 'Sara'},
      );
      await pumpFrames(tester, 8);

      expect(tester.takeException(), isNull);
      expect(find.byType(OnboardingPage), findsOneWidget);

      final companions = CompanionCatalog.companionsFor(WorldMode.children);
      expect(companions, hasLength(8));
      for (final spec in companions) {
        expect(spec.unlockCostCoins, 0);
        expect(
          find.byKey(ValueKey('onboarding-character-${spec.id}')),
          findsOneWidget,
        );
      }

      final nameField = tester.widget<TextField>(
        find.byKey(const ValueKey('onboarding-name-field')),
      );
      expect(nameField.controller?.text, 'Sara');

      // The active character card shows the player's name, not its class name.
      final bearCard = find.byKey(
        const ValueKey('onboarding-character-animal_bear'),
      );
      expect(
        find.descendant(of: bearCard, matching: find.text('Sara')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bearCard, matching: find.text('Pip')),
        findsNothing,
      );

      // Pick a character that used to cost coins; it must be free now and the
      // synced name must move to the newly active card.
      final pandaCard = find.byKey(
        const ValueKey('onboarding-character-animal_panda'),
      );
      await tester.ensureVisible(pandaCard);
      await tester.tap(pandaCard);
      await pumpFrames(tester, 4);
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: pandaCard, matching: find.text('Sara')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bearCard, matching: find.text('Pip')),
        findsOneWidget,
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('onboarding-continue')),
      );
      await tester.tap(find.byKey(const ValueKey('onboarding-continue')));
      await pumpFrames(tester, 8);

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const ValueKey('onboarding-placement-skip')),
        findsOneWidget,
      );
      expect(sl<SettingsCubit>().state.onboardingStep, 3);
      expect(sl<SettingsCubit>().state.worldMode, WorldMode.children);
    },
  );

  testWidgets(
    'Placement exam can be taken from onboarding and reveals a level',
    (tester) async {
      await bootApp(
        tester,
        settings: {
          'localeCode': 'en',
          'worldMode': 'adult',
          'darkMode': true,
          'hasSelectedWorld': false,
          'hasCompletedPlacement': false,
          'hasCompletedOnboarding': false,
          'onboardingStep': 3,
          'nativeLanguageCode': 'fa',
          'learningLanguageCode': 'en',
        },
        profile: {'name': 'Aria'},
        useDiskCurriculum: true,
      );
      await pumpFrames(tester, 8);

      expect(tester.takeException(), isNull);
      final start = find.byKey(const ValueKey('onboarding-placement-start'));
      expect(start, findsOneWidget);
      await tester.ensureVisible(start);
      await tester.tap(start);
      await pumpFrames(tester, 8);

      expect(find.byType(PlacementExamPage), findsOneWidget);
      expect(find.byType(PlacementOptionTile), findsWidgets);

      // The bundled question pool can be shorter than ten at some levels, so
      // answer until the result view replaces the options.
      for (var i = 0; i < 12; i++) {
        final options = find.byType(PlacementOptionTile);
        if (options.evaluate().isEmpty) break;
        await tester.tap(options.first);
        await pumpFrames(tester, 2);
      }

      expect(find.textContaining('Your level:'), findsOneWidget);
      final keep = find.textContaining('Keep ');
      if (keep.evaluate().isNotEmpty) {
        await tester.ensureVisible(keep.first);
        await tester.tap(keep.first);
      } else {
        final beginner = find.text('Start learning at A1');
        await tester.ensureVisible(beginner);
        await tester.tap(beginner);
      }
      await pumpFrames(tester, 10);

      expect(find.byType(PlacementExamPage), findsNothing);
      expect(
        find.byKey(const ValueKey('onboarding-account-skip')),
        findsOneWidget,
      );
      final settings = sl<SettingsCubit>().state;
      expect(settings.hasCompletedPlacement, isTrue);
      expect(settings.userCefrLevel, isIn(['A1', 'A2', 'B1', 'B2', 'C1']));
      expect(settings.onboardingStep, 4);
    },
  );

  testWidgets('Account step opens sign up and sign in, and stays skippable', (
    tester,
  ) async {
    await bootApp(
      tester,
      settings: {
        'localeCode': 'en',
        'worldMode': 'adult',
        'darkMode': true,
        'hasSelectedWorld': true,
        'hasCompletedPlacement': true,
        'hasCompletedOnboarding': false,
        'onboardingStep': 4,
        'nativeLanguageCode': 'fa',
        'learningLanguageCode': 'en',
      },
      profile: {'name': 'Aria'},
    );
    await pumpFrames(tester, 8);
    expect(tester.takeException(), isNull);

    final create = find.byKey(const ValueKey('onboarding-account-create'));
    await tester.ensureVisible(create);
    await tester.tap(create);
    await pumpFrames(tester, 8);
    expect(find.byType(AuthPage), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await pumpFrames(tester, 8);
    expect(find.byType(AuthPage), findsNothing);
    expect(
      find.byKey(const ValueKey('onboarding-account-skip')),
      findsOneWidget,
    );

    final signIn = find.byKey(const ValueKey('onboarding-account-signin'));
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await pumpFrames(tester, 8);
    expect(find.byType(AuthPage), findsOneWidget);
    expect(find.text('Sign in to Cloud Sync'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await pumpFrames(tester, 8);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(sl<SettingsCubit>().state.hasCompletedOnboarding, isFalse);
  });

  testWidgets('Interrupted onboarding resumes on the optional account step', (
    tester,
  ) async {
    await bootApp(
      tester,
      size: const Size(390, 844),
      settings: {
        'localeCode': 'en',
        'worldMode': 'children',
        'darkMode': false,
        'hasSelectedWorld': true,
        'hasCompletedPlacement': true,
        'hasCompletedOnboarding': false,
        'onboardingStep': 4,
        'nativeLanguageCode': 'fa',
        'learningLanguageCode': 'en',
        'userCefrLevel': 'A2',
      },
      profile: {'name': 'Maya', 'activeChildCompanionId': 'animal_owl'},
    );
    await pumpFrames(tester, 8);

    expect(tester.takeException(), isNull);
    expect(find.text('Save your legend in the cloud'), findsOneWidget);
    final skip = find.byKey(const ValueKey('onboarding-account-skip'));
    await tester.ensureVisible(skip);
    await tester.tap(skip);
    await pumpFrames(tester, 12);

    expect(find.byType(OnboardingPage), findsNothing);
    expect(find.byType(RootShellPage), findsOneWidget);
    expect(sl<SettingsCubit>().state.hasCompletedOnboarding, isTrue);
    expect(sl<SettingsCubit>().state.userCefrLevel, 'A2');
  });
}
