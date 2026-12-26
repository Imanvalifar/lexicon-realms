import 'dart:ui';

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
    return needed > minH ? needed : minH;
  }

  /// Lesson grounds in pixels, ordered lesson 1 (bottom shore) up to the
  /// boss (summit), in a clean left-right zig-zag.
  static List<Offset> stageGroundsPx(
    Size mapSize, {
    required bool mirrored,
    required int count,
  }) {
    if (count <= 0) return const [];
    const bends = [0.30, 0.66, 0.37, 0.72, 0.28, 0.61, 0.34, 0.69, 0.29, 0.62];
    final list = <Offset>[];
    for (var i = 0; i < count; i++) {
      final baseX = bends[i % bends.length];
      final x = (mirrored ? 1 - baseX : baseX) * mapSize.width;
      final y = mapSize.height - 260 - i * (mapSize.height - 520) / (count > 1 ? count - 1 : 1);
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
  }) {
    final entry = Offset(
      size.width * (mirrored ? 0.62 : 0.38),
      size.height + 20,
    );
    final pts = [
      entry,
      ...stageGroundsPx(size, mirrored: mirrored, count: count),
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

  /// Organic continent outline covering nearly the whole screen with sea
  /// bays along the edges — full bleed, never a rectangular card.
  static Path landPath(Size size) {
    const normPts = [
      Offset(-0.06, 0.02),
      Offset(0.14, -0.035),
      Offset(0.30, 0.025),
      Offset(0.48, -0.03),
      Offset(0.66, 0.03),
      Offset(0.83, -0.03),
      Offset(0.97, 0.035),
      Offset(1.06, 0.13),
      Offset(0.985, 0.26),
      Offset(1.045, 0.40),
      Offset(0.975, 0.53),
      Offset(1.04, 0.67),
      Offset(0.97, 0.81),
      Offset(1.045, 0.94),
      Offset(0.95, 1.06),
      Offset(0.79, 1.01),
      Offset(0.65, 1.045),
      Offset(0.50, 0.985),
      Offset(0.34, 1.045),
      Offset(0.19, 0.995),
      Offset(0.05, 1.05),
      Offset(-0.06, 0.95),
      Offset(-0.02, 0.83),
      Offset(0.035, 0.71),
      Offset(-0.035, 0.57),
      Offset(0.025, 0.44),
      Offset(-0.03, 0.31),
      Offset(0.035, 0.19),
    ];
    final pts = [
      for (final p in normPts) Offset(p.dx * size.width, p.dy * size.height),
    ];
    return closedCatmullRom(pts);
  }

  static Path closedCatmullRom(List<Offset> pts) {
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    final n = pts.length;
    for (var i = 0; i < n; i++) {
      final p0 = pts[(i - 1 + n) % n];
      final p1 = pts[i];
      final p2 = pts[(i + 1) % n];
      final p3 = pts[(i + 2) % n];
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
    return path..close();
  }

  static Offset toPixels(Offset norm, Size size) =>
      Offset(norm.dx * size.width, norm.dy * size.height);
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
    this.roadSamples,
  );

  final Size size;
  final Path road;
  final List<Offset> grounds;
  final List<double> stageOffsets;
  final PathMetric metric;
  final double roadLength;
  final List<Offset> roadSamples;

  static TreasureMapGeometry build({
    required Size size,
    required bool mirrored,
    required int count,
  }) {
    final road = TreasureMapLayout.roadPath(
      size,
      mirrored: mirrored,
      count: count,
    );
    final metrics = road.computeMetrics().toList();
    final metric = metrics.first;
    final length = metric.length;
    final grounds = TreasureMapLayout.stageGroundsPx(
      size,
      mirrored: mirrored,
      count: count,
    );
    final stageOffsets = <double>[];
    for (final g in grounds) {
      var bestD = 0.0;
      var bestDist = double.infinity;
      for (var d = 0.0; d <= length; d += 2) {
        final pos = metric.getTangentForOffset(d)?.position;
        if (pos == null) continue;
        final dist = (pos - g).distanceSquared;
        if (dist < bestDist) {
          bestDist = dist;
          bestD = d;
        }
      }
      stageOffsets.add(bestD);
    }
    final samples = <Offset>[];
    for (var d = 0.0; d <= length; d += 7) {
      final pos = metric.getTangentForOffset(d)?.position;
      if (pos != null) samples.add(pos);
    }
    return TreasureMapGeometry._(
      size,
      road,
      grounds,
      stageOffsets,
      metric,
      length,
      samples,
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
