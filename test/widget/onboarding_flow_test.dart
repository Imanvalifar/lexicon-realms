import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/cloud/presentation/widgets/auth_page.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_host.dart';
import 'package:lexicon_realms/features/home/presentation/pages/root_shell_page.dart';
import 'package:lexicon_realms/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:lexicon_realms/features/placement/presentation/pages/placement_exam_page.dart';
import 'package:lexicon_realms/features/placement/presentation/pages/placement_intro_page.dart';
import 'package:lexicon_realms/features/placement/presentation/widgets/placement_option_tile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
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
    Map<String, dynamic>? draft,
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
      if (draft != null) 'onboarding_draft_v1': jsonEncode(draft),
      if (profile != null) 'player_profile_v1': jsonEncode(profile),
    });
    await tester.runAsync(() => sl.reset());
    final db = AppDatabase.memory();
    addTearDown(db.close);
    await initServiceLocator(databaseOverride: db);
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

  Finder control(String id) => find.byKey(ValueKey('onboarding-$id'));

  Future<void> tap(WidgetTester tester, String id) async {
    final target = control(id);
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await pumpFrames(tester, 6);
    expect(tester.takeException(), isNull);
  }

  testWidgets(
    'Back preserves each world and guest completion grants only the final choice once',
    (tester) async {
      await bootApp(
        tester,
        settings: {'localeCode': 'fa'},
        size: const Size(390, 844),
      );
      await pumpFrames(tester, 6);
      final settings = sl<SettingsCubit>();
      final progression = sl<ProgressionBloc>();
      await tap(tester, 'locale');
      await tap(tester, 'continue');
      expect(settings.state.localeCode, 'en');
      await tap(tester, 'world-adult');
      await tap(tester, 'continue');
      final figures = tester.widgetList<CompanionFigure>(
        find.byType(CompanionFigure),
      );
      expect(figures, hasLength(9));
      for (final figure in figures) {
        expect(figure.equippedItems, isEmpty);
        expect(figure.level, 1);
        expect(figure.animate, isFalse);
      }
      await tester.enterText(control('name-field'), 'A');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tap(tester, 'name-idea');
      String name() =>
          tester.widget<TextField>(control('name-field')).controller!.text;
      expect(name().length, greaterThan(1));
      await tester.enterText(control('name-field'), 'Mina');
      await tap(tester, 'character-warden_eira');
      await tap(tester, 'back');
      await tap(tester, 'world-children');
      await tap(tester, 'continue');
      await tap(tester, 'character-animal_owl');
      await tester.binding.handlePopRoute();
      await pumpFrames(tester, 6);
      await tap(tester, 'world-adult');
      await tap(tester, 'continue');
      expect(name(), 'Mina');
      expect(
        find.descendant(
          of: control('character-warden_eira'),
          matching: find.text('Mina'),
        ),
        findsOneWidget,
      );
      expect(settings.onboardingDraft?.child, 'animal_owl');
      expect(
        progression.state.profile.unlockedCompanionIds,
        CompanionCatalog.starters,
      );
      await tap(tester, 'continue');
      await tap(tester, 'placement-skip');
      expect(
        GuideScope.maybeOf(tester.element(find.byType(OnboardingPage))),
        isNull,
      );
      final guest = control('account-skip');
      await tester.ensureVisible(guest);
      await tester.pump();
      await tester.tap(guest);
      await tester.tap(guest);
      // The bloc was booted in runAsync. Let the real profile write finish
      // before advancing the app gate's animation in the test clock.
      for (
        var i = 0;
        i < 30 && !sl<SettingsCubit>().state.hasCompletedOnboarding;
        i++
      ) {
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
      }
      await pumpFrames(tester, 12);
      final profile = progression.state.profile;
      expect(profile.name, 'Mina');
      expect(profile.activeCompanionIdFor(WorldMode.adult), 'warden_eira');
      expect(profile.unlockedCompanionIds, {
        ...CompanionCatalog.starters,
        'warden_eira',
      });
      expect(profile.ownedShopItemIds, isEmpty);
      expect(profile.coins, 150);
      expect(profile.xp, 0);
      expect(settings.onboardingDraft, isNull);
      expect(settings.state.userCefrLevel, 'A1');
      expect(find.byType(RootShellPage), findsOneWidget);
      final guides = GuideScope.maybeOf(
        tester.element(find.byType(RootShellPage)),
      )!.guides;
      expect(guides.state.offer?.id, GuideId.journey);
      expect(guides.state.record(GuideId.journey), unopened);
      await settings.reopenPlacement();
      await pumpFrames(tester, 8);
      expect(find.byType(PlacementIntroPage), findsOneWidget);
      await tap(tester, 'placement-skip');
      await pumpFrames(tester, 4);
      expect(find.byType(RootShellPage), findsOneWidget);
      expect(progression.state.profile, profile);
    },
  );

  testWidgets(
    'Resumed RTL draft supports large type, motion off and keyboard in both orientations',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await bootApp(
        tester,
        size: const Size(320, 568),
        settings: {
          'onboardingStep': 2,
          'localeCode': 'fa',
          'worldMode': 'children',
          'darkMode': false,
        },
        draft: {'name': 'آریا', 'children': 'animal_owl'},
        profile: {'name': 'Earlier'},
      );
      await pumpFrames(tester, 5);
      expect(
        tester.widget<TextField>(control('name-field')).controller?.text,
        'آریا',
      );
      expect(find.byKey(const ValueKey('animal_owl')), findsOneWidget);
      for (final size in const [
        Size(320, 568),
        Size(430, 932),
        Size(768, 1024),
        Size(568, 320),
      ]) {
        tester.view.physicalSize = size;
        await tester.pump();
        await tester.ensureVisible(control('name-field'));
        await tester.showKeyboard(control('name-field'));
        tester.view.viewInsets = const FakeViewPadding(bottom: 215);
        await pumpFrames(tester, 3);
        await tester.ensureVisible(control('continue'));
        await tester.pump();
        expect(
          control('continue').hitTestable(),
          findsOneWidget,
          reason: '$size',
        );
        expect(tester.takeException(), isNull);
        tester.view.resetViewInsets();
        await tester.pump();
      }
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpFrames(tester, 4);
      expect(control('placement-skip'), findsOneWidget);
    },
  );

  testWidgets(
    'Children hero step offers all eight starter choices on a phone and continues',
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
        find.descendant(of: bearCard, matching: find.text('پیپ')),
        findsNothing,
      );

      // The synced name moves to the newly active card.
      final foxCard = find.byKey(
        const ValueKey('onboarding-character-animal_fox'),
      );
      await tester.ensureVisible(foxCard);
      await tester.tap(foxCard);
      await pumpFrames(tester, 4);
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: foxCard, matching: find.text('Sara')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bearCard, matching: find.text('پیپ')),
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
      expect(find.byKey(const ValueKey('guide-placement')), findsNothing);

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
