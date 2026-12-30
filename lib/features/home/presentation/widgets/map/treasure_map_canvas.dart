import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:material_ui/material_ui.dart';

import 'map_scenery.dart';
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
    this.headerInset = 0,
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
  final double headerInset;
  final void Function(Stage stage) onStageTap;

  @override
  State<TreasureMapCanvas> createState() => _TreasureMapCanvasState();
}

class _TreasureMapCanvasState extends State<TreasureMapCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _runController;
  HeroRun? _activeRun;
  TreasureMapGeometry? _geometry;
  List<double>? _trail;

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
    if (widget.size != oldWidget.size ||
        widget.mirrored != oldWidget.mirrored ||
        widget.stages.length != oldWidget.stages.length) {
      _geometry = null;
    }
    final run = widget.heroRun;
    if (run != null &&
        run.id != _activeRun?.id &&
        run.toIndex != run.fromIndex) {
      _activeRun = run;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _runController.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _runController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stages.isEmpty) return SizedBox.fromSize(size: widget.size);
    final animate = !MediaQuery.disableAnimationsOf(context);
    final hero = widget.heroIndex.clamp(0, widget.stages.length - 1);
    final showHero = widget.states[hero].unlocked;
    final paths = widget.theme.portraitTrail;
    final trail = context.worldPalette.mode.isChildren
        ? paths?.kid
        : paths?.adult;
    if (_trail != trail) {
      _trail = trail;
      _geometry = null;
    }
    final geom = _geometry ??= TreasureMapGeometry.build(
      portraitTrail: trail,
      size: widget.size,
      mirrored: widget.mirrored,
      count: widget.stages.length,
    );
    final grounds = geom.grounds;
    final bossIdx = widget.stages.length - 1;
    final scroll = Scrollable.maybeOf(context)?.position;

    return SizedBox(
      width: widget.size.width,
      height: widget.size.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: IllustratedTerrain(theme: widget.theme, size: widget.size),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: TreasureMapPainter(
                  geometry: geom,
                  style: widget.theme.style,
                  reached: widget.states.lastIndexWhere((s) => s.unlocked),
                  children: context.worldPalette.mode.isChildren,
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: ClipRect(
              clipper: scroll == null || widget.headerInset == 0
                  ? null
                  : _StageWindow(scroll, widget.headerInset, grounds),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Treasure chest beside the boss platform (closed until mastered).
                  if (bossIdx >= 0 && bossIdx < grounds.length)
                    Positioned(
                      left: grounds[bossIdx].dx + (widget.mirrored ? -86 : 48),
                      top: grounds[bossIdx].dy - 48,
                      child: IgnorePointer(
                        child: SvgAsset(
                          widget.states[bossIdx].completed
                              ? GameArt.of(context).chestOpen
                              : GameArt.of(context).chestClosed,
                          width: 38,
                          height: 38,
                        ),
                      ),
                    ),

                  for (
                    var i = 0;
                    i < widget.stages.length && i < grounds.length;
                    i++
                  )
                    Positioned(
                      left: grounds[i].dx - StageMarker.width / 2,
                      top: grounds[i].dy - StageMarker.groundOffset,
                      child: GuideTarget.when(
                        i == hero,
                        GuideId.map,
                        0,
                        child: StageMarker(
                          key: ValueKey('stage_marker_${widget.stages[i].id}'),
                          stage: widget.stages[i],
                          occupied: showHero && i == hero,
                          state: widget.states[i],
                          theme: widget.theme,
                          onTap: widget.states[i].unlocked
                              ? () => widget.onStageTap(widget.stages[i])
                              : null,
                        ),
                      ),
                    ),

                  if (showHero)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _runController,
                        child: ActiveHeroPreview(
                          profile: widget.profile,
                          size: 92,
                          animate: animate,
                          showPedestal: false,
                        ),
                        builder: (context, child) {
                          final running = animate && _runController.isAnimating;
                          double d = geom.stageOffsets[hero];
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
                                math
                                    .sin(_runController.value * math.pi * 14)
                                    .abs() *
                                5.5;
                            tilt =
                                math.sin(_runController.value * math.pi * 14) *
                                0.07;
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
                                left: pos.dx - 46,
                                top: pos.dy - 90 - hop,
                                width: 92,
                                height: 92,
                                child: GestureDetector(
                                  excludeFromSemantics: true,
                                  behavior: HitTestBehavior.opaque,
                                  onTap: running
                                      ? null
                                      : () => widget.onStageTap(
                                          widget.stages[hero],
                                        ),
                                  child: Transform(
                                    alignment: Alignment.bottomCenter,
                                    // The shared rig's feet sit 48 / 460 above its base.
                                    transform: Matrix4.translationValues(
                                      0,
                                      7,
                                      0,
                                    )..rotateZ(tilt),
                                    child: Transform.flip(
                                      flipX: faceLeft,
                                      child: child,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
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

/// Only the scenery and road slide under the header. Clip the interactive
/// layer at paint time, so scrolling never rebuilds markers or the hero.
/// If a platform has passed the edge, take its label and stars with it.
class _StageWindow extends CustomClipper<Rect> {
  _StageWindow(this.scroll, this.inset, this.grounds) : super(reclip: scroll);

  final ScrollPosition scroll;
  final double inset;
  final List<Offset> grounds;

  @override
  Rect getClip(Size size) {
    final edge = scroll.pixels + inset;
    var top = edge;
    for (final ground in grounds) {
      if (ground.dy - StageMarker.groundOffset < edge) {
        top = math.max(
          top,
          ground.dy + StageMarker.maxHeight - StageMarker.groundOffset,
        );
      }
    }
    return Rect.fromLTRB(0, top, size.width, size.height);
  }

  @override
  bool shouldReclip(_StageWindow old) =>
      scroll != old.scroll || inset != old.inset || grounds != old.grounds;
}
