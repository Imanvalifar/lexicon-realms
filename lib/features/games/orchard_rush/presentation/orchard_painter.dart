part of 'orchard_board.dart';

class _OrchardPainter extends CustomPainter {
  _OrchardPainter({
    required this.round,
    required this.atlas,
    required this.labels,
    required this.trail,
    required this.accent,
    required this.pick,
    required Listenable pulse,
  }) : super(repaint: pulse);

  final OrchardRound round;
  final ui.Image? atlas;
  final List<TextPainter> labels;
  final List<(Offset, double)> trail;
  final Color accent;
  final ValueChanged<int> pick;

  static const _colors = [
    Color(0xFFFF5F78), Color(0xFFFFBE53),
    Color(0xFFD890FF), Color(0xFF52E7D1),
  ];
  final _brush = Paint();
  final _sprite = Paint()..filterQuality = FilterQuality.low;
  static final _star = Path()..addPolygon([
    for (var n = 0; n < 10; n++)
      Offset.fromDirection(-math.pi / 2 + n * math.pi / 5, n.isEven ? 13 : 7),
  ], true);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var i = 0; i < round.answers.length; i++) {
      final pose = round.pose(i, size);
      final kind = (i + round.seed) % 4;
      final rejected = round.retry == i;
      final reveal = (round.hinted || round.complete) && i == round.correctIndex;
      final chosen = round.selected == i;
      final color = reveal ? const Color(0xFF7CFFBA)
          : rejected || chosen ? const Color(0xFFFF7272) : _colors[kind];
      final t = (round.effectAge / 0.62).clamp(0.0, 1.0);
      final r = pose.radius;
      final center = pose.center;
      if (reveal) {
        canvas.drawCircle(center, r + 4, _brush
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = color);
      }
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(pose.angle);
      if (rejected) canvas.scale(0.68);
      if (chosen && round.success && !round.children && !round.still) {
        // Each half follows a separate trajectory, with the original atlas
        // sampled on each side of the cut. No extra bitmaps or saveLayer.
        for (final sign in [-1, 1]) {
          canvas.save();
          canvas.translate(sign * r * t * 1.6, r * (3 * t * t - 1.3 * t));
          canvas.rotate(sign * t * 1.6);
          canvas.clipRect(Rect.fromLTWH(sign == 1 ? 0 : -r, -r, r, 2 * r));
          _fruit(canvas, kind, r, opacity: 1 - t);
          canvas.restore();
        }
      } else {
        if (chosen && !round.still) {
          canvas.translate(0, -r * 0.24 * math.sin(t * math.pi));
          canvas.scale(1 + math.sin(t * math.pi * 2) * 0.14);
        }
        _fruit(canvas, kind, r, opacity: rejected ? 0.5 : 1);
      }
      canvas.restore();

      if (chosen && !round.still && t < 1) {
        for (var n = 0; n < 16; n++) {
          final p = center + Offset.fromDirection(
            math.pi * n / 8, r * (0.65 + t * (n.isEven ? 1.15 : 1.75)),
          ) + Offset(0, 36 * t * t);
          canvas.drawCircle(p, (1 - t) * (n.isEven ? 4 : 6), _brush
            ..style = PaintingStyle.fill
            ..color = n.isEven ? color : const Color(0xFFFFF1AC));
        }
      }
      final tag = RRect.fromRectAndRadius(pose.tag, const Radius.circular(16));
      canvas.drawRRect(tag, _brush
        ..style = PaintingStyle.fill
        ..color = rejected ? const Color(0xBF7B4753) : const Color(0xFF171632));
      canvas.drawRRect(tag, _brush
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = reveal ? 3 : 1.6);
      final label = labels[i];
      final scale = math.min(1.0, math.min(
        (pose.tag.width - 12) / math.max(1.0, label.width),
        (pose.tag.height - 3) / math.max(1.0, label.height),
      )).clamp(0.0, 1.0);
      canvas.save();
      canvas.translate(pose.tag.center.dx, pose.tag.center.dy);
      canvas.scale(scale);
      label.paint(canvas, Offset(-label.width / 2, -label.height / 2));
      canvas.restore();
    }

    if (!round.hinted) {
      final center = round.star(size);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.drawCircle(Offset.zero, 17, _brush
        ..style = PaintingStyle.fill
        ..color = round.collected ? const Color(0xFF206C64) : const Color(0xFF4F325D));
      canvas.drawPath(_star, _brush..color =
          round.collected ? const Color(0xFF8BFCD2) : const Color(0xFFFFDE62));
      canvas.drawPath(_star, _brush
        ..color = const Color(0xFFFFF9D7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4);
      canvas.restore();
    }
    if (!round.still) {
      for (var i = 1; i < trail.length; i++) {
        final w = i / trail.length;
        final color = round.children ? _colors[(i ~/ 3) % 4] : accent;
        canvas.drawLine(trail[i - 1].$1, trail[i].$1, _brush
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3 + w * 9
          ..color = color.withValues(alpha: 0.68));
        canvas.drawLine(trail[i - 1].$1, trail[i].$1, _brush
          ..strokeWidth = 1 + w * 3
          ..color = Colors.white);
      }
    }
    canvas.restore();
  }

  void _fruit(Canvas canvas, int kind, double r, {required double opacity}) {
    final image = atlas;
    if (image == null) {
      canvas.drawCircle(Offset.zero, r, _brush
        ..style = PaintingStyle.fill
        ..color = _colors[kind].withValues(alpha: opacity));
      canvas.drawOval(Rect.fromLTWH(0, -r, r * 0.7, r * 0.35),
          _brush..color = const Color(0xFF75D195));
      return;
    }
    final cell = image.width / 4;
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(kind * cell, round.children ? cell : 0, cell, cell).deflate(1),
      Rect.fromCircle(center: Offset.zero, radius: r),
      _sprite..color = Colors.white.withValues(alpha: opacity),
    );
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) => [
    for (var i = 0; i < round.answers.length; i++)
      CustomPainterSemantics(
        rect: round.pose(i, size).tag.inflate(6),
        properties: SemanticsProperties(
          label: round.answers[i],
          textDirection: TextDirection.ltr,
          button: true,
          onTap: () => pick(i),
        ),
      ),
  ];

  @override
  bool shouldRepaint(_OrchardPainter old) => old.round != round ||
      old.atlas != atlas || old.accent != accent;
}
