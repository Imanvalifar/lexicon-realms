import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Circular, hand-painted flag badge. Drawing the flags keeps them crisp and
/// identical across Android, Windows and web where flag emoji are missing.
class FlagBadge extends StatelessWidget {
  const FlagBadge({
    super.key,
    required this.flag,
    this.size = 40,
    this.borderColor,
    this.dimmed = false,
  });

  final String flag;
  final double size;
  final Color? borderColor;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final badge = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FlagPainter(
          flag: flag,
          borderColor: borderColor ?? Colors.white.withValues(alpha: 0.35),
        ),
      ),
    );
    if (!dimmed) return badge;
    return Opacity(opacity: 0.62, child: badge);
  }
}

class _FlagPainter extends CustomPainter {
  const _FlagPainter({required this.flag, required this.borderColor});

  final String flag;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final clip = Path()..addOval(rect);
    canvas.save();
    canvas.clipPath(clip);
    _paintFlag(canvas, rect);
    canvas.restore();

    // Soft top gloss for a polished, dimensional badge.
    canvas.drawArc(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      math.pi * 1.05,
      math.pi * 0.9,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      rect.center,
      size.width / 2 - 0.7,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _paintFlag(Canvas canvas, Rect r) {
    switch (flag) {
      case 'ir':
        _bands(canvas, r, const [
          Color(0xFF239F40),
          Color(0xFFFFFFFF),
          Color(0xFFDA0000),
        ]);
        final red = Paint()..color = const Color(0xFFDA0000);
        // Stylised emblem in the centre band.
        canvas.drawCircle(r.center, r.width * 0.07, red);
        canvas.drawRect(
          Rect.fromCenter(
            center: r.center.translate(0, -r.height * 0.10),
            width: r.width * 0.035,
            height: r.height * 0.10,
          ),
          red,
        );
        canvas.drawRect(
          Rect.fromCenter(
            center: r.center.translate(0, r.height * 0.11),
            width: r.width * 0.035,
            height: r.height * 0.09,
          ),
          red,
        );
      case 'sa':
        canvas.drawRect(r, Paint()..color = const Color(0xFF006C35));
        final white = Paint()
          ..color = Colors.white
          ..strokeWidth = r.height * 0.055
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(r.left + r.width * 0.22, r.top + r.height * 0.42),
          Offset(r.right - r.width * 0.22, r.top + r.height * 0.42),
          white,
        );
        final sword = Paint()
          ..color = Colors.white
          ..strokeWidth = r.height * 0.055
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(r.left + r.width * 0.24, r.top + r.height * 0.63),
          Offset(r.right - r.width * 0.20, r.top + r.height * 0.63),
          sword,
        );
        canvas.drawRect(
          Rect.fromLTWH(
            r.right - r.width * 0.25,
            r.top + r.height * 0.57,
            r.width * 0.06,
            r.height * 0.12,
          ),
          sword,
        );
      case 'tr':
        canvas.drawRect(r, Paint()..color = const Color(0xFFE30A17));
        canvas.drawCircle(
          r.center.translate(-r.width * 0.08, 0),
          r.width * 0.19,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          r.center.translate(-r.width * 0.02, 0),
          r.width * 0.15,
          Paint()..color = const Color(0xFFE30A17),
        );
        _star(
          canvas,
          r.center.translate(r.width * 0.17, 0),
          r.width * 0.09,
          Paint()..color = Colors.white,
        );
      case 'es':
        _bands(
          canvas,
          r,
          const [Color(0xFFAA151B), Color(0xFFF1BF00), Color(0xFFAA151B)],
          weights: const [0.25, 0.5, 0.25],
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: r.center.translate(-r.width * 0.16, 0),
              width: r.width * 0.12,
              height: r.height * 0.22,
            ),
            Radius.circular(r.width * 0.03),
          ),
          Paint()..color = const Color(0xFFAA151B),
        );
      case 'fr':
        _vertical(canvas, r, const [
          Color(0xFF0055A4),
          Color(0xFFFFFFFF),
          Color(0xFFEF4135),
        ]);
      case 'de':
        _bands(canvas, r, const [
          Color(0xFF111111),
          Color(0xFFDD0000),
          Color(0xFFFFCE00),
        ]);
      case 'gb':
        canvas.drawRect(r, Paint()..color = const Color(0xFF012169));
        final white = Paint()
          ..color = Colors.white
          ..strokeWidth = r.width * 0.16;
        canvas.drawLine(r.topLeft, r.bottomRight, white);
        canvas.drawLine(r.topRight, r.bottomLeft, white);
        final red = Paint()
          ..color = const Color(0xFFC8102E)
          ..strokeWidth = r.width * 0.075;
        canvas.drawLine(r.topLeft, r.bottomRight, red);
        canvas.drawLine(r.topRight, r.bottomLeft, red);
        final whiteCross = Paint()
          ..color = Colors.white
          ..strokeWidth = r.width * 0.22;
        canvas.drawLine(
          Offset(r.center.dx, r.top),
          Offset(r.center.dx, r.bottom),
          whiteCross,
        );
        canvas.drawLine(
          Offset(r.left, r.center.dy),
          Offset(r.right, r.center.dy),
          whiteCross,
        );
        final redCross = Paint()
          ..color = const Color(0xFFC8102E)
          ..strokeWidth = r.width * 0.12;
        canvas.drawLine(
          Offset(r.center.dx, r.top),
          Offset(r.center.dx, r.bottom),
          redCross,
        );
        canvas.drawLine(
          Offset(r.left, r.center.dy),
          Offset(r.right, r.center.dy),
          redCross,
        );
      case 'cn':
        canvas.drawRect(r, Paint()..color = const Color(0xFFDE2910));
        final yellow = Paint()..color = const Color(0xFFFFDE00);
        _star(
          canvas,
          r.topLeft.translate(r.width * 0.27, r.height * 0.28),
          r.width * 0.16,
          yellow,
        );
        for (final offset in const [
          Offset(0.46, 0.16),
          Offset(0.52, 0.28),
          Offset(0.52, 0.42),
          Offset(0.45, 0.54),
        ]) {
          _star(
            canvas,
            r.topLeft.translate(r.width * offset.dx, r.height * offset.dy),
            r.width * 0.055,
            yellow,
          );
        }
      case 'jp':
        canvas.drawRect(r, Paint()..color = Colors.white);
        canvas.drawCircle(
          r.center,
          r.width * 0.25,
          Paint()..color = const Color(0xFFBC002D),
        );
      default:
        _bands(canvas, r, const [
          Color(0xFF64748B),
          Color(0xFF94A3B8),
          Color(0xFF64748B),
        ]);
    }
  }

  void _bands(
    Canvas canvas,
    Rect r,
    List<Color> colors, {
    List<double>? weights,
  }) {
    final w = weights ?? List<double>.filled(colors.length, 1 / colors.length);
    var top = r.top;
    for (var i = 0; i < colors.length; i++) {
      final height = r.height * w[i];
      canvas.drawRect(
        Rect.fromLTWH(r.left, top, r.width, height + 0.5),
        Paint()..color = colors[i],
      );
      top += height;
    }
  }

  void _vertical(Canvas canvas, Rect r, List<Color> colors) {
    final width = r.width / colors.length;
    for (var i = 0; i < colors.length; i++) {
      canvas.drawRect(
        Rect.fromLTWH(r.left + width * i, r.top, width + 0.5, r.height),
        Paint()..color = colors[i],
      );
    }
  }

  void _star(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.42;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FlagPainter oldDelegate) =>
      oldDelegate.flag != flag || oldDelegate.borderColor != borderColor;
}
