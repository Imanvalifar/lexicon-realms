import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/prism_course.dart';
import '../domain/prism_round.dart';
import 'prism_viewport.dart';

part 'prism_painters.dart';
part 'prism_controls.dart';

class PrismPuttBoard extends StatefulWidget {
  const PrismPuttBoard({
    super.key,
    required this.sessionBloc,
    required this.audioService,
    required this.speechService,
    required this.topClearance,
    required this.hintTrigger,
    required this.playerProfile,
  });

  final GameSessionBloc sessionBloc;
  final AudioService audioService;
  final SpeechService speechService;
  final double topClearance;
  final ValueListenable<int> hintTrigger;
  final PlayerProfile playerProfile;

  @override
  State<PrismPuttBoard> createState() => PrismPuttBoardState();
}

class PrismPuttBoardState extends State<PrismPuttBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flight;
  ui.Image? _atlas;
  PrismRound? _round;
  PrismViewport? _view;
  int _index = -1;
  int? _pointer;
  Offset? _origin;
  bool _still = false;
  double _previousDistance = 0;

  bool get _playing => _round != null &&
      widget.sessionBloc.state.phase == SessionPhase.playing &&
      widget.sessionBloc.state.currentIndex == _index;

  @override
  void initState() {
    super.initState();
    _flight = AnimationController(vsync: this)
      ..addListener(_contacts)
      ..addStatusListener(_onStatus);
    widget.hintTrigger.addListener(_hint);
    unawaited(_loadAtlas());
  }

  @override
  void didUpdateWidget(PrismPuttBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.hintTrigger != oldWidget.hintTrigger) {
      oldWidget.hintTrigger.removeListener(_hint);
      widget.hintTrigger.addListener(_hint);
    }
  }

  Future<void> _loadAtlas() async {
    try {
      final bytes = await rootBundle.load(GameSvgAssets.prismAtlas);
      final codec = await ui.instantiateImageCodec(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      try {
        final image = (await codec.getNextFrame()).image;
        if (mounted) {
          setState(() => _atlas = image);
        } else {
          image.dispose();
        }
      } finally {
        codec.dispose();
      }
    } catch (error) {
      // The painter also has vector fallbacks for every game piece.
      debugPrint('Prism Putt atlas unavailable: $error');
    }
  }

  @override
  void dispose() {
    widget.hintTrigger.removeListener(_hint);
    _flight.dispose();
    _atlas?.dispose();
    super.dispose();
  }

  void _cancelInput() {
    _pointer = null;
    _origin = null;
  }

  void _phaseChanged(BuildContext context, GameSessionState state) {
    if (!_playing) {
      _flight.stop(canceled: false);
      _cancelInput();
    } else if (_round!.rolling && !_flight.isAnimating) {
      _flight.forward();
    }
  }

  void _hint() {
    if (!_playing || !_round!.hint()) return;
    _cancelInput();
    setState(() {});
    widget.sessionBloc.add(const HintUsed());
    final word = widget.sessionBloc.state.currentChallenge!.spokenText;
    if (word.isNotEmpty) unawaited(widget.speechService.speak(word));
  }

  void _assist(int index) {
    if (!_playing || !_round!.ready) return;
    _cancelInput();
    setState(() => _round!.lineUp(index));
    widget.audioService.playSfx(SoundEffect.tap);
  }

  bool handleKey(KeyDownEvent event) {
    if (!_playing || !_round!.ready || _view == null) return false;
    final key = event.logicalKey;
    final number = int.tryParse(event.character ?? '');
    if (number != null && number >= 1 && number <= _round!.course.lanes) {
      _assist(number - 1);
    } else if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      _roll();
    } else {
      final left = key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.arrowUp;
      final right = key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.arrowDown;
      if (!left && !right) return false;
      final angle = _round!.line?.shot.angle ?? 0;
      setState(() => _round!.aim(angle + (left ? -0.022 : 0.022)));
    }
    return true;
  }

  void _aim(Offset local) {
    final r = _round!;
    final delta = _view!.unproject(local, r.course.depth) - r.course.tee;
    final cancel = delta.distance < r.course.radius * 1.15 || delta.dy >= 0;
    setState(() {
      if (cancel) {
        r.line = null;
      } else {
        r.aim(math.atan2(delta.dx, -delta.dy));
      }
    });
  }

  void _down(PointerDownEvent event) {
    if (!_playing || !_round!.ready || _pointer != null) return;
    _pointer = event.pointer;
    _origin = event.localPosition;
  }

  void _move(PointerMoveEvent event) {
    if (!_playing || _pointer != event.pointer) return;
    _aim(event.localPosition);
  }

  void _up(PointerUpEvent event) {
    if (!_playing || _pointer != event.pointer) return;
    final dragged = (_origin! - event.localPosition).distance >= 5;
    _cancelInput();
    _aim(event.localPosition);
    if (dragged) _roll();
  }

  void _roll() {
    if (!_playing || !_round!.launch()) return;
    _cancelInput();
    _previousDistance = 0;
    final r = _round!;
    widget.audioService.playSfx(SoundEffect.pop, volume: 0.72);
    if (_still) {
      _settle();
      return;
    }
    final speed = widget.sessionBloc.state.difficulty.speedMultiplier.clamp(0.9, 1.3);
    final ms = (r.course.children ? 780 : 610) * r.line!.shot.length /
        r.course.depth / (r.course.children ? 1 : speed);
    setState(() {});
    _flight.duration = Duration(milliseconds: ms.clamp(430, 1900).round());
    _flight.forward(from: 0);
  }

  void _contacts() {
    if (!_playing || !_round!.rolling) return;
    final line = _round!.line!;
    final d = _flight.value * line.shot.length;
    bool passed(double mark) => _previousDistance < mark && mark <= d;
    if (!line.assisted && !_round!.hinted && line.pickups.any(passed)) {
      widget.audioService.playSfx(SoundEffect.coin, volume: 0.75);
    } else {
      for (var i = 1; i <= line.shot.banks; i++) {
        if (passed(line.shot.contact(i))) {
          widget.audioService.playSfx(SoundEffect.tap, volume: 0.60);
          break;
        }
      }
    }
    _previousDistance = d;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _playing) _settle();
  }

  void _settle() {
    final r = _round!;
    if (!r.rolling) return;
    final submitted = r.settle();
    setState(() {});
    if (!submitted) {
      widget.audioService.playSfx(SoundEffect.tap);
      return;
    }
    final q = widget.sessionBloc.state.currentChallenge!;
    widget.audioService.playSfx(r.correct ? SoundEffect.correct : SoundEffect.wrong);
    if (r.correct && q.spokenText.isNotEmpty) {
      unawaited(widget.speechService.speak(q.spokenText));
    }
    widget.sessionBloc.add(AnswerSubmitted(
      isCorrect: r.correct,
      userAnswer: q.options[r.selected!],
      challengeIndex: _index,
      bonusPoints: r.bonus,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final world = context.worldPalette.mode;
    final hero = widget.playerProfile.activeCompanionIdFor(world);
    final accent = CompanionCatalog.byId(hero).secondaryColor;
    final viewport = MediaQuery.sizeOf(context);
    _still = MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    return BlocConsumer<GameSessionBloc, GameSessionState>(
      bloc: widget.sessionBloc,
      listener: _phaseChanged,
      builder: (context, state) {
        final q = state.currentChallenge;
        if (q == null || !q.options.contains(q.correctAnswer)) {
          return const SizedBox.shrink();
        }
        return RealmScene(
          location: state.config.stageId,
          fallback: world.isChildren ? 'beach' : 'archive',
          shade: world.isChildren ? const Color(0x44356B82) : const Color(0x88110F26),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(8, widget.topClearance + 2, 8,
                  viewport.width >= viewport.height && viewport.height >= 500 ? 34 : 6),
              child: LayoutBuilder(builder: (context, box) {
                if (box.maxWidth < 48 || box.maxHeight < 48) {
                  return const SizedBox.shrink();
                }
                if (_view?.size != box.biggest || _view?.lanes != q.options.length) {
                  _cancelInput();
                  _view = PrismViewport(box.biggest, q.options.length);
                }
                final view = _view!;
                if (_index != state.currentIndex) {
                  _index = state.currentIndex;
                  _cancelInput();
                  _round = PrismRound(PrismCourse(
                    children: world.isChildren,
                    seed: (state.config.seed ?? q.id.hashCode) + _index * 37,
                    depth: view.depth,
                    lanes: q.options.length,
                  ), q.options.indexOf(q.correctAnswer));
                }
                final r = _round!..fit(view.depth);
                final line = r.line;
                return Stack(fit: StackFit.expand, children: [
                  RepaintBoundary(
                    child: CustomPaint(painter: _TablePainter(view, r.course, _atlas)),
                  ),
                  Listener(
                    key: const ValueKey('prism-field'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: _down,
                    onPointerMove: _move,
                    onPointerUp: _up,
                    onPointerCancel: (event) {
                      if (_pointer == event.pointer) _cancelInput();
                    },
                    child: RepaintBoundary(
                      child: CustomPaint(painter: _PlayPainter(
                        view: view, course: r.course, line: line, rolling: r.rolling,
                        complete: r.complete, hinted: r.hinted, motion: _flight,
                        atlas: _atlas, accent: accent,
                      )),
                    ),
                  ),
                  for (var i = 0; i < q.options.length; i++)
                    Positioned.fromRect(
                      rect: view.label(i).deflate(1.6),
                      child: _WordPocket(
                        key: ValueKey('prism-pocket-$i'),
                        label: q.options[i],
                        number: i,
                        lit: (r.hinted || r.complete) && r.answer == i,
                        aimed: r.ready && line != null && line.shot.pocket == i &&
                            (line.assisted || r.course.children),
                        rejected: r.rejected == i || (r.selected == i && !r.correct),
                        onTap: _playing && r.ready && r.rejected != i ? () => _assist(i) : null,
                      ),
                    ),
                  Positioned.fromRect(
                    rect: view.panel,
                    child: _Controls(
                      round: r, wide: view.wide, profile: widget.playerProfile,
                      roll: _roll,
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
