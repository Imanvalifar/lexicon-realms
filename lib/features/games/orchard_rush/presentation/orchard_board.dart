import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show CustomPainterSemantics, SemanticsBuilderCallback;
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/orchard_round.dart';

part 'orchard_painter.dart';

class OrchardBoard extends StatefulWidget {
  const OrchardBoard({
    super.key,
    required this.sessionBloc,
    required this.audio,
    required this.speech,
    required this.hintTrigger,
    required this.topClearance,
    required this.playerProfile,
  });

  final GameSessionBloc sessionBloc;
  final AudioService audio;
  final SpeechService speech;
  final ValueListenable<int> hintTrigger;
  final double topClearance;
  final PlayerProfile playerProfile;

  @override
  State<OrchardBoard> createState() => OrchardBoardState();
}

class OrchardBoardState extends State<OrchardBoard>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _paint = _PaintClock();
  final _labels = <TextPainter>[];
  final _trail = <(Offset, double)>[];
  double _age = 0;
  bool _slow = false;
  ui.Image? _atlas;
  Duration? _lastFrame;
  OrchardRound? _round;
  int _index = -1;
  int? _pointer;
  Offset? _previous;
  Size _bounds = Size.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_frame)..start();
    widget.hintTrigger.addListener(_hint);
    unawaited(_loadFruit());
  }

  @override
  void didUpdateWidget(OrchardBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hintTrigger != oldWidget.hintTrigger) {
      oldWidget.hintTrigger.removeListener(_hint);
      widget.hintTrigger.addListener(_hint);
    }
  }

  Future<void> _loadFruit() async {
    try {
      final bytes = await rootBundle.load('assets/images/shared/game_elements/props/orchard.webp');
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      try {
        final image = (await codec.getNextFrame()).image;
        if (!mounted) {
          image.dispose();
          return;
        }
        setState(() => _atlas = image);
      } finally {
        codec.dispose();
      }
    } catch (error) {
      // The procedural fruit remains playable if a platform lacks WebP.
      debugPrint('Orchard sprite unavailable: $error');
    }
  }

  void _releaseLabels() {
    for (final label in _labels) {
      label.dispose();
    }
    _labels.clear();
  }

  @override
  void dispose() {
    widget.hintTrigger.removeListener(_hint);
    _ticker.dispose();
    _paint.dispose();
    _releaseLabels();
    _atlas?.dispose();
    super.dispose();
  }

  void _prepare(GameSessionState state, bool children, bool still) {
    final challenge = state.currentChallenge!;
    if (_index == state.currentIndex && children == _round?.children &&
        still == _round?.still) return;
    _index = state.currentIndex;
    _round = OrchardRound(
      answers: challenge.options,
      correctIndex: challenge.options.indexOf(challenge.correctAnswer),
      children: children,
      speed: state.difficulty.speedMultiplier,
      seed: _index + (state.config.seed ?? 3),
      still: still,
    )..relaxed = _slow;
    _pointer = null;
    _previous = null;
    _trail.clear();
    _releaseLabels();
    for (final answer in challenge.options) {
      _labels.add(TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: answer,
          style: const TextStyle(
            fontFamily: 'Fredoka', fontSize: 19, fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      )..layout());
    }
  }

  void _frame(Duration time) {
    final last = _lastFrame;
    _lastFrame = time;
    final round = _round;
    if (last == null || round == null) return;
    final state = widget.sessionBloc.state;
    if (state.phase != SessionPhase.playing &&
        !(round.complete && state.phase != SessionPhase.paused)) return;
    final dt = ((time - last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _age += dt;
    final hasTrail = _trail.isNotEmpty;
    _trail.removeWhere((point) => _age - point.$2 > 0.19);
    if (round.complete && round.effectAge > 0.75 && !hasTrail) return;
    if (round.still && !hasTrail && !round.complete) return;
    round.advance(dt);
    _paint.tick();
  }

  bool get _playing {
    final state = widget.sessionBloc.state;
    return state.phase == SessionPhase.playing &&
        state.currentIndex == _index && _round?.complete == false;
  }

  void _hint() {
    if (!_playing || _round!.hinted) return;
    _round!.hinted = true;
    widget.sessionBloc.add(const HintUsed());
    final word = widget.sessionBloc.state.currentChallenge!.spokenText;
    if (word.isNotEmpty) unawaited(widget.speech.speak(word));
    _paint.tick();
  }

  void pick(int index) {
    if (!_playing) return;
    if (_round!.choose(index)) _resolve();
  }

  void _move(PointerEvent e) {
    if (!_playing || _pointer != e.pointer) return;
    final point = e.localPosition;
    final round = _round!;
    final hadStar = round.collected;
    if (_trail.length >= 24) _trail.removeAt(0);
    _trail.add((point, _age));
    final hit = round.stroke(_previous ?? point, point, _bounds);
    _previous = point;
    if (!hadStar && round.collected) widget.audio.playSfx(SoundEffect.coin);
    if (hit) _resolve();
    _paint.tick();
  }

  void _resolve() {
    _pointer = null;
    final round = _round!;
    _paint.tick();
    if (!round.complete) {
      widget.audio.playSfx(SoundEffect.tap);
      return;
    }
    final correct = round.success;
    widget.audio.playSfx(correct ? SoundEffect.pop : SoundEffect.wrong);
    final word = widget.sessionBloc.state.currentChallenge!.spokenText;
    if (correct && word.isNotEmpty) unawaited(widget.speech.speak(word));
    widget.sessionBloc.add(AnswerSubmitted(
      isCorrect: correct,
      userAnswer: round.answers[round.selected!],
      challengeIndex: _index,
      bonusPoints: round.points,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final mode = context.worldPalette.mode;
    final friend = CompanionCatalog.byId(widget.playerProfile.activeCompanionIdFor(mode));
    final still = MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return BlocBuilder<GameSessionBloc, GameSessionState>(
      bloc: widget.sessionBloc,
      builder: (context, state) {
        final challenge = state.currentChallenge;
        if (challenge == null || challenge.options.isEmpty ||
            !challenge.options.contains(challenge.correctAnswer)) {
          return const SizedBox.shrink();
        }
        _prepare(state, mode.isChildren, still);
        if (state.phase == SessionPhase.paused) {
          _pointer = null;
          _previous = null;
        }
        return RealmScene(
          location: state.config.stageId,
          fallback: mode.isChildren ? 'meadow' : 'village',
          shade: mode.isChildren ? const Color(0x44342351) : const Color(0x85120829),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(6, widget.topClearance, 6,
                  MediaQuery.orientationOf(context) == Orientation.landscape &&
                      MediaQuery.sizeOf(context).height >= 500 ? 34 : 4),
              child: LayoutBuilder(builder: (context, constraints) {
                if (_bounds != constraints.biggest) {
                  _bounds = constraints.biggest;
                  _pointer = null;
                  _trail.clear();
                }
                return Stack(fit: StackFit.expand, children: [
                  Listener(
                    key: const ValueKey('orchard-field'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (e) {
                      if (!_playing || _pointer != null) return;
                      _pointer = e.pointer;
                      _previous = null;
                      _trail.clear();
                      _move(e);
                    },
                    onPointerMove: _move,
                    onPointerUp: (e) {
                      _move(e);
                      if (e.pointer == _pointer) _pointer = null;
                    },
                    onPointerCancel: (e) {
                      if (e.pointer == _pointer) _pointer = null;
                    },
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _OrchardPainter(
                          round: _round!,
                          atlas: _atlas,
                          labels: _labels,
                          trail: _trail,
                          pulse: _paint,
                          accent: friend.secondaryColor,
                          pick: pick,
                        ),
                      ),
                    ),
                  ),
                  if (!still)
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: IconButton.filledTonal(
                        tooltip: context.l10n.isPersian
                            ? (_slow ? 'سرعت عادی' : 'حرکت آهسته')
                            : (_slow ? 'Normal speed' : 'Slow motion'),
                        isSelected: _slow,
                        onPressed: () => setState(() {
                          _slow = !_slow;
                          _round!.relaxed = _slow;
                        }),
                        icon: const Icon(Icons.slow_motion_video_rounded),
                        selectedIcon: const Icon(Icons.speed_rounded),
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

class _PaintClock extends ChangeNotifier {
  void tick() => notifyListeners();
}
