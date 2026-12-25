import 'package:flutter/material.dart';

/// Draws a bespoke atmospheric landscape banner for each of the 4 Realms.
class RealmLandmarkPainter extends CustomPainter {
  const RealmLandmarkPainter({
    required this.realmId,
    required this.primaryColor,
    required this.secondaryColor,
    required this.isUnlocked,
  });

  final String realmId;
  final Color primaryColor;
  final Color secondaryColor;
  final bool isUnlocked;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // Base sky gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [primaryColor, secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );

    if (realmId.contains('woods') || realmId.contains('forest')) {
      _paintWoods(canvas, w, h);
    } else if (realmId.contains('crystal') || realmId.contains('cavern')) {
      _paintCrystal(canvas, w, h);
    } else if (realmId.contains('sky') || realmId.contains('isle')) {
      _paintSky(canvas, w, h);
    } else {
      _paintCitadel(canvas, w, h);
    }

    if (!isUnlocked) {
      canvas.drawRect(rect, Paint()..color = Colors.black.withValues(alpha: 0.42));
    }
  }

  void _paintWoods(Canvas canvas, double w, double h) {
    // Distant hills
    final hill = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.65)
      ..quadraticBezierTo(w * 0.28, h * 0.42, w * 0.58, h * 0.68)
      ..quadraticBezierTo(w * 0.82, h * 0.48, w, h * 0.64)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = Colors.black.withValues(alpha: 0.20));

    // Pine silhouettes on right
    for (var i = 0; i < 4; i++) {
      final tx = w * (0.64 + i * 0.09);
      final tree = Path()
        ..moveTo(tx, h * 0.32 + (i % 2) * 14)
        ..lineTo(tx - 20, h * 0.88)
        ..lineTo(tx + 20, h * 0.88)
        ..close();
      canvas.drawPath(tree, Paint()..color = Colors.black.withValues(alpha: 0.28));
    }

    // Fireflies
    for (var i = 0; i < 7; i++) {
      canvas.drawCircle(
        Offset(w * (0.15 + i * 0.12), h * (0.28 + (i % 3) * 0.16)),
        3.2,
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.75),
      );
    }
  }

  void _paintCrystal(Canvas canvas, double w, double h) {
    // Glowing crystal spires
    for (var i = 0; i < 5; i++) {
      final cx = w * (0.58 + i * 0.085);
      final topY = h * (0.22 + (i % 2) * 0.18);
      final crystal = Path()
        ..moveTo(cx, topY)
        ..lineTo(cx + 14, h * 0.55)
        ..lineTo(cx + 8, h)
        ..lineTo(cx - 8, h)
        ..lineTo(cx - 14, h * 0.55)
        ..close();
      canvas.drawPath(
        crystal,
        Paint()..color = Colors.white.withValues(alpha: 0.16 + (i % 2) * 0.10),
      );
    }
  }

  void _paintSky(Canvas canvas, double w, double h) {
    // Floating islands & clouds
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.76, h * 0.35), width: 120, height: 34),
      Paint()..color = Colors.white.withValues(alpha: 0.25),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.86, h * 0.65), width: 95, height: 28),
      Paint()..color = Colors.white.withValues(alpha: 0.20),
    );
    // Sun/moon halo
    canvas.drawCircle(
      Offset(w * 0.84, h * 0.30),
      26,
      Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.45),
    );
  }

  void _paintCitadel(Canvas canvas, double w, double h) {
    // Celestial ring
    canvas.drawCircle(
      Offset(w * 0.80, h * 0.46),
      38,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = const Color(0xFFFDE68A).withValues(alpha: 0.45),
    );
    // Spires
    for (var i = 0; i < 3; i++) {
      final sx = w * (0.68 + i * 0.11);
      final spire = Path()
        ..moveTo(sx, h * (0.20 + (i == 1 ? -0.06 : 0.08)))
        ..lineTo(sx + 16, h)
        ..lineTo(sx - 16, h)
        ..close();
      canvas.drawPath(spire, Paint()..color = Colors.black.withValues(alpha: 0.28));
    }
  }

  @override
  bool shouldRepaint(covariant RealmLandmarkPainter old) =>
      old.realmId != realmId || old.isUnlocked != isUnlocked;
}
