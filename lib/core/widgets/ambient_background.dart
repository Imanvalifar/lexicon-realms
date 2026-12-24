import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Ambient twilight sky with slowly drifting glowing particles for menus.
class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key, required this.child, this.accentColor});

  final Widget child;
  final Color? accentColor;

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  late final List<_StarSpec> _stars = _generateStars(70);

  static List<_StarSpec> _generateStars(int count) {
    final rng = math.Random(42);
    return List.generate(
      count,
      (_) => _StarSpec(
        dx: rng.nextDouble(),
        dy: rng.nextDouble(),
        radius: 0.8 + rng.nextDouble() * 2.4,
        speed: 0.2 + rng.nextDouble() * 0.8,
        phase: rng.nextDouble() * math.pi * 2,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accentColor ?? AppColors.primary;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.bgDeep,
            Color.lerp(AppColors.bgSurface, accent.withValues(alpha: 0.35), 0.4)!,
            AppColors.bgDeep,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.7, -0.8),
                  radius: 1.3,
                  colors: [
                    accent.withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                painter: _StarfieldPainter(_stars, _controller.value, accent),
              ),
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}

class _StarSpec {
  const _StarSpec({
    required this.dx,
    required this.dy,
    required this.radius,
    required this.speed,
    required this.phase,
  });

  final double dx;
  final double dy;
  final double radius;
  final double speed;
  final double phase;
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter(this.stars, this.t, this.accent);

  final List<_StarSpec> stars;
  final double t;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final time = t * 2 * math.pi;
    for (final s in stars) {
      final x = ((s.dx + t * 0.04 * s.speed) % 1.0) * size.width;
      final y = ((s.dy - t * 0.06 * s.speed) % 1.0 + 1.0) % 1.0 * size.height;
      final twinkle = (math.sin(time * s.speed + s.phase) + 1) / 2;
      final alpha = 0.18 + 0.55 * twinkle;
      final paint = Paint()
        ..color = Color.lerp(Colors.white, accent, 0.45)!.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), s.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarfieldPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.accent != accent;
}
