part of 'prism_putt_board.dart';

/// Both layers paint from the same world coordinates. The engraved rails,
/// pockets and static obstacles sit behind their own repaint boundary.
abstract class _PrismPainter extends CustomPainter {
  _PrismPainter(this.view, this.course, this.atlas, {super.repaint});

  final PrismViewport view;
  final PrismCourse course;
  final ui.Image? atlas;
  final _imagePaint = Paint()..filterQuality = FilterQuality.low;
  final _brush = Paint();
  bool get kids => course.children;
  double get radius => course.radius * view.unit;
  Offset project(Offset p) => view.project(p, course.depth);

  Paint fill(Color color) => _brush
    ..style = PaintingStyle.fill
    ..color = color;

  Paint stroke(Color color, double width) => _brush
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..color = color;

  void piece(Canvas canvas, int index, Offset center, double r) {
    final image = atlas;
    if (image == null) {
      const colors = [Color(0xFFE0FDFF), Color(0xFFAB86FC), Color(0xFFFFCC54)];
      canvas.drawCircle(center, r, fill(colors[index]));
      canvas.drawCircle(center, r * 0.79, stroke(Colors.white70, 1.5));
      return;
    }
    final cell = image.width / 3;
    canvas.drawImageRect(
      image, Rect.fromLTWH(index * cell, kids ? cell : 0, cell, cell).deflate(1.5),
      Rect.fromCircle(center: center, radius: r), _imagePaint,
    );
  }
}

class _TablePainter extends _PrismPainter {
  _TablePainter(super.view, super.course, super.atlas);

  @override
  void paint(Canvas canvas, Size size) {
    final field = view.field;
    final rail = field.inflate(radius);
    final frame = RRect.fromRectAndRadius(rail, Radius.circular(radius * 1.15));
    final metal = kids ? const Color(0xFF96FFE7) : const Color(0xFFDFB970);
    canvas.drawRRect(frame.inflate(4), fill(const Color(0xEB10182E)));
    canvas.drawRRect(frame.inflate(2.4), stroke(metal, 1.6));
    canvas.drawRRect(frame, Paint()..shader = RadialGradient(
      center: const Alignment(-0.15, -0.16),
      radius: 0.89,
      colors: kids
          ? const [Color(0xFF36A5B6), Color(0xFF157D98), Color(0xFF23587E)]
          : const [Color(0xFF244970), Color(0xFF1F3052), Color(0xFF101735)],
    ).createShader(rail));

    canvas.save();
    canvas.clipRRect(frame);
    _engraving(canvas, field);
    for (var i = 1; i < 16; i++) {
      final major = i % 4 == 0;
      final y = course.depth * i / 16;
      for (final x in [0.0, 1.0]) {
        final center = project(Offset(x, y));
        canvas.drawCircle(center, major ? 2.4 : 1.1,
            fill(major ? metal.withValues(alpha: 0.75) : Colors.white24));
      }
    }
    for (var i = 0; i < course.lanes; i++) {
      final x = course.center(i);
      final center = project(Offset(x, 0));
      final glow = _lanes[i % _lanes.length];
      final half = view.span * course.halfMouth;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      if (view.wide) canvas.rotate(math.pi / 2);
      final well = RRect.fromRectAndRadius(
        Rect.fromLTRB(-half, -radius * 1.4, half, radius * 0.63),
        Radius.circular(radius * 0.68),
      );
      canvas.drawRRect(well.inflate(2), fill(glow.withValues(alpha: 0.25)));
      canvas.drawRRect(well, fill(const Color(0xFF080F24)));
      canvas.drawRRect(well, stroke(glow, 2.5));
      canvas.drawLine(Offset(-half * 0.58, -radius * 0.32),
          Offset(half * 0.58, -radius * 0.32), stroke(glow, 2));
      canvas.restore();
    }
    for (final bumper in course.bumpers) {
      final p = project(bumper);
      final r = course.bumperRadius * view.unit;
      canvas.drawCircle(p + const Offset(0, 3), r + 1.5, fill(Colors.black26));
      canvas.drawCircle(p, r + 4, stroke(metal.withValues(alpha: 0.48), 1.3));
      piece(canvas, 1, p, r);
    }
    final tee = project(course.tee);
    canvas.drawCircle(tee, radius * 1.55, fill(Colors.black26));
    canvas.drawCircle(tee, radius * 1.55, stroke(metal, 1.8));
    canvas.drawCircle(tee, radius * 1.28, stroke(Colors.white24, 1));
    canvas.restore();
  }

