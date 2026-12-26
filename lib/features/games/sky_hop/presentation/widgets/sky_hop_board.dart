import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:material_ui/material_ui.dart';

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
    );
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
    if (state.phase != SessionPhase.playing || _resolved || _hintedIndex != null) return;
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

  // Geometry and scoring use the very same clock, including after a pause.
  double _flight(int lane) => math.sin(2 * math.pi *
      (_floatCtrl.value + lane * 0.317 + _loadedIndex * 0.139));

  void _pop(int index, int round, bool kids, bool still) {
    final state = widget.sessionBloc.state;
    final challenge = state.currentChallenge;
    if (challenge == null || state.currentIndex != round || _resolved ||
        state.phase != SessionPhase.playing) {
      return;
    }
    final selected = challenge.options[index];
    final correct = selected == challenge.correctAnswer;
    final onBeat = still || _flight(index).abs() <= (kids ? 0.50 : 0.25);
    _floatCtrl.stop();
    setState(() {
      _resolved = true;
      _tappedIndex = index;
    });
    if (correct && challenge.spokenText.isNotEmpty) {
      unawaited(widget.speechService.speak(challenge.spokenText));
    }
    widget.audioService.playSfx(correct ? SoundEffect.pop : SoundEffect.wrong);
    widget.sessionBloc.add(AnswerSubmitted(
      isCorrect: correct,
      userAnswer: selected,
      challengeIndex: round,
      bonusPoints: onBeat && _hintedIndex == null ? 30 : 0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final kids = context.worldPalette.mode.isChildren;
    final still = MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return BlocBuilder<GameSessionBloc, GameSessionState>(
      bloc: widget.sessionBloc,
      builder: (context, state) {
        final challenge = state.currentChallenge;
        if (challenge == null) return const SizedBox.shrink();
        _syncChallenge(state);
        final options = challenge.options;
        final running = state.phase == SessionPhase.playing && !still && !_resolved;
        if (running && !_floatCtrl.isAnimating) {
          _floatCtrl.repeat(period: Duration(milliseconds: kids ? 8100 :
              (5800 / state.difficulty.speedMultiplier.clamp(0.9, 1.4)).round()));
        } else if (!running && _floatCtrl.isAnimating) {
          _floatCtrl.stop();
        }

        return RealmScene(
          location: state.config.stageId,
          fallback: 'frost',
          shade: kids ? const Color(0x451D4B69) : const Color(0x88081D40),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(6, widget.topClearance + 4, 6,
                  MediaQuery.orientationOf(context) == Orientation.landscape &&
                      MediaQuery.sizeOf(context).height >= 500 ? 34 : 6),
              child: LayoutBuilder(builder: (context, box) {
                final height = box.maxHeight;
                final balloon = math.min(166.0, height * 0.60);
                final span = math.max(0.0, (height - balloon) * 0.47);
                final band = span * (kids ? 1.0 : 0.5);
                final pilot = box.maxWidth > 640 && widget.playerProfile != null;
                final lead = pilot ? 88.0 : 0.0;
                final width = (box.maxWidth - lead) / math.max(1, options.length);
                final size = math.min(172.0, width * 0.94);
                return Stack(alignment: Alignment.center, children: [
                  if (_hintedIndex == null)
                    Positioned(
                      height: math.max(14.0, band),
                      left: 0, right: 0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: const Color(0xFFFFDB7B)),
                          color: const Color(0x50FFCF55),
                        ),
                      ),
                    ),
                  if (pilot)
                    Positioned(
                      left: 0,
                      child: ActiveHeroPreview(
                        profile: widget.playerProfile!, size: 84, animate: running,
                      ),
                    ),
                  for (var i = 0; i < options.length; i++)
                    Positioned(
                      left: lead + (i + 0.5) * width - size / 2,
                      width: size, top: 0, bottom: 0,
                      child: AnimatedBuilder(
                        animation: _floatCtrl,
                        child: RepaintBoundary(
                          child: SkyBalloonWidget(
                            key: ValueKey('sky-$i'),
                            label: options[i],
                            balloonIndex: i,
                            popState: _tappedIndex == i
                                ? (challenge.correctAnswer == options[i]
                                    ? BalloonPopState.correct : BalloonPopState.wrong)
                                : _hintedIndex == i
                                    ? BalloonPopState.hinted : BalloonPopState.idle,
                            onTap: () => _pop(i, state.currentIndex, kids, still),
                          ),
                        ),
                        builder: (context, child) {
                          final y = still ? 0.0 : _flight(i) * span;
                          final bonus = y.abs() <= band / 2 && _hintedIndex == null;
                          return Center(
                            child: Transform.translate(
                              offset: Offset(0, y),
                              child: SizedBox(
                                height: balloon,
                                child: Stack(fit: StackFit.expand, children: [
                                  child!,
                                  if (bonus)
                                    const Positioned(
                                      top: 0, right: 0,
                                      child: IgnorePointer(
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: Color(0xFFFFDF87),
                                            borderRadius: BorderRadius.all(Radius.circular(12)),
                                          ),
                                          child: Padding(
                                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            child: Text('+30', style: TextStyle(
                                              fontSize: 13, fontWeight: FontWeight.bold,
                                              color: Color(0xFF3B2440),
                                            )),
                                          ),
                                        ),
                                      ),
                                    ),
                                ]),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ]);
              }),
            ),
          ),
        );
      },
    );
  }
}
