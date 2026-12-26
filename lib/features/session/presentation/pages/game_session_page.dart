import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/games/boss_battle/game/boss_battle_game.dart';
import 'package:lexicon_realms/features/games/rune_bridge/game/rune_bridge_game.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:lexicon_realms/features/games/sky_hop/presentation/widgets/sky_hop_board.dart';
import 'package:lexicon_realms/features/games/spell_forge/game/spell_forge_game.dart';
import 'package:lexicon_realms/features/games/star_match/presentation/widgets/star_match_board.dart';
import 'package:lexicon_realms/features/games/treasure_quest/presentation/widgets/treasure_quest_board.dart';
import 'package:lexicon_realms/features/games/word_catcher/game/word_catcher_game.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/features/session/presentation/pages/session_result_page.dart';
import 'package:lexicon_realms/features/session/presentation/widgets/session_hud_widgets.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Hosts the Flame world and Flutter HUD overlays inside a shared 1280x720
/// coordinate frame scaled uniformly by FittedBox (zero letterbox drift).
class GameSessionPage extends StatefulWidget {
  const GameSessionPage({
    super.key,
    required this.config,
    this.priorityWordIds = const [],
  });

  final SessionConfig config;
  final List<String> priorityWordIds;

  @override
  State<GameSessionPage> createState() => _GameSessionPageState();
}

