import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'package:lexicon_realms/features/games/shared/game_theme.dart';

/// Painted knight companion who crosses the completed grammar bridge.
class HeroRunner extends PositionComponent {
  HeroRunner() : super(size: Vector2(76, 96), anchor: Anchor.bottomCenter, priority: 60);

  bool isWalking = false;
  double _time = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final legSwing = isWalking ? math.sin(_time * 22) * 12 : 0.0;
    final bob = isWalking ? (math.sin(_time * 22).abs() * 6) : math.sin(_time * 3) * 1.5;
    canvas.save();
    canvas.translate(0, -bob);

    final w = size.x;
    final h = size.y;

    // Shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h - 2), width: 52, height: 10),
      Paint()..color = const Color(0xFF000000).withValues(alpha: 0.35),
    );

    // Legs
    final legPaint = Paint()..color = const Color(0xFF334155);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w / 2 - 16 + legSwing * 0.4, h - 28, 12, 28), const Radius.circular(5)),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w / 2 + 4 - legSwing * 0.4, h - 28, 12, 28), const Radius.circular(5)),
      legPaint,
    );

    // Flowing cape behind hero
    final capeFlutter = math.sin(_time * (isWalking ? 16 : 5)) * 7;
    final cape = Path()
      ..moveTo(w / 2 - 16, h * 0.32)
      ..lineTo(w / 2 + 18, h * 0.32)
      ..lineTo(w / 2 + 30 + capeFlutter, h * 0.88)
      ..lineTo(w / 2 - 30 + capeFlutter, h * 0.88)
      ..close();
    canvas.drawPath(cape, Paint()..color = const Color(0xFFEF4444));
    canvas.drawPath(cape, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFFFCA5A5));

    // Armor torso
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w / 2 - 20, h * 0.32, 40, h * 0.38), const Radius.circular(10)),
      Paint()..color = const Color(0xFF6366F1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w / 2 - 20, h * 0.32, 40, h * 0.38), const Radius.circular(10)),
      Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFFC7D2FE),
    );

    // Helmet / head
    canvas.drawCircle(Offset(w / 2, h * 0.22), 21, Paint()..color = const Color(0xFFE2E8F0));
    // Helmet plume
    final plume = Path()
      ..moveTo(w / 2 - 4, h * 0.08)
      ..quadraticBezierTo(w / 2 + 30, h * 0.02, w / 2 + 24 + capeFlutter * 0.5, h * 0.2)
      ..lineTo(w / 2 + 8, h * 0.1)
      ..close();
    canvas.drawPath(plume, Paint()..color = GamePalette.gold);

    // Visor eye slit
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w / 2 - 2, h * 0.19, 20, 7), const Radius.circular(3)),
      Paint()..color = const Color(0xFF0F172A),
    );

    // Glowing rune blade held forward
    canvas.save();
    canvas.translate(w / 2 + 26, h * 0.52);
    canvas.rotate(0.25);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-3, -50, 6, 52), const Radius.circular(3)),
      Paint()..color = GamePalette.cyan,
    );
    canvas.drawCircle(const Offset(0, -26), 11, Paint()..color = GamePalette.cyan.withValues(alpha: 0.22));
    canvas.drawRect(const Rect.fromLTWH(-12, -4, 24, 6), Paint()..color = GamePalette.gold);
    canvas.restore();

    canvas.restore();
  }
}
