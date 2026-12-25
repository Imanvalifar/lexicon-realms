import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Full-bleed fantasy sanctuary backdrop that recolors smoothly to match the
/// active hero's element. Draws moonlight, castle spires (or meadow hills for
/// children), rotating arcane rings and rising light motes.
class HeroSanctuaryScene extends StatelessWidget {
  const HeroSanctuaryScene({
    super.key,
    required this.accentColor,
    required this.secondaryColor,
    required this.isDark,
  });

  final Color accentColor;
  final Color secondaryColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: accentColor),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, accent, _) {
        return TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: secondaryColor),
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOutCubic,
          builder: (context, secondary, _) {
            return _SanctuaryAnimator(
              accent: accent ?? accentColor,
              secondary: secondary ?? secondaryColor,
              isDark: isDark,
            );
          },
        );
      },
    );
  }
}

class _SanctuaryAnimator extends StatefulWidget {
  const _SanctuaryAnimator({
    required this.accent,
    required this.secondary,
    required this.isDark,
  });

  final Color accent;
  final Color secondary;
  final bool isDark;

  @override
  State<_SanctuaryAnimator> createState() => _SanctuaryAnimatorState();
}

class _SanctuaryAnimatorState extends State<_SanctuaryAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  final Stopwatch _clock = Stopwatch()..start();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          painter: _SanctuaryPainter(
            timeSec: _clock.elapsedMilliseconds / 1000.0,
            accent: widget.accent,
            secondary: widget.secondary,
            isDark: widget.isDark,
          ),
        ),
      ),
    );
  }
}

class _SanctuaryPainter extends CustomPainter {
  const _SanctuaryPainter({
    required this.timeSec,
    required this.accent,
    required this.secondary,
    required this.isDark,
  });

  final double timeSec;
  final Color accent;
  final Color secondary;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Sky / atmosphere gradient tinted by hero element
    final skyRect = Offset.zero & size;
    final skyColors = isDark
        ? [
            const Color(0xFF070B18),
            Color.lerp(const Color(0xFF101A38), accent, 0.20)!,
            Color.lerp(const Color(0xFF1B1740), accent, 0.28)!,
          ]
        : [
            Color.lerp(const Color(0xFFBEE9FF), accent, 0.14)!,
            Color.lerp(const Color(0xFFE6F7FF), secondary, 0.12)!,
            const Color(0xFFEAFBE7),
          ];
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = LinearGradient(
          colors: skyColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(skyRect),
    );

