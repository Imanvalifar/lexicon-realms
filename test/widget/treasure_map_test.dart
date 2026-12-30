import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/map_cartouche.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/treasure_map_canvas.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/map/treasure_map_tab.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpFrames(WidgetTester tester, [int n = 8]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _bootToMapTab(
  WidgetTester tester, {
  Size size = const Size(430, 900),
}) async {
  SharedPreferences.setMockInitialValues({
    'app_settings_v1': jsonEncode({
      'sfxEnabled': true,
      'musicEnabled': true,
      'ttsEnabled': true,
      'persianHintsEnabled': true,
      'localeCode': 'en',
      'worldMode': 'adult',
      'darkMode': true,
      'hasSelectedWorld': true,
      'hasCompletedPlacement': true,
      'hasCompletedOnboarding': true,
      'onboardingStep': 5,
      'nativeLanguageCode': 'fa',
      'learningLanguageCode': 'en',
      'userCefrLevel': 'A1',
    }),
  });
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.runAsync(() => sl.reset());
  await initServiceLocator(databaseOverride: AppDatabase.memory());

  await tester.runAsync(() async {
    await tester.pumpWidget(const LexiconRealmsApp());
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await tester.pump();
  });
  await _pumpFrames(tester, 10);

  await tester.tap(find.byIcon(Icons.map_outlined));
  await _pumpFrames(tester, 8);
}

SessionRewardInput _victory(String stageId, {int xp = 120, int coins = 50}) {
  return SessionRewardInput(
    stageId: stageId,
    isVictory: true,
    stars: 3,
    score: 600,
    correctCount: 6,
    wrongCount: 0,
    maxCombo: 4,
    baseXp: xp,
    baseCoins: coins,
    wordIdsEncountered: const [],
    reviewedWordCount: 0,
  );
}

void main() {
  testWidgets(
    'Treasure map shows the active category map and names every stage game',
    (tester) async {
      await _bootToMapTab(tester);

      expect(find.byType(TreasureMapTab), findsOneWidget);
      expect(find.text('Wildpaw Isle'), findsOneWidget);
      expect(find.textContaining('Animals'), findsWidgets);
      expect(find.textContaining('Map 1 of 28'), findsOneWidget);
      // The player's own hero stands on the map at the active place.
      expect(find.byType(ActiveHeroPreview), findsOneWidget);

      // Every place on the map states its exact mini-game.
      expect(find.text('Orchard Rush'), findsWidgets);
      expect(find.text('Spell Forge'), findsWidgets);
      expect(find.text('Boss Battle'), findsWidgets);

      // Locked future categories are not shown until the current one is done.
      expect(find.text('Feast Harbor'), findsNothing);
      expect(find.byType(CustomPaint), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Stage preview names the exact game and offers a game-specific play button',
    (tester) async {
      await _bootToMapTab(tester);

      await tester.tap(
        find.byKey(const ValueKey('stage_marker_wildpaw_isle_1')),
      );
      await _pumpFrames(tester, 8);

      expect(find.text('Game you\'ll play'.toUpperCase()), findsOneWidget);
      expect(find.text('Play Orchard Rush'), findsOneWidget);
      expect(find.text('Pawprint Shore'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Finishing a category flips the map to the next category automatically',
    (tester) async {
      await _bootToMapTab(tester);
      expect(find.text('Wildpaw Isle'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsWidgets);
      final navBar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(navBar.backgroundColor, Colors.transparent);

      final context = tester.element(find.byType(TreasureMapTab));
      final bloc = context.read<ProgressionBloc>();

      for (final id in [for (var i = 1; i <= 10; i++) 'wildpaw_isle_$i']) {
        bloc.add(ProgressionSessionCompleted(_victory(id)));
        await tester.runAsync(
          () async => Future<void>.delayed(const Duration(milliseconds: 60)),
        );
        await _pumpFrames(tester, 4);
      }
      await _pumpFrames(tester, 10);

      // The chart switched to the next vocabulary category.
      expect(find.text('Feast Harbor'), findsOneWidget);
      expect(find.text('Wildpaw Isle'), findsNothing);
      expect(find.textContaining('New map unlocked!'), findsOneWidget);
      expect(find.text('Treasure Quest'), findsWidgets);
      expect(find.text('Orchard Rush'), findsWidgets);
      expect(find.text('Boss Battle'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Compact phone layout: atlas lists every category and preview fits without overflow',
    (tester) async {
      await _bootToMapTab(tester);
      // Shrink to a compact phone after onboarding to verify the map layout.
      tester.view.physicalSize = const Size(360, 740);
      await _pumpFrames(tester, 6);

      await tester.tap(find.text('Atlas'));
      await _pumpFrames(tester, 8);
      expect(find.text('Feast Harbor'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Astral Observatory'),
        250,
        scrollable: find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Scrollable),
        ),
      );
      await _pumpFrames(tester, 4);
      expect(find.text('Astral Observatory'), findsOneWidget);
      expect(find.textContaining('Locked'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.tapAt(const Offset(180, 20));
      await _pumpFrames(tester, 8);

      await tester.tap(
        find.byKey(const ValueKey('stage_marker_wildpaw_isle_1')),
      );
      await _pumpFrames(tester, 8);
      expect(find.text('Play Orchard Rush'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'All 10 lesson markers never overlap each other on the tall scroll map',
    (tester) async {
      await _bootToMapTab(tester);
      tester.view.physicalSize = const Size(360, 740);
      await _pumpFrames(tester, 8);

      final rects = <Rect>[];
      for (var i = 1; i <= 10; i++) {
        final finder = find.byKey(ValueKey('stage_marker_wildpaw_isle_$i'));
        expect(finder, findsOneWidget);
        rects.add(tester.getRect(finder));
      }
      for (var i = 0; i < rects.length; i++) {
        for (var j = i + 1; j < rects.length; j++) {
          expect(
            rects[i].overlaps(rects[j]),
            isFalse,
            reason:
                'Marker ${i + 1} (${rects[i]}) overlaps marker ${j + 1} (${rects[j]})',
          );
        }
      }
      // Lesson 1 is auto-scrolled into the visible area initially.
      expect(rects[0].bottom, lessThan(740));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Winning a lesson makes the hero run along the road to the next lesson',
    (tester) async {
      await _bootToMapTab(tester);

      final heroKey = find.byKey(const ValueKey('map_hero_overlay'));
      expect(heroKey, findsOneWidget);
      final before = tester.getRect(heroKey);

      final context = tester.element(find.byType(TreasureMapTab));
      final bloc = context.read<ProgressionBloc>();
      bloc.add(ProgressionSessionCompleted(_victory('wildpaw_isle_1')));

      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 120)),
      );
      await _pumpFrames(tester, 10); // mid-run

      final mid = tester.getRect(heroKey);
      expect((mid.center - before.center).distance, greaterThan(12));

      // Finish the run and camera follow animation.
      for (var i = 0; i < 32; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      final after = tester.getRect(heroKey);
      final marker2 = tester.getRect(
        find.byKey(const ValueKey('stage_marker_wildpaw_isle_2')),
      );
      // Marker ground point sits at top + 44; hero feet sit near ground + 2.
      final expectedGroundY = marker2.top + 44;
      expect((after.bottom - (expectedGroundY + 2)).abs(), lessThan(8));
      expect((after.center.dx - marker2.center.dx).abs(), lessThan(4));
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('rotation preserves a manually explored section', (tester) async {
    await _bootToMapTab(tester);
    final controller = tester
        .widget<SingleChildScrollView>(
          find.descendant(
            of: find.byType(TreasureMapTab),
            matching: find.byType(SingleChildScrollView),
          ),
        )
        .controller!;
    double focus() {
      final height = controller.position.viewportDimension;
      return (controller.offset + height / 2 - 260) /
          (controller.position.maxScrollExtent + height - 520);
    }

    controller.jumpTo(480);
    await tester.pump();
    final previous = focus();
    tester.view.physicalSize = const Size(1024, 768);
    await _pumpFrames(tester);
    expect(focus(), closeTo(previous, .001));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'locate hero restores the camera and rotation keeps it tappable',
    (tester) async {
      await _bootToMapTab(tester);
      final hero = find.byKey(const ValueKey('map_hero_overlay'));
      final scroll = tester.widget<SingleChildScrollView>(
        find.descendant(
          of: find.byType(TreasureMapTab),
          matching: find.byType(SingleChildScrollView),
        ),
      );
      final before = tester.getCenter(hero);
      expect(before.dy, inInclusiveRange(400, 600));
      expect(tester.getSize(find.byType(TreasureMapTab)), const Size(430, 900));
      scroll.controller!.jumpTo(0);
      await tester.pump();
      await tester.tap(find.text('Wildpaw Isle'));
      await _pumpFrames(tester);
      expect((tester.getCenter(hero) - before).distance, lessThan(1));

      tester.view.physicalSize = const Size(740, 360);
      await _pumpFrames(tester);
      final rect = tester.getRect(hero);
      expect(rect.top, greaterThan(68));
      expect(rect.bottom, lessThan(285));
      await tester.tap(hero);
      await _pumpFrames(tester);
      expect(find.text('Play Orchard Rush'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('stage targets stay below the header across resizes and RTL', (
    tester,
  ) async {
    await _bootToMapTab(tester);
    final hero = find.byKey(const ValueKey('map_hero_overlay'));
    final canvas = find.byType(TreasureMapCanvas);
    final first = find.byKey(const ValueKey('stage_marker_wildpaw_isle_1'));
    final settings = sl<SettingsCubit>();
    for (final rtl in [false, true]) {
      if (rtl) {
        await tester.runAsync(() async {
          await settings.selectWorld(WorldMode.children);
          await settings.setLocale('fa');
        });
        await _pumpFrames(tester);
      }
      expect(
        Directionality.of(tester.element(canvas)),
        rtl ? TextDirection.rtl : TextDirection.ltr,
      );
      for (final (width, height, dpr) in const [
        (320, 568, 2),
        (390, 844, 3),
        (430, 932, 2),
        (844, 390, 3),
        (932, 430, 2),
        (768, 1024, 2),
        (1024, 768, 1.5),
        (1366, 768, 1),
        (1920, 1080, 1),
        (2560, 1440, 1),
        (3440, 1440, 1),
        (5120, 1440, 1),
      ]) {
        final size = Size(width.toDouble(), height.toDouble());
        tester.view.devicePixelRatio = dpr.toDouble();
        tester.view.physicalSize = size * dpr.toDouble();
        await _pumpFrames(tester, 4);
        final title = tester.getRect(find.byType(MapCartouche));
        final world = tester.getRect(canvas);
        final clip = tester.widget<ClipRect>(
          find
              .descendant(
                of: canvas,
                matching: find.byWidgetPredicate(
                  (w) => w is ClipRect && w.clipper != null,
                ),
              )
              .first,
        );
        final visible = clip.clipper!.getClip(world.size).shift(world.topLeft);
        expect(
          visible.top,
          greaterThanOrEqualTo(title.bottom - .01),
          reason: '$size',
        );
        expect(
          tester.getRect(hero).top,
          greaterThanOrEqualTo(visible.top - .01),
          reason: '$size',
        );
        expect(
          tester.getRect(first).bottom,
          lessThan(height - 60),
          reason: '$size',
        );
        expect(hero.hitTestable(), findsOneWidget, reason: '$size');
        expect(tester.takeException(), isNull);
      }
    }
  });
}
