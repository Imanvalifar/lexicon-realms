import 'package:material_ui/material_ui.dart';

import 'map_theme.dart';
import 'treasure_map_layout.dart';

/// Static masonry or timber causeway. The hero, markers and inlaid stones
/// all use the same path metric. No animation listens to this painter.
class TreasureMapPainter extends CustomPainter {
  const TreasureMapPainter({
    required this.geometry,
    required this.style,
    required this.reached,
    required this.children,
  });

  final TreasureMapGeometry geometry;
  final MapArtStyle style;
  final int reached;
  final bool children;

  @override
  void paint(Canvas canvas, Size size) {
    final road = geometry.road;
    final pathPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    void stroke(Path path, Color color, double width) {
      pathPaint
        ..color = color
        ..strokeWidth = width;
      canvas.drawPath(path, pathPaint);
    }

    final timber = switch (style) {
      MapArtStyle.fen ||
      MapArtStyle.tea ||
      MapArtStyle.pageant ||
      MapArtStyle.voyage ||
      MapArtStyle.dockyard ||
      MapArtStyle.prism ||
      MapArtStyle.parley ||
      MapArtStyle.feast ||
      MapArtStyle.harbor => true,
      _ => false,
    };
    final moonlit = switch (style) {
      MapArtStyle.weather ||
      MapArtStyle.archive ||
      MapArtStyle.academy ||
      MapArtStyle.astral ||
      MapArtStyle.crown ||
      MapArtStyle.frost ||
      MapArtStyle.summit => true,
      _ => false,
    };
    final tiles = timber
        ? const [Color(0xFFE7A154), Color(0xFFF9BD70), Color(0xFFF6B064)]
        : moonlit
        ? const [Color(0xFFADBCE0), Color(0xFFD8E1F7), Color(0xFFC1D2F2)]
        : const [Color(0xFFE7BC80), Color(0xFFFFDFA4), Color(0xFFF1CF95)];
    final mortar = timber ? const Color(0xFF874026)
        : moonlit ? const Color(0xFF535375) : const Color(0xFFA06C46);
    final depth = road.shift(const Offset(0.7, 3));
    stroke(depth, const Color(0x333C221D), 40);
    stroke(depth, const Color(0x73312523), 36);
    stroke(road, const Color(0xFF57392E), 34);
    stroke(road, const Color(0xFFFFDF93), 31.5);
    stroke(road, mortar, 27);
    _pave(canvas, tiles, timber);
    if (reached >= 0) {
      final walked = geometry.segment(0, geometry.stageOffsets[reached]);
      stroke(walked, const Color(0x883F2723), 9);
      stroke(walked, const Color(0xFFFFE184), 6.5);
      stroke(walked, children ? const Color(0xFF129379) : const Color(0xFF166B81), 4);
    }
    _inlays(canvas);
  }

  /// Batch the faces, bevels and studs by material rather than issuing
  /// several separate draw calls for every paving stone on the island.
  void _pave(Canvas canvas, List<Color> tiles, bool timber) {
    final faces = [Path(), Path(), Path()];
    final bevels = Path();
    final studs = Path();
    final step = timber ? 12.0 : 17.0;
    final metric = geometry.metric;
    var start = metric.getTangentForOffset(0)!;
    for (var i = 0; i * step < geometry.roadLength; i++) {
      final end = metric.getTangentForOffset(
        ((i + 1) * step).clamp(0.0, geometry.roadLength),
      )!;
      final n0 = Offset(-start.vector.dy, start.vector.dx);
      final n1 = Offset(-end.vector.dy, end.vector.dx);
      final a = start.position + start.vector * 0.65;
      final b = end.position - end.vector * 0.65;
      final tone = (i * 13 + i ~/ 4) % faces.length;
      void slab(double left, double right, int shade) {
        final l = a + n0 * left;
        final r = a + n0 * right;
        faces[shade]
          ..moveTo(l.dx, l.dy)
          ..lineTo(r.dx, r.dy)
          ..lineTo(b.dx + n1.dx * right, b.dy + n1.dy * right)
          ..lineTo(b.dx + n1.dx * left, b.dy + n1.dy * left)
          ..close();
        bevels
          ..moveTo(l.dx, l.dy)
          ..lineTo(r.dx, r.dy);
      }

      if (timber) {
        slab(-12.4, 12.4, tone);
        if (i.isEven) {
          final center = (a + b) / 2;
          for (final side in [-1, 1]) {
            studs.addOval(Rect.fromCircle(
              center: center + (n0 + n1) * (4.7 * side),
              radius: 1.15,
            ));
          }
        }
      } else {
        final seam = i.isEven ? 4.0 : -4.0;
        slab(-12.4, seam - 0.5, tone);
        slab(seam + 0.5, 12.4, (tone + 1) % faces.length);
      }
      start = end;
    }
    for (var i = 0; i < faces.length; i++) {
      canvas.drawPath(faces[i], Paint()..color = tiles[i]);
    }
    canvas.drawPath(
      bevels,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xAAFFF6D8),
    );
    if (timber) canvas.drawPath(studs, Paint()..color = const Color(0xFF885032));
  }

  void _inlays(Canvas canvas) {
    final centers = geometry.stageOffsets;
    final outline = Paint()..color = const Color(0xFF744527);
    final jewel = Paint();
    for (var i = 1; i < centers.length; i++) {
      final distance = (centers[i - 1] + centers[i]) / 2;
      final p = geometry.pointAtDistance(distance);
      final t = geometry.tangentAtDistance(distance);
      final n = Offset(-t.dy, t.dx);
      final diamond = Path()
        ..addPolygon([p + t * 9, p + n * 6, p - t * 9, p - n * 6], true);
      canvas.drawPath(diamond, outline);
      canvas.drawPath(
        Path()..addPolygon([p + t * 7, p + n * 4, p - t * 7, p - n * 4], true),
        jewel..color = const Color(0xFFFFE59B),
      );
      canvas.drawCircle(p, 2.6, jewel..color = i <= reached
          ? const Color(0xFF007E81) : const Color(0xFFBE7941));
    }
  }

  @override
  bool shouldRepaint(TreasureMapPainter old) =>
      geometry != old.geometry ||
      style != old.style ||
      children != old.children ||
      reached != old.reached;
}
