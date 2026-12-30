import 'package:flame/components.dart';
import 'package:flame/text.dart';
import 'package:material_ui/material_ui.dart';


class FloatingLabel extends PositionComponent {
  FloatingLabel({
    required Vector2 position,
    required this.text,
    required this.color,
    this.fontSize = 36,
    this.duration = 1.15,
  }) : super(
          position: position,
          anchor: Anchor.center,
          priority: 1000,
        );

  final String text;
  final Color color;
  final double fontSize;
  final double duration;

  double _elapsed = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    position.y -= dt * 95 * (1.2 - t);
    scale.setAll(t < 0.15 ? 0.5 + (t / 0.15) * 0.6 : 1.1 - (t - 0.15) * 0.12);
    if (_elapsed >= duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / duration).clamp(0.0, 1.0);
    final alpha = t > 0.65 ? (1 - (t - 0.65) / 0.35).clamp(0.0, 1.0) : 1.0;
    final c = color.withValues(alpha: alpha);
    final strokePaint = TextPaint(
      style: TextStyle(
        color: Colors.black.withValues(alpha: alpha * 0.65),
        fontSize: fontSize,
        fontFamily: 'Fredoka',
        fontFamilyFallback: const ['NotoSansArabic'],
        fontWeight: FontWeight.w700,
      ),
    );
    // Simple drop shadow for legibility
    strokePaint.render(canvas, text, Vector2(2, 2), anchor: Anchor.center);
    TextPaint(
      style: TextStyle(
        color: c,
        fontSize: fontSize,
        fontFamily: 'Fredoka',
        fontFamilyFallback: const ['NotoSansArabic'],
        fontWeight: FontWeight.w700,
      ),
    ).render(canvas, text, Vector2.zero(), anchor: Anchor.center);
  }
}
