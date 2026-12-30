import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/games/treasure_quest/domain/treasure_trail.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_event.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:material_ui/material_ui.dart';

import 'treasure_crate_tile.dart';

/// Trace a reversible route through gems before opening a labelled chest.
/// A direct tap on the answer is always available as a motor-access alternative.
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
  State<TreasureQuestBoard> createState() => TreasureQuestBoardState();
}

class TreasureQuestBoardState extends State<TreasureQuestBoard> {
  int? _tappedIndex;
  int? _hintIndex;
  int _round = -1;
  int? _pointer;
  Offset? _last;
  late TreasureTrail _trail;
  Size? _size;

  @override
  void initState() {
    super.initState();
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
    super.dispose();
  }

  void _onHintTriggered() {
    final state = widget.sessionBloc.state;
    if (!_playing || _hintIndex != null) return;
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

  bool get _playing =>
      widget.sessionBloc.state.phase == SessionPhase.playing &&
      widget.sessionBloc.state.currentIndex == _round &&
      _tappedIndex == null;

  void pick(int index) {
    if (index >= 0 &&
        index <
            (widget.sessionBloc.state.currentChallenge?.options.length ?? 0)) {
      _open(index, _round);
    }
  }

  void _open(int index, int round) {
    final challenge = widget.sessionBloc.state.currentChallenge;
    if (!_playing || round != _round || challenge == null) return;
    final selected = challenge.options[index];
    final correct = selected == challenge.correctAnswer;
    setState(() => _tappedIndex = index);
    widget.audioService.playSfx(correct ? SoundEffect.coin : SoundEffect.wrong);
    if (correct && challenge.spokenText.isNotEmpty) {
      unawaited(widget.speechService.speak(challenge.spokenText));
    }
    widget.sessionBloc.add(AnswerSubmitted(
      isCorrect: correct,
      userAnswer: selected,
      challengeIndex: round,
      bonusPoints: _hintIndex == null ? _trail.reward : 0,
    ));
  }

  void _move(PointerEvent e, _TrailGrid grid) {
    if (!_playing || _pointer != e.pointer) return;
    final end = e.localPosition;
    final start = _last ?? end;
    _last = end;
    final before = _trail.collected;
    final steps = ((end - start).distance / grid.stride * 3).ceil().clamp(1, 80);
    var changed = false;
    for (var n = 1; n <= steps; n++) {
      final tile = grid.cell(Offset.lerp(start, end, n / steps)!);
      if (tile != null && _trail.visit(tile)) changed = true;
    }
    if (!changed) return;
    if (_trail.collected > before) widget.audioService.playSfx(SoundEffect.coin);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final kids = widget.worldMode.isChildren;
    return BlocBuilder<GameSessionBloc, GameSessionState>(
      bloc: widget.sessionBloc,
      builder: (context, state) {
        final challenge = state.currentChallenge;
        if (challenge == null || challenge.options.isEmpty) return const SizedBox.shrink();
        final options = challenge.options;
        if (_round != state.currentIndex) {
          _round = state.currentIndex;
          _trail = TreasureTrail(lanes: options.length, children: kids,
              seed: _round + (state.config.seed ?? 5));
          _tappedIndex = null;
          _hintIndex = null;
          _pointer = null;
        }
        if (!_playing) _pointer = null;
        return RealmScene(
          location: state.config.stageId,
          children: kids,
          enabled: state.phase != SessionPhase.paused,
          fallback: kids ? 'meadow' : 'harbor',
          shade: kids ? const Color(0x4434465E) : const Color(0x801C1636),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(6, widget.topClearance + 2, 6,
                  MediaQuery.orientationOf(context) == Orientation.landscape &&
                      MediaQuery.sizeOf(context).height >= 500 ? 34 : 6),
              child: LayoutBuilder(builder: (context, box) {
                if (_size != box.biggest) {
                  _size = box.biggest;
                  _pointer = null;
                }
                final grid = _TrailGrid(box.biggest, _trail);
                final target = grid.tile(_trail.head);
                final heroSize = math.min(100.0, grid.stride * 0.94);
                final still = MediaQuery.disableAnimationsOf(context) ||
                    MediaQuery.accessibleNavigationOf(context);
                return Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) {
                    if (!_playing || _pointer != null || grid.cell(e.localPosition) == null) return;
                    _pointer = e.pointer;
                    _last = null;
                    _move(e, grid);
                  },
                  onPointerMove: (e) => _move(e, grid),
                  onPointerCancel: (e) {
                    if (e.pointer == _pointer) _pointer = null;
                  },
                  onPointerUp: (e) {
                    if (e.pointer != _pointer) return;
                    _move(e, grid);
                    _pointer = null;
                    if (_trail.path.length <= 1) return;
                    for (var i = 0; i < options.length; i++) {
                      if (grid.chest(i).contains(e.localPosition)) {
                        _open(i, state.currentIndex);
                        return;
                      }
                    }
                  },
                  child: Stack(fit: StackFit.expand, children: [
                    for (var n = 0; n < _trail.lanes * _trail.rows; n++)
                      Positioned.fromRect(
                        rect: grid.tile(n).deflate(2),
                        child: _stone(n, grid),
                      ),
                    AnimatedPositioned(
                      key: ValueKey((_round, box.biggest)),
                      duration: still ? Duration.zero : const Duration(milliseconds: 110),
                      curve: Curves.easeOutCubic,
                      left: target.center.dx - heroSize / 2,
                      top: target.center.dy - heroSize / 2,
                      width: heroSize,
                      height: heroSize,
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: widget.playerProfile != null
                              ? ActiveHeroPreview(profile: widget.playerProfile!,
                                  size: heroSize, animate: false)
                              : const Icon(Icons.pets_rounded, color: Colors.white),
                        ),
                      ),
                    ),
                    for (var i = 0; i < options.length; i++)
                      Positioned.fromRect(
                        rect: grid.chest(i).deflate(2),
                        child: TreasureCrateTile(
                          key: ValueKey('chest-$i'),
                          label: options[i],
                          worldMode: widget.worldMode,
                          horizontal: grid.wide,
                          revealState: _tappedIndex != i
                              ? CrateRevealState.idle
                              : options[i] == challenge.correctAnswer
                                  ? CrateRevealState.correct : CrateRevealState.wrong,
                          isHintHighlighted: _hintIndex == i,
                          onTap: () => _open(i, state.currentIndex),
                        ),
                      ),
                  ]),
                );
              }),
            ),
          ),
        );
      },
    );
  }

  Widget _stone(int n, _TrailGrid grid) {
    final used = _trail.path.contains(n);
    final jewel = _trail.gems.contains(n);
    final size = math.max(1.0, math.min(88.0, grid.stride - 8));
    final kids = widget.worldMode.isChildren;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kids ? 28 : 12),
        color: used
            ? const Color(0xD433AD95)
            : kids ? const Color(0xAC396C82) : const Color(0xC31D193C),
        border: Border.all(
          color: used ? const Color(0xFFABFFDF) : const Color(0x52FFFFFF),
          width: used ? 2 : 1,
        ),
      ),
      child: Center(
        child: n == _trail.head
            ? const SizedBox.shrink()
            : _trail.rocks.contains(n)
                ? SvgAsset(GameArt.forMode(widget.worldMode).rockPeak, height: size, width: size)
                : jewel && !used
                    ? SvgAsset(GameArt.forMode(widget.worldMode).gems[n % 4], height: size, width: size)
                    : jewel && _hintIndex == null
                        ? FittedBox(child: Text(kids ? '+20' : '+15',
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)))
                        : Icon(used ? Icons.check_rounded : Icons.circle,
                            color: used ? Colors.white : Colors.white38, size: used ? 15 : 5),
      ),
    );
  }
}

