import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/text.dart';
import 'package:flutter/material.dart';

import '../spell_forge_game.dart';

/// Draws the arcane forge anvil, rune sockets and glowing slots, delegating
/// socket taps back to the game controller.
class AnvilBoard extends PositionComponent with TapCallbacks, HasGameReference<SpellForgeGame> {
  AnvilBoard() : super(priority: 15);

  double _time = 0;
  final TextPaint _letterPaint = TextPaint(
    style: const TextStyle(
      color: Colors.white,
      fontSize: 44,
      fontFamily: 'Fredoka',
      fontWeight: FontWeight.w700,
    ),
  );

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void onTapDown(TapDownEvent event) {
    final slots = game.slotCenters;
    if (slots.isEmpty) return;
    final local = event.localPosition;
    for (var i = 0; i < slots.length; i++) {
      final c = slots[i];
      // Convert game-space slot center into this component's local space
      final rel = c - position;
      if ((local.x - rel.x).abs() < 46 && (local.y - rel.y).abs() < 52) {
        game.onSocketTapped(i);
        return;
      }
    }
  }

  @override
  bool containsLocalPoint(Vector2 point) => true; // Handled selectively in onTapDown above

  @override
  void render(Canvas canvas) {
    final shake = game.forgeShakeOffset;
    canvas.save();
    canvas.translate(shake, 0);

    // Draw socket stones in world space (component positioned at 0,0)
    final centers = game.slotCenters;
    final letters = game.currentLetters;

    // Forge stone slab
    if (centers.isNotEmpty) {
      final minX = centers.first.x - 92;
      final maxX = centers.last.x + 92;
      final slab = RRect.fromRectAndRadius(
        Rect.fromLTWH(minX, centers.first.y - 78, maxX - minX, 156),
        const Radius.circular(36),
      );
      canvas.drawRRect(slab, Paint()..color = const Color(0xFF2A1D52).withValues(alpha: 0.92));
      canvas.drawRRect(
        slab.deflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFA78BFA).withValues(alpha: 0.55),
      );
      // Runic base bar
      canvas.drawRect(
        Rect.fromLTWH(minX + 24, slab.bottom - 18, slab.width - 48, 4),
        Paint()..color = const Color(0xFF22D3EE).withValues(alpha: 0.5 + 0.3 * math.sin(_time * 3)),
      );
    }

    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      final rrect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(c.x, c.y), width: 86, height: 102),
        const Radius.circular(18),
      );
      final hasLetter = i < letters.length;
      final wrongFlash = game.forgeErrorFlash > 0;

      canvas.drawRRect(
        rrect,
        Paint()
          ..color = wrongFlash
              ? const Color(0xFF7F1D1D)
              : hasLetter
                  ? const Color(0xFF4C1D95)
                  : const Color(0xFF1E163B),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = wrongFlash
              ? const Color(0xFFEF4444)
              : hasLetter
                  ? const Color(0xFFFBBF24)
                  : const Color(0xFF7C3AED).withValues(alpha: 0.55),
      );

      if (hasLetter) {
        _letterPaint.render(canvas, letters[i].toUpperCase(), Vector2(c.x, c.y + 2), anchor: Anchor.center);
      } else {
        // Subtle rune dot placeholder
        canvas.drawCircle(
          Offset(c.x, c.y),
          5,
          Paint()..color = Colors.white.withValues(alpha: 0.2 + 0.15 * math.sin(_time * 2 + i)),
        );
      }
    }

    // Forge anvil body underneath sockets
    if (centers.isNotEmpty) {
      final midX = (centers.first.x + centers.last.x) / 2;
      final topY = centers.first.y + 86;
      final anvilPath = Path()
        ..moveTo(midX - 150, topY)
        ..lineTo(midX + 150, topY)
        ..lineTo(midX + 105, topY + 26)
        ..lineTo(midX + 62, topY + 36)
        ..lineTo(midX + 82, topY + 86)
        ..lineTo(midX - 82, topY + 86)
        ..lineTo(midX - 62, topY + 36)
        ..lineTo(midX - 105, topY + 26)
        ..close();
      canvas.drawPath(
        anvilPath,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF64748B), Color(0xFF334155), Color(0xFF1E293B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(Rect.fromLTWH(midX - 160, topY, 320, 100)),
      );
      canvas.drawPath(
        anvilPath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = const Color(0xFF94A3B8),
      );
      // Glowing anvil top plate
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(midX - 158, topY - 8, 316, 16), const Radius.circular(6)),
        Paint()..color = const Color(0xFFFB923C),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(midX - 150, topY - 6, 300, 8), const Radius.circular(4)),
        Paint()..color = const Color(0xFFFDE68A),
      );
    }

    canvas.restore();
  }
}
