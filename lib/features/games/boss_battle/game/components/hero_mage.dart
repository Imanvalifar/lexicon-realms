import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'package:lexicon_realms/features/games/shared/game_theme.dart';

/// The player's Lexicon Mage companion with arcane circle, runed hat and
/// crystal staff that glows when casting spells.
class HeroMage extends PositionComponent {
  HeroMage() : super(size: Vector2(170, 225), anchor: Anchor.bottomCenter, priority: 40);

  double _time = 0;
  double _castGlow = 0;
  double _hurtFlash = 0;
  double _lunge = 0;

  void cast() {
    _castGlow = 1.0;
    _lunge = 1.0;
  }

  void takeDamage() => _hurtFlash = 1.0;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_castGlow > 0) _castGlow = (_castGlow - dt * 1.5).clamp(0.0, 1.0);
    if (_hurtFlash > 0) _hurtFlash = (_hurtFlash - dt * 2.6).clamp(0.0, 1.0);
    if (_lunge > 0) _lunge = (_lunge - dt * 3.0).clamp(0.0, 1.0);
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final cx = w / 2;
    final bob = math.sin(_time * 3) * 3;
    final lungeX = math.sin(_lunge * math.pi) * 18;

    canvas.save();
    canvas.translate(lungeX, bob);

    // Rotating arcane circle under mage
    final circleCenter = Offset(cx - lungeX, h - 4 + bob);
    canvas.drawOval(
      Rect.fromCenter(center: circleCenter, width: 140, height: 30),
      Paint()
        ..color = GamePalette.cyan.withValues(alpha: 0.25 + _castGlow * 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.save();
    canvas.translate(circleCenter.dx, circleCenter.dy);
    canvas.scale(1, 0.21);
    canvas.rotate(_time * 1.2);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawCircle(Offset(math.cos(a) * 62, math.sin(a) * 62), 6, Paint()..color = GamePalette.cyan);
    }
    canvas.restore();

    // Robe body
    final robe = Path()
      ..moveTo(cx - 24, h * 0.42)
      ..lineTo(cx + 24, h * 0.42)
      ..lineTo(cx + 46, h * 0.96)
      ..lineTo(cx - 46, h * 0.96)
      ..close();
    canvas.drawPath(
      robe,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF4C1D95), Color(0xFF2E1065)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawPath(robe, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = const Color(0xFFC4B5FD));

    // Golden sash / belt
    canvas.drawRect(Rect.fromLTWH(cx - 31, h * 0.62, 62, 9), Paint()..color = GamePalette.gold);
    // Star rune on robe
    canvas.drawCircle(Offset(cx, h * 0.53), 8, Paint()..color = GamePalette.gold.withValues(alpha: 0.85));

    // Head & beard
    canvas.drawCircle(Offset(cx, h * 0.34), 20, Paint()..color = const Color(0xFFFDE68A));
    final beard = Path()
      ..moveTo(cx - 18, h * 0.35)
      ..lineTo(cx + 18, h * 0.35)
      ..quadraticBezierTo(cx + 14, h * 0.5, cx + 4, h * 0.54)
      ..quadraticBezierTo(cx - 10, h * 0.48, cx - 18, h * 0.35)
      ..close();
    canvas.drawPath(beard, Paint()..color = Colors.white);
    // Eyes
    canvas.drawCircle(Offset(cx + 3, h * 0.33), 2.6, Paint()..color = const Color(0xFF0F172A));
    canvas.drawCircle(Offset(cx + 13, h * 0.33), 2.6, Paint()..color = const Color(0xFF0F172A));

    // Pointed wizard hat
    final hat = Path()
      ..moveTo(cx - 34, h * 0.29)
      ..lineTo(cx + 34, h * 0.29)
      ..lineTo(cx + 18, h * 0.14)
      ..lineTo(cx + 4, -2)
      ..lineTo(cx - 14, h * 0.14)
      ..close();
    canvas.drawPath(hat, Paint()..color = const Color(0xFF5B21B6));
    canvas.drawPath(hat, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = GamePalette.gold);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(cx - 32, h * 0.26, 64, 9), const Radius.circular(4)),
      Paint()..color = GamePalette.gold,
    );

    // Staff arm + staff
    final staffBaseX = cx + 46 + _castGlow * 10;
    canvas.drawLine(
      Offset(staffBaseX, h * 0.84),
      Offset(staffBaseX - 4, h * 0.12),
      Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );
    final orbCenter = Offset(staffBaseX - 4, h * 0.1);
    canvas.drawCircle(
      orbCenter,
      30 + _castGlow * 24,
      Paint()..color = GamePalette.cyan.withValues(alpha: 0.18 + _castGlow * 0.35),
    );
    canvas.drawCircle(orbCenter, 15, Paint()..color = GamePalette.cyan);
    canvas.drawCircle(orbCenter - const Offset(4, 4), 6, Paint()..color = Colors.white);

    if (_hurtFlash > 0) {
      canvas.drawCircle(
        Offset(cx, h * 0.5),
        95,
        Paint()..color = GamePalette.coral.withValues(alpha: _hurtFlash * 0.38),
      );
    }

    canvas.restore();
  }
}
