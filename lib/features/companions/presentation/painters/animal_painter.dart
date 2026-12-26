import 'dart:math' as math;

import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an expressive, storybook-style Animal companion (Bear, Fox, Owl)
/// with tier evolution (1-4) and visibly equipped Treasure Chest items.
class AnimalPainter extends CustomPainter {
  const AnimalPainter({
    required this.companionId,
    required this.level,
    required this.equippedItems,
    required this.animValue,
    required this.primaryColor,
    required this.secondaryColor,
  });

  final String companionId;
  final int level;
  final Map<String, String> equippedItems;
  final double animValue;
  final Color primaryColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final t = animValue * math.pi * 2;
    final hop = math.sin(t).abs() * -(h * 0.028);
    final tier = CompanionSpec.tierForLevel(level);

    final toyId = equippedItems[CompanionItemSlot.weaponOrToy.storageKey];
    final hatId = equippedItems[CompanionItemSlot.shieldOrBadge.storageKey];
    final auraId = equippedItems[CompanionItemSlot.cloakOrAura.storageKey];

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.91), width: w * 0.48, height: h * 0.08),
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.14),
    );

    canvas.save();
    canvas.translate(0, hop);

    // Rainbow wings / Firefly aura behind animal
    if (auraId == 'aura_rainbow_halo' || tier >= 4) {
      _drawRainbowWings(canvas, cx, h, t);
    } else if (auraId == 'aura_firefly_glow' || tier >= 3) {
      _drawFireflies(canvas, cx, w, h, t);
    }

    if (companionId == 'animal_fox') {
      _drawFoxTail(canvas, cx, w, h, t);
    }

    // Body
    final bodyCenter = Offset(cx, h * 0.62);
    final bodyColor = switch (companionId) {
      'animal_fox' => const Color(0xFFF97316),
      'animal_owl' => const Color(0xFF8B5CF6),
      _ => const Color(0xFFB45309),
    };
    final bellyColor = switch (companionId) {
      'animal_fox' => const Color(0xFFFFF7ED),
      'animal_owl' => const Color(0xFFEDE9FE),
      _ => const Color(0xFFFDE68A),
    };

    canvas.drawOval(
      Rect.fromCenter(center: bodyCenter, width: w * 0.38, height: h * 0.38),
      Paint()..color = bodyColor,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.64), width: w * 0.24, height: h * 0.26),
      Paint()..color = bellyColor,
    );

    // Cute feet
    for (final dir in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + dir * w * 0.11, h * 0.82), width: w * 0.12, height: h * 0.08),
        Paint()..color = bodyColor,
      );
    }

    // Explorer Scarf (Tier 2+ or default cute scarf)
    final scarfColor = auraId == 'aura_firefly_glow'
        ? const Color(0xFF10B981)
        : secondaryColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.48), width: w * 0.30, height: h * 0.07),
        const Radius.circular(10),
      ),
      Paint()..color = scarfColor,
    );

    // Head & Ears
    _drawHead(canvas, cx, w, h, bodyColor, bellyColor, t);

    // Hat / Crown (from Treasure Chest or Tier 3+)
    _drawHatOrCrown(canvas, cx, w, h, hatId, tier);

    // Toy / Wand / Spyglass
    if (toyId != null) {
      _drawToy(canvas, cx, w, h, t, toyId);
    }

    canvas.restore();
  }

  void _drawFoxTail(Canvas canvas, double cx, double w, double h, double t) {
    final wag = math.sin(t * 2) * 8;
    final tail = Path()
      ..moveTo(cx + w * 0.12, h * 0.72)
      ..quadraticBezierTo(cx + w * 0.42, h * 0.60 + wag, cx + w * 0.36, h * 0.44 + wag)
      ..quadraticBezierTo(cx + w * 0.24, h * 0.56, cx + w * 0.12, h * 0.66)
      ..close();
    canvas.drawPath(tail, Paint()..color = const Color(0xFFF97316));
    canvas.drawCircle(
      Offset(cx + w * 0.36, h * 0.46 + wag),
      w * 0.055,
      Paint()..color = Colors.white,
    );
  }

  void _drawHead(
    Canvas canvas,
    double cx,
    double w,
    double h,
    Color bodyColor,
    Color bellyColor,
    double t,
  ) {
    final headCenter = Offset(cx, h * 0.33);
    final headR = w * 0.19;

    // Ears
    if (companionId == 'animal_bear') {
      for (final dir in [-1.0, 1.0]) {
        final earCenter = Offset(cx + dir * headR * 0.78, h * 0.20);
        canvas.drawCircle(earCenter, headR * 0.36, Paint()..color = bodyColor);
        canvas.drawCircle(earCenter, headR * 0.20, Paint()..color = bellyColor);
      }
    } else if (companionId == 'animal_fox') {
      for (final dir in [-1.0, 1.0]) {
        final ear = Path()
          ..moveTo(cx + dir * headR * 0.35, h * 0.22)
          ..lineTo(cx + dir * headR * 0.95, h * 0.10)
          ..lineTo(cx + dir * headR * 0.92, h * 0.30)
          ..close();
        canvas.drawPath(ear, Paint()..color = bodyColor);
      }
    } else {
      // Owl ear tufts
      for (final dir in [-1.0, 1.0]) {
        final tuft = Path()
          ..moveTo(cx + dir * headR * 0.45, h * 0.19)
          ..lineTo(cx + dir * headR * 0.92, h * 0.12)
          ..lineTo(cx + dir * headR * 0.85, h * 0.26)
          ..close();
        canvas.drawPath(tuft, Paint()..color = const Color(0xFF6D28D9));
      }
    }

    // Head circle
    canvas.drawCircle(headCenter, headR, Paint()..color = bodyColor);

    // Muzzle / Owl face mask
    if (companionId == 'animal_owl') {
      canvas.drawCircle(Offset(cx - headR * 0.36, h * 0.33), headR * 0.34, Paint()..color = bellyColor);
      canvas.drawCircle(Offset(cx + headR * 0.36, h * 0.33), headR * 0.34, Paint()..color = bellyColor);
    } else {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * 0.37), width: headR * 0.95, height: headR * 0.65),
        Paint()..color = bellyColor,
      );
    }

    // Expressive Eyes with catchlights
    for (final dir in [-1.0, 1.0]) {
      final eyePos = Offset(cx + dir * headR * 0.36, h * 0.32);
      canvas.drawCircle(eyePos, headR * 0.16, Paint()..color = const Color(0xFF0F172A));
      canvas.drawCircle(
        Offset(eyePos.dx - 2.2, eyePos.dy - 2.2),
        headR * 0.055,
        Paint()..color = Colors.white,
      );
      // Rosy cheeks
      canvas.drawCircle(
        Offset(cx + dir * headR * 0.58, h * 0.37),
        headR * 0.12,
        Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.45),
      );
    }

    // Nose or Beak
    if (companionId == 'animal_owl') {
      final beak = Path()
        ..moveTo(cx - 6, h * 0.34)
        ..lineTo(cx + 6, h * 0.34)
        ..lineTo(cx, h * 0.40)
        ..close();
      canvas.drawPath(beak, Paint()..color = const Color(0xFFF59E0B));
    } else {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * 0.355), width: 12, height: 8),
        Paint()..color = const Color(0xFF1E293B),
      );
    }
  }

  void _drawHatOrCrown(Canvas canvas, double cx, double w, double h, String? hatId, int tier) {
    if (hatId == 'badge_wizard_hat') {
      final hat = Path()
        ..moveTo(cx - w * 0.16, h * 0.19)
        ..lineTo(cx, h * 0.03)
        ..lineTo(cx + w * 0.16, h * 0.19)
        ..close();
      canvas.drawPath(hat, Paint()..color = const Color(0xFF7C3AED));
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * 0.19), width: w * 0.38, height: h * 0.05),
        Paint()..color = const Color(0xFF5B21B6),
      );
      canvas.drawCircle(Offset(cx, h * 0.12), 4, Paint()..color = const Color(0xFFFBBF24));
    } else if (hatId == 'badge_explorer_hat' || tier >= 3) {
      final crown = Path()
        ..moveTo(cx - w * 0.10, h * 0.18)
        ..lineTo(cx - w * 0.07, h * 0.09)
        ..lineTo(cx, h * 0.14)
        ..lineTo(cx + w * 0.07, h * 0.09)
        ..lineTo(cx + w * 0.10, h * 0.18)
        ..close();
      canvas.drawPath(crown, Paint()..color = const Color(0xFFFBBF24));
    }
  }

  void _drawToy(Canvas canvas, double cx, double w, double h, double t, String toyId) {
    final hand = Offset(cx + w * 0.24, h * 0.56);
    if (toyId == 'toy_star_wand') {
      canvas.drawLine(
        Offset(hand.dx, hand.dy + 12),
        Offset(hand.dx + 12, hand.dy - 24),
        Paint()
          ..color = const Color(0xFFEC4899)
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(hand.dx + 12, hand.dy - 26),
        8 + math.sin(t * 2) * 1.5,
        Paint()..color = const Color(0xFFFBBF24),
      );
    } else {
      // Spyglass
      canvas.drawLine(
        Offset(hand.dx, hand.dy + 4),
        Offset(hand.dx + 16, hand.dy - 14),
        Paint()
          ..color = const Color(0xFF0EA5E9)
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawRainbowWings(Canvas canvas, double cx, double h, double t) {
    final flap = math.sin(t * 1.5) * 5;
    for (final dir in [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(cx + dir * 16, h * 0.54)
        ..quadraticBezierTo(cx + dir * 68, h * 0.36 + flap, cx + dir * 70, h * 0.56 + flap)
        ..quadraticBezierTo(cx + dir * 48, h * 0.68, cx + dir * 16, h * 0.64)
        ..close();
      canvas.drawPath(
        wing,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFEC4899), Color(0xFFFBBF24), Color(0xFF38BDF8)],
          ).createShader(Rect.fromCenter(center: Offset(cx, h * 0.52), width: 150, height: 80)),
      );
    }
  }

  void _drawFireflies(Canvas canvas, double cx, double w, double h, double t) {
    for (var i = 0; i < 5; i++) {
      final angle = t + i * 1.25;
      final fx = cx + math.cos(angle) * w * 0.34;
      final fy = h * 0.50 + math.sin(angle * 2) * h * 0.14;
      canvas.drawCircle(
        Offset(fx, fy),
        3.2,
        Paint()..color = const Color(0xFFFBBF24).withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant AnimalPainter old) =>
      old.companionId != companionId ||
      old.level != level ||
      old.animValue != animValue ||
      old.equippedItems != equippedItems;
}