/// The logical path always grows toward row zero. In landscape the chests
/// move to the right, keeping each word wide without shrinking the route.
class _TrailGrid {
  _TrailGrid(this.size, this.trail);
  final Size size;
  final TreasureTrail trail;
  bool get wide => size.width > size.height * 1.35;
  double get _extent => wide ? size.width : size.height;
  double get _across => (wide ? size.height : size.width) / trail.lanes;
  double get _exit => wide ? math.min(208.0, _extent * 0.30) : math.min(118.0, _extent * 0.26);
  double get _step => (_extent - _exit) / trail.rows;
  double get stride => math.max(1.0, math.min(_step, _across));

  Rect chest(int lane) => wide
      ? Rect.fromLTWH(_extent - _exit, lane * _across, _exit, _across)
      : Rect.fromLTWH(lane * _across, 0, _across, _exit);

  Rect tile(int n) {
    final offset = (n % trail.lanes) * _across;
    final depth = _exit + (n ~/ trail.lanes) * _step;
    return wide
        ? Rect.fromLTWH(_extent - depth - _step, offset, _step, _across)
        : Rect.fromLTWH(offset, depth, _across, _step);
  }

  int? cell(Offset p) {
    if (size.isEmpty || !(Offset.zero & size).contains(p)) return null;
    final depth = (wide ? _extent - p.dx : p.dy) - _exit;
    if (depth < 0 || depth >= _step * trail.rows) return null;
    return (depth ~/ _step) * trail.lanes + ((wide ? p.dy : p.dx) ~/ _across);
  }
}
