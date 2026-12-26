import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'map_stage_state.dart';
import 'map_theme.dart';
import 'treasure_map_layout.dart';

/// Clean, neat, full-bleed game world map painter.
///
/// Collision rules are enforced geometrically before anything is drawn:
/// every mountain, landmark, tree, rock and lake owns an exact bounding box
/// and must clear the smooth road corridor, every stage platform/signboard,
/// the top HUD/title, the bottom navigation bar and all previously placed
/// boxes. Objects therefore never overlap each other or sit on the road.
class TreasureMapPainter extends CustomPainter {
  const TreasureMapPainter({
    required this.theme,
    required this.mirrored,
    required this.mapSeed,
    required this.stageStates,
  });

  final TreasureMapTheme theme;
  final bool mirrored;
  final int mapSeed;
  final List<MapStageState> stageStates;

  // Soft biome-harmonised foliage (muted sage/teal, never harsh neon green).
  Color get _leafLight =>
      Color.lerp(const Color(0xFF83A982), theme.landLight, 0.34)!;
  Color get _leafMid => Color.lerp(const Color(0xFF5E8B73), theme.land, 0.30)!;
  Color get _leafDark => Color.lerp(const Color(0xFF3E6657), theme.land, 0.24)!;

  Color get _grassDark => Color.lerp(theme.land, theme.ink, 0.22)!;
  Color get _grassDeep => Color.lerp(theme.land, theme.ink, 0.38)!;
  Color get _grassBright => Color.lerp(theme.landLight, Colors.white, 0.12)!;
  Color get _dirtDark => Color.lerp(theme.sand, theme.ink, 0.40)!;
  Color get _dirt => Color.lerp(theme.sand, theme.accent, 0.08)!;
  Color get _waterDeep => Color.lerp(theme.seaDeep, Colors.black, 0.16)!;

  Paint _fill(Color c) => Paint()..color = c;
  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final land = TreasureMapLayout.landPath(size);
    final geom = TreasureMapGeometry.build(
      size: size,
      mirrored: mirrored,
      count: stageStates.length,
    );
    final w = size.width;
    final h = size.height;

    final forbidden = <Rect>[
      // Top & bottom shore margins stay clean (map scrolls underneath HUD).
      Rect.fromLTRB(0, 0, w, 96),
      Rect.fromLTRB(0, h - 86, w, h + 30),
      // Every stage platform + plaque + hero zone.
      for (final g in geom.grounds)
        Rect.fromLTRB(g.dx - 72, g.dy - 114, g.dx + 72, g.dy + 56),
    ];

    final placed = <_PlacedProp>[];

    bool isFree(Rect box, {double roadMargin = 16, double gap = 6}) {
      final padded = box.inflate(gap);
      if (padded.left < 4 ||
          padded.right > w - 4 ||
          padded.top < 4 ||
          padded.bottom > h - 4) {
        return false;
      }
      if (!land.contains(box.center)) return false;
      for (final f in forbidden) {
        if (padded.overlaps(f)) return false;
      }
      for (final p in placed) {
        if (padded.overlaps(p.box)) return false;
      }
      final roadBox = box.inflate(roadMargin);
      for (var i = 0; i < geom.roadSamples.length; i += 2) {
        if (roadBox.contains(geom.roadSamples[i])) return false;
      }
      return true;
    }

    void register(Rect box, _PropKind kind, {int variant = 0, double s = 1}) {
      placed.add(_PlacedProp(box: box, kind: kind, variant: variant, s: s));
    }

    _paintOcean(canvas, size);
    _paintLand(canvas, size, land);

    // Small lake placed in a verified clear spot (props treat it as forbidden).
    final lakeBox = _placeLake(canvas, size, isFree);
    if (lakeBox != null) forbidden.add(lakeBox);

    final rng = math.Random(mapSeed * 7919 + 17);

