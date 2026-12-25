import 'package:flutter/material.dart';

/// Paints a smooth S-curve trail between consecutive stage nodes on the Realms map.
class JourneyConnectorPainter extends CustomPainter {
  const JourneyConnectorPainter({
    required this.fromAlignX,
    required this.toAlignX,
    required this.color,
    required this.isCompleted,
  });

  /// Horizontal alignment in [-1, 1] of the upper node.
  final double fromAlignX;

  /// Horizontal alignment in [-1, 1] of the lower node.
  final double toAlignX;
  final Color color;
  final bool isCompleted;

  @override
  void paint(Canvas canvas, Size size) {
    final startX = size.width * (0.5 + fromAlignX * 0.26);
    final endX = size.width * (0.5 + toAlignX * 0.26);
    final path = Path()
      ..moveTo(startX, 0)
      ..cubicTo(
        startX,
        size.height * 0.5,
        endX,
        size.height * 0.5,
        endX,
        size.height,
      );

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: isCompleted ? 0.55 : 0.20),
    );
  }

  @override
  bool shouldRepaint(covariant JourneyConnectorPainter old) =>
      old.fromAlignX != fromAlignX ||
      old.toAlignX != toAlignX ||
      old.isCompleted != isCompleted ||
      old.color != color;
}
