import 'dart:async';
import 'dart:math' as math;

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/games/boss_battle/game/boss_battle_game.dart';
import 'package:lexicon_realms/features/games/orchard_rush/presentation/orchard_board.dart';
import 'package:lexicon_realms/features/games/prism_putt/presentation/prism_putt_board.dart';
import 'package:lexicon_realms/features/games/rune_bridge/game/rune_bridge_game.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:lexicon_realms/features/games/shared/round_memory.dart';
import 'package:lexicon_realms/features/games/shared/tile_trace.dart';
import 'package:lexicon_realms/features/games/spell_forge/game/spell_forge_game.dart';
import 'package:lexicon_realms/features/games/treasure_quest/presentation/widgets/treasure_quest_board.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'practice_bloc.dart';

class PracticeView extends StatefulWidget {
  const PracticeView({
    super.key,
    required this.mode,
    required this.instruction,
    required this.onBack,
    required this.onSkip,
    required this.onDone,
    required this.beforeGame,
  });
  final GameMode mode;
  final String instruction;
  final VoidCallback onBack, onSkip, onDone;
  final bool beforeGame;
  @override
  State<PracticeView> createState() => _PracticeViewState();
}

class _PracticeViewState extends State<PracticeView>
    with WidgetsBindingObserver {
  late PracticeBloc _bloc = PracticeBloc(widget.mode);
  var _board = GlobalKey<_PracticeBoardState>();
  bool _current = true;
  bool _resumed = true;
  bool _controls = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.isCurrentOf(context) ?? true;
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _resumed = state == AppLifecycleState.resumed);
    _sync();
  }

  void _sync() {
    _bloc.add(
      _current && _resumed ? const ResumeRequested() : const PauseRequested(),
    );
  }

  void _retry() {
    unawaited(_bloc.close());
    setState(() {
      _board = GlobalKey<_PracticeBoardState>();
      _bloc = PracticeBloc(widget.mode);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.worldPalette;
    final q = _bloc.state.currentChallenge!;
    final labels = q.options;
    return Material(
      color: p.bgSurface,
      child: SafeArea(
        child: BlocBuilder<PracticeBloc, GameSessionState>(
          bloc: _bloc,
          builder: (context, state) {
            final correct = state.feedbackIsCorrect;
            final result = correct == null
                ? widget.instruction
                : correct
                ? '${l.guideSuccess}  ${q.correctAnswer}'
                : l.guideRetry;
            final heading = Row(
              children: [
                IconButton(
                  tooltip: l.guideBack,
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(
                    '${l.modeLabel(widget.mode)}  ·  2 / 2',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: p.textPrimary,
                    ),
                  ),
                ),
                if (correct == null)
                  IconButton(
                    icon: const Icon(Icons.keyboard_rounded),
                    tooltip: l.guideControls,
                    isSelected: _controls,
                    onPressed: () => setState(() => _controls = !_controls),
                  ),
              ],
            );
            final text = Semantics(
              liveRegion: true,
              child: Text(
                result,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: p.mode.isChildren ? 19 : 17,
                ),
              ),
            );
            final actions = Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4,
              children: [
                if (correct != true)
                  TextButton(
                    key: const Key('guide-skip'),
                    onPressed: widget.onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: p.textSecondary,
                    ),
                    child: Text(
                      widget.beforeGame ? l.guideDoneOrSkip : l.guideSkip,
                    ),
                  ),
                if (correct != null)
                  FilledButton(
                    key: const Key('guide-finish'),
                    onPressed: correct ? widget.onDone : _retry,
                    child: Text(
                      correct
                          ? (widget.beforeGame ? l.guidePlay : l.guideDone)
                          : l.guideAgain,
                    ),
                  ),
              ],
            );
            final alt = _controls || MediaQuery.accessibleNavigationOf(context);
            final buttons = Wrap(
              alignment: WrapAlignment.center,
              spacing: 5,
              children: [
                for (final (i, word) in labels.indexed)
                  OutlinedButton(
                    key: ValueKey('practice-choice-$i'),
                    onPressed: () => _board.currentState?.select(i),
                    child: Text(word),
                  ),
                if (widget.mode == GameMode.prismPutt)
                  FilledButton(
                    onPressed: () => _board.currentState?.roll(),
                    child: Text(l.prismRoll),
                  ),
              ],
            );
            return Focus(
              autofocus: true,
              onKeyEvent: (_, event) {
                if (event is! KeyDownEvent || correct != null) {
                  return KeyEventResult.ignored;
                }
                final key = event.logicalKey;
                final board = _board.currentState;
                if (board == null) return KeyEventResult.ignored;
                final n = int.tryParse(event.character ?? '');
                if (n != null && n >= 1 && n <= labels.length) {
                  board.select(n - 1);
                } else if (widget.mode == GameMode.spellForge &&
                    key == LogicalKeyboardKey.backspace) {
                  board.undoLetter();
                } else if (widget.mode == GameMode.spellForge &&
                    labels.contains(event.character?.toLowerCase())) {
                  board.select(labels.indexOf(event.character!.toLowerCase()));
                } else if (widget.mode == GameMode.prismPutt &&
                    key == LogicalKeyboardKey.space) {
                  board.roll();
                } else {
                  return KeyEventResult.ignored;
                }
                return KeyEventResult.handled;
              },
              child: LayoutBuilder(
                builder: (_, box) {
                  final wide = box.maxWidth > box.maxHeight * 1.25;
                  final bar = SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        heading,
                        text,
                        if (correct == null && alt) buttons,
                        actions,
                      ],
                    ),
                  );
                  return Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    children: [
                      ConstrainedBox(
                        constraints: wide
                            ? BoxConstraints(
                                maxWidth: math.min(box.maxWidth * .4, 340),
                              )
                            : BoxConstraints(maxHeight: box.maxHeight * .47),
                        child: bar,
                      ),
                      Expanded(
                        child: ClipRect(
                          child: IgnorePointer(
                            ignoring: correct != null || !_resumed || !_current,
                            child: TickerMode(
                              enabled: _resumed && _current,
                              child: KeyedSubtree(
                                key: ObjectKey(_bloc),
                                child: _PracticeBoard(key: _board, bloc: _bloc),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

/// This adapter only changes the board's viewport and input source. All hit
/// testing, physics, word ordering and correctness come from the live engines.
class _PracticeBoard extends StatefulWidget {
  const _PracticeBoard({super.key, required this.bloc});
  final PracticeBloc bloc;
  @override
  State<_PracticeBoard> createState() => _PracticeBoardState();
}

class _PracticeBoardState extends State<_PracticeBoard> {
  final _orchard = GlobalKey<OrchardBoardState>();
  final _prism = GlobalKey<PrismPuttBoardState>();
  final _chests = GlobalKey<TreasureQuestBoardState>();
  final _hint = ValueNotifier(0);
  final _memory = RoundMemory();
  FlameGame? _engine;
  Size? _size;
  void select(int i) {
    if (widget.bloc.state.phase != SessionPhase.playing) return;
    _orchard.currentState?.pick(i);
    _prism.currentState?.aimAt(i);
    _chests.currentState?.pick(i);
    switch (_engine) {
      case final SpellForgeGame g:
        g.typeLetterFromKeyboard(
          widget.bloc.state.currentChallenge!.options[i],
        );
      case final RuneBridgeGame g:
        g.selectWord(i);
      case final BossBattleGame g:
        g.onOptionPressed(i);
    }
  }

  void undoLetter() {
    final game = _engine;
    if (game is SpellForgeGame) game.backspace();
  }

  void roll() => _prism.currentState?.roll();
  @override
  void dispose() {
    _hint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final world = context.worldPalette.mode;
    final profile = context.read<ProgressionBloc>().state.profile;
    final audio = sl<AudioService>();
    final speech = sl<SpeechService>();
    final bloc = widget.bloc;
    final l = context.l10n;
    final mode = bloc.state.config.mode;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        if (size.isEmpty) return const SizedBox.shrink();
        final layout = GameLayout.fromViewport(
          size,
          hudTopDp: 12,
          bottomSafeDp: 4,
        );
        Widget board;
        switch (mode) {
          case GameMode.orchardRush:
            board = OrchardBoard(
              key: _orchard,
              sessionBloc: bloc,
              audio: audio,
              speech: speech,
              topClearance: 4,
              hintTrigger: _hint,
              playerProfile: profile,
            );
          case GameMode.prismPutt:
            board = PrismPuttBoard(
              key: _prism,
              sessionBloc: bloc,
              audioService: audio,
              speechService: speech,
              topClearance: 4,
              hintTrigger: _hint,
              playerProfile: profile,
            );
          case GameMode.treasureQuest:
            board = TreasureQuestBoard(
              key: _chests,
              sessionBloc: bloc,
              audioService: audio,
              speechService: speech,
              worldMode: world,
              topClearance: 4,
              hintTrigger: _hint,
              playerProfile: profile,
            );
          case GameMode.bossBattle ||
              GameMode.runeBridge ||
              GameMode.spellForge:
            if (_size != size) {
              _size = size;
              _engine = switch (mode) {
                GameMode.bossBattle => BossBattleGame(
                  sessionBloc: bloc,
                  audioService: audio,
                  speechService: speech,
                  l10n: l,
                  layout: layout,
                  memory: _memory,
                  worldMode: world,
                  playerProfile: profile,
                ),
                GameMode.runeBridge => RuneBridgeGame(
                  sessionBloc: bloc,
                  audioService: audio,
                  speechService: speech,
                  l10n: l,
                  layout: layout,
                  memory: _memory,
                  worldMode: world,
                  playerProfile: profile,
                ),
                _ => SpellForgeGame(
                  sessionBloc: bloc,
                  audioService: audio,
                  speechService: speech,
                  l10n: l,
                  layout: layout,
                  memory: _memory,
                  worldMode: world,
                  playerProfile: profile,
                ),
              };
            }
            final game = _engine!;
            if (game is RuneBridgeGame) {
              game.sceneryEnabled = !MediaQuery.disableAnimationsOf(context);
            }
            board = RealmScene(
              children: world.isChildren,
              fallback: switch (mode) {
                GameMode.spellForge => 'forge',
                GameMode.bossBattle => 'academy',
                _ => 'grove',
              },
              shade: const Color(0x50100F29),
              child: TileTrace(
                key: ObjectKey(game),
                layout: layout,
                currentRound: () =>
                    bloc.state.phase == SessionPhase.playing ? 0 : null,
                hit: (a, b) {
                  if (game is RuneBridgeGame) game.trace(a, b);
                  if (game is SpellForgeGame) game.trace(a, b);
                },
                // These engines delegate keyboard shortcuts to the enclosing
                // Focus. Flame otherwise consumes every unrecognised key.
                child: ExcludeFocus(
                  child: GameWidget(game: game, autofocus: false),
                ),
              ),
            );
        }
        return MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(size: size, padding: EdgeInsets.zero),
          child: board,
        );
      },
    );
  }
}
