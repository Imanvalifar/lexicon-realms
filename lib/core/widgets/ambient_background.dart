import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/world_palette.dart';

/// Ambient background that adapts to the active WorldMode:
/// - Adult World: Deep twilight citadel sky with drifting arcane stars.
/// - Children World: Sunlit meadow sky with floating warm clouds & golden motes.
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
    duration: const Duration(seconds: 24),
  )..repeat();

  late final List<_ParticleSpec> _particles = _generateParticles(56);

  static List<_ParticleSpec> _generateParticles(int count) {
    final rng = math.Random(42);
    return List.generate(
      count,
      (_) => _ParticleSpec(
        dx: rng.nextDouble(),
        dy: rng.nextDouble(),
        radius: 1.0 + rng.nextDouble() * 2.6,
        speed: 0.15 + rng.nextDouble() * 0.65,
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
    final palette = context.worldPalette;
    final accent = widget.accentColor ?? palette.primary;

    return DecoratedBox(
      decoration: BoxDecoration(gradient: palette.backgroundGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.7, -0.8),
                  radius: 1.35,
                  colors: [
                    accent.withValues(alpha: palette.isDark ? 0.22 : 0.14),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => CustomPaint(
                  painter: _AmbientPainter(
                    particles: _particles,
                    t: _controller.value,
                    accent: accent,
                    isDark: palette.isDark,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}

class _ParticleSpec {
  const _ParticleSpec({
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

class _AmbientPainter extends CustomPainter {
  const _AmbientPainter({
    required this.particles,
    required this.t,
    required this.accent,
    required this.isDark,
  });

  final List<_ParticleSpec> particles;
  final double t;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    if (!isDark) {
      // Soft sunlit clouds in Children World
      paint.color = Colors.white.withValues(alpha: 0.45);
      final drift = math.sin(t * math.pi * 2) * 18;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(size.width * 0.2 + drift, size.height * 0.12), width: 160, height: 48),
        paint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(size.width * 0.78 - drift, size.height * 0.2), width: 200, height: 56),
        paint,
      );
    }

    for (var i = 0; i < particles.length; i++) {
      final p = particles[i];
      final y = ((p.dy - t * p.speed) % 1.0 + 1.0) % 1.0 * size.height;
      final x = p.dx * size.width + math.sin(t * math.pi * 2 + p.phase) * 10;
      final twinkle = 0.25 + 0.55 * ((math.sin(t * math.pi * 4 + p.phase) + 1) / 2);

      if (isDark) {
        paint.color = (i.isEven ? Colors.white : accent).withValues(alpha: twinkle);
      } else {
        paint.color = (i % 3 == 0 ? const Color(0xFFF59E0B) : accent)
            .withValues(alpha: twinkle * 0.45);
      }
      canvas.drawCircle(Offset(x, y), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter old) =>
      old.t != t || old.accent != accent || old.isDark != isDark;
}
