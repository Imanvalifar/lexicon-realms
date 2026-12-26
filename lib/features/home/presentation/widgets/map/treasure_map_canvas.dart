import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:material_ui/material_ui.dart';

import 'map_stage_state.dart';
import 'map_theme.dart';
import 'stage_marker.dart';
import 'treasure_map_layout.dart';
import 'treasure_map_painter.dart';

/// One leg of the hero's run along the road after winning a lesson.
class HeroRun {
  const HeroRun({
    required this.id,
    required this.fromIndex,
    required this.toIndex,
  });

  final int id;
  final int fromIndex;
  final int toIndex;
}

/// Edge-to-edge game world map at the real viewport [size]. A single hero
/// overlay stands on the active platform and runs along the smooth road when
/// [heroRun] fires.
class TreasureMapCanvas extends StatefulWidget {
  const TreasureMapCanvas({
    super.key,
    required this.size,
    required this.map,
    required this.theme,
    required this.stages,
    required this.states,
    required this.mirrored,
    required this.profile,
    required this.heroIndex,
    required this.onStageTap,
    this.heroRun,
  });

  final Size size;
  final TreasureMap map;
  final TreasureMapTheme theme;
  final List<Stage> stages;
  final List<MapStageState> states;
  final bool mirrored;
  final PlayerProfile profile;

  /// Index of the ground the hero belongs on (next uncompleted lesson).
  final int heroIndex;

  /// Non-null triggers the hero to run from -> to along the road once per id.
  final HeroRun? heroRun;
  final void Function(Stage stage) onStageTap;

  @override
  State<TreasureMapCanvas> createState() => _TreasureMapCanvasState();
}

