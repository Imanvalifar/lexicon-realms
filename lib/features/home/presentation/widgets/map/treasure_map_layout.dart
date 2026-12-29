import 'dart:math' as math;
import 'dart:ui';

import 'package:lexicon_realms/core/environment/environment_art.dart';

/// Geometry for a full-bleed game world map in normalised (0..1) coordinates,
/// plus a single smooth road curve shared by the painter, markers and the
/// running hero so everything follows the exact same pixels.
class TreasureMapLayout {
  const TreasureMapLayout._();

  /// Minimum vertical distance between consecutive lesson grounds.
  static const double lessonVerticalStep = 172.0;

  /// Total height of the scrollable world map for [count] lessons in a
  /// viewport of [viewport] size (always at least viewport height).
  static double mapHeightFor(Size viewport, int count) {
    final needed = 250 + (count - 1) * lessonVerticalStep + 270;
    final minH = viewport.height * 2.6;
    // Keep an equal-scale clearing even when the display is ultrawide.
    final fullWidth =
        viewport.width * (3 * PanelSpace.step / PanelSpace.maxWidth);
    return math.max(needed, math.max(minH, fullWidth));
  }

  /// Lesson grounds in pixels, ordered lesson 1 (bottom shore) up to the
  /// boss (summit), in a clean left-right zig-zag.
  static List<Offset> stageGroundsPx(
    Size mapSize, {
    required bool mirrored,
    required int count,
    List<double>? portraitTrail,
  }) {
    if (count <= 0) return const [];
    const bends = [0.36, 0.66, 0.38, 0.62, 0.34, 0.58, 0.37, 0.65, 0.35, 0.56];
    // Keep the walk in the central clearing, even on a desktop window.
    final span = mapSize.width.clamp(0.0, 620.0);
    // The artwork stops cropping at one panel width. As the clearing
    // opens, ease back to the normal zig-zag over half a panel of space.
    final panelWidth =
        mapSize.height * PanelSpace.width / (3 * PanelSpace.step);
    final clearing = panelWidth > 0
        ? ((mapSize.width / panelWidth - 1) * 2).clamp(0.0, 1.0)
        : 1.0;
    final list = <Offset>[];
    for (var i = 0; i < count; i++) {
      final baseX = bends[i % bends.length];
      final normal =
          mapSize.width / 2 + (mirrored ? 0.5 - baseX : baseX - 0.5) * span;
      final x = portraitTrail != null && i < portraitTrail.length
          ? lerpDouble(mapSize.width * portraitTrail[i], normal, clearing)!
          : normal;
      final y =
          mapSize.height -
          260 -
          i * (mapSize.height - 520) / (count > 1 ? count - 1 : 1);
      list.add(Offset(x, y));
    }
    return list;
  }

  /// Open Catmull-Rom spline (C1 smooth through every waypoint — no sharp
  /// corners at lessons) from a shore entry point through all lesson grounds.
  static Path roadPath(
    Size size, {
    required bool mirrored,
    required int count,
    List<double>? portraitTrail,
  }) {
    final entry = Offset(
      size.width / 2 + (mirrored ? -0.07 : 0.07) * size.width.clamp(0.0, 620.0),
      size.height + 20,
    );
    final pts = [
      entry,
      ...stageGroundsPx(
        size,
        mirrored: mirrored,
        count: count,
        portraitTrail: portraitTrail,
      ),
    ];
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    final n = pts.length;
    for (var i = 0; i < n - 1; i++) {
      final p0 = i == 0 ? pts[0] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 >= n ? pts[n - 1] : pts[i + 2];
      final c1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final c2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }
}

/// Shared road arc-length lookup so platforms, progress trail and the running
/// hero all sit on the exact same curve.
class TreasureMapGeometry {
  TreasureMapGeometry._(
    this.size,
    this.road,
    this.grounds,
    this.stageOffsets,
    this.metric,
    this.roadLength,
  );

  final Size size;
  final Path road;
  final List<Offset> grounds;
  final List<double> stageOffsets;
  final PathMetric metric;
  final double roadLength;

  static TreasureMapGeometry build({
    required Size size,
    required bool mirrored,
    required int count,
    List<double>? portraitTrail,
  }) {
    final road = TreasureMapLayout.roadPath(
      size,
      mirrored: mirrored,
      count: count,
      portraitTrail: portraitTrail,
    );
    final metrics = road.computeMetrics().toList();
    final metric = metrics.first;
    final length = metric.length;
    final grounds = TreasureMapLayout.stageGroundsPx(
      size,
      mirrored: mirrored,
      count: count,
      portraitTrail: portraitTrail,
    );
    // The spline climbs strictly upwards. Locate each crossing in log time
    // instead of walking the entire road in two-pixel steps for every stage.
    final stageOffsets = <double>[];
    for (final ground in grounds) {
      var low = stageOffsets.isEmpty ? 0.0 : stageOffsets.last;
      var high = length;
      while (high - low > 0.05) {
        final mid = (low + high) / 2;
        final y = metric.getTangentForOffset(mid)!.position.dy;
        if (y > ground.dy) {
          low = mid;
        } else {
          high = mid;
        }
      }
      stageOffsets.add(high);
    }
    return TreasureMapGeometry._(
      size,
      road,
      grounds,
      stageOffsets,
      metric,
      length,
    );
  }

  Offset pointAtDistance(double d) {
    final dd = d.clamp(0.0, roadLength);
    return metric.getTangentForOffset(dd)?.position ?? grounds.first;
  }

  Offset tangentAtDistance(double d) {
    final dd = d.clamp(0.0, roadLength);
    return metric.getTangentForOffset(dd)?.vector ?? Offset.zero;
  }

  Path segment(double fromD, double toD) {
    return metric.extractPath(
      fromD.clamp(0.0, roadLength),
      toD.clamp(0.0, roadLength),
    );
  }
}
