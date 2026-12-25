import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';

import 'star_match_card_tile.dart';

/// Interactive Starlight Memory Match board driven by [GameSessionBloc].
///
/// Cards briefly preview face-up for 1.3s at the start of each round so the
/// player genuinely memorizes where the target word is before flipping!
class StarMatchBoard extends StatefulWidget {
  const StarMatchBoard({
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
  State<StarMatchBoard> createState() => _StarMatchBoardState();
}

class _StarMatchBoardState extends State<StarMatchBoard> {
  int _loadedIndex = -1;
  List<String> _options = const [];
  final Set<int> _revealed = {};
  int? _matchedIndex;
  int? _errorIndex;
  int? _hintedIndex;
  bool _locked = false;
  bool _previewing = false;
  Timer? _previewTimer;
  Timer? _wrongTimer;

  @override
  void initState() {
    super.initState();
    widget.hintTrigger?.addListener(_onHintTriggered);
  }

  @override
  void didUpdateWidget(covariant StarMatchBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.hintTrigger != widget.hintTrigger) {
      oldWidget.hintTrigger?.removeListener(_onHintTriggered);
      widget.hintTrigger?.addListener(_onHintTriggered);
    }
  }

  @override
  void dispose() {
    widget.hintTrigger?.removeListener(_onHintTriggered);
    _previewTimer?.cancel();
    _wrongTimer?.cancel();
    super.dispose();
  }

  void _onHintTriggered() {
    final state = widget.sessionBloc.state;
    if (state.phase != SessionPhase.playing || _locked) return;
    final challenge = state.currentChallenge;
    if (challenge == null) return;
    final idx = _options.indexOf(challenge.correctAnswer);
    if (idx < 0) return;
    setState(() {
      _hintedIndex = idx;
      _revealed.add(idx);
    });
    widget.sessionBloc.add(const HintUsed());
    widget.audioService.playSfx(SoundEffect.coin);
    if (challenge.spokenText.isNotEmpty) {
      unawaited(widget.speechService.speak(challenge.spokenText));
    }
  }

  void _syncChallenge(GameSessionState state, Challenge challenge) {
    if (_loadedIndex == state.currentIndex) return;
    _loadedIndex = state.currentIndex;
    _options = challenge.options;
    _matchedIndex = null;
    _errorIndex = null;
    _hintedIndex = null;
    _locked = false;
    _previewTimer?.cancel();
    _wrongTimer?.cancel();

    // Brief memory preview: show all cards face-up for 1.3s when playing starts.
    _revealed
      ..clear()
      ..addAll(List.generate(_options.length, (i) => i));
    _previewing = true;
    _previewTimer = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      setState(() {
        _previewing = false;
        _revealed.clear();
        if (_hintedIndex != null) _revealed.add(_hintedIndex!);
      });
    });
  }

  void _onCardTap(GameSessionState state, int index, Challenge challenge) {
    if (state.phase != SessionPhase.playing ||
        _previewing ||
        _locked ||
        _matchedIndex != null) {
      return;
    }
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
      _wrongTimer?.cancel();
      _wrongTimer = Timer(const Duration(milliseconds: 450), () {
        if (!mounted) return;
        setState(() {
          _revealed.remove(index);
          _errorIndex = null;
          _locked = false;
        });
        if (widget.sessionBloc.state.phase == SessionPhase.playing) {
          widget.sessionBloc.add(
            AnswerSubmitted(isCorrect: false, userAnswer: selected),
          );
        }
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
        if (state.phase == SessionPhase.playing) {
          _syncChallenge(state, challenge);
        }
        const cardColors = [
          Color(0xFFF59E0B),
          Color(0xFF0EA5E9),
          Color(0xFF10B981),
          Color(0xFFEC4899),
        ];

        return Container(
          decoration: BoxDecoration(gradient: palette.backgroundGradient),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(18, widget.topClearance + 8, 18, 18),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 280;
                  final cols = compact && _options.length > 2
                      ? _options.length.clamp(2, 4)
                      : 2;
                  final aspect = compact ? 1.45 : 1.38;
                  final laneW = constraints.maxWidth < 420 ? 76.0 : 118.0;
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
                              maxWidth: compact ? 760 : 520,
                            ),
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _options.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: cols,
                                    mainAxisSpacing: 12,
                                    crossAxisSpacing: 12,
                                    childAspectRatio: aspect,
                                  ),
                              itemBuilder: (context, i) {
                                return StarMatchCardTile(
                                  label: _options[i],
                                  isRevealed: _revealed.contains(i),
                                  isMatched: _matchedIndex == i,
                                  isError: _errorIndex == i,
                                  isHinted: _hintedIndex == i,
                                  accentColor:
                                      cardColors[i % cardColors.length],
                                  onTap: () => _onCardTap(state, i, challenge),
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
          ),
        );
      },
    );
  }
}
