import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/games/shared/components/flame_svg_renderer.dart';

import 'package:lexicon_realms/features/games/shared/game_theme.dart';

/// The towering dark titan of Babel with vector sprite, breathing idle,
/// hit recoil, cast wind-up, and enraged crimson aura.
class BabelBoss extends PositionComponent {
  BabelBoss({this.hpRatio = 1.0})
      : super(size: Vector2(230, 260), anchor: Anchor.bottomCenter, priority: 45);

  final FlameSvgRenderer _bossSvg = FlameSvgRenderer(GameSvgAssets.babelBoss);
  double hpRatio;
  double _time = 0;
  double _hitFlash = 0;
  double _recoil = 0;
  double _castPulse = 0;

  bool get isEnraged => hpRatio < 0.5;

  void takeHit() {
    _hitFlash = 1.0;
    _recoil = 1.0;
  }

  void performAttack() => _castPulse = 1.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _bossSvg.load();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_hitFlash > 0) _hitFlash = (_hitFlash - dt * 3.2).clamp(0.0, 1.0);
    if (_recoil > 0) _recoil = (_recoil - dt * 2.8).clamp(0.0, 1.0);
    if (_castPulse > 0) _castPulse = (_castPulse - dt * 1.6).clamp(0.0, 1.0);
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final cx = w / 2;
    final speed = isEnraged ? 5.0 : 2.2;
    final bob = math.sin(_time * speed) * 7;
    final recoilX = _recoil * 22;
    final accent = Color.lerp(const Color(0xFFF59E0B), GamePalette.coral, isEnraged ? 1.0 : 0.2)!;

    canvas.save();
    canvas.translate(recoilX, bob);

    // Ground shadow & infernal aura
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx - recoilX, h - 2 - bob), width: 190, height: 24),
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(cx, h * 0.55),
      110 + _castPulse * 28,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: 0.26 + (isEnraged ? 0.16 : 0) + _castPulse * 0.22),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, h * 0.55), radius: 145)),
    );

    // Orbiting rune shards
    for (var i = 0; i < 3; i++) {
      final angle = _time * (isEnraged ? 2.4 : 1.2) + i * (2 * math.pi / 3);
      final ox = cx + math.cos(angle) * 98;
      final oy = h * 0.44 + math.sin(angle) * 48;
      canvas.save();
      canvas.translate(ox, oy);
      canvas.rotate(angle);
      final shard = Path()
        ..moveTo(0, -12)
        ..lineTo(8, 0)
        ..lineTo(0, 12)
        ..lineTo(-8, 0)
        ..close();
      canvas.drawPath(shard, Paint()..color = accent);
      canvas.drawPath(shard, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Colors.white70);
      canvas.restore();
    }

    if (_bossSvg.isLoaded) {
      _bossSvg.paint(canvas, Rect.fromLTWH(8, 6, w - 16, h - 14));
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(cx - 46, h * 0.28, 92, h * 0.64), const Radius.circular(20)),
        Paint()..color = const Color(0xFF3B0764),
      );
      canvas.drawCircle(Offset(cx, h * 0.25), 28, Paint()..color = const Color(0xFF581C87));
    }

    if (_castPulse > 0) {
      canvas.drawCircle(
        Offset(cx - 82, h * 0.42),
        24 + _castPulse * 20,
        Paint()..color = GamePalette.coral.withValues(alpha: _castPulse * 0.85),
      );
    }

    if (_hitFlash > 0) {
      canvas.drawCircle(
        Offset(cx, h * 0.5),
        106,
        Paint()..color = Colors.white.withValues(alpha: _hitFlash * 0.34),
      );
    }

    canvas.restore();
  }
}
