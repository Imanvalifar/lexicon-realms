import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';

import 'star_match_card_tile.dart';

/// Interactive Starlight Memory Match board driven by [GameSessionBloc].
class StarMatchBoard extends StatefulWidget {
  const StarMatchBoard({
    super.key,
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
  });

  final GameSessionBloc sessionBloc;
  final AudioService audioService;
  final SpeechService speechService;

  @override
  State<StarMatchBoard> createState() => _StarMatchBoardState();
}

class _StarMatchBoardState extends State<StarMatchBoard> {
  int _loadedIndex = -1;
  List<String> _options = const [];
  final Set<int> _revealed = {};
  int? _matchedIndex;
  int? _errorIndex;
  bool _locked = false;

  void _syncChallenge(GameSessionState state, Challenge challenge) {
    if (_loadedIndex == state.currentIndex) return;
    _loadedIndex = state.currentIndex;
    _options = challenge.options;
    _revealed.clear();
    _matchedIndex = null;
    _errorIndex = null;
    _locked = false;
  }

  void _onCardTap(int index, Challenge challenge) {
    if (_locked || _matchedIndex != null) return;
    final selected = _options[index];
    widget.audioService.playSfx(SoundEffect.tap);

    setState(() => _revealed.add(index));

    if (selected == challenge.correctAnswer) {
      _locked = true;
      setState(() => _matchedIndex = index);
      unawaited(widget.speechService.speak(challenge.spokenText));
      widget.audioService.playSfx(SoundEffect.correct);
      widget.sessionBloc.add(
        AnswerSubmitted(isCorrect: true, userAnswer: selected),
      );
    } else {
      _locked = true;
      setState(() => _errorIndex = index);
      widget.audioService.playSfx(SoundEffect.wrong);
      Future<void>.delayed(const Duration(milliseconds: 520), () {
        if (!mounted) return;
        setState(() {
          _revealed.remove(index);
          _errorIndex = null;
          _locked = false;
        });
        widget.sessionBloc.add(
          AnswerSubmitted(isCorrect: false, userAnswer: selected),
        );
      });
    }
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
        _syncChallenge(state, challenge);
        const cardColors = [
          Color(0xFFF59E0B),
          Color(0xFF0EA5E9),
          Color(0xFF10B981),
          Color(0xFFEC4899),
        ];

        return Container(
          decoration: BoxDecoration(gradient: palette.backgroundGradient),
          padding: const EdgeInsets.fromLTRB(20, 148, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _options.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.35,
                ),
                itemBuilder: (context, i) {
                  return StarMatchCardTile(
                    label: _options[i],
                    isRevealed: _revealed.contains(i),
                    isMatched: _matchedIndex == i,
                    isError: _errorIndex == i,
                    accentColor: cardColors[i % cardColors.length],
                    onTap: () => _onCardTap(i, challenge),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
