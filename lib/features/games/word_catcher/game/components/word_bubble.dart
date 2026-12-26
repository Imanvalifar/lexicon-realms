import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/text.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:material_ui/material_ui.dart';

import '../word_catcher_game.dart';
import 'player_catcher.dart';

class WordBubble extends PositionComponent
    with HasGameReference<WordCatcherGame>, CollisionCallbacks, TapCallbacks {
  WordBubble({
    required Vector2 position,
    required this.word,
    required this.baseFallSpeed,
    required this.tint,
  }) : super(
          position: position,
          anchor: Anchor.center,
          priority: 30,
        );

  final String word;
  final double baseFallSpeed;
  final Color tint;

  late double _width;
  late final TextPaint _textPaint;
  late double _fontSize;

  double _time = 0;
  double _spawnAnim = 0;
  late double _phase;
  late double _startX;
  bool isCaught = false;
  bool missedBottom = false;
  bool _isHinted = false;

  void markHinted() => _isHinted = true;

  static const double bubbleHeight = 86;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _phase = position.x % 6.28;
    _startX = position.x;
    _fontSize = word.length > 11 ? 24.0 : (word.length > 8 ? 28.0 : 32.0);
    _textPaint = TextPaint(
      style: TextStyle(
        color: Colors.white,
        fontSize: _fontSize,
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w700,
      ),
    );
    final measured = _textPaint.toTextPainter(word).width;
    final maxBubbleW = game.layout.isPortrait ? 210.0 : 280.0;
    _width = (measured + 64).clamp(148.0, maxBubbleW);
    size = Vector2(_width, bubbleHeight);
    scale.setAll(0.4);

    await add(
      RectangleHitbox(
        size: size * 0.88,
        position: (size * 0.06),
        collisionType: CollisionType.passive,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isCaught || missedBottom) return;
    if (game.sessionBloc.state.phase != SessionPhase.playing) return;
    _time += dt;
    if (_spawnAnim < 1.0) {
      _spawnAnim = (_spawnAnim + dt * 4.5).clamp(0.0, 1.0);
      final pop = 0.4 + 0.6 * math.sin(_spawnAnim * math.pi * 0.5);
      scale.setAll(pop);
    }
    final speedMult = game.sessionBloc.state.difficulty.speedMultiplier;
    position.y += baseFallSpeed * speedMult * dt;
    final sway = math.sin(_time * 1.8 + _phase) * 14;
    position.x = (_startX + sway).clamp(_width / 2 + 16, game.size.x - _width / 2 - 16);

    if (position.y - bubbleHeight / 2 > game.size.y + 20) {
      missedBottom = true;
      game.handleBubbleMissed(this);
      removeFromParent();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isCaught || missedBottom) return;
    if (game.sessionBloc.state.phase != SessionPhase.playing) return;
    // Directing the skiff smoothly to the tapped lane feels responsive while
    // keeping physical catching intact.
    game.player.targetX = position.x;
    if ((game.player.position.x - position.x).abs() < 80 &&
        (game.player.position.y - position.y).abs() < 150) {
      isCaught = true;
      game.handleBubbleCaught(this);
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollisionStart(intersectionPoints, other);
    if (isCaught || other is! PlayerCatcher) return;
    isCaught = true;
    game.handleBubbleCaught(this);
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(h / 2));

    // Outer soft glow (golden pulse when hinted)
    final glowColor = _isHinted ? const Color(0xFFFBBF24) : tint;
    final glowAlpha = _isHinted ? (0.35 + 0.25 * math.sin(_time * 6)) : 0.20;
    canvas.drawRRect(
      rrect.inflate(_isHinted ? 12 : 8),
      Paint()..color = glowColor.withValues(alpha: glowAlpha),
    );
    // Orb body gradient
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            Color.lerp(tint, Colors.white, 0.22)!,
            tint,
            Color.lerp(tint, Colors.black, 0.28)!,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rrect.outerRect),
    );
    // Crisp border
    canvas.drawRRect(
      rrect.deflate(1.2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = Colors.white.withValues(alpha: 0.65),
    );
    // Glass highlight capsule
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, 8, w * 0.46, h * 0.24),
        const Radius.circular(20),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.22),
    );

    // Word text
    _textPaint.render(canvas, word, Vector2(w / 2, h / 2 + 2), anchor: Anchor.center);
  }
}