    // Reserve a compass spot in a clear corner before props are placed.
    final compassCenter = _placeCompassSpot(size, forbidden, land, geom);

    // Mountains (small, neat, sparse — never on road, never touching).
    for (
      var i = 0;
      i < 2400 && placed.where((p) => p.kind == _PropKind.mountain).length < 20;
      i++
    ) {
      final edgeBias = rng.nextDouble() < 0.65;
      final nx = edgeBias
          ? (rng.nextBool()
                ? 0.03 + rng.nextDouble() * 0.20
                : 0.77 + rng.nextDouble() * 0.20)
          : 0.08 + rng.nextDouble() * 0.84;
      final ny = 0.15 + rng.nextDouble() * 0.75;
      final cx = nx * w;
      final baseY = ny * h;
      const boxW = 48.0;
      const boxH = 36.0;
      final box = Rect.fromLTWH(cx - boxW / 2, baseY - boxH + 4, boxW, boxH);
      if (!isFree(box, roadMargin: 22, gap: 8)) continue;
      register(
        box,
        _PropKind.mountain,
        variant: rng.nextInt(2),
        s: 0.8 + rng.nextDouble() * 0.35,
      );
    }

    // Three small signature landmarks per theme, in collision-free pockets.
    for (
      var i = 0;
      i < 1200 && placed.where((p) => p.kind == _PropKind.landmark).length < 6;
      i++
    ) {
      final cx = (0.10 + rng.nextDouble() * 0.80) * w;
      final baseY = (0.17 + rng.nextDouble() * 0.74) * h;
      const boxW = 32.0;
      const boxH = 32.0;
      final box = Rect.fromLTWH(cx - boxW / 2, baseY - boxH + 3, boxW, boxH);
      if (!isFree(box, roadMargin: 18, gap: 8)) continue;
      register(box, _PropKind.landmark, variant: i % 3, s: 1);
    }

    // Small tidy trees, bushes and rocks — generous spacing, soft colours.
    var trees = 0;
    var bushes = 0;
    var rocks = 0;
    for (
      var i = 0;
      i < 6500 && (trees < 78 || bushes < 22 || rocks < 22);
      i++
    ) {
      final cx = (0.04 + rng.nextDouble() * 0.92) * w;
      final baseY = (0.15 + rng.nextDouble() * 0.80) * h;
      final roll = rng.nextDouble();
      late final _PropKind kind;
      late final Rect box;
      if (roll < 0.64 && trees < 78) {
        kind = _PropKind.tree;
        const bw = 26.0;
        const bh = 34.0;
        box = Rect.fromLTWH(cx - bw / 2, baseY - bh + 2, bw, bh);
      } else if (roll < 0.84 && bushes < 22) {
        kind = _PropKind.bush;
        const bw = 18.0;
        const bh = 14.0;
        box = Rect.fromLTWH(cx - bw / 2, baseY - bh + 2, bw, bh);
      } else if (rocks < 22) {
        kind = _PropKind.rock;
        const bw = 18.0;
        const bh = 13.0;
        box = Rect.fromLTWH(cx - bw / 2, baseY - bh + 2, bw, bh);
      } else {
        continue;
      }
      if (!isFree(box, roadMargin: 17, gap: 5)) continue;
      final variant = rng.nextInt(3);
      final s = kind == _PropKind.tree ? 0.86 + rng.nextDouble() * 0.28 : 1.0;
      register(box, kind, variant: variant, s: s);
      if (kind == _PropKind.tree) trees++;
      if (kind == _PropKind.bush) bushes++;
      if (kind == _PropKind.rock) rocks++;
    }

    _paintRoad(canvas, geom);
    _paintPlatforms(canvas, geom.grounds);
    if (compassCenter != null) _paintCompass(canvas, compassCenter);

