import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paints a realistic metallic/crystal trophy cup with laurel accents and pedestal.
class TrophyEmblemPainter extends CustomPainter {
  const TrophyEmblemPainter({
    required this.isUnlocked,
    required this.tierIndex,
  });

  final bool isUnlocked;
  final int tierIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final primary = !isUnlocked
        ? const Color(0xFF64748B)
        : switch (tierIndex % 4) {
            0 => const Color(0xFFF59E0B), // Gold
            1 => const Color(0xFF38BDF8), // Crystal Diamond
            2 => const Color(0xFFA855F7), // Mythic Amethyst
            _ => const Color(0xFF10B981), // Emerald
          };
    final highlight = isUnlocked ? Colors.white.withValues(alpha: 0.75) : const Color(0xFF94A3B8);
    final shadow = isUnlocked ? primary.withValues(alpha: 0.55) : const Color(0xFF334155);

    // Glow halo if unlocked
    if (isUnlocked) {
      canvas.drawCircle(
        Offset(cx, h * 0.42),
        w * 0.40,
        Paint()
          ..shader = RadialGradient(
            colors: [primary.withValues(alpha: 0.35), Colors.transparent],
          ).createShader(Rect.fromCircle(center: Offset(cx, h * 0.42), radius: w * 0.40)),
      );
    }

    // Laurel leaves
    final leafPaint = Paint()
      ..color = primary.withValues(alpha: isUnlocked ? 0.55 : 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    for (final dir in [-1.0, 1.0]) {
      final arcRect = Rect.fromCenter(center: Offset(cx, h * 0.44), width: w * 0.74, height: h * 0.56);
      canvas.drawArc(
        arcRect,
        dir < 0 ? math.pi * 0.65 : -math.pi * 0.15,
        math.pi * 0.5,
        false,
        leafPaint,
      );
    }

    // Trophy Cup
    final cup = Path()
      ..moveTo(cx - w * 0.22, h * 0.20)
      ..lineTo(cx + w * 0.22, h * 0.20)
      ..quadraticBezierTo(cx + w * 0.20, h * 0.52, cx + w * 0.06, h * 0.58)
      ..lineTo(cx - w * 0.06, h * 0.58)
      ..quadraticBezierTo(cx - w * 0.20, h * 0.52, cx - w * 0.22, h * 0.20)
      ..close();

    canvas.drawPath(
      cup,
      Paint()
        ..shader = LinearGradient(
          colors: [highlight, primary, shadow],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(cx - w * 0.24, h * 0.20, w * 0.48, h * 0.40)),
    );

    // Handles
    for (final dir in [-1.0, 1.0]) {
      final handle = Path()
        ..moveTo(cx + dir * w * 0.21, h * 0.24)
        ..quadraticBezierTo(cx + dir * w * 0.34, h * 0.32, cx + dir * w * 0.17, h * 0.44);
      canvas.drawPath(
        handle,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..strokeCap = StrokeCap.round
          ..color = primary,
      );
    }

    // Stem & Pedestal
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, h * 0.66), width: w * 0.09, height: h * 0.16),
      Paint()..color = shadow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.78), width: w * 0.38, height: h * 0.12),
        const Radius.circular(4),
      ),
      Paint()..color = primary,
    );
  }

  @override
  bool shouldRepaint(covariant TrophyEmblemPainter old) =>
      old.isUnlocked != isUnlocked || old.tierIndex != tierIndex;
}
