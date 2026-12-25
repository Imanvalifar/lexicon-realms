import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/games/shared/components/flame_svg_renderer.dart';

import 'package:lexicon_realms/features/games/shared/game_theme.dart';

/// The player's Lexicon Mage companion with arcane circle and vector hero sprite.
class HeroMage extends PositionComponent {
  HeroMage() : super(size: Vector2(160, 210), anchor: Anchor.bottomCenter, priority: 40);

  final FlameSvgRenderer _mageSvg = FlameSvgRenderer(GameSvgAssets.heroMage);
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
  Future<void> onLoad() async {
    await super.onLoad();
    await _mageSvg.load();
  }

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
    final lungeX = math.sin(_lunge * math.pi) * 20;

    canvas.save();
    canvas.translate(lungeX, bob);

    // Rotating arcane circle under mage
    final circleCenter = Offset(cx - lungeX, h - 4 - bob);
    canvas.drawOval(
      Rect.fromCenter(center: circleCenter, width: 132, height: 28),
      Paint()
        ..color = GamePalette.cyan.withValues(alpha: 0.28 + _castGlow * 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.save();
    canvas.translate(circleCenter.dx, circleCenter.dy);
    canvas.scale(1, 0.21);
    canvas.rotate(_time * 1.2);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawCircle(Offset(math.cos(a) * 58, math.sin(a) * 58), 5.5, Paint()..color = GamePalette.cyan);
    }
    canvas.restore();

    if (_castGlow > 0) {
      canvas.drawCircle(
        Offset(cx + 38, h * 0.16),
        28 + _castGlow * 28,
        Paint()..color = GamePalette.cyan.withValues(alpha: _castGlow * 0.38),
      );
    }

    if (_mageSvg.isLoaded) {
      _mageSvg.paint(canvas, Rect.fromLTWH(6, 4, w - 12, h - 10));
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - 26, h * 0.35, 52, h * 0.58), const Radius.circular(14)),
        Paint()..color = const Color(0xFF4C1D95),
      );
      canvas.drawCircle(Offset(cx, h * 0.26), 22, Paint()..color = const Color(0xFFFDE68A));
    }

    if (_hurtFlash > 0) {
      canvas.drawCircle(
        Offset(cx, h * 0.5),
        90,
        Paint()..color = GamePalette.coral.withValues(alpha: _hurtFlash * 0.42),
      );
    }

    canvas.restore();
  }
}
