import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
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
import 'package:lexicon_realms/features/guides/presentation/game_guide_gate.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/session/presentation/models/session_viewport.dart';
import 'package:lexicon_realms/features/session/presentation/pages/session_result_page.dart';
import 'package:lexicon_realms/features/session/presentation/widgets/session_hud.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/session_pause_dialog.dart';

/// Hosts the live playfield and reserves safe space for the session HUD.
class GameSessionPage extends StatelessWidget {
  const GameSessionPage({
    super.key,
    required this.config,
    this.priorityWordIds = const [],
  });

  final SessionConfig config;
  final List<String> priorityWordIds;

  @override
  Widget build(BuildContext context) => GameGuideGate(
    mode: config.mode,
    stageId: config.stageId,
    child: _LiveSession(config, priorityWordIds),
  );
}

class _LiveSession extends StatefulWidget {
  const _LiveSession(this.config, this.priorityWordIds);
  final SessionConfig config;
  final List<String> priorityWordIds;

  @override
  State<_LiveSession> createState() => _GameSessionPageState();
}

class _GameSessionPageState extends State<_LiveSession>
    with WidgetsBindingObserver {
  late GameSessionBloc _sessionBloc;
  FlameGame? _game;
  final _orchard = GlobalKey<OrchardBoardState>();
  final _prism = GlobalKey<PrismPuttBoardState>();
  SpellForgeGame? _spellForge;
  RuneBridgeGame? _runeBridge;
  BossBattleGame? _bossBattle;
  late final SpeechService _speechService;
  final ValueNotifier<int> _hintTrigger = ValueNotifier<int>(0);
  bool _navigatedToResult = false;
  bool _pauseDialogOpen = false;
  GameLayout? _layout;
  final _memory = RoundMemory();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _speechService = sl<SpeechService>();
    _initSession();
  }

  void _initSession() {
    final persian = context.read<SettingsCubit>().state.persianHintsEnabled;
    final effectiveConfig = widget.config.withPersianPrompts(persian);
    final playerLevel = context.read<ProgressionBloc>().state.profile.level;
    _sessionBloc = sl<GameSessionBloc>(
      param1: effectiveConfig,
      param2: playerLevel,
    )..add(SessionStarted(priorityWordIds: widget.priorityWordIds));
    _navigatedToResult = false;
    _layout = null;
  }

  /// Defers world creation to after the first layout pass: reading the
  /// inherited [MediaQuery] / [Localizations] during [initState] is illegal,
  /// and [LayoutBuilder] hands us the exact viewport the [GameWidget] fills.
  void _scheduleGameBuild(GameLayout layout, AppLocalizations l10n) {
    _layout = layout;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !identical(layout, _layout)) return;
      setState(() => _buildGame(layout, l10n));
    });
  }

  /// (Re)creates the Flame world for the current [layout]. The authoritative
  /// game state lives in [_sessionBloc], so rotating the device can safely
  /// rebuild the world to fit the new viewport without losing progress.
  void _buildGame(GameLayout layout, AppLocalizations l10n) {
    _layout = layout;
    _spellForge = null;
    _runeBridge = null;
    _bossBattle = null;

    final audio = sl<AudioService>();
    final worldMode = context.read<SettingsCubit>().state.worldMode;
    final profile = context.read<ProgressionBloc>().state.profile;
    switch (_sessionBloc.state.config.mode) {
      case GameMode.spellForge:
        final g = SpellForgeGame(
          sessionBloc: _sessionBloc,
          audioService: audio,
          speechService: _speechService,
          l10n: l10n,
          layout: layout,
          memory: _memory,
          worldMode: worldMode,
          playerProfile: profile,
        );
        _spellForge = g;
        _game = g;
      case GameMode.runeBridge:
        final g = RuneBridgeGame(
          sessionBloc: _sessionBloc,
          audioService: audio,
          speechService: _speechService,
          l10n: l10n,
          layout: layout,
          memory: _memory,
          worldMode: worldMode,
          playerProfile: profile,
        );
        _runeBridge = g;
        _game = g;
      case GameMode.bossBattle:
        final g = BossBattleGame(
          sessionBloc: _sessionBloc,
          audioService: audio,
          speechService: _speechService,
          l10n: l10n,
          layout: layout,
          memory: _memory,
          worldMode: worldMode,
          playerProfile: profile,
        );
        _bossBattle = g;
        _game = g;
      case GameMode.orchardRush:
      case GameMode.prismPutt:
      case GameMode.treasureQuest:
        _game = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _hintTrigger.dispose();
    unawaited(_speechService.stop());
    _sessionBloc.close();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Only a true background event should pause. `inactive` fires on rotation
    // and transient system UI. Hidden browser tabs also pause. We open
    // the dialog so the player always has a way to resume.
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (!_pauseDialogOpen &&
          (_sessionBloc.state.phase == SessionPhase.playing ||
              _sessionBloc.state.phase == SessionPhase.feedback)) {
        _openPauseDialog();
      }
    }
  }

  void _openPauseDialog() {
    if (_pauseDialogOpen) return;
    final phase = _sessionBloc.state.phase;
    final alreadyPaused = phase == SessionPhase.paused;
    if (!alreadyPaused &&
        phase != SessionPhase.playing &&
        phase != SessionPhase.feedback) {
      return;
    }
    setState(() => _pauseDialogOpen = true);
    if (!alreadyPaused) _sessionBloc.add(const PauseRequested());
    unawaited(_speechService.stop());

    final audio = sl<AudioService>();
    unawaited(audio.blockMusic(MusicBlock.gamePaused, blocked: true));
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return SessionPauseDialog(
          mode: widget.config.mode,
          l10n: context.l10n,
          onResume: () => _resumeAndClose(dialogContext),
          onRestart: () => _restartAndClose(dialogContext),
          onExit: () => _exitAndClose(dialogContext),
        );
      },
    ).whenComplete(() {
      unawaited(audio.blockMusic(MusicBlock.gamePaused, blocked: false));
      if (!mounted) return;
      if (_pauseDialogOpen) {
        setState(() => _pauseDialogOpen = false);
      }
      // Safety net: if the route was removed externally while still paused,
      // never leave the player on a frozen, dialog-less board.
      if (_sessionBloc.state.phase == SessionPhase.paused) {
        _sessionBloc.add(const ResumeRequested());
      }
    });
  }

  void _resumeAndClose(BuildContext dialogContext) {
    Navigator.of(dialogContext).pop();
    if (!mounted) return;
    setState(() => _pauseDialogOpen = false);
    _sessionBloc.add(const ResumeRequested());
  }

  void _restartAndClose(BuildContext dialogContext) {
    Navigator.of(dialogContext).pop();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameSessionPage(
          config: widget.config,
          priorityWordIds: widget.priorityWordIds,
        ),
      ),
    );
  }

  void _exitAndClose(BuildContext dialogContext) {
    Navigator.of(dialogContext).pop();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _useHint() {
    if (_sessionBloc.state.phase != SessionPhase.playing) return;
    final sf = _spellForge;
    final rb = _runeBridge;
    final bb = _bossBattle;
    if (sf != null) sf.useHint();
    if (rb != null) rb.useHint();
    if (bb != null) bb.useHint();
    if (sf == null && rb == null && bb == null) {
      _hintTrigger.value++;
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    final phase = _sessionBloc.state.phase;

    if (event is KeyDownEvent &&
        (key == LogicalKeyboardKey.escape || key == LogicalKeyboardKey.keyP)) {
      if (phase == SessionPhase.paused) {
        Navigator.of(context).pop();
        setState(() => _pauseDialogOpen = false);
        _sessionBloc.add(const ResumeRequested());
      } else {
        _openPauseDialog();
      }
      return KeyEventResult.handled;
    }

    if (phase != SessionPhase.playing) return KeyEventResult.ignored;

    if (event is KeyDownEvent &&
        (_prism.currentState?.handleKey(event) ?? false)) {
      return KeyEventResult.handled;
    }

    if (event is KeyDownEvent && _orchard.currentState != null) {
      final number = int.tryParse(event.character ?? '');
      if (number != null && number >= 1 && number <= 4) {
        _orchard.currentState!.pick(number - 1);
        return KeyEventResult.handled;
      }
    }

    final sf = _spellForge;
    if (sf != null && (event is KeyDownEvent || event is KeyRepeatEvent)) {
      if (key == LogicalKeyboardKey.backspace) {
        sf.backspace();
        return KeyEventResult.handled;
      }
      final ch = event.character;
      if (ch != null && RegExp(r'^[a-zA-Z]$').hasMatch(ch)) {
        sf.typeLetterFromKeyboard(ch);
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  void _goToResult(GameSessionState state) {
    if (_navigatedToResult) return;
    _navigatedToResult = true;
    final result = state.toResult();
    final delayMs = state.config.mode == GameMode.bossBattle ? 1050 : 750;
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => SessionResultPage(
            result: result,
            priorityWordIds: widget.priorityWordIds,
          ),
        ),
      );
    });
  }

  Widget _buildPlayfield({
    required BuildContext context,
    required GameMode mode,
    required double topClearance,
    required PlayerProfile playerProfile,
  }) => switch (mode) {
    GameMode.orchardRush => OrchardBoard(
      key: _orchard,
      sessionBloc: _sessionBloc,
      audio: sl<AudioService>(),
      speech: _speechService,
      topClearance: topClearance,
      hintTrigger: _hintTrigger,
      playerProfile: playerProfile,
    ),
    GameMode.prismPutt => PrismPuttBoard(
      key: _prism,
      sessionBloc: _sessionBloc,
      audioService: sl<AudioService>(),
      speechService: _speechService,
      topClearance: topClearance,
      hintTrigger: _hintTrigger,
      playerProfile: playerProfile,
    ),
    GameMode.treasureQuest => TreasureQuestBoard(
      sessionBloc: _sessionBloc,
      audioService: sl<AudioService>(),
      speechService: _speechService,
      worldMode: context.read<SettingsCubit>().state.worldMode,
      topClearance: topClearance,
      hintTrigger: _hintTrigger,
      playerProfile: playerProfile,
    ),
    GameMode.spellForge ||
    GameMode.runeBridge ||
    GameMode.bossBattle => _buildFlamePlayfield(),
  };

  Widget _buildFlamePlayfield() {
    final game = _game;
    if (game == null) return const SizedBox.shrink();
    return TileTrace(
      key: ValueKey(game),
      layout: _layout!,
      currentRound: () {
        final state = _sessionBloc.state;
        return state.phase == SessionPhase.playing ? state.currentIndex : null;
      },
      hit: (start, end) {
        _spellForge?.trace(start, end);
        _runeBridge?.trace(start, end);
      },
      // The session owns pause, replay and letter shortcuts.
      child: ExcludeFocus(
        child: GameWidget<FlameGame>(game: game, autofocus: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = _sessionBloc.state.config;
    final mode = config.mode;
    _runeBridge?.sceneryEnabled =
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    final persianEnabled = context
        .watch<SettingsCubit>()
        .state
        .persianHintsEnabled;
    final playerProfile = context.watch<ProgressionBloc>().state.profile;

    return Focus(
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _openPauseDialog();
        },
        child: Scaffold(
          backgroundColor: AppColors.bgDeep,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final viewport = SessionViewport.fromSize(
                constraints.biggest,
                MediaQuery.paddingOf(context),
                mode,
              );
              final layout = viewport.playfield;
              final usesFlame = switch (mode) {
                GameMode.spellForge ||
                GameMode.runeBridge ||
                GameMode.bossBattle => true,
                GameMode.orchardRush ||
                GameMode.prismPutt ||
                GameMode.treasureQuest => false,
              };
              if (usesFlame && viewport.needsNewPlayfield(_layout)) {
                _scheduleGameBuild(layout, context.l10n);
              }

              return Stack(
                children: [
                  if (usesFlame)
                    Positioned.fill(
                      child:
                          BlocSelector<GameSessionBloc, GameSessionState, bool>(
                            bloc: _sessionBloc,
                            selector: (state) =>
                                state.phase != SessionPhase.paused,
                            builder: (context, enabled) {
                              final kids = context.worldPalette.mode.isChildren;
                              return RealmScene(
                                enabled: enabled,
                                children: kids,
                                location: config.stageId,
                                fallback: switch (mode) {
                                  GameMode.spellForge => 'forge',
                                  GameMode.bossBattle => 'academy',
                                  _ => 'grove',
                                },
                                shade: kids
                                    ? const Color(0x33100F29)
                                    : const Color(0x73100F29),
                              );
                            },
                          ),
                    ),
                  // The Flame world is full-bleed: it fills the whole window,
                  // including the status bar, navigation bar and cutout areas.
                  Positioned.fill(
                    child: _buildPlayfield(
                      context: context,
                      mode: mode,
                      topClearance: viewport.topClearance,
                      playerProfile: playerProfile,
                    ),
                  ),
                  // HUD overlays stay inside the safe area.
                  SafeArea(
                    child: BlocConsumer<GameSessionBloc, GameSessionState>(
                      bloc: _sessionBloc,
                      listenWhen: (prev, next) => prev.phase != next.phase,
                      listener: (context, state) {
                        if (state.phase == SessionPhase.won ||
                            state.phase == SessionPhase.lost) {
                          _goToResult(state);
                        }
                      },
                      builder: (context, state) => SessionHud(
                        config: config,
                        state: state,
                        viewport: viewport,
                        playerProfile: playerProfile,
                        persianEnabled: persianEnabled,
                        speechService: _speechService,
                        onPause: _openPauseDialog,
                        onHint: _useHint,
                        onCountdownCompleted: () =>
                            _sessionBloc.add(const CountdownCompleted()),
                        onBackspace: mode == GameMode.spellForge
                            ? () => _spellForge?.backspace()
                            : null,
                        onClear: mode == GameMode.runeBridge
                            ? () => _runeBridge?.clearAllPlaced()
                            : null,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
