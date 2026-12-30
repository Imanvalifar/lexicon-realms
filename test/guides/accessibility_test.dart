import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_card.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_center.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_host.dart';
import 'package:lexicon_realms/features/guides/presentation/practice_view.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/widgets/session_hud.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'app_driver.dart';

void main() {
  testWidgets('Tips, keyboard, safe areas and accessible game replay', (
    t,
  ) async {
    final d = GuideDriver(t, true, language: 'en', size: const Size(390, 844));
    await d.start();
    final ctx = d.context;
    final l = ctx.l10n;
    final guides = GuideScope.maybeOf(ctx)!.guides;
    final progress = ctx.read<ProgressionBloc>();
    final before = progress.state.profile;
    await d.frames(5);
    await d.tap(d.key('offer-journey'));
    expect(guides.state.run?.id, GuideId.journey);
    expect(t.getSemantics(d.key('guide-next')).label, contains(l.guideNext));
    await d.shot('phone');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await d.frames();
    expect(guides.state.run?.step, 1);

    t.view.physicalSize = const Size(768, 1024);
    t.view.viewPadding = const FakeViewPadding(top: 44, bottom: 26);
    await d.frames();
    expect(t.getRect(find.byType(GuideCard)).top, greaterThanOrEqualTo(44));
    await d.shot('tablet');
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await d.settle();
    expect(guides.state.run, isNull);
    expect(guides.state.record(GuideId.journey), (
      status: GuideStatus.inProgress,
      step: 1,
    ));
    await d.tap(d.key('guide-journey'));
    expect(guides.state.run?.step, 1);
    await d.tap(find.byTooltip(l.guideBack));
    expect(guides.state.run?.step, 0);
    await d.tap(d.key('guide-skip'));
    expect(guides.state.record(GuideId.journey).status, GuideStatus.skipped);

    t.view.resetViewPadding();
    t.view.physicalSize = const Size(1366, 768);
    await d.frames();
    await d.tap(find.byTooltip(l.settings));
    await d.frames(10);
    expect(find.byTooltip(l.guideDismissTip), findsOneWidget);
    expect(l.guideDismissTip, isNot(l.libraryClose));
    await d.tap(d.key('guide-hide-tip'));
    expect(guides.state.record(GuideId.settings), unopened);
    await d.tap(find.text(l.guideCenter));
    await t.scrollUntilVisible(
      d.key('replay-play.forge'),
      480,
      scrollable: find
          .descendant(
            of: find.byType(GuideCenter),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await d.tap(d.key('replay-play.forge'));
    await d.tap(d.key('guide-next'));
    await d.settle(180);
    expect(find.byType(PracticeView), findsOneWidget);
    expect(find.byType(SessionHud), findsNothing);
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(state);
      await t.pump();
    }
    await d.frames();
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(
          disableAnimations: true,
          accessibleNavigation: true,
        );
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await d.frames();
    expect(d.key('practice-choice-1').hitTestable(), findsOneWidget);
    await d.shot('desktop-keyboard');
    for (final key in [
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.keyA,
      LogicalKeyboardKey.keyT,
    ]) {
      await t.sendKeyEvent(key, character: key.keyLabel.toLowerCase());
      await d.frames();
    }
    expect(d.key('guide-finish'), findsOneWidget);
    await d.shot('desktop-feedback');
    await d.tap(d.key('guide-finish'));
    expect(find.byType(GuideCenter), findsOneWidget);
    expect(guides.state.record(GuideId.forge).status, GuideStatus.completed);
    expect(find.byType(SessionHud), findsNothing);
    expect(progress.state.profile, before);
  });

  testWidgets('A world change cancels the old lesson without losing its step', (
    t,
  ) async {
    final d = GuideDriver(
      t,
      false,
      language: 'fa',
      size: const Size(1280, 720),
    );
    await d.start();
    final settings = d.context.read<SettingsCubit>();
    final previous = GuideScope.maybeOf(d.context)!.guides;
    await d.tap(d.key('guide-journey'));
    await d.tap(d.key('guide-next'));
    await d.shot('desktop');
    await settings.selectWorld(WorldMode.children);
    await d.settle();
    expect(find.byType(GuideCard), findsNothing);
    expect(previous.isClosed, isTrue);
    expect(
      GuideScope.maybeOf(d.context)!.guides.state.record(GuideId.journey),
      unopened,
    );
    await settings.selectWorld(WorldMode.adult);
    await d.settle();
    await d.tap(d.key('guide-journey'));
    expect(GuideScope.maybeOf(d.context)!.guides.state.run?.step, 1);
    await d.tap(d.key('guide-skip'));
  });
}
