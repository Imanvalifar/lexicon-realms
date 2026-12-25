import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';

import 'gem_combo_bar.dart';
import 'treasure_crate_tile.dart';
import 'treasure_scenery_layer.dart';

/// Playable SVG-powered Treasure Crate Quest board. Players crack open the
/// crate matching the prompt word to collect gems and build combo multipliers.
class TreasureQuestBoard extends StatefulWidget {
  const TreasureQuestBoard({
    super.key,
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
    required this.worldMode,
  });

  final GameSessionBloc sessionBloc;
  final AudioService audioService;
  final SpeechService speechService;
  final WorldMode worldMode;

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
  }

  @override
  void dispose() {
    _cloudController.dispose();
    super.dispose();
  }

  void _onCrateTap(GameSessionState state, int index, String option) {
    if (state.phase != SessionPhase.playing || _tappedIndex != null) return;
    final challenge = state.currentChallenge;
    if (challenge == null) return;

    final isCorrect = option == challenge.correctAnswer;
    setState(() {
      _tappedIndex = index;
      _tappedState =
          isCorrect ? CrateRevealState.correct : CrateRevealState.wrong;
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
              worldMode: widget.worldMode,
              cloudAnimation: _cloudController,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 225, 18, 36),
                child: Column(
                  children: [
                    GemComboBar(combo: state.combo),
                    const SizedBox(height: 14),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 1.25,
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
                                onTap: () => _onCrateTap(state, i, options[i]),
                              );
                            },
                          ),
                        ),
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
