import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/text.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:material_ui/material_ui.dart';

import '../spell_forge_game.dart';

class LetterCrystal extends PositionComponent
    with TapCallbacks, HasGameReference<SpellForgeGame> {
  LetterCrystal({
    required Vector2 position,
    required this.char,
    required this.crystalColor,
    required this.homePosition,
  }) : super(
          position: position,
          size: Vector2(92, 102),
          anchor: Anchor.center,
          priority: 30,
        );

  final String char;
  final Color crystalColor;
  final Vector2 homePosition;

  bool isConsumed = false;
  double _time = 0;
  late final TextPaint _paint = TextPaint(
    style: const TextStyle(
      color: Colors.white,
      fontSize: 44,
      fontFamily: 'Fredoka',
      fontWeight: FontWeight.w700,
    ),
  );

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    final bob = math.sin(_time * 2.6 + homePosition.x * 0.02) * 6;
    final targetY = homePosition.y + (isConsumed ? 18 : bob);
    position.y += (targetY - position.y) * (dt * 14).clamp(0.0, 1.0);
    // Smoothly fly to socket position when consumed
    if (isConsumed) {
      position.x += (homePosition.x - position.x) * (dt * 10).clamp(0.0, 1.0);
    } else {
      position.x += (homePosition.x - position.x) * (dt * 12).clamp(0.0, 1.0);
    }
  }

  void snapToSocket(Vector2 socketCenter) {
    position.setFrom(socketCenter);
    homePosition.setFrom(socketCenter);
  }

  void resetHome(Vector2 newHome) {
    homePosition.setFrom(newHome);
    isConsumed = false;
  }

  @override
  bool containsLocalPoint(Vector2 point) {
    if (isConsumed) return false;
    return super.containsLocalPoint(point);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isConsumed) return;
    if (game.sessionBloc.state.phase != SessionPhase.playing) return;
    game.onCrystalTapped(this);
  }

  @override
  void render(Canvas canvas) {
    if (isConsumed) return;
    if (game.guideFor(char)) {
      canvas.drawCircle(Offset(size.x / 2, size.y / 2), size.x * 0.54, _guide);
    }
    canvas.drawPicture(_face ??= _recordFace());
  }

  final _guide = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5
    ..color = const Color(0xFFFFED8D);
  ui.Picture? _face;

  // The crystal only moves. Record its facets, shading and glyph once.
  ui.Picture _recordFace() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final w = size.x;
    final h = size.y;
    const alpha = 1.0;
    final center = Offset(w / 2, h / 2);

    // Faceted hexagonal gem silhouette
    final gem = Path()
      ..moveTo(w * 0.28, h * 0.06)
      ..lineTo(w * 0.72, h * 0.06)
      ..lineTo(w * 0.96, h * 0.42)
      ..lineTo(w * 0.72, h * 0.94)
      ..lineTo(w * 0.28, h * 0.94)
      ..lineTo(w * 0.04, h * 0.42)
      ..close();

    // Glow behind gem
    canvas.drawCircle(center, w * 0.56, Paint()..color = crystalColor.withValues(alpha: 0.2 * alpha));

    canvas.drawPath(
      gem,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(crystalColor, Colors.white, 0.35)!.withValues(alpha: alpha),
            crystalColor.withValues(alpha: alpha),
            Color.lerp(crystalColor, Colors.black, 0.3)!.withValues(alpha: alpha),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // Inner facet lines
    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: 0.35 * alpha);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.28, h * 0.06)
        ..lineTo(w * 0.38, h * 0.42)
        ..lineTo(w * 0.28, h * 0.94)
        ..moveTo(w * 0.72, h * 0.06)
        ..lineTo(w * 0.62, h * 0.42)
        ..lineTo(w * 0.72, h * 0.94),
      facetPaint,
    );

    canvas.drawPath(
      gem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white.withValues(alpha: 0.6 * alpha),
    );

    _paint.render(canvas, char.toUpperCase(), Vector2(w / 2, h / 2 + 2), anchor: Anchor.center);
    return recorder.endRecording();
  }

  @override
  void onRemove() {
    _face?.dispose();
    _face = null;
    super.onRemove();
  }
}
