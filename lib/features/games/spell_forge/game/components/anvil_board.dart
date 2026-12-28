import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/text.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/games/shared/components/flame_svg_renderer.dart';
import 'package:material_ui/material_ui.dart';

import '../spell_forge_game.dart';

/// Draws the arcane forge anvil, rune sockets and glowing slots, delegating
/// socket taps back to the game controller.
class AnvilBoard extends PositionComponent with TapCallbacks, HasGameReference<SpellForgeGame> {
  AnvilBoard() : super(priority: 15);

  late final _anvilSvg = FlameSvgRenderer(GameArt.forMode(game.worldMode).magicAnvil);
  double _time = 0;
  final TextPaint _letterPaint = TextPaint(
    style: const TextStyle(
      color: Colors.white,
      fontSize: 40,
      fontFamily: 'Fredoka',
      fontWeight: FontWeight.w700,
    ),
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    unawaited(_anvilSvg.load());
  }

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
      if ((local.x - rel.x).abs() <= game.slotWidth * 0.5 + 2 && (local.y - rel.y).abs() < 52) {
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

    final slotW = game.slotWidth;
    final slotH = (slotW * 1.16).clamp(64.0, 100.0);

    // Forge stone slab
    if (centers.isNotEmpty) {
      final minX = math.max(16.0, centers.first.x - slotW * 0.85);
      final maxX = math.min(game.size.x - 16.0, centers.last.x + slotW * 0.85);
      final slab = RRect.fromRectAndRadius(
        Rect.fromLTWH(minX, centers.first.y - slotH * 0.72, maxX - minX, slotH * 1.44),
        const Radius.circular(32),
      );
      canvas.drawRRect(slab, Paint()..color = const Color(0xFF2A1D52).withValues(alpha: 0.92));
      final successGlow = game.forgeSuccessGlow;
      canvas.drawRRect(
        slab.deflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 + successGlow * 3
          ..color = Color.lerp(
            const Color(0xFFA78BFA).withValues(alpha: 0.55),
            const Color(0xFFFBBF24),
            successGlow,
          )!,
      );
      // Runic base bar
      canvas.drawRect(
        Rect.fromLTWH(minX + 24, slab.bottom - 14, math.max(20, slab.width - 48), 4),
        Paint()
          ..color = Color.lerp(
            const Color(0xFF22D3EE),
            const Color(0xFFFBBF24),
            successGlow,
          )!.withValues(alpha: 0.55 + 0.3 * math.sin(_time * 3)),
      );
    }

    for (var i = 0; i < centers.length; i++) {
      final c = centers[i];
      final rrect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(c.x, c.y), width: slotW, height: slotH),
        const Radius.circular(16),
      );
      final hasLetter = i < letters.length;
      final wrongFlash = game.forgeErrorFlash > 0;
      final successGlow = game.forgeSuccessGlow > 0;

      canvas.drawRRect(
        rrect,
        Paint()
          ..color = wrongFlash
              ? const Color(0xFF7F1D1D)
              : successGlow
                  ? const Color(0xFF065F46)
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
              : successGlow
                  ? const Color(0xFF34D399)
                  : hasLetter
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFF7C3AED).withValues(alpha: 0.55),
      );

      if (hasLetter) {
        _letterPaint.render(canvas, letters[i].toUpperCase(), Vector2(c.x, c.y + 2), anchor: Anchor.center);
      } else {
        canvas.drawCircle(
          Offset(c.x, c.y),
          5,
          Paint()..color = Colors.white.withValues(alpha: 0.2 + 0.15 * math.sin(_time * 2 + i)),
        );
      }
    }

    // Compact SVG anvil emblem tucked cleanly under the slab above the crystal pool.
    if (centers.isNotEmpty && game.showAnvil) {
      final midX = (centers.first.x + centers.last.x) / 2;
      final topY = centers.first.y + slotH * 0.72 + 4;
      if (_anvilSvg.isLoaded) {
        _anvilSvg.paint(
          canvas,
          Rect.fromCenter(center: Offset(midX, topY + 28), width: 120, height: 64),
        );
      }
    }

    canvas.restore();
  }
}
