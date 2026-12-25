import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';

import 'sky_balloon_widget.dart';

/// Colorful rising-balloon arcade game designed for children & quick reflexes.
class SkyHopBoard extends StatefulWidget {
  const SkyHopBoard({
    super.key,
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
  });

  final GameSessionBloc sessionBloc;
  final AudioService audioService;
  final SpeechService speechService;

  @override
  State<SkyHopBoard> createState() => _SkyHopBoardState();
}

class _SkyHopBoardState extends State<SkyHopBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  int _loadedIndex = -1;
  bool _resolved = false;

  static const _balloonColors = [
    Color(0xFFEC4899),
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
  ];

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  void _syncChallenge(GameSessionState state) {
    if (_loadedIndex == state.currentIndex) return;
    _loadedIndex = state.currentIndex;
    _resolved = false;
  }

  void _onPop(String selected, Challenge challenge) {
    if (_resolved) return;
    _resolved = true;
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

        return Container(
          decoration: BoxDecoration(
            gradient: palette.isDark
                ? const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF312E81)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : const LinearGradient(
                    colors: [Color(0xFF38BDF8), Color(0xFFBAE6FD), Color(0xFFDCFCE7)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 150, 20, 28),
          child: AnimatedBuilder(
            animation: _floatCtrl,
            builder: (context, _) {
              final t = _floatCtrl.value * math.pi * 2;
              return Center(
                child: Wrap(
                  spacing: 18,
                  runSpacing: 22,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < options.length; i++)
                      Transform.translate(
                        offset: Offset(
                          math.sin(t + i * 1.4) * 6,
                          math.cos(t + i * 1.1) * 14,
                        ),
                        child: SkyBalloonWidget(
                          label: options[i],
                          color: _balloonColors[i % _balloonColors.length],
                          onTap: () => _onPop(options[i], challenge),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