    // Moon (adult) or sun (children) with layered soft glow
    final moonCenter = Offset(w * 0.80, h * 0.15);
    final moonR = math.min(w, h) * 0.065;
    final moonColor = isDark
        ? const Color(0xFFFEF3C7)
        : const Color(0xFFFFF7C2);
    for (final mult in const [4.2, 2.6, 1.7]) {
      canvas.drawCircle(
        moonCenter,
        moonR * mult,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  moonColor.withValues(alpha: isDark ? 0.10 : 0.18),
                  moonColor.withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCircle(center: moonCenter, radius: moonR * mult),
              ),
      );
    }
    canvas.drawCircle(
      moonCenter,
      moonR,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white, moonColor],
          center: const Alignment(-0.3, -0.3),
        ).createShader(Rect.fromCircle(center: moonCenter, radius: moonR)),
    );

    // Twinkling stars / pollen motes
    final paint = Paint();
    for (var i = 0; i < 42; i++) {
      final fx = ((i * 73) % 101) / 101.0;
      final fy = ((i * 37) % 67) / 67.0;
      final twinkle =
          0.35 + 0.65 * ((math.sin(timeSec * 1.7 + i * 1.3) + 1) / 2);
      final y =
          ((fy * 0.65 - timeSec * 0.004 * (1 + i % 3)) % 0.68 + 0.68) % 0.68;
      final x = (fx + math.sin(timeSec * 0.5 + i) * 0.008) * w;
      paint.color = (i.isEven ? Colors.white : secondary).withValues(
        alpha: (isDark ? 0.55 : 0.4) * twinkle,
      );
      canvas.drawCircle(Offset(x, y * h), (0.9 + (i % 3) * 0.6), paint);
    }

    // Central portal glow & slowly rotating rune circles behind the hero
    final portalCenter = Offset(w * 0.5, h * 0.43);
    final portalR = math.min(w * 0.44, h * 0.29);
    canvas.drawCircle(
      portalCenter,
      portalR * 1.25,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                accent.withValues(alpha: isDark ? 0.26 : 0.18),
                accent.withValues(alpha: 0.08),
                Colors.transparent,
              ],
              stops: const [0.0, 0.55, 1.0],
            ).createShader(
              Rect.fromCircle(center: portalCenter, radius: portalR * 1.25),
            ),
    );

    canvas.save();
    canvas.translate(portalCenter.dx, portalCenter.dy);
    canvas.drawCircle(
      Offset.zero,
      portalR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = secondary.withValues(alpha: isDark ? 0.20 : 0.22),
    );
    canvas.drawCircle(
      Offset.zero,
      portalR * 0.88,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = accent.withValues(alpha: 0.16),
    );
    for (var i = 0; i < 36; i++) {
      final a = (i / 36) * math.pi * 2 + timeSec * 0.05;
      final r1 = portalR * (i % 3 == 0 ? 0.94 : 0.97);
      final r2 = portalR * 1.03;
      canvas.drawLine(
        Offset(math.cos(a) * r1, math.sin(a) * r1),
        Offset(math.cos(a) * r2, math.sin(a) * r2),
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = secondary.withValues(alpha: isDark ? 0.24 : 0.26),
      );
    }
    canvas.restore();

    if (isDark) {
      _paintCitadelSkyline(canvas, size);
    } else {
      _paintMeadowHills(canvas, size);
    }

    // Soft ground mist vignette at the bottom for UI legibility
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.68, w, h * 0.32),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            (isDark ? const Color(0xFF070B18) : const Color(0xFFDDF3FF))
                .withValues(alpha: 0.85),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(0, h * 0.68, w, h * 0.32)),
    );
  }

  void _paintCitadelSkyline(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final baseY = h * 0.84;

    // Distant wall silhouette
    final wallPath = Path()..moveTo(0, baseY);
    for (var x = 0.0; x <= w + 20; x += 22) {
      final notch = (x / 22).floor().isEven ? 0.0 : 8.0;
      wallPath.lineTo(x, baseY - 18 - notch);
    }
    wallPath
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      wallPath,
      Paint()..color = const Color(0xFF0D142A).withValues(alpha: 0.85),
    );

    // Castle towers & spires at varied positions
    final towers = [
      (0.04, 0.11, 0.16),
      (0.16, 0.075, 0.23),
      (0.29, 0.10, 0.13),
      (0.70, 0.10, 0.14),
      (0.83, 0.075, 0.25),
      (0.94, 0.11, 0.17),
    ];
    for (final (fx, fw, fh) in towers) {
      final tw = w * fw;
      final left = w * fx - tw / 2;
      final top = baseY - h * fh - 18;
      final bodyPaint = Paint()
        ..color = const Color(0xFF111A34).withValues(alpha: 0.92);
      canvas.drawRect(Rect.fromLTWH(left, top, tw, h), bodyPaint);
      // Spire roof
      final roof = Path()
        ..moveTo(left - tw * 0.16, top + 2)
        ..lineTo(left + tw / 2, top - tw * 1.15)
        ..lineTo(left + tw * 1.16, top + 2)
        ..close();
      canvas.drawPath(roof, Paint()..color = const Color(0xFF0A1024));

      // Glowing slit windows
      for (var wy = top + 18; wy < baseY - 12; wy += 26) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(left + tw / 2, wy),
              width: 4,
              height: 11,
            ),
            const Radius.circular(2),
          ),
          Paint()..color = secondary.withValues(alpha: 0.22),
        );
      }
    }
  }

  void _paintMeadowHills(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    for (final (dy, col) in [
      (0.78, const Color(0xFFBBF7D0)),
      (0.83, const Color(0xFF86EFAC)),
      (0.88, const Color(0xFF4ADE80)),
    ]) {
      final path = Path()
        ..moveTo(0, h * dy)
        ..quadraticBezierTo(w * 0.25, h * (dy - 0.06), w * 0.5, h * dy)
        ..quadraticBezierTo(w * 0.75, h * (dy + 0.04), w, h * (dy - 0.02))
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();
      canvas.drawPath(path, Paint()..color = col.withValues(alpha: 0.55));
    }
  }

  @override
  bool shouldRepaint(covariant _SanctuaryPainter old) =>
      old.timeSec != timeSec ||
      old.accent != accent ||
      old.secondary != secondary ||
      old.isDark != isDark;
}
