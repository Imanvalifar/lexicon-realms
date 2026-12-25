import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/games/shared/components/flame_svg_renderer.dart';

import 'package:lexicon_realms/features/games/shared/game_theme.dart';

/// Vector knight companion who crosses the completed grammar bridge.
class HeroRunner extends PositionComponent {
  HeroRunner() : super(size: Vector2(82, 102), anchor: Anchor.bottomCenter, priority: 60);

  final FlameSvgRenderer _runnerSvg = FlameSvgRenderer(GameSvgAssets.heroRunner);
  bool isWalking = false;
  double _time = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await _runnerSvg.load();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final bob = isWalking ? (math.sin(_time * 22).abs() * 7) : math.sin(_time * 3) * 2;
    final tilt = isWalking ? math.sin(_time * 22) * 0.06 : 0.0;
    final w = size.x;
    final h = size.y;

    // Ground shadow
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h - 2), width: 52, height: 10),
      Paint()..color = const Color(0xFF000000).withValues(alpha: 0.35),
    );

    canvas.save();
    canvas.translate(w / 2, h / 2 - bob);
    canvas.rotate(tilt);
    canvas.translate(-w / 2, -h / 2);

    if (_runnerSvg.isLoaded) {
      _runnerSvg.paint(canvas, Rect.fromLTWH(0, 0, w, h - 4));
      canvas.restore();
      return;
    }

    // Fallback procedural knight for unit tests
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w / 2 - 18, h * 0.32, 36, h * 0.42), const Radius.circular(10)),
      Paint()..color = const Color(0xFF0D9488),
    );
    canvas.drawCircle(Offset(w / 2, h * 0.22), 18, Paint()..color = const Color(0xFFE2E8F0));
    canvas.drawCircle(Offset(w / 2 + 10, h * 0.14), 6, Paint()..color = GamePalette.gold);
    canvas.restore();
  }
}
