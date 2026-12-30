import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/armory/armory_navigation.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/armory/look_card.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_host.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/customize_hero_button.dart';
import 'package:lexicon_realms/features/profile/presentation/widgets/profile_sheet.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/features/session/presentation/widgets/session_pause_dialog.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'app_driver.dart';

void main() {
  for (final kids in [false, true]) {
    testWidgets(
      'Explore the real shell, first visit, interruption, replay and reset, children=$kids',
      (tester) async {
        final d = GuideDriver(tester, kids);
        await d.start();
        final ctx = d.context;
        final l = ctx.l10n;
        final guides = GuideScope.maybeOf(ctx)!.guides;
        final nav = Navigator.of(ctx);
        final progress = ctx.read<ProgressionBloc>();
        final before = progress.state.profile;
        Future<void> pop() async {
          nav.pop();
          await d.settle();
        }

        Future<void> next() => d.tap(d.key('guide-next'));
        Future<void> lesson(GuideId id, {String? sample}) async {
          await d.tap(d.key('guide-${id.key}'));
          expect(guides.state.run?.id, id);
          if (sample != null) await d.tap(find.text(sample));
          if (id == GuideId.review) {
            await d.tap(d.key('guide-sample-0'));
            expect(find.text(l.guideSoon), findsOneWidget);
          }
          await d.shot(id.key);
          while (guides.state.run != null) {
            await next();
          }
          expect(guides.state.record(id).status, GuideStatus.completed);
        }

        await d.frames(4);
        expect(guides.state.offer?.id, GuideId.journey);
        await d.shot('first-visit');
        await d.tap(d.key('guide-journey'));
        await d.shot('journey');
        await next();
        await pop();
        expect(guides.state.record(GuideId.journey), (
          step: 1,
          status: GuideStatus.inProgress,
        ));
        await d.tap(d.key('guide-journey'));
        expect(guides.state.run?.step, 1);
        await next();
        await next();
        await next();
        await d.tap(find.byType(ProfileAvatarButton));
        await lesson(GuideId.profile);
        await lesson(GuideId.account);
        await pop();
        await d.tap(find.byIcon(Icons.landscape_rounded));
        await lesson(GuideId.scenery);
        await pop();
        await d.tap(find.byType(CustomizeHeroButton));
        await lesson(GuideId.armory);
        await d.tap(find.byKey(const ValueKey(ArmoryTab.outfits)));
        await d.tap(d.key('guide-gear'));
        await next();
        await d.tap(d.key('guide-sample-0'));
        expect(find.text(l.guideGearCost), findsOneWidget);
        await d.tap(d.key('guide-sample-1'));
        expect(find.text(l.guideSuccess), findsOneWidget);
        await d.shot('gear');
        await next();
        expect(progress.state.profile, before);
        await d.tap(find.byKey(const ValueKey(ArmoryTab.looks)));
        await d.tap(find.byType(LookCard).first);
        await lesson(GuideId.fitting, sample: l.guideSampleHat);
        await pop();
        await pop();
        await d.tap(find.byIcon(Icons.map_outlined));
        await lesson(GuideId.map, sample: l.guideUnlocked);
        await d.tap(d.key('stage_marker_wildpaw_isle_1'));
        await lesson(GuideId.stage);
        await pop();
        await d.tap(find.text(l.atlasShort));
        await lesson(GuideId.atlas);
        await pop();
        final srs = ctx.read<SrsCubit>();
        await srs.registerEncounteredWords(['a1_apple']);
        final schedule = srs.state;
        await d.tap(find.byIcon(Icons.menu_book_outlined));
        await lesson(GuideId.lexicon);
        await d.tap(find.text('Review 1'));
        await lesson(GuideId.review, sample: l.guideReveal);
        expect(srs.state, schedule);
        const spell = GameMode.spellForge;
        await d.tap(
          find.text(
            l.modeTaglineLine(l.modeLabel(spell), l.modeTagline(spell)),
          ),
        );
        await d.settle();
        final page = tester.widget<GameSessionPage>(
          find.byType(GameSessionPage),
        );
        expect(page.config.isSrsReview, isTrue);
        expect(page.priorityWordIds, ['a1_apple']);
        expect(guides.state.run?.id, GuideId.forge);
        await d.tap(d.key('guide-skip'));
        await d.frames(46);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await d.settle();
        expect(find.byType(SessionPauseDialog), findsOneWidget);
        await d.tap(find.text(l.exitToMap));
        expect(srs.state, schedule);
        await d.tap(find.byIcon(Icons.emoji_events_outlined));
        await lesson(GuideId.trophies);
        await d.tap(find.byIcon(Icons.home_outlined));
        await d.frames(14);
        expect(guides.state.offer, isNull);
        await d.tap(find.byTooltip(l.settings));
        await lesson(GuideId.settings);
        await d.tap(find.text(l.guideCenter));
        await d.shot('center');
        await d.tap(d.key('replay-journey'));
        await d.shot('replay');
        await d.tap(d.key('guide-skip'));
        expect(
          guides.state.record(GuideId.journey).status,
          GuideStatus.completed,
        );
        await d.tap(d.key('guide-reset'));
        await d.tap(d.key('guide-confirm-reset'));
        expect(guides.state.records, isEmpty);
        expect(progress.state.profile, before);
      },
      timeout: const Timeout(Duration(minutes: 4)),
    );
  }
}