    // Depth-sort every placed object by ground line and draw.
    placed.sort((a, b) => a.box.bottom.compareTo(b.box.bottom));
    for (final p in placed) {
      switch (p.kind) {
        case _PropKind.mountain:
          _mountainInBox(canvas, p.box, snow: p.variant == 0);
          break;
        case _PropKind.landmark:
          _miniLandmark(
            canvas,
            Offset(p.box.center.dx, p.box.bottom - 3),
            p.variant,
            t: theme,
          );
          break;
        case _PropKind.tree:
          _tree(
            canvas,
            Offset(p.box.center.dx, p.box.bottom - 3),
            0.92,
            p.variant,
          );
          break;
        case _PropKind.bush:
          _bush(canvas, Offset(p.box.center.dx, p.box.bottom - 2), 0.85);
          break;
        case _PropKind.rock:
          _rock(canvas, Offset(p.box.center.dx, p.box.bottom - 2), 0.8);
          break;
      }
    }

    _paintLighting(canvas, size);
  }

  // ---------------------------------------------------------------------------
  // Ocean & continent
  // ---------------------------------------------------------------------------

  void _paintOcean(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(theme.sea, Colors.white, 0.10)!,
            theme.sea,
            theme.seaDeep,
            _waterDeep,
          ],
          stops: const [0.0, 0.4, 0.82, 1.0],
        ).createShader(rect),
    );

    final rng = math.Random(mapSeed ^ 0x5ea);
    for (var i = 0; i < (size.height * 0.085).round(); i++) {
      final o = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final s = 0.7 + rng.nextDouble() * 0.4;
      final wave = Path()
        ..moveTo(o.dx - 9 * s, o.dy)
        ..quadraticBezierTo(o.dx - 4 * s, o.dy - 3.5 * s, o.dx, o.dy)
        ..quadraticBezierTo(o.dx + 4 * s, o.dy + 3.5 * s, o.dx + 9 * s, o.dy);
      canvas.drawPath(wave, _stroke(Colors.white.withValues(alpha: 0.22), 1.5));
    }
  }

  void _paintLand(Canvas canvas, Size size, Path land) {
    canvas.drawPath(
      land.shift(const Offset(0, 7)),
      _fill(Colors.black.withValues(alpha: 0.22)),
    );
    canvas.drawPath(land, _stroke(_dirtDark.withValues(alpha: 0.55), 30));
    canvas.drawPath(land, _stroke(theme.sand, 25));

    final bounds = land.getBounds();
    canvas.drawPath(
      land,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _grassBright,
            theme.landLight,
            theme.land,
            Color.lerp(theme.land, theme.landLight, 0.18)!,
          ],
          stops: const [0.0, 0.32, 0.74, 1.0],
        ).createShader(bounds),
    );

    canvas.save();
    canvas.clipPath(land);
    canvas.drawPath(land, _stroke(_grassDeep.withValues(alpha: 0.28), 20));
    final rng = math.Random(mapSeed ^ 0x7ea);
    for (var i = 0; i < (size.height * 0.024).round(); i++) {
      final c = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final r = 40 + rng.nextDouble() * 70;
      final col = i.isEven
          ? _grassBright.withValues(alpha: 0.13)
          : _grassDark.withValues(alpha: 0.10);
      canvas.drawRect(
        Rect.fromCircle(center: c, radius: r),
        Paint()
          ..shader = ui.Gradient.radial(c, r, [col, col.withValues(alpha: 0)]),
      );
    }
    canvas.restore();
    canvas.drawPath(land, _stroke(theme.ink.withValues(alpha: 0.45), 1.5));
  }

  Rect? _placeLake(
    Canvas canvas,
    Size size,
    bool Function(Rect, {double roadMargin, double gap}) isFree,
  ) {
    // Try perimeter pockets; only draw when completely clear of road/stages.
    final candidates = <Offset>[
      const Offset(0.12, 0.64),
      const Offset(0.88, 0.64),
      const Offset(0.50, 0.22),
      const Offset(0.50, 0.86),
      const Offset(0.14, 0.20),
      const Offset(0.86, 0.20),
    ];
    for (final c in candidates) {
      final center = Offset(c.dx * size.width, c.dy * size.height);
      const box = Size(64, 38);
      final rect = Rect.fromLTWH(
        center.dx - box.width / 2,
        center.dy - box.height / 2 - 4,
        box.width,
        box.height,
      );
      if (!isFree(rect, roadMargin: 26, gap: 6)) continue;

      final shore = Path()
        ..addOval(Rect.fromCenter(center: center, width: 56, height: 32));
      canvas.drawPath(shore, _fill(theme.sand));
      canvas.drawPath(shore, _stroke(theme.ink.withValues(alpha: 0.35), 1.2));
      canvas.drawPath(
        Path()..addOval(Rect.fromCenter(center: center, width: 46, height: 24)),
        _fill(theme.sea),
      );
      canvas.drawPath(
        Path()
          ..moveTo(center.dx - 14, center.dy - 3)
          ..quadraticBezierTo(
            center.dx,
            center.dy - 7,
            center.dx + 14,
            center.dy - 3,
          ),
        _stroke(Colors.white.withValues(alpha: 0.45), 1.4),
      );
      canvas.drawCircle(center + const Offset(12, 4), 3, _fill(_leafMid));
      return rect;
    }
    return null;
  }

  Offset? _placeCompassSpot(
    Size size,
    List<Rect> forbidden,
    Path land,
    TreasureMapGeometry geom,
  ) {
    final candidates = [
      const Offset(0.90, 0.87),
      const Offset(0.10, 0.87),
      const Offset(0.90, 0.17),
      const Offset(0.10, 0.17),
    ];
    for (final n in candidates) {
      final c = Offset(n.dx * size.width, n.dy * size.height);
      final box = Rect.fromCircle(center: c, radius: 25);
      final overlapsStage = forbidden.any(box.inflate(2).overlaps);
      if (!overlapsStage && land.contains(c)) {
        final nearRoad = geom.roadSamples.any(
          (s) => box.inflate(8).contains(s),
        );
        if (!nearRoad) {
          forbidden.add(box);
          return c;
        }
      }
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Smooth continuous road + progress
  // ---------------------------------------------------------------------------

  void _paintRoad(Canvas canvas, TreasureMapGeometry geom) {
    final road = geom.road;
    canvas.drawPath(
      road.shift(const Offset(0, 3)),
      _stroke(Colors.black.withValues(alpha: 0.16), 34),
    );
    canvas.drawPath(road, _stroke(_dirtDark.withValues(alpha: 0.8), 30));
    canvas.drawPath(road, _stroke(theme.sand, 26));
    canvas.drawPath(road, _stroke(_dirt, 21));
    canvas.drawPath(road, _stroke(Color.lerp(_dirt, Colors.white, 0.24)!, 10));

    // Subtle stepping pebbles along the curve.
    final rng = math.Random(mapSeed ^ 0xc0b);
    final pebbleA = _fill(_dirtDark.withValues(alpha: 0.55));
    for (var d = 6.0; d < geom.roadLength - 6; d += 16) {
      final pos = geom.pointAtDistance(d);
      final v = geom.tangentAtDistance(d);
      if (v.distance == 0) continue;
      final n = Offset(-v.dy, v.dx) / v.distance;
      for (final side in [-1.0, 1.0]) {
        final p = pos + n * (side * (5 + rng.nextDouble() * 2.5));
        canvas.drawCircle(p, 1.1, pebbleA);
      }
    }

    // Completed portion of the road glows softly in the category accent.
    var maxCompletedIndex = -1;
    for (
      var i = 0;
      i < stageStates.length && i < geom.stageOffsets.length;
      i++
    ) {
      if (stageStates[i].completed) maxCompletedIndex = i;
    }
    if (maxCompletedIndex >= 0) {
      final toD = geom.stageOffsets[maxCompletedIndex];
      final donePath = geom.segment(0, toD);
      canvas.drawPath(
        donePath,
        _stroke(theme.accent.withValues(alpha: 0.28), 12),
      );
      canvas.drawPath(
        donePath,
        _stroke(theme.accent.withValues(alpha: 0.92), 3.6),
      );
      for (var d = 18.0; d < toD - 14; d += 34) {
        final pos = geom.pointAtDistance(d);
        final v = geom.tangentAtDistance(d);
        if (v.distance == 0) continue;
        final a = math.atan2(v.dy, v.dx);
        final c = math.cos(a);
        final s = math.sin(a);
        Offset rot(double x, double y) =>
            pos + Offset(x * c - y * s, x * s + y * c);
        final chevron = Path()
          ..moveTo(rot(-3, -4.5).dx, rot(-3, -4.5).dy)
          ..lineTo(rot(3, 0).dx, rot(3, 0).dy)
          ..lineTo(rot(-3, 4.5).dx, rot(-3, 4.5).dy);
        canvas.drawPath(
          chevron,
          _stroke(Colors.white.withValues(alpha: 0.9), 1.8),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Stage platforms & boss X
  // ---------------------------------------------------------------------------

  void _paintPlatforms(Canvas canvas, List<Offset> grounds) {
    for (var i = 0; i < grounds.length; i++) {
      final g = grounds[i];
      final state = i < stageStates.length ? stageStates[i] : null;
      final isBoss = i == grounds.length - 1;
      final completed = state?.completed ?? false;
      final isNext = state?.isNext ?? false;
      final rx = isBoss ? 33.0 : 28.0;
      final ry = isBoss ? 13.5 : 12.0;

      canvas.drawOval(
        Rect.fromCenter(
          center: g + const Offset(0, 5),
          width: rx * 2.2,
          height: ry * 2.2,
        ),
        _fill(Colors.black.withValues(alpha: 0.24)),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: g + const Offset(0, 4),
          width: rx * 2,
          height: ry * 2,
        ),
        _fill(Color.lerp(theme.sand, theme.ink, 0.32)!),
      );
      canvas.drawOval(
        Rect.fromCenter(center: g, width: rx * 2, height: ry * 2),
        _fill(
          completed
              ? Color.lerp(theme.sand, const Color(0xFFFFE3A3), 0.45)!
              : theme.sand,
        ),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: g,
          width: (rx - 4.5) * 2,
          height: (ry - 2.2) * 2,
        ),
        _stroke(
          (completed || isNext)
              ? theme.accent
              : theme.ink.withValues(alpha: 0.38),
          isNext ? 2.2 : 1.8,
        ),
      );

      if (isBoss) {
        // Compact red X behind the boss marker.
        final c = g + const Offset(0, -24);
        final xp = _stroke(theme.accent, 5.5);
        final xInk = _stroke(theme.ink.withValues(alpha: 0.30), 8.5);
        for (final s in [1.0, -1.0]) {
          final p1 = c + Offset(-27, -27 * s);
          final p2 = c + Offset(27, 27 * s);
          canvas.drawLine(p1, p2, xInk);
          canvas.drawLine(p1, p2, xp);
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Small neat props
  // ---------------------------------------------------------------------------

  void _mountainInBox(Canvas canvas, Rect box, {required bool snow}) {
    final base = Offset(box.center.dx, box.bottom - 2);
    final w = box.width - 6;
    final h = box.height - 4;
    canvas.drawOval(
      Rect.fromCenter(
        center: base + const Offset(1, 0),
        width: w * 0.95,
        height: w * 0.2,
      ),
      _fill(_grassDeep.withValues(alpha: 0.28)),
    );
    final peak = Offset(base.dx, base.dy - h);
    final left = Offset(base.dx - w * 0.5, base.dy);
    final right = Offset(base.dx + w * 0.5, base.dy);
    final midBase = Offset(base.dx + w * 0.05, base.dy);

    canvas.drawPath(
      Path()
        ..moveTo(left.dx, left.dy)
        ..lineTo(peak.dx, peak.dy)
        ..lineTo(midBase.dx, midBase.dy)
        ..close(),
      Paint()..color = Color.lerp(theme.sand, theme.landLight, 0.35)!,
    );
    canvas.drawPath(
      Path()
        ..moveTo(peak.dx, peak.dy)
        ..lineTo(right.dx, right.dy)
        ..lineTo(midBase.dx, midBase.dy)
        ..close(),
      Paint()..color = Color.lerp(theme.sand, theme.ink, 0.28)!,
    );

    if (snow) {
      final sl = Offset.lerp(peak, left, 0.30)!;
      final sr = Offset.lerp(peak, right, 0.30)!;
      canvas.drawPath(
        Path()
          ..moveTo(peak.dx, peak.dy)
          ..lineTo(sl.dx, sl.dy)
          ..lineTo(sl.dx + w * 0.09, sl.dy - 2.5)
          ..lineTo(sr.dx - w * 0.07, sr.dy - 2)
          ..lineTo(sr.dx, sr.dy)
          ..close(),
        _fill(Colors.white.withValues(alpha: 0.88)),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(left.dx, left.dy)
        ..lineTo(peak.dx, peak.dy)
        ..lineTo(right.dx, right.dy),
      _stroke(theme.ink.withValues(alpha: 0.38), 1.1),
    );
  }

  void _tree(Canvas canvas, Offset base, double s, int variant) {
    canvas.drawOval(
      Rect.fromCenter(
        center: base + const Offset(2, 1),
        width: 24 * s,
        height: 8 * s,
      ),
      _fill(_grassDeep.withValues(alpha: 0.30)),
    );
    canvas.drawRect(
      Rect.fromLTWH(base.dx - 2 * s, base.dy - 9 * s, 4 * s, 9 * s),
      _fill(const Color(0xFF6D513B)),
    );

    if (variant != 1) {
      // Two-layer slim conifer.
      for (var i = 0; i < 2; i++) {
        final w = (11 - i * 2.6) * s;
        final bottomY = base.dy - (7 + i * 9) * s;
        final topY = bottomY - 15 * s;
        final tri = Path()
          ..moveTo(base.dx, topY)
          ..lineTo(base.dx + w, bottomY)
          ..quadraticBezierTo(base.dx, bottomY + 2 * s, base.dx - w, bottomY)
          ..close();
        canvas.drawPath(
          tri,
          Paint()
            ..shader =
                LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [i == 0 ? _leafMid : _leafLight, _leafDark],
                ).createShader(
                  Rect.fromLTWH(base.dx - w, topY, w * 2, bottomY - topY + 2),
                ),
        );
      }
    } else {
      // Round canopy.
      final c = base + Offset(0, -18 * s);
      for (final part in [
        const Offset(-5, 2),
        const Offset(5, 2),
        const Offset(0, -5),
      ]) {
        final p = c + part * s;
        canvas.drawCircle(
          p,
          8.5 * s,
          Paint()
            ..shader = ui.Gradient.radial(
              p - Offset(2 * s, 2.5 * s),
              9 * s,
              [_leafLight, _leafMid, _leafDark],
              const [0.0, 0.6, 1.0],
            ),
        );
      }
    }
  }

  void _bush(Canvas canvas, Offset base, double s) {
    canvas.drawOval(
      Rect.fromCenter(center: base, width: 18 * s, height: 6 * s),
      _fill(_grassDeep.withValues(alpha: 0.28)),
    );
    for (final dx in [-4.5, 4.5, 0.0]) {
      canvas.drawCircle(
        base + Offset(dx * s, (dx == 0 ? -6 : -4) * s),
        (dx == 0 ? 6 : 5) * s,
        _fill(dx == 0 ? _leafLight : _leafMid),
      );
    }
  }

  void _rock(Canvas canvas, Offset base, double s) {
    final rock = Path()
      ..moveTo(base.dx - 8 * s, base.dy)
      ..lineTo(base.dx - 5 * s, base.dy - 8 * s)
      ..lineTo(base.dx + 2 * s, base.dy - 10 * s)
      ..lineTo(base.dx + 8 * s, base.dy - 5 * s)
      ..lineTo(base.dx + 9 * s, base.dy)
      ..close();
    canvas.drawPath(rock, _fill(theme.sand));
    canvas.drawPath(
      Path()
        ..moveTo(base.dx + 2 * s, base.dy - 10 * s)
        ..lineTo(base.dx + 8 * s, base.dy - 5 * s)
        ..lineTo(base.dx + 9 * s, base.dy)
        ..lineTo(base.dx + 2 * s, base.dy),
      _fill(Color.lerp(theme.sand, theme.ink, 0.22)!),
    );
  }

  void _miniLandmark(
    Canvas canvas,
    Offset base,
    int variant, {
    required TreasureMapTheme t,
  }) {
    switch (t.style) {
      case MapArtStyle.archive:
        final center = base.translate(0, -13);
        canvas.drawCircle(center, 11, _fill(t.seaDeep));
        canvas.drawCircle(center, 11, _stroke(t.accent, 2));
        canvas.drawOval(Rect.fromCenter(center: center, width: 34, height: 9),
            _stroke(t.paperTop, 1.5));
        canvas.drawCircle(center, 4, _fill(t.accent));
        break;
      case MapArtStyle.dunes:
        final glass = Path()
          ..moveTo(-8, -23)..lineTo(8, -23)..lineTo(-8, 0)..lineTo(8, 0)
          ..close();
        canvas.drawPath(glass.shift(base), _fill(t.accent));
        canvas.drawPath(glass.shift(base), _stroke(t.ink, 1.6));
        for (final y in [-24.0, -1.0]) {
          canvas.drawLine(base.translate(-10, y), base.translate(10, y),
              _stroke(t.ink, 3));
        }
        break;
      case MapArtStyle.forge:
        final peak = Path()
          ..moveTo(-16, 0)..lineTo(-5, -17)..lineTo(6, -17)..lineTo(15, 0)
          ..close();
        canvas.drawPath(peak.shift(base), _fill(t.ink));
        final lava = Path()
          ..moveTo(-8, -12)..lineTo(-5, -17)..lineTo(6, -17)
          ..lineTo(11, -7)..lineTo(4, -13)..lineTo(0, -5)..lineTo(-3, -13)
          ..close();
        canvas.drawPath(lava.shift(base), _fill(t.accent));
        canvas.drawCircle(base.translate(3, -23), 2.5, _fill(t.accent));
        canvas.drawCircle(base.translate(-2, -28), 1.4, _fill(t.accent));
        break;
      case MapArtStyle.frost:
      case MapArtStyle.prism:
      case MapArtStyle.apothecary:
        // Small crystal cluster.
        for (final (dx, h, c) in [
          (-6.0, 14.0, _leafLight),
          (1.0, 21.0, t.accent),
          (7.0, 13.0, t.landLight),
        ]) {
          final p = Path()
            ..moveTo(base.dx + dx, base.dy - h)
            ..lineTo(base.dx + dx + 5, base.dy - 6)
            ..lineTo(base.dx + dx + 4, base.dy)
            ..lineTo(base.dx + dx - 4, base.dy)
            ..lineTo(base.dx + dx - 4, base.dy - 6)
            ..close();
          canvas.drawPath(p, _fill(c));
          canvas.drawPath(p, _stroke(t.ink.withValues(alpha: 0.4), 1));
        }
        break;
      case MapArtStyle.voyage:
      case MapArtStyle.parley:
      case MapArtStyle.summit:
        // Small lighthouse/tower.
        canvas.drawRect(
          Rect.fromLTWH(base.dx - 5, base.dy - 20, 10, 20),
          _fill(t.paperTop),
        );
        canvas.drawRect(
          Rect.fromLTWH(base.dx - 5.5, base.dy - 24, 11, 5),
          _fill(t.accent),
        );
        canvas.drawRect(
          Rect.fromLTWH(base.dx - 5, base.dy - 20, 10, 20),
          _stroke(t.ink.withValues(alpha: 0.5), 1.2),
        );
        break;
      default:
        // Tiny cottage/tent accent.
        canvas.drawRect(
          Rect.fromLTWH(base.dx - 8, base.dy - 10, 16, 10),
          _fill(t.paperTop),
        );
        final roof = Path()
          ..moveTo(base.dx - 10, base.dy - 10)
          ..lineTo(base.dx, base.dy - 19)
          ..lineTo(base.dx + 10, base.dy - 10)
          ..close();
        canvas.drawPath(roof, _fill(t.accent));
        canvas.drawPath(roof, _stroke(t.ink.withValues(alpha: 0.5), 1.1));
        canvas.drawRect(
          Rect.fromLTWH(base.dx - 2.5, base.dy - 6, 5, 6),
          _fill(t.accentDark),
        );
    }
  }

  // ---------------------------------------------------------------------------
  // Compass & lighting
  // ---------------------------------------------------------------------------

  void _paintCompass(Canvas canvas, Offset c) {
    const r = 19.0;
    canvas.drawCircle(
      c + const Offset(0, 2),
      r + 2,
      _fill(Colors.black.withValues(alpha: 0.20)),
    );
    canvas.drawCircle(c, r, _fill(theme.sand.withValues(alpha: 0.92)));
    canvas.drawCircle(c, r, _stroke(theme.ink.withValues(alpha: 0.65), 1.4));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final len = i.isEven ? r - 4 : (r - 4) * 0.58;
      final tip = c + Offset(math.cos(a) * len, math.sin(a) * len);
      final left =
          c + Offset(math.cos(a - 0.26) * 3.2, math.sin(a - 0.26) * 3.2);
      final right =
          c + Offset(math.cos(a + 0.26) * 3.2, math.sin(a + 0.26) * 3.2);
      canvas.drawPath(
        Path()
          ..moveTo(tip.dx, tip.dy)
          ..lineTo(left.dx, left.dy)
          ..lineTo(c.dx, c.dy)
          ..lineTo(right.dx, right.dy)
          ..close(),
        _fill(i == 0 ? theme.accent : theme.ink.withValues(alpha: 0.75)),
      );
    }
  }

  void _paintLighting(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.25, -size.height * 0.1),
          size.height * 0.85,
          [Colors.white.withValues(alpha: 0.13), Colors.transparent],
        ),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.26),
            Colors.transparent,
            Colors.transparent,
            Colors.black.withValues(alpha: 0.12),
          ],
          stops: const [0.0, 0.16, 0.84, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant TreasureMapPainter old) {
    if (old.theme.style != theme.style ||
        old.mirrored != mirrored ||
        old.mapSeed != mapSeed ||
        old.stageStates.length != stageStates.length) {
      return true;
    }
    for (var i = 0; i < stageStates.length; i++) {
      final a = old.stageStates[i];
      final b = stageStates[i];
      if (a.unlocked != b.unlocked ||
          a.completed != b.completed ||
          a.isNext != b.isNext ||
          a.stars != b.stars) {
        return true;
      }
    }
    return false;
  }
}

enum _PropKind { mountain, landmark, tree, bush, rock }

class _PlacedProp {
  const _PlacedProp({
    required this.box,
    required this.kind,
    required this.variant,
    required this.s,
  });

  final Rect box;
  final _PropKind kind;
  final int variant;
  final double s;
}
