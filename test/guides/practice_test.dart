import 'package:flame/game.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/games/boss_battle/game/boss_battle_game.dart';
import 'package:lexicon_realms/features/games/rune_bridge/game/components/word_rune.dart';
import 'package:lexicon_realms/features/games/shared/components/glow_button.dart';
import 'package:lexicon_realms/features/games/spell_forge/game/components/letter_crystal.dart';
import 'package:lexicon_realms/features/guides/domain/guide.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_host.dart';
import 'package:lexicon_realms/features/guides/presentation/practice_bloc.dart';
import 'package:lexicon_realms/features/guides/presentation/practice_view.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/session/presentation/widgets/session_hud.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'app_driver.dart';

void main() {
  test(
    'practice answers have no score, hearts, word or session effects',
    () async {
      for (final mode in GameMode.values) {
        final bloc = PracticeBloc(mode);
        final before = bloc.state;
        bloc.add(const PauseRequested());
        await bloc.stream.first;
        expect(bloc.state.phase, SessionPhase.paused);
        bloc.add(const AnswerSubmitted(isCorrect: true));
        bloc.add(const ResumeRequested());
        await bloc.stream.first;
        expect(bloc.state, before);
        bloc.add(const AnswerSubmitted(isCorrect: false, bonusPoints: 40));
        await bloc.stream.first;
        expect(
          bloc.state,
          before.copyWith(
            phase: SessionPhase.feedback,
            feedbackIsCorrect: false,
          ),
        );
        await bloc.close();
      }
    },
  );
  for (final kids in [false, true]) {
    testWidgets(
      'Real practice, all six boards to live sessions, children=$kids',
      (tester) async {
        final d = GuideDriver(tester, kids);
        await d.start();
        final progression = d.context.read<ProgressionBloc>();
        final initial = progression.state.profile;
        final stages = d.context.read<CurriculumCubit>().state.bundle!.stages;
        final nav = Navigator.of(d.context);
        final guides = GuideScope.maybeOf(d.context)!.guides;
        for (final mode in GameMode.values) {
          final id = GuideId.game(mode);
          launchStage(d.context, stages.firstWhere((s) => s.mode == mode));
          await d.settle();
          expect(guides.state.run?.id, id);
          expect(find.byType(SessionHud), findsNothing);
          if (mode == GameMode.orchardRush) await d.shot('first-game');
          await d.tap(d.key('guide-next'));
          expect(find.byType(PracticeView), findsOneWidget);
          await d.settle(280);
          await d.shot(id.key);
          final prompt = tester.element(find.byType(PracticeView)).l10n;
          if (mode == GameMode.bossBattle) {
            final widget = tester.widget<GameWidget>(
              find.byWidgetPredicate((w) => w is GameWidget),
            );
            final game = widget.game! as BossBattleGame;
            final before = game.turnSecondsLeft;
            await tester.pump(const Duration(minutes: 1));
            expect(game.turnSecondsLeft, before);
          }
          if (mode == GameMode.prismPutt) {
            await d.tap(d.key('prism-pocket-1'));
            await d.tap(d.key('prism-roll'));
            await d.frames(30);
          } else if (mode == GameMode.treasureQuest) {
            if (!kids) {
              await d.tap(d.key('chest-0'));
              await d.tap(d.key('guide-finish'));
            }
            await d.tap(d.key('chest-2'));
          } else if (!kids && mode != GameMode.orchardRush) {
            final board = find.byWidgetPredicate((w) => w is GameWidget);
            final engine = tester.widget<GameWidget>(board).game! as FlameGame;
            final goal = switch (mode) {
              GameMode.spellForge => ['c', 'a', 't'],
              GameMode.runeBridge => ['I', 'like', 'cats'],
              _ => ['am'],
            };
            for (final word in goal) {
              final position = switch (mode) {
                GameMode.spellForge =>
                  engine.world.children
                      .whereType<LetterCrystal>()
                      .firstWhere((c) => c.char.toLowerCase() == word)
                      .center,
                GameMode.runeBridge =>
                  engine.world.children
                      .whereType<WordRune>()
                      .firstWhere((c) => c.word == word)
                      .center,
                _ =>
                  engine.world.children
                      .whereType<GlowButton>()
                      .firstWhere((c) => c.label == word)
                      .center,
              };
              final point = engine.camera.localToGlobal(position.clone());
              await tester.tapAt(tester.getTopLeft(board) + point.toOffset());
              await d.frames();
            }
          } else {
            await d.tap(find.byTooltip(prompt.guideControls));
            final picks = switch (mode) {
              GameMode.spellForge || GameMode.runeBridge => [1, 2, 0],
              _ => [1],
            };
            for (final i in picks) {
              await d.tap(d.key('practice-choice-$i'));
            }
          }
          expect(d.key('guide-finish'), findsOneWidget, reason: id.key);
          expect(find.byType(SessionHud), findsNothing);
          expect(progression.state.profile, initial);
          await d.tap(d.key('guide-finish'));
          expect(
            guides.state.record(id).status,
            GuideStatus.completed,
            reason: id.key,
          );
          expect(find.byType(SessionHud), findsOneWidget);
          nav.popUntil((r) => r.isFirst);
          await d.settle();
        }
        expect(progression.state.profile, initial);
      },
      timeout: const Timeout(Duration(minutes: 4)),
    );
  }
}