  void _engraving(Canvas canvas, Rect field) {
    final center = field.center;
    final d = field.shortestSide * 0.31;
    const faint = Color(0x22E4FFFF);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset.zero, d * (0.50 + i * 0.22), stroke(faint, 1.1));
    }
    if (!kids) {
      for (var i = 0; i < 32; i++) {
        canvas.drawLine(Offset(0, -d * 0.86), Offset(0, -d * 0.94), stroke(faint, 1));
        if (i % 4 == 0) {
          final ray = Path()
            ..moveTo(0, -d * (i % 8 == 0 ? 1.22 : 0.75))
            ..lineTo(d * 0.11, -d * 0.16)
            ..lineTo(0, 0)
            ..lineTo(-d * 0.11, -d * 0.16)
            ..close();
          canvas.drawPath(ray, fill(const Color(0x12E9FFFA)));
          canvas.drawPath(ray, stroke(faint, 0.9));
        }
        canvas.rotate(math.pi / 16);
      }
    }
    canvas.restore();
    for (var i = 0; i < 26; i++) {
      final p = Offset(field.left + (i * 43 % 103) * field.width / 103,
          field.top + (i * 67 % 127) * field.height / 127);
      if (kids) {
        canvas.drawCircle(p, 2.5 + (i % 5), stroke(faint, 1.3));
        canvas.drawCircle(p + const Offset(-1, -1), 1.1, fill(Colors.white24));
      } else {
        canvas.drawCircle(p, 0.75 + i % 2, fill(Colors.white24));
      }
    }
  }

  @override
  bool shouldRepaint(_TablePainter old) =>
      old.view != view || old.course != course || old.atlas != atlas;
}

class _PlayPainter extends _PrismPainter {
  _PlayPainter({
    required PrismViewport view,
    required PrismCourse course,
    required ui.Image? atlas,
    required this.line,
    required this.rolling,
    required this.complete,
    required this.hinted,
    required this.motion,
    required this.accent,
  }) : super(view, course, atlas, repaint: motion);

  final PrismLine? line;
  final bool rolling;
  final bool complete;
  final bool hinted;
  final Animation<double> motion;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final current = line;
    final shot = current?.shot;
    final progress = complete ? 1.0 : rolling ? motion.value : 0.0;
    final distance = (shot?.length ?? 0) * progress;
    if (!hinted && current?.assisted != true) {
      for (var i = 0; i < course.stars.length; i++) {
        final star = project(course.stars[i]);
        final t = current?.pickups[i] ?? double.infinity;
        if (t <= distance) {
          _ring(canvas, star, distance - t, const Color(0xFFFFDF6A));
        } else {
          final r = course.starRadius * view.unit;
          canvas.drawCircle(star, r * 1.27, fill(const Color(0x35442209)));
          piece(canvas, 2, star, r);
        }
      }
    }
    final origin = project(course.tee);
    if (shot == null) {
      final direction = view.wide ? const Offset(1, 0) : const Offset(0, -1);
      final side = Offset(-direction.dy, direction.dx);
      for (var i = 0; i < 2; i++) {
        final tip = origin + direction * radius * (2.1 + 0.58 * i);
        final tail = tip - direction * radius * 0.32;
        final paint = stroke(i == 0 ? Colors.white70 : Colors.white38, 2);
        canvas.drawLine(tail + side * radius * 0.35, tip, paint);
        canvas.drawLine(tail - side * radius * 0.35, tip, paint);
      }
    } else if (rolling) {
      for (var i = 11; i > 0; i--) {
        final p = project(shot.at(distance - i * 0.015));
        final ratio = (12 - i) / 12;
        canvas.drawCircle(p, radius * ratio * 0.80,
            fill(accent.withValues(alpha: ratio * 0.45)));
      }
      for (var i = 1; i <= shot.banks; i++) {
        _ring(canvas, project(shot.points[i]), distance - shot.contact(i), accent);
      }
    } else if (!complete) {
      _guide(canvas, shot, kids || hinted || current!.assisted);
    }
    final ball = shot == null ? origin : project(shot.at(distance));
    canvas.drawCircle(ball + const Offset(0, 2), radius + 1, fill(Colors.black26));
    canvas.drawCircle(ball, radius + 1.8, stroke(Colors.white60, 1));
    piece(canvas, 0, ball, radius);
  }

  void _guide(Canvas canvas, PrismShot shot, bool full) {
    final segments = full ? shot.points.length - 1 : math.min(2, shot.points.length - 1);
    for (var i = 0; i < segments; i++) {
      final a = project(shot.points[i]);
      final b = project(shot.points[i + 1]);
      final delta = b - a;
      final n = math.max(1, (delta.distance / 10).round());
      canvas.drawLine(a, b, stroke(const Color(0x449FF7FD), 2));
      for (var j = 1; j < n; j++) {
        canvas.drawCircle(a + delta * (j / n), 1.95, fill(Colors.white));
      }
      canvas.drawCircle(b, 5.2, stroke(Colors.white, 1.6));
    }
    if (segments == shot.points.length - 1 && shot.pocket != null) {
      final p = project(shot.points.last);
      canvas.drawCircle(p, radius * 0.85, fill(Colors.white30));
      canvas.drawCircle(p, radius * 0.85, stroke(Colors.white, 1.6));
    }
  }

  void _ring(Canvas canvas, Offset p, double age, Color color) {
    if (age < 0 || age > 0.22) return;
    final t = age / 0.22;
    canvas.drawCircle(p, radius * (1 + t * 1.8),
        stroke(color.withValues(alpha: 1 - t), (1 - t) * 3));
  }

  @override
  bool shouldRepaint(_PlayPainter old) =>
      old.view != view || old.course != course || old.atlas != atlas ||
      old.line != line || old.rolling != rolling || old.complete != complete ||
      old.hinted != hinted || old.accent != accent;
}
