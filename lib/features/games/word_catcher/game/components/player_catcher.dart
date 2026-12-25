import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:flutter/material.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/games/shared/components/flame_svg_renderer.dart';

import '../word_catcher_game.dart';

/// The player's enchanted winged sky-skiff catcher, gliding across the floor.
class PlayerCatcher extends PositionComponent
    with HasGameReference<WordCatcherGame>, CollisionCallbacks {
  PlayerCatcher()
      : super(
          size: Vector2(210, 108),
          anchor: Anchor.center,
          priority: 20,
        );

  final FlameSvgRenderer _skiffSvg = FlameSvgRenderer(GameSvgAssets.skyCatcher);

  double targetX = 640;
  int keyboardDirection = 0;
  double _time = 0;
  double _happyPulse = 0;
  double _tiltAngle = 0;

  void celebrate() => _happyPulse = 0.55;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _skiffSvg.load();
    add(
      RectangleHitbox(
        size: Vector2(size.x * 0.80, size.y * 0.56),
        position: Vector2(size.x * 0.10, size.y * 0.22),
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
      targetX += keyboardDirection * 760 * dt;
    }
    targetX = targetX.clamp(size.x * 0.55, game.size.x - size.x * 0.55);
    final prevX = position.x;
    final factor = 1 - math.exp(-dt * 18);
    position.x += (targetX - position.x) * factor;
    final vx = dt > 0 ? (position.x - prevX) / dt : 0.0;
    final desiredTilt = (vx / 1400).clamp(-0.18, 0.18);
    _tiltAngle += (desiredTilt - _tiltAngle) * (dt * 14).clamp(0.0, 1.0);
    angle = _tiltAngle;
    position.y = game.layout.groundY + math.sin(_time * 3.4) * 3.5;
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final cy = size.y / 2 + 4;
    final bob = math.sin(_time * 4) * 2;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, size.y - 4), width: 164, height: 20),
      Paint()..color = const Color(0xFF000000).withValues(alpha: 0.35),
    );

    // Catching energy field (glowing arc above rim)
    final fieldRect = Rect.fromCenter(
      center: Offset(cx, cy - 16 + bob),
      width: 176,
      height: 102,
    );
    canvas.drawArc(
      fieldRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF22D3EE),
          const Color(0xFF10B981),
          _happyPulse,
        )!.withValues(alpha: 0.20 + (_happyPulse > 0 ? 0.28 : 0))
        ..style = PaintingStyle.fill,
    );
    canvas.drawArc(
      fieldRect.deflate(2),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF67E8F9).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    if (_skiffSvg.isLoaded) {
      _skiffSvg.paint(
        canvas,
        Rect.fromCenter(center: Offset(cx, cy + 8), width: size.x * 0.96, height: size.y * 0.84),
      );
      return;
    }

    // Fallback procedural skiff for unit tests without asset bundle
    final bowlR = RRect.fromRectAndCorners(
      Rect.fromCenter(center: Offset(cx, cy + 14), width: 156, height: 60),
      bottomLeft: const Radius.circular(42),
      bottomRight: const Radius.circular(42),
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
    );
    canvas.drawRRect(bowlR, Paint()..color = const Color(0xFF7C3AED));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 12), width: 164, height: 16),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFFBBF24),
    );
  }
}
