import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import 'package:lexicon_realms/features/games/shared/game_theme.dart';

/// The towering dark titan of Babel, hand-painted procedurally with
/// breathing idle, hit recoil, cast wind-up and enraged crimson aura.
class BabelBoss extends PositionComponent {
  BabelBoss({this.hpRatio = 1.0})
      : super(size: Vector2(260, 300), anchor: Anchor.bottomCenter, priority: 45);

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
      Rect.fromCenter(center: Offset(cx - recoilX, h - 2 + bob.abs()), width: 210, height: 26),
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(cx, h * 0.55),
      120 + _castPulse * 30,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: 0.26 + (isEnraged ? 0.14 : 0) + _castPulse * 0.2),
            accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, h * 0.55), radius: 160)),
    );

    // Orbiting rune shards
    for (var i = 0; i < 3; i++) {
      final angle = _time * (isEnraged ? 2.4 : 1.2) + i * (2 * math.pi / 3);
      final ox = cx + math.cos(angle) * 112;
      final oy = h * 0.42 + math.sin(angle) * 56;
      canvas.save();
      canvas.translate(ox, oy);
      canvas.rotate(angle);
      final shard = Path()
        ..moveTo(0, -14)
        ..lineTo(9, 0)
        ..lineTo(0, 14)
        ..lineTo(-9, 0)
        ..close();
      canvas.drawPath(shard, Paint()..color = accent);
      canvas.drawPath(shard, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = Colors.white70);
      canvas.restore();
    }

    // Tattered dark cloak / lower body silhouette
    final bodyPath = Path()
      ..moveTo(cx - 46, h * 0.3)
      ..lineTo(cx + 46, h * 0.3)
      ..lineTo(cx + 84, h * 0.94)
      ..lineTo(cx + 52, h * 0.88)
      ..lineTo(cx + 24, h * 0.97)
      ..lineTo(cx - 10, h * 0.88)
      ..lineTo(cx - 44, h * 0.96)
      ..lineTo(cx - 86, h * 0.9)
      ..close();
    canvas.drawPath(
      bodyPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF3B0764), Color(0xFF1E1B4B), Color(0xFF0F0728)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.drawPath(bodyPath, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = accent.withValues(alpha: 0.7));

    // Shoulder pauldrons with spikes
    for (final dir in [-1.0, 1.0]) {
      final shoulderX = cx + dir * 66;
      canvas.drawCircle(Offset(shoulderX, h * 0.34), 26, Paint()..color = const Color(0xFF312E81));
      final spike = Path()
        ..moveTo(shoulderX - dir * 12, h * 0.3)
        ..lineTo(shoulderX + dir * 34, h * 0.18)
        ..lineTo(shoulderX + dir * 18, h * 0.36)
        ..close();
      canvas.drawPath(spike, Paint()..color = accent);
    }

    // Molten chest core
    final coreY = h * 0.53;
    canvas.drawCircle(Offset(cx, coreY), 28, Paint()..color = accent.withValues(alpha: 0.25));
    canvas.drawCircle(Offset(cx, coreY), 19, Paint()..color = accent);
    canvas.drawCircle(Offset(cx, coreY), 9, Paint()..color = Colors.white);

    // Head / helm with Babel horns
    final headY = h * 0.2;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, headY + 10), width: 70, height: 74), const Radius.circular(18)),
      Paint()..color = const Color(0xFF1E1B4B),
    );
    for (final dir in [-1.0, 1.0]) {
      final horn = Path()
        ..moveTo(cx + dir * 26, headY - 6)
        ..quadraticBezierTo(cx + dir * 72, headY - 52, cx + dir * 54, headY - 96)
        ..quadraticBezierTo(cx + dir * 42, headY - 48, cx + dir * 16, headY - 20)
        ..close();
      canvas.drawPath(horn, Paint()..color = const Color(0xFFCBD5E1));
      canvas.drawPath(horn, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = accent);
    }

    // Crown of Babel spires
    final crown = Path()
      ..moveTo(cx - 34, headY - 24)
      ..lineTo(cx - 38, headY - 54)
      ..lineTo(cx - 18, headY - 36)
      ..lineTo(cx, headY - 68)
      ..lineTo(cx + 18, headY - 36)
      ..lineTo(cx + 38, headY - 54)
      ..lineTo(cx + 34, headY - 24)
      ..close();
    canvas.drawPath(crown, Paint()..color = GamePalette.gold);

    // Glowing eyes
    for (final dir in [-1.0, 1.0]) {
      final eye = Path()
        ..moveTo(cx + dir * 6, headY + 6)
        ..lineTo(cx + dir * 26, headY + 1)
        ..lineTo(cx + dir * 24, headY + 13)
        ..close();
      canvas.drawPath(eye, Paint()..color = isEnraged ? GamePalette.coral : GamePalette.gold);
    }

    // Casting claw glow
    if (_castPulse > 0) {
      canvas.drawCircle(
        Offset(cx - 96, h * 0.4),
        26 + _castPulse * 22,
        Paint()..color = GamePalette.coral.withValues(alpha: _castPulse * 0.85),
      );
    }

    // White hit flash overlay
    if (_hitFlash > 0) {
      canvas.drawCircle(
        Offset(cx, h * 0.5),
        118,
        Paint()..color = Colors.white.withValues(alpha: _hitFlash * 0.32),
      );
    }

    canvas.restore();
  }
}
