import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:material_ui/material_ui.dart';

import 'gem_combo_bar.dart';
import 'treasure_crate_tile.dart';
import 'treasure_scenery_layer.dart';

/// Playable SVG-powered Treasure Chest Quest board. Players crack open the
/// chest matching the prompt word to collect gems and build combo multipliers.
class TreasureQuestBoard extends StatefulWidget {
  const TreasureQuestBoard({
    super.key,
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
    required this.worldMode,
    this.topClearance = 210,
    this.hintTrigger,
    this.playerProfile,
  });

  final GameSessionBloc sessionBloc;
  final AudioService audioService;
  final SpeechService speechService;
  final WorldMode worldMode;
  final double topClearance;
  final ValueListenable<int>? hintTrigger;
  final PlayerProfile? playerProfile;

  @override
  State<TreasureQuestBoard> createState() => _TreasureQuestBoardState();
}

class _TreasureQuestBoardState extends State<TreasureQuestBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _cloudController;
  int? _tappedIndex;
  CrateRevealState _tappedState = CrateRevealState.idle;
  int? _hintIndex;
  String? _lastChallengeId;

  @override
  void initState() {
    super.initState();
    _cloudController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat(reverse: true);
    widget.hintTrigger?.addListener(_onHintTriggered);
  }

  @override
  void didUpdateWidget(covariant TreasureQuestBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hintTrigger != widget.hintTrigger) {
      oldWidget.hintTrigger?.removeListener(_onHintTriggered);
      widget.hintTrigger?.addListener(_onHintTriggered);
    }
  }

  @override
  void dispose() {
    widget.hintTrigger?.removeListener(_onHintTriggered);
    _cloudController.dispose();
    super.dispose();
  }

  void _onHintTriggered() {
    final state = widget.sessionBloc.state;
    if (state.phase != SessionPhase.playing || _tappedIndex != null) return;
    final challenge = state.currentChallenge;
    if (challenge == null) return;
    final idx = challenge.options.indexOf(challenge.correctAnswer);
    if (idx < 0) return;
    setState(() => _hintIndex = idx);
    widget.sessionBloc.add(const HintUsed());
    widget.audioService.playSfx(SoundEffect.coin);
    if (challenge.spokenText.isNotEmpty) {
      unawaited(widget.speechService.speak(challenge.spokenText));
    }
  }

  void _onCrateTap(GameSessionState state, int index, String option) {
    if (state.phase != SessionPhase.playing || _tappedIndex != null) return;
    final challenge = state.currentChallenge;
    if (challenge == null) return;

    final isCorrect = option == challenge.correctAnswer;
    setState(() {
      _tappedIndex = index;
      _tappedState = isCorrect
          ? CrateRevealState.correct
          : CrateRevealState.wrong;
    });

    widget.audioService.playSfx(
      isCorrect ? SoundEffect.coin : SoundEffect.wrong,
    );
    if (isCorrect && challenge.spokenText.isNotEmpty) {
      unawaited(widget.speechService.speak(challenge.spokenText));
    }

    widget.sessionBloc.add(
      AnswerSubmitted(isCorrect: isCorrect, userAnswer: option),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameSessionBloc, GameSessionState>(
      bloc: widget.sessionBloc,
      builder: (context, state) {
        final challenge = state.currentChallenge;
        if (challenge != null && challenge.id != _lastChallengeId) {
          _lastChallengeId = challenge.id;
          _tappedIndex = null;
          _tappedState = CrateRevealState.idle;
          _hintIndex = null;
        }

        final options = challenge?.options ?? const <String>[];
        return Stack(
          fit: StackFit.expand,
          children: [
            TreasureSceneryLayer(
              stageId: state.config.stageId,
              worldMode: widget.worldMode,
              cloudAnimation: _cloudController,
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  widget.topClearance + 6,
                  16,
                  18,
                ),
                child: Column(
                  children: [
                    GemComboBar(combo: state.combo),
                    const SizedBox(height: 10),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxHeight < 240;
                          final cols = compact && options.length > 2
                              ? options.length.clamp(2, 4)
                              : 2;
                          final aspect = compact ? 1.32 : 1.24;
                          final laneW = constraints.maxWidth < 420
                              ? 76.0
                              : 118.0;
                          return Row(
                            children: [
                              SizedBox(
                                width: laneW,
                                child: Center(
                                  child: IgnorePointer(
                                    child: ActiveHeroPreview(
                                      profile:
                                          widget.playerProfile ??
                                          PlayerProfile.initial(),
                                      size: laneW - 4,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: compact ? 780 : 620,
                                    ),
                                    child: GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: cols,
                                            mainAxisSpacing: 12,
                                            crossAxisSpacing: 12,
                                            childAspectRatio: aspect,
                                          ),
                                      itemCount: options.length,
                                      itemBuilder: (context, i) {
                                        final reveal = _tappedIndex == i
                                            ? _tappedState
                                            : CrateRevealState.idle;
                                        return TreasureCrateTile(
                                          label: options[i],
                                          index: i,
                                          worldMode: widget.worldMode,
                                          revealState: reveal,
                                          isHintHighlighted: _hintIndex == i,
                                          onTap: () =>
                                              _onCrateTap(state, i, options[i]),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
