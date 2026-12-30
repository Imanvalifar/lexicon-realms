import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/environment/living_layer.dart';
import 'package:lexicon_realms/core/images/avif_asset.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/games/orchard_rush/domain/orchard_round.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/session_question_source.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/features/session/presentation/widgets/session_hud_widgets.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_fixtures.dart';

void main() {
  testWidgets(
    'Active hero appears in every game and enemy suit scales with level',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({
        'app_settings_v1': jsonEncode({
          'sfxEnabled': false,
          'musicEnabled': false,
          'ttsEnabled': false,
          'persianHintsEnabled': false,
          'localeCode': 'en',
          'worldMode': 'adult',
          'hasSelectedWorld': true,
          'hasCompletedPlacement': true,
          'userCefrLevel': 'A1',
        }),
        'player_profile_v1': jsonEncode({
          'level': 7,
          'coins': 2500,
          'activeAdultCompanionId': 'knight_lyra',
          'equippedItemsByCompanion': {
            'knight_lyra': {
              'outfit': 'outfit_dawn_regalia',
              'headgear': 'head_gold_tiara',
              'weaponOrToy': 'weapon_solar_staff',
            },
          },
        }),
      });

      await tester.runAsync(() => sl.reset());
      await initServiceLocator(databaseOverride: AppDatabase.memory());
      // Use the fast on-disk curriculum bundle so tests do not wait for the
      // 20k-word seed DB extraction (the app installs that at first launch).
      if (sl.isRegistered<LoadCurriculumUseCase>()) {
        await sl.unregister<LoadCurriculumUseCase>();
      }
      if (sl.isRegistered<SessionQuestionSource>()) {
        await sl.unregister<SessionQuestionSource>();
      }
      sl.registerSingleton<LoadCurriculumUseCase>(
        LoadCurriculumUseCase(FakeCurriculumRepository(loadBundleFromDisk())),
      );
      sl.registerSingleton<SessionQuestionSource>(
        const _DiskOnlyQuestionSource(),
      );
      final progression = sl<ProgressionBloc>()
        ..add(const ProgressionStarted());
      final curriculum = sl<CurriculumCubit>();
      unawaited(curriculum.load());
      final srs = sl<SrsCubit>();
      unawaited(srs.load());

      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 800)),
      );
      expect(progression.state.profile.level, 7);
      expect(progression.state.profile.activeAdultCompanionId, 'knight_lyra');

      Future<void> pumpFrames(int n) async {
        for (var i = 0; i < n; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      for (final world in WorldMode.values) {
        await tester.runAsync(() => sl<SettingsCubit>().selectWorld(world));
        for (final mode in [
          GameMode.bossBattle,
          GameMode.orchardRush,
          GameMode.runeBridge,
          GameMode.spellForge,
          GameMode.prismPutt,
          GameMode.treasureQuest,
        ]) {
          final config = SessionConfig(
            title: 'Preview Quest',
            mode: mode,
            goalCount: 3,
            maxHearts: 4,
            cefrLevels: const ['A1', 'A2'],
            categories: const [],
            rewardXp: 100,
            rewardCoins: 50,
            bossName: null,
            seed: 14,
          );
          // Resolve the real frame before mounting in the simulated clock.
          final fallback = switch (mode) {
            GameMode.spellForge => 'forge',
            GameMode.runeBridge => 'grove',
            GameMode.bossBattle => 'academy',
            GameMode.prismPutt => world.isChildren ? 'beach' : 'archive',
            GameMode.orchardRush => 'village',
            GameMode.treasureQuest => world.isChildren ? 'meadow' : 'harbor',
          };
          final background = AvifAsset(RealmArt.path(null,
              children: world.isChildren, fallback: fallback));
          await tester.pumpWidget(const SizedBox.shrink());
          final host = tester.element(find.byType(SizedBox));
          await tester.runAsync(() => precacheImage(background, host));
          // Keep the countdown on the fake clock so a pump advances it.
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(extensions: [
                WorldPalette.of(world, isDark: world.isAdult),
              ]),
              locale: Locale(world.isChildren ? 'fa' : 'en'),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: world.isChildren),
                child: child!,
              ),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MultiBlocProvider(
                providers: [
                  BlocProvider<SettingsCubit>.value(value: sl<SettingsCubit>()),
                  BlocProvider<ProgressionBloc>.value(value: progression),
                  BlocProvider<CurriculumCubit>.value(value: curriculum),
                  BlocProvider<SrsCubit>.value(value: srs),
                ],
                child: GameSessionPage(config: config),
              ),
            ),
          );
          await pumpFrames(34);
          expect(find.byType(PromptCard), findsOneWidget,
              reason: 'Waiting for $mode in $world to become playable');
          expect(
            tester.takeException(),
            isNull,
            reason: 'Mode $mode threw an error',
          );
          expect(find.byType(RealmScene), findsOneWidget);
          expect(find.byType(LivingLayer), findsOneWidget);
          final landscape = find.descendant(
            of: find.byType(RealmScene),
            matching: find.byWidgetPredicate((w) => w is Image && w.image == background),
          );
          expect(landscape, findsOneWidget, reason: '$world $mode');
          final motion = find.descendant(
            of: find.byType(LivingLayer),
            matching: find.byWidgetPredicate(
              (w) => w is CustomPaint && (w.painter == null || w.painter is LivingPainter),
            ),
          );
          final paint = tester.widget<CustomPaint>(motion).painter as LivingPainter?;
          if (world.isChildren) {
            expect(paint, isNull, reason: 'Reduced motion must keep the original image');
          } else {
            expect(paint!.clock.seconds, greaterThan(0));
          }
          // Hero appears in HUD bust and/or in-board figure.
          expect(
            find.byType(HeroBustAvatar).evaluate().isNotEmpty ||
                find.byType(CompanionFigure).evaluate().isNotEmpty,
            isTrue,
            reason: 'Hero missing from $mode',
          );
          if (mode == GameMode.bossBattle && world.isAdult) {
            expect(find.textContaining('Blackened Plate Suit'), findsOneWidget);
            expect(find.textContaining('IRON DARK KNIGHT'), findsOneWidget);
          }
          for (final viewport in const [
            Size(844, 390), Size(568, 320), Size(320, 568),
          ]) {
            tester.view.physicalSize = viewport;
            await pumpFrames(4);
            expect(tester.takeException(), isNull, reason: '$mode at $viewport');
            expect(landscape, findsOneWidget);
            if (paint != null) {
              final updated = tester.widget<CustomPaint>(motion).painter as LivingPainter;
              expect(updated.clock, same(paint.clock), reason: 'Rotation reset $mode');
            }
          }
          final session = tester.widget<SessionTopBar>(find.byType(SessionTopBar)).state;
          final challenge = session.currentChallenge!;
          final index = challenge.options.indexOf(challenge.correctAnswer);
          if (mode == GameMode.treasureQuest || mode == GameMode.prismPutt ||
              (mode == GameMode.orchardRush && world.isChildren)) {
            if (mode == GameMode.orchardRush) {
              final field = tester.getRect(find.byKey(const ValueKey('orchard-field')));
              final game = OrchardRound(answers: challenge.options, correctIndex: index,
                  children: true, speed: 1, seed: 14, still: true);
              final star = field.topLeft + game.star(field.size);
              final end = field.topLeft + game.pose(index, field.size).center;
              final gesture = await tester.startGesture(star);
              await gesture.moveTo(end);
              await gesture.up();
            } else {
              if (mode == GameMode.prismPutt) {
                await tester.tap(find.byKey(ValueKey('prism-pocket-$index')));
                await tester.pump();
                expect(tester.widget<SessionTopBar>(find.byType(SessionTopBar))
                    .state.correctCount, 0);
                await tester.tap(find.byKey(const ValueKey('prism-roll')));
                if (world.isAdult) {
                  await pumpFrames(1);
                  tester.view.physicalSize = const Size(844, 390);
                  await pumpFrames(19);
                }
              } else {
                await tester.tap(find.byKey(ValueKey('chest-$index')));
              }
            }
            await pumpFrames(2);
            final after = tester.widget<SessionTopBar>(find.byType(SessionTopBar)).state;
            expect(after.correctCount, 1, reason: 'Touch delivery for $world $mode');
            if (mode == GameMode.orchardRush) expect(after.score, 140);
            if (mode == GameMode.prismPutt) expect(after.score, 100);
            expect(tester.takeException(), isNull);
          }
          await tester.pumpWidget(const SizedBox.shrink());
          tester.view.physicalSize = const Size(390, 844);
        }
      }

      await tester.runAsync(() => sl.reset());
    },
  );
}

class _DiskOnlyQuestionSource implements SessionQuestionSource {
  const _DiskOnlyQuestionSource();

  @override
  Future<List<Challenge>?> generate(
    SessionConfig config, {
    List<String> priorityWordIds = const [],
  }) async => const [];
}
