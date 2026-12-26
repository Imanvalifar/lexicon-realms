import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:material_ui/material_ui.dart';

/// High-performance, allocation-friendly pooled particle burst system.
class ParticlePoolComponent extends Component {
  ParticlePoolComponent() : super(priority: 900);

  static const int _capacity = 360;
  final List<_Particle> _particles = List.generate(_capacity, (_) => _Particle());
  final math.Random _rng = math.Random();
  int _cursor = 0;
  int _active = 0;
  final _paint = Paint();

  void burst(
    Vector2 position, {
    Color color = const Color(0xFFFBBF24),
    Color? secondaryColor,
    int count = 28,
    double speed = 360,
    double gravity = 420,
  }) {
    for (var i = 0; i < count; i++) {
      final p = _particles[_cursor % _capacity];
      _cursor++;
      if (!p.active) _active++;
      final angle = _rng.nextDouble() * math.pi * 2;
      final magnitude = (0.35 + _rng.nextDouble() * 0.65) * speed;
      final life = 0.65 + _rng.nextDouble() * 0.55;
      p
        ..active = true
        ..x = position.x
        ..y = position.y
        ..vx = math.cos(angle) * magnitude
        ..vy = math.sin(angle) * magnitude - 80
        ..life = life
        ..maxLife = life
        ..size = 3 + _rng.nextDouble() * 5
        ..gravity = gravity
        ..color = (secondaryColor != null && _rng.nextBool()) ? secondaryColor : color
        ..square = _rng.nextBool();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_active == 0) return;
    final drag = math.pow(0.985, dt * 60).toDouble();
    for (final p in _particles) {
      if (!p.active) continue;
      p.life -= dt;
      if (p.life <= 0) {
        p.active = false;
        _active--;
        continue;
      }
      p.vy += p.gravity * dt;
      p.vx *= drag;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (_active == 0) return;
    final paint = _paint;
    for (final p in _particles) {
      if (!p.active) continue;
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: alpha);
      final r = p.size * (0.5 + alpha * 0.5);
      if (p.square) {
        canvas.drawRect(Rect.fromCenter(center: Offset(p.x, p.y), width: r * 1.6, height: r * 1.6), paint);
      } else {
        canvas.drawCircle(Offset(p.x, p.y), r, paint);
      }
    }
  }
}

class _Particle {
  bool active = false;
  double x = 0, y = 0, vx = 0, vy = 0, life = 0, maxLife = 1, size = 4, gravity = 400;
  Color color = const Color(0xFFFFFFFF);
  bool square = false;
}