class _GameSessionPageState extends State<GameSessionPage>
    with WidgetsBindingObserver {
  late GameSessionBloc _sessionBloc;
  FlameGame? _game;
  WordCatcherGame? _wordCatcher;
  SpellForgeGame? _spellForge;
  RuneBridgeGame? _runeBridge;
  BossBattleGame? _bossBattle;
  late final SpeechService _speechService;
  final ValueNotifier<int> _hintTrigger = ValueNotifier<int>(0);
  bool _navigatedToResult = false;
  bool _pauseDialogOpen = false;
  GameLayout? _layout;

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
      if (!mounted) return;
      setState(() => _buildGame(layout, l10n));
    });
  }

  /// (Re)creates the Flame world for the current [layout]. The authoritative
  /// game state lives in [_sessionBloc], so rotating the device can safely
  /// rebuild the world to fit the new viewport without losing progress.
  void _buildGame(GameLayout layout, AppLocalizations l10n) {
    _layout = layout;
    _wordCatcher = null;
    _spellForge = null;
    _runeBridge = null;
    _bossBattle = null;

    final audio = sl<AudioService>();
    final worldMode = context.read<SettingsCubit>().state.worldMode;
    final profile = context.read<ProgressionBloc>().state.profile;
    switch (_sessionBloc.state.config.mode) {
      case GameMode.wordCatcher:
        final g = WordCatcherGame(
          sessionBloc: _sessionBloc,
          audioService: audio,
          speechService: _speechService,
          l10n: l10n,
          layout: layout,
          worldMode: worldMode,
          playerProfile: profile,
        );
        _wordCatcher = g;
        _game = g;
      case GameMode.spellForge:
        final g = SpellForgeGame(
          sessionBloc: _sessionBloc,
          audioService: audio,
          speechService: _speechService,
          l10n: l10n,
          layout: layout,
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
          worldMode: worldMode,
          playerProfile: profile,
        );
        _bossBattle = g;
        _game = g;
      case GameMode.starMatch:
      case GameMode.skyHop:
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
    // and transient system UI, and `hidden` is also emitted on the way back to
    // the foreground, so neither may freeze the round. When we do pause we open
    // the dialog so the player always has a way to resume.
    if (state == AppLifecycleState.paused) {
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

    void resumeAndClose(BuildContext dialogContext) {
      Navigator.of(dialogContext).pop();
      if (!mounted) return;
      setState(() => _pauseDialogOpen = false);
      _sessionBloc.add(const ResumeRequested());
    }

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final compact = MediaQuery.sizeOf(dialogContext).shortestSide < 600;
        final buttonHeight = compact ? 46.0 : 58.0;
        // Intercept Android back inside the dialog so it resumes the game
        // instead of silently popping the dialog and stranding `paused`.
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            resumeAndClose(dialogContext);
          },
          child: AlertDialog(
            backgroundColor: AppColors.bgSurface,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            titlePadding: EdgeInsets.fromLTRB(24, compact ? 16 : 24, 24, 0),
            contentPadding: EdgeInsets.fromLTRB(
              24,
              compact ? 8 : 16,
              24,
              compact ? 12 : 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            title: Text(
              context.l10n.adventurePaused,
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
              ),
            ),
            content: SizedBox(
              width: 340,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.modeInstruction(widget.config.mode),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: compact ? 12 : 24),
                    JuicyButton(
                      label: context.l10n.resume,
                      icon: Icons.play_arrow_rounded,
                      width: double.infinity,
                      height: buttonHeight,
                      color: AppColors.success,
                      shadowColor: AppColors.successDark,
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        if (!mounted) return;
                        setState(() => _pauseDialogOpen = false);
                        _sessionBloc.add(const ResumeRequested());
                      },
                    ),
                    SizedBox(height: compact ? 8 : 12),
                    JuicyButton(
                      label: context.l10n.restart,
                      icon: Icons.replay_rounded,
                      width: double.infinity,
                      height: buttonHeight,
                      color: AppColors.primary,
                      onPressed: () {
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
                      },
                    ),
                    SizedBox(height: compact ? 8 : 12),
                    JuicyButton(
                      label: context.l10n.exitToMap,
                      icon: Icons.map_rounded,
                      width: double.infinity,
                      height: buttonHeight,
                      color: AppColors.danger,
                      shadowColor: AppColors.dangerDark,
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        if (!mounted) return;
                        Navigator.of(context).pop();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) {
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

  void _useHint() {
    if (_sessionBloc.state.phase != SessionPhase.playing) return;
    final wc = _wordCatcher;
    final sf = _spellForge;
    final rb = _runeBridge;
    final bb = _bossBattle;
    if (wc != null) wc.useHintRevealCorrect();
    if (sf != null) sf.useHint();
    if (rb != null) rb.useHint();
    if (bb != null) bb.useHint();
    if (wc == null && sf == null && rb == null && bb == null) {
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

    final wc = _wordCatcher;
    if (wc != null) {
      if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.keyA) {
        wc.setKeyboardDirection(event is KeyUpEvent ? 0 : -1);
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.arrowRight ||
          key == LogicalKeyboardKey.keyD) {
        wc.setKeyboardDirection(event is KeyUpEvent ? 0 : 1);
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

  @override
  Widget build(BuildContext context) {
    final config = _sessionBloc.state.config;
    final mode = config.mode;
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
              final safePadding = MediaQuery.paddingOf(context);
              final viewport = constraints.biggest;
              final isPortrait = viewport.height > viewport.width;
              final compact = viewport.shortestSide < 600;
              final topBarH = (compact ? 50.0 : 58.0) + 16.0;
              final bossBarH = mode == GameMode.bossBattle
                  ? (compact ? 48.0 : 56.0)
                  : 0.0;
              final promptCardH = isPortrait
                  ? 132.0
                  : (compact ? 104.0 : 132.0);
              const promptPad = 12.0;
              final portraitInstrH = (isPortrait && mode != GameMode.bossBattle)
                  ? 32.0
                  : 0.0;
              final hudTopDp =
                  safePadding.top +
                  topBarH +
                  bossBarH +
                  promptCardH +
                  promptPad +
                  portraitInstrH;

              final layout = GameLayout.fromViewport(
                viewport,
                hudTopDp: hudTopDp,
                bottomSafeDp: safePadding.bottom,
              );
              final current = _layout;
              if (current == null ||
                  (current.width - layout.width).abs() > 0.5 ||
                  (current.height - layout.height).abs() > 0.5 ||
                  (current.hudBottomY - layout.hudBottomY).abs() > 1.0) {
                _scheduleGameBuild(layout, context.l10n);
              }
              final cardMaxWidth = layout.isPortrait
                  ? double.infinity
                  : (mode == GameMode.bossBattle ? 660.0 : 900.0);

              return Stack(
                children: [
                  // The Flame world is full-bleed: it fills the whole window,
                  // including the status bar, navigation bar and cutout areas.
                  Positioned.fill(
                    child: mode == GameMode.starMatch
                        ? StarMatchBoard(
                            sessionBloc: _sessionBloc,
                            audioService: sl<AudioService>(),
                            speechService: _speechService,
                            topClearance: hudTopDp,
                            hintTrigger: _hintTrigger,
                            playerProfile: playerProfile,
                          )
                        : mode == GameMode.skyHop
                        ? SkyHopBoard(
                            sessionBloc: _sessionBloc,
                            audioService: sl<AudioService>(),
                            speechService: _speechService,
                            topClearance: hudTopDp,
                            hintTrigger: _hintTrigger,
                            playerProfile: playerProfile,
                          )
                        : mode == GameMode.treasureQuest
                        ? TreasureQuestBoard(
                            sessionBloc: _sessionBloc,
                            audioService: sl<AudioService>(),
                            speechService: _speechService,
                            worldMode: context
                                .read<SettingsCubit>()
                                .state
                                .worldMode,
                            topClearance: hudTopDp,
                            hintTrigger: _hintTrigger,
                            playerProfile: playerProfile,
                          )
                        : (_game != null
                              ? GameWidget<FlameGame>(game: _game!)
                              : const ColoredBox(color: AppColors.bgDeep)),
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
                      builder: (context, state) {
                        final challenge = state.currentChallenge;
                        final isFeedback =
                            state.phase == SessionPhase.feedback &&
                            challenge != null;
                        final cardHeight = layout.isPortrait
                            ? (isFeedback ? 168.0 : 132.0)
                            : (compact
                                  ? (isFeedback ? 118.0 : 104.0)
                                  : (isFeedback ? 142.0 : 132.0));
                        final sessionTitle = context.l10n.sessionTitle(
                          config.stageId,
                          config.title,
                          isSrsReview: config.isSrsReview,
                        );
                        final title =
                            config.bossName != null &&
                                mode != GameMode.bossBattle
                            ? '$sessionTitle ${context.l10n.bossChallengeSuffix}'
                            : sessionTitle;

                        return Stack(
                          children: [
                            Column(
                              children: [
                                // Top HUD bar (full width, responsive internally)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: compact ? 8 : 18,
                                    vertical: 8,
                                  ),
                                  child: SessionTopBar(
                                    state: state,
                                    mode: mode,
                                    compact: compact,
                                    title: title,
                                    onPause: _openPauseDialog,
                                    playerProfile: playerProfile,
                                  ),
                                ),
                                // Boss HP bar for Boss Battle
                                if (mode == GameMode.bossBattle) ...[
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact ? 14 : 36,
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        if (layout.isLandscape)
                                          Text(
                                            CompanionCatalog.byId(
                                              playerProfile
                                                  .activeCompanionIdFor(
                                                    context.worldPalette.mode,
                                                  ),
                                            ).name,
                                            style: TextStyle(
                                              fontFamily: 'Fredoka',
                                              fontWeight: FontWeight.w700,
                                              fontSize: compact ? 13 : 17,
                                              color: AppColors.accent
                                                  .withValues(alpha: 0.9),
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                        const Spacer(),
                                        SizedBox(
                                          width: layout.isPortrait ? 220 : 480,
                                          child: _BossHealthHeader(
                                            state: state,
                                            playerLevel: playerProfile.level,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                // Prompt or Feedback card
                                if (challenge != null &&
                                    state.phase != SessionPhase.countdown)
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: compact ? 12 : 24,
                                      vertical: 6,
                                    ),
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: cardMaxWidth,
                                        ),
                                        child: SizedBox(
                                          height: cardHeight,
                                          child: isFeedback
                                              ? FeedbackCard(
                                                  state: state,
                                                  persianEnabled:
                                                      persianEnabled,
                                                  compact: compact,
                                                  speechService: _speechService,
                                                )
                                              : PromptCard(
                                                  challenge: challenge,
                                                  mode: mode,
                                                  persianEnabled:
                                                      persianEnabled,
                                                  compact: compact,
                                                  onHint: _useHint,
                                                  speechService: _speechService,
                                                  onBackspace:
                                                      mode ==
                                                          GameMode.spellForge
                                                      ? () => _spellForge
                                                            ?.backspace()
                                                      : null,
                                                  onClear:
                                                      mode ==
                                                          GameMode.runeBridge
                                                      ? () => _runeBridge
                                                            ?.clearAllPlaced()
                                                      : null,
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                // Portrait: instruction sits under the prompt
                                // card, clear of the player basket at the bottom.
                                if (layout.isPortrait &&
                                    state.phase == SessionPhase.playing &&
                                    mode != GameMode.bossBattle)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 2,
                                    ),
                                    child: IgnorePointer(
                                      child: Text(
                                        context.l10n.modeInstruction(mode),
                                        maxLines: 2,
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Nunito',
                                          fontSize: compact ? 11 : 13,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white.withValues(
                                            alpha: 0.55,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                const Spacer(),
                                // Landscape: subtle instruction strip at bottom
                                if (!layout.isPortrait &&
                                    state.phase == SessionPhase.playing &&
                                    mode != GameMode.bossBattle)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 6,
                                    ),
                                    child: IgnorePointer(
                                      child: Text(
                                        context.l10n.modeInstruction(mode),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Nunito',
                                          fontSize: compact ? 11 : 13,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white.withValues(
                                            alpha: 0.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            // Countdown overlay
                            if (state.phase == SessionPhase.countdown ||
                                state.phase == SessionPhase.loading)
                              Positioned.fill(
                                child: state.phase == SessionPhase.countdown
                                    ? CountdownOverlay(
                                        onCompleted: () => _sessionBloc.add(
                                          const CountdownCompleted(),
                                        ),
                                      )
                                    : const ColoredBox(
                                        color: AppColors.bgDeep,
                                        child: Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                              ),
                          ],
                        );
                      },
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

class _BossHealthHeader extends StatelessWidget {
  const _BossHealthHeader({required this.state, required this.playerLevel});

  final GameSessionState state;
  final int playerLevel;

  @override
  Widget build(BuildContext context) {
    final ratio = state.bossHpRatio;
    final enraged = ratio < 0.5 && ratio > 0;
    final children = context.worldPalette.mode.isChildren;
    final enemy = EnemyScaling.forEncounter(
      playerLevel,
      state.config.stageId,
      children: children,
    );
    final bossName = children || state.config.bossName == null
        ? enemy.name
        : context.l10n.bossName(state.config.bossName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                enraged && !children
                    ? context.l10n.enraged
                    : 'LV.${enemy.playerLevel} · ${enemy.suitLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: enraged ? AppColors.danger : const Color(0xFFFDE68A),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                bossName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontWeight: FontWeight.w700,
                  fontSize: playerLevel >= 6 ? 14 : 16,
                  letterSpacing: 1.1,
                  color: const Color(0xFFFCA5A5),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Container(
                height: 22,
                width: double.infinity,
                color: Colors.white.withValues(alpha: 0.12),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 350),
                  widthFactor: ratio <= 0 ? 0.001 : ratio,
                  child: Container(
                    height: 22,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: enraged
                            ? const [Color(0xFFEF4444), Color(0xFFB91C1C)]
                            : const [Color(0xFFF87171), Color(0xFFDC2626)],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
