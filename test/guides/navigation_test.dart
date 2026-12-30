import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/games/orchard_rush/presentation/orchard_board.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_lesson.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_labels.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_fixtures.dart';
import 'app_driver.dart';

class _DelayedCurriculum implements LoadCurriculumUseCase {
  var response = Completer<Result<CurriculumBundle>>();

  @override
  Future<Result<CurriculumBundle>> call() => response.future;
}

void main() {
  testWidgets(
    'Early Home defers the offer through database loading and retry',
    (t) async {
      final d = GuideDriver(t, false);
      final curriculum = _DelayedCurriculum();
      await d.start(
        configure: () async {
          await sl.unregister<LoadCurriculumUseCase>();
          sl.registerSingleton<LoadCurriculumUseCase>(curriculum);
        },
      );
      final c = GuideScope.maybeOf(d.context)!.guides;
      final l = d.context.l10n;
      await d.frames(22);
      expect(find.text(l.loadingAdventure), findsOneWidget);
      expect(d.key('guide-journey'), findsNothing);
      expect(c.state.records, isEmpty);

      curriculum.response.complete(
        const ErrorResult(DataLoadFailure('Offline')),
      );
      await d.settle();
      expect(find.text(l.errorFailedCurriculum), findsOneWidget);
      curriculum.response = Completer<Result<CurriculumBundle>>();
      await d.tap(find.text(l.retry));
      await d.frames(12);
      expect(d.home, findsOneWidget);
      expect(d.key('guide-journey'), findsNothing);
      expect(c.state.records, isEmpty);

      curriculum.response.complete(Success(loadBundleFromDisk()));
      await d.settle();
      await d.frames(10);
      expect(find.text(l.loadingAdventure), findsNothing);
      expect(d.key('guide-journey').hitTestable(), findsOneWidget);
      expect(c.state.offer?.id, GuideId.journey);
      expect(c.state.record(GuideId.journey), unopened);
      await d.tap(d.key('offer-journey'));
      expect(c.state.run?.id, GuideId.journey);
      await d.tap(d.key('guide-skip'));
    },
  );

  testWidgets(
    'Interruption before scoring, skip, paused practice and real result',
    (t) async {
      final d = GuideDriver(t, false);
      await d.start();
      final ctx = d.context;
      final nav = Navigator.of(ctx);
      final l = ctx.l10n;
      final c = GuideScope.maybeOf(ctx)!.guides;
      final progress = ctx.read<ProgressionBloc>();
      final before = progress.state.profile;
      final stage = ctx.read<CurriculumCubit>().state.bundle!.stages.firstWhere(
        (s) => s.id == 'wildpaw_isle_1',
      );
      void launch() => launchStage(ctx, stage);
      launch();
      await d.settle();
      await d.tap(d.key('guide-next'));
      nav.pop();
      await d.settle();
      expect(c.state.record(GuideId.orchard), (
        step: 1,
        status: GuideStatus.inProgress,
      ));
      expect(progress.state.profile, before);
      launch();
      await d.settle();
      expect(c.state.run?.step, 1);
      await d.tap(d.key('guide-skip'));
      expect(c.state.record(GuideId.orchard).status, GuideStatus.skipped);
      await d.frames(47);
      final board = find.byType(OrchardBoard);
      final session = t.widget<OrchardBoard>(board).sessionBloc;
      expect(session.state.phase, SessionPhase.playing);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await d.settle();
      final paused = session.state;
      expect(paused.phase, SessionPhase.paused);
      await d.tap(d.key('guide-play.orchard'));
      await d.tap(d.key('guide-next'));
      await d.shot('pause-replay');
      await d.tap(d.key('guide-skip'));
      expect(session.state, paused);
      expect(progress.state.profile, before);
      await d.tap(find.text(l.resume));
      for (
        var i = 0;
        i < stage.goalCount && session.state.phase == SessionPhase.playing;
        i++
      ) {
        final q = session.state.currentChallenge!;
        t
            .state<OrchardBoardState>(board)
            .pick(q.options.indexOf(q.correctAnswer));
        await d.frames(17);
      }
      await d.frames(24);
      await d.tap(d.key('guide-result'));
      await d.shot('result');
      final afterGame = progress.state.profile;
      await d.tap(d.key('guide-next'));
      await d.tap(d.key('guide-sample-0'));
      await d.shot('daily');
      await d.tap(d.key('guide-next'));
      await d.tap(d.key('guide-next'));
      expect(c.state.record(GuideId.result).status, GuideStatus.completed);
      expect(progress.state.profile, afterGame);
      nav.popUntil((r) => r.isFirst);
      await d.settle();
      launch();
      await d.settle();
      expect(c.state.run, isNull);
      expect(board, findsOneWidget);
      nav.pop();
      await d.settle();
    },
  );
  testWidgets(
    'Placement and free store, locale, motion, small screen and world scope',
    (t) async {
      final d = GuideDriver(t, false);
      await d.start();
      final ctx = d.context;
      final settings = ctx.read<SettingsCubit>();
      final c = GuideScope.maybeOf(ctx)!.guides;
      final nav = Navigator.of(ctx);
      final progress = ctx.read<ProgressionBloc>();
      final before = progress.state.profile;
      await d.tap(find.byTooltip(ctx.l10n.storeOpen));
      await d.settle();
      await d.tap(d.key('guide-store'));
      await d.shot('store');
      await d.tap(d.key('guide-next'));
      await d.tap(d.key('guide-next'));
      expect(progress.state.profile, before);
      nav.pop();
      await d.settle();
      await d.tap(find.byTooltip(ctx.l10n.settings));
      await d.tap(find.text(SettingsLabels.retakePlacement));
      await d.tap(d.key('onboarding-placement-start'));
      await d.settle();
      await d.tap(d.key('guide-placement'));
      await d.shot('placement');
      await d.tap(d.key('guide-skip'));
      nav.pop();
      await d.settle();
      await d.tap(d.key('onboarding-placement-skip'));
      await d.tap(d.key('guide-journey'));
      await d.tap(d.key('guide-next'));
      await settings.setLocale('fa');
      await d.frames();
      expect(GuideScope.maybeOf(d.context)!.guides, same(c));
      expect(c.state.run?.step, 1);
      expect(find.text(d.context.l10n.guideJourney2), findsOneWidget);
      t.view.physicalSize = const Size(320, 568);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await d.frames();
      expect(d.key('guide-next').hitTestable(), findsOneWidget);
      expect(d.key('guide-skip').hitTestable(), findsOneWidget);
      await d.shot('large-200', locale: 'fa');
      t.view.physicalSize = const Size(844, 390);
      await d.frames();
      await d.tap(d.key('guide-next'));
      await d.tap(d.key('guide-next'));
      await d.tap(d.key('guide-next'));
      expect(c.state.record(GuideId.journey).status, GuideStatus.completed);
      t.platformDispatcher.clearTextScaleFactorTestValue();
      await settings.selectWorld(WorldMode.children);
      await d.settle();
      expect(
        GuideScope.maybeOf(d.context)!.guides.state.record(GuideId.journey),
        unopened,
      );
      await settings.selectWorld(WorldMode.adult);
      await d.settle();
      expect(
        GuideScope.maybeOf(d.context)!.guides.state
            .record(GuideId.journey)
            .status,
        GuideStatus.completed,
      );
    },
  );
  testWidgets('Hidden tab, keyboard, busy route, late and missing targets', (
    t,
  ) async {
    final d = GuideDriver(t, false);
    await d.start();
    final c = GuideScope.maybeOf(d.context)!.guides;
    final nav = Navigator.of(d.context);
    final visible = ValueNotifier(false);
    addTearDown(visible.dispose);
    const target = Key('late-target');
    final route = MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        body: Column(
          children: [
            const GuideButton(GuideId.details),
            const TickerMode(enabled: false, child: GuideButton(GuideId.store)),
            ValueListenableBuilder<bool>(
              valueListenable: visible,
              builder: (_, on, _) => on
                  ? const GuideTarget(
                      GuideId.details,
                      0,
                      child: Text('Ready', key: target),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
    t.view.viewInsets = const FakeViewPadding(bottom: 230);
    unawaited(nav.push(route));
    await d.frames(16);
    expect(c.state.offer, isNull);
    t.view.resetViewInsets();
    unawaited(
      showDialog<void>(
        context: route.subtreeContext!,
        builder: (_) => const AlertDialog(title: Text('Wait')),
      ),
    );
    await d.frames(16);
    expect(c.state.offer, isNull);
    nav.pop();
    await d.frames(16);
    expect(c.state.offer?.id, GuideId.details);
    await t.tap(d.key('guide-details'));
    await d.frames(2);
    visible.value = true;
    await d.frames();
    GuidePosition position() => t
        .widgetList<CustomSingleChildLayout>(
          find.byType(CustomSingleChildLayout),
        )
        .map((w) => w.delegate)
        .whereType<GuidePosition>()
        .single;
    expect(position().target, t.getRect(find.byKey(target)));
    await d.tap(d.key('guide-next'));
    await d.frames(10);
    expect(position().target, isNull);
    // An external route can arrive while a lesson is shown. It must not
    // be popped by the outgoing lesson or leave the next guide blocked.
    unawaited(
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: GuideButton(GuideId.map)),
        ),
      ),
    );
    await d.settle();
    expect(c.state.run, isNull);
    expect(c.state.record(GuideId.details).status, GuideStatus.inProgress);
    await d.tap(d.key('guide-map'));
    expect(c.state.run?.id, GuideId.map);
    nav.pop();
    await d.settle();
    expect(c.state.record(GuideId.map).status, GuideStatus.inProgress);
    nav.pop();
    await d.settle();
    expect(d.key('guide-details'), findsOneWidget);
    nav.pop();
    await d.settle();
    expect(c.state.run, isNull);
  });
}
