import 'dart:math' as math;

import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:material_ui/material_ui.dart';

/// Renders a richly detailed, animated Knight figure with tier evolution (1-4)
/// and visibly equipped Armory items (weapon, shield/tome, cloak/wings).
class KnightPainter extends CustomPainter {
  const KnightPainter({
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
    final bob = math.sin(t) * (h * 0.018);
    final tier = CompanionSpec.tierForLevel(level);

    final weaponId = equippedItems[CompanionItemSlot.weaponOrToy.storageKey];
    final shieldId = equippedItems[CompanionItemSlot.shieldOrBadge.storageKey];
    final cloakId = equippedItems[CompanionItemSlot.cloakOrAura.storageKey];

    // 1. Ground shadow & arcane rune circle (Tier 2+)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, h * 0.92), width: w * 0.54, height: h * 0.09),
      Paint()..color = Colors.black.withValues(alpha: 0.32),
    );

    if (tier >= 2) {
      final auraColor = cloakId == 'armory_celestial_wings'
          ? const Color(0xFF38BDF8)
          : secondaryColor;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * 0.90), width: w * 0.64, height: h * 0.12),
        Paint()
          ..color = auraColor.withValues(alpha: 0.28 + tier * 0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    canvas.save();
    canvas.translate(0, bob);

    // 2. Celestial Wings or Sovereign Cloak behind the knight
    if (cloakId == 'armory_celestial_wings' || tier >= 4) {
      _drawWings(canvas, cx, h, t, cloakId == 'armory_celestial_wings');
    }
    _drawCape(canvas, cx, w, h, t, cloakId);

    // 3. Legs & Greaves
    final legPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF475569), Color(0xFF1E293B)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(cx - w * 0.18, h * 0.65, w * 0.36, h * 0.25));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - w * 0.14, h * 0.66, w * 0.10, h * 0.22),
        const Radius.circular(6),
      ),
      legPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.04, h * 0.66, w * 0.10, h * 0.22),
        const Radius.circular(6),
      ),
      legPaint,
    );

    // 4. Armored Torso & Breastplate
    final torsoRect = Rect.fromCenter(
      center: Offset(cx, h * 0.54),
      width: w * 0.34,
      height: h * 0.28,
    );
    final armorColors = companionId == 'knight_kael'
        ? [const Color(0xFF1E293B), const Color(0xFF064E3B)]
        : companionId == 'knight_lyra'
            ? [const Color(0xFF4338CA), const Color(0xFF1E1B4B)]
            : [const Color(0xFF94A3B8), const Color(0xFF334155)];

    final torsoPath = Path()
      ..moveTo(torsoRect.left, torsoRect.top + 8)
      ..quadraticBezierTo(cx, torsoRect.top - 6, torsoRect.right, torsoRect.top + 8)
      ..lineTo(torsoRect.right - w * 0.04, torsoRect.bottom)
      ..lineTo(torsoRect.left + w * 0.04, torsoRect.bottom)
      ..close();

    canvas.drawPath(
      torsoPath,
      Paint()
        ..shader = LinearGradient(
          colors: armorColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(torsoRect),
    );
    canvas.drawPath(
      torsoPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tier >= 2 ? 2.4 : 1.5
        ..color = tier >= 2 ? secondaryColor : Colors.white.withValues(alpha: 0.4),
    );

    // Chest emblem
    canvas.drawCircle(
      Offset(cx, h * 0.52),
      w * 0.045,
      Paint()..color = secondaryColor.withValues(alpha: 0.9),
    );
    canvas.drawCircle(
      Offset(cx, h * 0.52),
      w * 0.025,
      Paint()..color = primaryColor,
    );

    // 5. Pauldrons (Shoulder Armor) - bigger on higher tiers
    final pauldronR = w * (0.085 + tier * 0.008);
    for (final dir in [-1.0, 1.0]) {
      final pCenter = Offset(cx + dir * w * 0.19, h * 0.44);
      canvas.drawCircle(
        pCenter,
        pauldronR,
        Paint()
          ..shader = RadialGradient(
            colors: [Colors.white.withValues(alpha: 0.7), primaryColor, const Color(0xFF1E293B)],
            center: const Alignment(-0.3, -0.4),
          ).createShader(Rect.fromCircle(center: pCenter, radius: pauldronR)),
      );
      canvas.drawCircle(
        pCenter,
        pauldronR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = secondaryColor,
      );
    }

    // 6. Helm / Head
    _drawHead(canvas, cx, w, h, tier);

    // 7. Weapon (Right side)
    _drawWeapon(canvas, cx, w, h, t, weaponId);

    // 8. Shield or Runed Grimoire (Left side)
    _drawShieldOrTome(canvas, cx, w, h, t, shieldId);

    // 9. Tier 3+ Floating Sparkles
    if (tier >= 3) {
      for (var i = 0; i < 4; i++) {
        final angle = t + i * (math.pi / 2);
        final sx = cx + math.cos(angle) * w * 0.34;
        final sy = h * 0.48 + math.sin(angle * 2) * h * 0.12;
        canvas.drawCircle(
          Offset(sx, sy),
          2.6,
          Paint()..color = secondaryColor.withValues(alpha: 0.85),
        );
      }
    }

    canvas.restore();
  }

  void _drawCape(Canvas canvas, double cx, double w, double h, double t, String? cloakId) {
    final sway = math.sin(t) * w * 0.03;
    final capeColor = cloakId == 'armory_royal_cloak'
        ? const Color(0xFFDC2626)
        : primaryColor.withValues(alpha: 0.85);
    final cape = Path()
      ..moveTo(cx - w * 0.14, h * 0.42)
      ..lineTo(cx + w * 0.14, h * 0.42)
      ..quadraticBezierTo(cx + w * 0.25 + sway, h * 0.68, cx + w * 0.22 + sway, h * 0.84)
      ..lineTo(cx - w * 0.22 + sway, h * 0.84)
      ..quadraticBezierTo(cx - w * 0.25 + sway, h * 0.68, cx - w * 0.14, h * 0.42)
      ..close();
    canvas.drawPath(
      cape,
      Paint()
        ..shader = LinearGradient(
          colors: [capeColor, const Color(0xFF0F172A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(cx - w * 0.25, h * 0.42, w * 0.5, h * 0.45)),
    );
  }

  void _drawWings(Canvas canvas, double cx, double h, double t, bool celestial) {
    final flap = math.sin(t) * 5;
    final wingColor = celestial ? const Color(0xFF38BDF8) : secondaryColor;
    for (final dir in [-1.0, 1.0]) {
      final wing = Path()
        ..moveTo(cx + dir * 14, h * 0.46)
        ..quadraticBezierTo(cx + dir * 75, h * 0.22 + flap, cx + dir * 82, h * 0.42 + flap)
        ..quadraticBezierTo(cx + dir * 58, h * 0.56, cx + dir * 14, h * 0.56)
        ..close();
      canvas.drawPath(
        wing,
        Paint()..color = wingColor.withValues(alpha: 0.35),
      );
      canvas.drawPath(
        wing,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = wingColor.withValues(alpha: 0.8),
      );
    }
  }

  void _drawHead(Canvas canvas, double cx, double w, double h, int tier) {
    final headCenter = Offset(cx, h * 0.28);
    final headR = w * 0.135;

    if (companionId == 'knight_kael') {
      // Hooded shadow cowl
      final hood = Path()
        ..moveTo(cx - headR * 1.15, h * 0.37)
        ..quadraticBezierTo(cx - headR * 1.1, h * 0.12, cx, h * 0.11)
        ..quadraticBezierTo(cx + headR * 1.1, h * 0.12, cx + headR * 1.15, h * 0.37)
        ..close();
      canvas.drawPath(hood, Paint()..color = const Color(0xFF0F172A));
      canvas.drawPath(
        hood,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = primaryColor,
      );
      // Glowing emerald eyes
      canvas.drawCircle(Offset(cx - headR * 0.36, h * 0.28), 3.2, Paint()..color = const Color(0xFF34D399));
      canvas.drawCircle(Offset(cx + headR * 0.36, h * 0.28), 3.2, Paint()..color = const Color(0xFF34D399));
      return;
    }

    // Helm / Plume
    if (tier >= 2 || companionId == 'knight_aldric') {
      final plume = Path()
        ..moveTo(cx - 5, h * 0.14)
        ..quadraticBezierTo(cx + 18, h * 0.03, cx + 26, h * 0.15)
        ..quadraticBezierTo(cx + 10, h * 0.17, cx - 2, h * 0.17)
        ..close();
      canvas.drawPath(plume, Paint()..color = secondaryColor);
    }

    canvas.drawCircle(
      headCenter,
      headR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.8),
            companionId == 'knight_lyra' ? const Color(0xFF6366F1) : const Color(0xFF94A3B8),
            const Color(0xFF334155),
          ],
          center: const Alignment(-0.3, -0.4),
        ).createShader(Rect.fromCircle(center: headCenter, radius: headR)),
    );

    // Visor slit with glowing eyes
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.285), width: headR * 1.45, height: headR * 0.42),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(Offset(cx - headR * 0.32, h * 0.285), 2.8, Paint()..color = const Color(0xFF38BDF8));
    canvas.drawCircle(Offset(cx + headR * 0.32, h * 0.285), 2.8, Paint()..color = const Color(0xFF38BDF8));

    // Crown / Circlet for Tier 3+
    if (tier >= 3) {
      final crown = Path()
        ..moveTo(cx - headR * 0.7, h * 0.17)
        ..lineTo(cx - headR * 0.45, h * 0.10)
        ..lineTo(cx, h * 0.15)
        ..lineTo(cx + headR * 0.45, h * 0.10)
        ..lineTo(cx + headR * 0.7, h * 0.17)
        ..close();
      canvas.drawPath(crown, Paint()..color = const Color(0xFFFBBF24));
    }
  }

  void _drawWeapon(Canvas canvas, double cx, double w, double h, double t, String? weaponId) {
    final hand = Offset(cx + w * 0.24, h * 0.56);
    final isSunfire = weaponId == 'armory_sunfire_blade';
    final isHalberd = weaponId == 'armory_astral_lance' || companionId == 'knight_lyra';
    final bladeColor = isSunfire
        ? const Color(0xFFF59E0B)
        : isHalberd
            ? const Color(0xFF38BDF8)
            : const Color(0xFFE2E8F0);

    canvas.save();
    canvas.translate(hand.dx, hand.dy);
    canvas.rotate(0.22 + math.sin(t) * 0.04);

    if (isHalberd) {
      canvas.drawLine(
        Offset(0, h * 0.16),
        Offset(0, -h * 0.30),
        Paint()
          ..color = const Color(0xFF94A3B8)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      final head = Path()
        ..moveTo(0, -h * 0.36)
        ..lineTo(10, -h * 0.26)
        ..lineTo(0, -h * 0.18)
        ..lineTo(-10, -h * 0.26)
        ..close();
      canvas.drawPath(head, Paint()..color = bladeColor);
    } else {
      // Sword blade
      final blade = Path()
        ..moveTo(-4, 0)
        ..lineTo(0, -h * 0.30)
        ..lineTo(4, 0)
        ..close();
      canvas.drawPath(
        blade,
        Paint()
          ..shader = LinearGradient(
            colors: [Colors.white, bladeColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ).createShader(Rect.fromLTWH(-4, -h * 0.30, 8, h * 0.30)),
      );
      // Crossguard
      canvas.drawLine(
        const Offset(-10, 0),
        const Offset(10, 0),
        Paint()
          ..color = secondaryColor
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  void _drawShieldOrTome(Canvas canvas, double cx, double w, double h, double t, String? shieldId) {
    final pos = Offset(cx - w * 0.24, h * 0.56);
    if (shieldId == 'armory_arcane_tome') {
      final floatY = math.cos(t * 1.5) * 4;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(pos.dx, pos.dy - 10 + floatY), width: w * 0.14, height: h * 0.14),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, Paint()..color = const Color(0xFF7C3AED));
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0xFF22D3EE),
      );
      return;
    }

    final shieldColor = shieldId == 'armory_aegis_shield'
        ? const Color(0xFFF59E0B)
        : primaryColor;
    final shield = Path()
      ..moveTo(pos.dx - w * 0.09, pos.dy - h * 0.10)
      ..lineTo(pos.dx + w * 0.09, pos.dy - h * 0.10)
      ..lineTo(pos.dx + w * 0.07, pos.dy + h * 0.05)
      ..lineTo(pos.dx, pos.dy + h * 0.12)
      ..lineTo(pos.dx - w * 0.07, pos.dy + h * 0.05)
      ..close();
    canvas.drawPath(shield, Paint()..color = shieldColor);
    canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(0xFFFDE68A),
    );
  }

  @override
  bool shouldRepaint(covariant KnightPainter old) =>
      old.companionId != companionId ||
      old.level != level ||
      old.animValue != animValue ||
      old.equippedItems != equippedItems;
}
