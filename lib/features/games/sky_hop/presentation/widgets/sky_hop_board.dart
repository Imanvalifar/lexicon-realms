import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';

import 'sky_balloon_widget.dart';

/// Rising hot-air balloon arcade game with drifting SVG clouds and hint glow.
class SkyHopBoard extends StatefulWidget {
  const SkyHopBoard({
    super.key,
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
    this.topClearance = 210,
    this.hintTrigger,
    this.playerProfile,
  });

  final GameSessionBloc sessionBloc;
  final AudioService audioService;
  final SpeechService speechService;
  final double topClearance;
  final ValueListenable<int>? hintTrigger;
  final PlayerProfile? playerProfile;

  @override
  State<SkyHopBoard> createState() => _SkyHopBoardState();
}

class _SkyHopBoardState extends State<SkyHopBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  int _loadedIndex = -1;
  bool _resolved = false;
  int? _tappedIndex;
  int? _hintedIndex;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
    widget.hintTrigger?.addListener(_onHintTriggered);
  }

  @override
  void didUpdateWidget(covariant SkyHopBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hintTrigger != widget.hintTrigger) {
      oldWidget.hintTrigger?.removeListener(_onHintTriggered);
      widget.hintTrigger?.addListener(_onHintTriggered);
    }
  }

  @override
  void dispose() {
    widget.hintTrigger?.removeListener(_onHintTriggered);
    _floatCtrl.dispose();
    super.dispose();
  }

  void _onHintTriggered() {
    final state = widget.sessionBloc.state;
    if (state.phase != SessionPhase.playing || _resolved) return;
    final challenge = state.currentChallenge;
    if (challenge == null) return;
    final idx = challenge.options.indexOf(challenge.correctAnswer);
    if (idx < 0) return;
    setState(() => _hintedIndex = idx);
    widget.sessionBloc.add(const HintUsed());
    widget.audioService.playSfx(SoundEffect.coin);
    if (challenge.spokenText.isNotEmpty) {
      unawaited(widget.speechService.speak(challenge.spokenText));
    }
  }

  void _syncChallenge(GameSessionState state) {
    if (_loadedIndex == state.currentIndex) return;
    _loadedIndex = state.currentIndex;
    _resolved = false;
    _tappedIndex = null;
    _hintedIndex = null;
  }

  void _onPop(
    GameSessionState state,
    int index,
    String selected,
    Challenge challenge,
  ) {
    if (state.phase != SessionPhase.playing || _resolved) return;
    setState(() {
      _resolved = true;
      _tappedIndex = index;
    });
    final correct = selected == challenge.correctAnswer;
    if (correct) {
      unawaited(widget.speechService.speak(challenge.spokenText));
      widget.audioService.playSfx(SoundEffect.pop);
    } else {
      widget.audioService.playSfx(SoundEffect.wrong);
    }
    widget.sessionBloc.add(
      AnswerSubmitted(isCorrect: correct, userAnswer: selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return BlocBuilder<GameSessionBloc, GameSessionState>(
      bloc: widget.sessionBloc,
      builder: (context, state) {
        final challenge = state.currentChallenge;
        if (state.phase == SessionPhase.loading || challenge == null) {
          return const SizedBox.shrink();
        }
        _syncChallenge(state);
        final options = challenge.options;

        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: palette.isDark
                    ? const LinearGradient(
                        colors: [
                          Color(0xFF0F172A),
                          Color(0xFF1E3A8A),
                          Color(0xFF312E81),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : const LinearGradient(
                        colors: [
                          Color(0xFF0284C7),
                          Color(0xFF38BDF8),
                          Color(0xFFBAE6FD),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
              ),
            ),
            // Drifting SVG clouds
            AnimatedBuilder(
              animation: _floatCtrl,
              builder: (context, _) {
                final t = _floatCtrl.value;
                return Stack(
                  children: [
                    Positioned(
                      top: widget.topClearance + 8,
                      left: -20 + t * 90,
                      child: const Opacity(
                        opacity: 0.55,
                        child: SvgAsset(
                          GameSvgAssets.cloud1,
                          width: 110,
                          height: 60,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 24,
                      right: -10 + (1 - t) * 80,
                      child: const Opacity(
                        opacity: 0.45,
                        child: SvgAsset(
                          GameSvgAssets.cloud3,
                          width: 130,
                          height: 56,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  widget.topClearance + 8,
                  16,
                  20,
                ),
                child: Center(
                  child: SingleChildScrollView(
                    child: AnimatedBuilder(
                      animation: _floatCtrl,
                      builder: (context, _) {
                        final t = _floatCtrl.value * math.pi * 2;
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IgnorePointer(
                              child: ActiveHeroPreview(
                                profile:
                                    widget.playerProfile ??
                                    PlayerProfile.initial(),
                                size: 98,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Wrap(
                                spacing: 16,
                                runSpacing: 18,
                                alignment: WrapAlignment.center,
                                children: [
                                  for (var i = 0; i < options.length; i++)
                                    Transform.translate(
                                      offset: Offset(
                                        math.sin(t + i * 1.4) * 5,
                                        math.cos(t + i * 1.1) * 10,
                                      ),
                                      child: SkyBalloonWidget(
                                        label: options[i],
                                        balloonIndex: i,
                                        popState: _tappedIndex == i
                                            ? (options[i] ==
                                                      challenge.correctAnswer
                                                  ? BalloonPopState.correct
                                                  : BalloonPopState.wrong)
                                            : (_hintedIndex == i
                                                  ? BalloonPopState.hinted
                                                  : BalloonPopState.idle),
                                        onTap: () => _onPop(
                                          state,
                                          i,
                                          options[i],
                                          challenge,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
