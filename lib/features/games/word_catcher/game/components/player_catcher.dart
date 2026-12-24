import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:flutter/material.dart';

import '../word_catcher_game.dart';

/// The player's enchanted spirit catcher, gliding across the woods floor.
class PlayerCatcher extends PositionComponent
    with HasGameReference<WordCatcherGame>, CollisionCallbacks {
  PlayerCatcher()
      : super(
          size: Vector2(220, 110),
          anchor: Anchor.center,
          priority: 20,
        );

  double targetX = 640;
  int keyboardDirection = 0;
  double _time = 0;
  double _happyPulse = 0;

  void celebrate() => _happyPulse = 0.45;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      RectangleHitbox(
        size: Vector2(size.x * 0.78, size.y * 0.52),
        position: Vector2(size.x * 0.11, size.y * 0.2),
        collisionType: CollisionType.active,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_happyPulse > 0) _happyPulse = (_happyPulse - dt).clamp(0.0, 1.0);

    if (keyboardDirection != 0) {
      targetX += keyboardDirection * 720 * dt;
    }
    targetX = targetX.clamp(size.x * 0.6, game.size.x - size.x * 0.6);
    // Smooth exponential follow for weighty, tactile feel
    final factor = 1 - math.exp(-dt * 16);
    position.x += (targetX - position.x) * factor;
    position.y = game.size.y - 72 + math.sin(_time * 3.4) * 3;
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2 + 6;
    final bob = math.sin(_time * 4) * 2;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, size.y - 6), width: 170, height: 22),
      Paint()..color = const Color(0xFF000000).withValues(alpha: 0.35),
    );

    // Catching energy field (glowing arc above rim)
    final fieldRect = Rect.fromCenter(center: Offset(cx, cy - 16 + bob), width: 188, height: 110);
    canvas.drawArc(
      fieldRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Color.lerp(const Color(0xFF22D3EE), const Color(0xFF10B981), _happyPulse)!
            .withValues(alpha: 0.18 + (_happyPulse > 0 ? 0.25 : 0))
        ..style = PaintingStyle.fill,
    );
    canvas.drawArc(
      fieldRect.deflate(2),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF67E8F9).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Side wings / leaf fins
    final wingPaint = Paint()..color = const Color(0xFF34D399);
    for (final dir in [-1.0, 1.0]) {
      final flap = math.sin(_time * 6) * 5;
      final path = Path()
        ..moveTo(cx + dir * 52, cy + 8)
        ..quadraticBezierTo(
          cx + dir * 112,
          cy - 24 + flap,
          cx + dir * 124,
          cy - 8 + flap,
        )
        ..quadraticBezierTo(
          cx + dir * 92,
          cy + 22,
          cx + dir * 56,
          cy + 24,
        )
        ..close();
      canvas.drawPath(path, wingPaint);
      canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = const Color(0xFFA7F3D0));
    }

    // Bowl body (enchanted golden-purple vessel)
    final bowlR = RRect.fromRectAndCorners(
      Rect.fromCenter(center: Offset(cx, cy + 14), width: 156, height: 66),
      bottomLeft: const Radius.circular(48),
      bottomRight: const Radius.circular(48),
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
    );
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bowlR.outerRect);
    canvas.drawRRect(bowlR, bodyPaint);
    canvas.drawRRect(
      bowlR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFFC4B5FD).withValues(alpha: 0.85),
    );

    // Golden rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 14), width: 168, height: 20),
        const Radius.circular(10),
      ),
      Paint()..color = const Color(0xFFFBBF24),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 16), width: 160, height: 12),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFFDE68A),
    );

    // Glowing gem emblem on front
    canvas.drawCircle(Offset(cx, cy + 20), 13, Paint()..color = const Color(0xFF22D3EE));
    canvas.drawCircle(Offset(cx - 3, cy + 17), 5, Paint()..color = Colors.white.withValues(alpha: 0.85));
  }
}