class _TreasureMapCanvasState extends State<TreasureMapCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _runController;
  HeroRun? _activeRun;

  @override
  void initState() {
    super.initState();
    _runController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );
  }

  @override
  void didUpdateWidget(covariant TreasureMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    final run = widget.heroRun;
    if (run != null &&
        run.id != _activeRun?.id &&
        run.toIndex != run.fromIndex) {
      _activeRun = run;
      _runController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _runController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final geom = TreasureMapGeometry.build(
      size: widget.size,
      mirrored: widget.mirrored,
      count: widget.stages.length,
    );
    final grounds = geom.grounds;
    final bossIdx = widget.stages.length - 1;

    return SizedBox(
      width: widget.size.width,
      height: widget.size.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: TreasureMapPainter(
                  theme: widget.theme,
                  mirrored: widget.mirrored,
                  mapSeed: widget.map.id.hashCode & 0xffff,
                  stageStates: widget.states,
                ),
              ),
            ),
          ),

          if (grounds.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: math.max(0.0, grounds.last.dy - 60),
              child: IgnorePointer(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.white, Colors.transparent],
                    stops: [0, 0.48, 1],
                  ).createShader(rect),
                  child: RealmScene(
                    location: widget.map.id,
                    shade: Colors.transparent,
                  ),
                ),
              ),
            ),

          // Treasure chest beside the boss platform (closed until mastered).
          if (bossIdx >= 0 && bossIdx < grounds.length)
            Positioned(
              left: grounds[bossIdx].dx + (widget.mirrored ? -86 : 48),
              top: grounds[bossIdx].dy - 48,
              child: IgnorePointer(
                child: SvgAsset(
                  widget.states[bossIdx].completed
                      ? GameSvgAssets.chestOpen
                      : GameSvgAssets.chestClosed,
                  width: 38,
                  height: 38,
                ),
              ),
            ),

          for (var i = 0; i < widget.stages.length && i < grounds.length; i++)
            Positioned(
              left: grounds[i].dx - StageMarker.width / 2,
              top: grounds[i].dy - StageMarker.groundOffset,
              child: StageMarker(
                key: ValueKey('stage_marker_${widget.stages[i].id}'),
                stage: widget.stages[i],
                state: widget.states[i],
                theme: widget.theme,
                onTap: widget.states[i].unlocked
                    ? () => widget.onStageTap(widget.stages[i])
                    : null,
              ),
            ),

          // Single hero overlay: stands on active platform or runs on the road.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _runController,
                builder: (context, _) {
                  final running =
                      _runController.status == AnimationStatus.forward;
                  double d =
                      geom.stageOffsets[widget.heroIndex.clamp(
                        0,
                        geom.stageOffsets.length - 1,
                      )];
                  double hop = 0;
                  double tilt = 0;
                  bool faceLeft = false;

                  if (running && _activeRun != null) {
                    final run = _activeRun!;
                    final fromD =
                        geom.stageOffsets[run.fromIndex.clamp(
                          0,
                          geom.stageOffsets.length - 1,
                        )];
                    final toD =
                        geom.stageOffsets[run.toIndex.clamp(
                          0,
                          geom.stageOffsets.length - 1,
                        )];
                    final t = Curves.easeInOutCubic.transform(
                      _runController.value,
                    );
                    d = ui.lerpDouble(fromD, toD, t) ?? fromD;
                    final tangent = geom.tangentAtDistance(d);
                    faceLeft = tangent.dx < -0.5;
                    hop =
                        math.sin(_runController.value * math.pi * 14).abs() *
                        5.5;
                    tilt = math.sin(_runController.value * math.pi * 14) * 0.07;
                  }

                  final pos = geom.pointAtDistance(d);
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      if (running)
                        for (var k = 1; k <= 3; k++)
                          _dustPuff(geom, d - k * 11, k),
                      Positioned(
                        key: const ValueKey('map_hero_overlay'),
                        left: pos.dx - 40,
                        top: pos.dy - 80 - hop,
                        width: 80,
                        height: 82,
                        child: Transform(
                          alignment: Alignment.bottomCenter,
                          transform: Matrix4.rotationZ(tilt),
                          child: Transform.flip(
                            flipX: faceLeft,
                            child: ActiveHeroPreview(
                              profile: widget.profile,
                              size: 80,
                              animate: true,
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

          Positioned.fill(
            child: IgnorePointer(
              child: _Fireflies(
                seed: widget.map.id.hashCode,
                accent: widget.theme.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dustPuff(TreasureMapGeometry geom, double d, int k) {
    if (d < 0 || d > geom.roadLength) return const SizedBox.shrink();
    final pos = geom.pointAtDistance(d);
    final r = 6.0 - k;
    return Positioned(
      left: pos.dx - r - k * 1.5,
      top: pos.dy - 4 - k * 2,
      child: Container(
        width: r * 2,
        height: r * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.theme.sand.withValues(alpha: 0.45 - k * 0.11),
        ),
      ),
    );
  }
}

class _Fireflies extends StatefulWidget {
  const _Fireflies({required this.seed, required this.accent});

  final int seed;
  final Color accent;

  @override
  State<_Fireflies> createState() => _FirefliesState();
}

class _FirefliesState extends State<_Fireflies>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _FirefliesPainter(
            widget.seed,
            _controller.value,
            widget.accent,
          ),
        );
      },
    );
  }
}

class _FirefliesPainter extends CustomPainter {
  const _FirefliesPainter(this.seed, this.t, this.accent);

  final int seed;
  final double t;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 10; i++) {
      final phase = ((t + i * 0.137) % 1.0) * 6.28318;
      final baseX = ((i * 73 + seed.abs() % 97) % 100) / 100.0 * size.width;
      final baseY = ((i * 41 + seed.abs() % 53) % 100) / 100.0 * size.height;
      final pos = Offset(
        baseX + 14 * (i.isEven ? 1 : -1) * math.sin(phase),
        baseY + 10 * math.cos(phase * 1.3),
      );
      final glow = 0.5 + 0.5 * math.sin(phase * 2);
      canvas.drawCircle(
        pos,
        4.5,
        Paint()..color = accent.withValues(alpha: 0.12 * glow),
      );
      canvas.drawCircle(
        pos,
        1.4,
        Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: 0.5 * glow),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FirefliesPainter old) =>
      old.t != t || old.accent != accent || old.seed != seed;
}
