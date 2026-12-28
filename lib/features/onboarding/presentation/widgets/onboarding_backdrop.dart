import 'dart:math' as math;

import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:material_ui/material_ui.dart';

/// Slow, GPU-friendly animated backdrop for the start flow: drifting light
/// orbs, twinkling stars and a pair of aurora ribbons. It paints with simple
/// gradients and paths (no blur filters) so it stays smooth on low-end phones
/// and software-rendered web.
class OnboardingBackdrop extends StatefulWidget {
  const OnboardingBackdrop({super.key});

  @override
  State<OnboardingBackdrop> createState() => _OnboardingBackdropState();
}

class _OnboardingBackdropState extends State<OnboardingBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 26),
  );
  bool _allowMotion = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.maybeOf(context);
    _allowMotion =
        media?.disableAnimations != true && media?.accessibleNavigation != true;
    if (_allowMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
      _controller.value = 0.18;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: palette.backgroundGradient),
        child: CustomPaint(
          painter: _BackdropPainter(palette: palette, animation: _controller),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter({required this.palette, required this.animation})
    : super(repaint: animation);

  final WorldPalette palette;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * math.pi * 2;
    final shortest = math.min(size.width, size.height);
    final longest = math.max(size.width, size.height);

    // Three soft light orbs drifting on independent sine waves.
    _orb(
      canvas,
      Offset(
        size.width * (0.10 + 0.045 * math.sin(t)),
        size.height * (0.20 + 0.035 * math.cos(t)),
      ),
      longest * 0.52,
      palette.primary.withValues(alpha: palette.isDark ? 0.30 : 0.22),
    );
    _orb(
      canvas,
      Offset(
        size.width * (0.90 + 0.035 * math.cos(t * 0.8)),
        size.height * (0.76 + 0.04 * math.sin(t * 0.8)),
      ),
      longest * 0.58,
      palette.accent.withValues(alpha: palette.isDark ? 0.22 : 0.18),
    );
    _orb(
      canvas,
      Offset(
        size.width * (0.56 + 0.05 * math.sin(t * 0.6 + 1.4)),
        size.height * (0.06 + 0.03 * math.cos(t * 0.6)),
      ),
      shortest * 0.75,
      palette.gold.withValues(alpha: palette.isDark ? 0.12 : 0.16),
    );

    // Flowing aurora ribbons.
    for (var i = 0; i < 3; i++) {
      final phase = t * (i.isEven ? 1 : -0.7) + i * 1.7;
      final y = size.height * (0.26 + i * 0.22) + math.sin(phase) * 26;
      final path = Path()
        ..moveTo(-size.width * 0.1, y)
        ..cubicTo(
          size.width * 0.28,
          y - 70 + math.cos(phase) * 28,
          size.width * 0.62,
          y + 84 + math.sin(phase) * 30,
          size.width * 1.1,
          y - 24,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..color = (i.isEven ? palette.accent : palette.primary).withValues(
            alpha: palette.isDark ? 0.14 : 0.11,
          ),
      );
    }

    // Twinkling stars. Deterministic positions keep the layout stable.
    final starPaint = Paint();
    final baseStar = palette.isDark ? Colors.white : palette.primary;
    for (var i = 0; i < 38; i++) {
      final fx = ((i * 73 + 17) % 101) / 101;
      final fy = ((i * 37 + 11) % 97) / 97;
      final twinkle =
          0.55 + 0.45 * math.sin(t * (0.7 + (i % 5) * 0.18) + i * 1.3);
      final radius = 1.0 + (i % 4) * 0.42;
      final alpha = (palette.isDark ? 0.48 : 0.28) * twinkle;
      starPaint.color = baseStar.withValues(alpha: alpha.clamp(0.05, 0.7));
      final center = Offset(fx * size.width, fy * size.height);
      canvas.drawCircle(center, radius, starPaint);
      if (i % 9 == 0) {
        // A tiny four-point sparkle on a few brighter stars.
        final sparkle = Paint()
          ..color = palette.gold.withValues(alpha: (alpha + 0.12).clamp(0, 0.8))
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round;
        final r = radius * 3.2;
        canvas.drawLine(
          center.translate(-r, 0),
          center.translate(r, 0),
          sparkle,
        );
        canvas.drawLine(
          center.translate(0, -r),
          center.translate(0, r),
          sparkle,
        );
      }
    }

    // Gentle vignette so content cards pop from the background.
    if (palette.isDark) {
      final vignette = Paint()
        ..shader = RadialGradient(
          colors: [Colors.transparent, Colors.black.withValues(alpha: 0.34)],
          stops: const [0.55, 1],
        ).createShader(Offset.zero & size);
      canvas.drawRect(Offset.zero & size, vignette);
    }
  }

  void _orb(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.palette != palette;
}
