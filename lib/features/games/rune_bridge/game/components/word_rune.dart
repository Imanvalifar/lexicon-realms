
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/text.dart';
import 'package:lexicon_realms/features/session/presentation/bloc/game_session_state.dart';
import 'package:material_ui/material_ui.dart';

import '../rune_bridge_game.dart';

class WordRune extends PositionComponent
    with TapCallbacks, HasGameReference<RuneBridgeGame> {
  WordRune({
    required Vector2 position,
    required this.word,
    required this.fontSize,
  }) : super(
          position: position,
          anchor: Anchor.center,
          priority: 40,
        );

  final String word;
  final double fontSize;

  static double measureTileWidth(String text, double fontSize) {
    final tp = TextPaint(
      style: TextStyle(
        color: const Color(0xFFFFFFFF),
        fontSize: fontSize,
        fontFamily: 'Fredoka',
        fontWeight: FontWeight.w600,
      ),
    ).toTextPainter(text);
    final width = (tp.width + 34).clamp(74.0, 480.0);
    tp.dispose();
    return width;
  }

  static const double tileHeight = 62;

  bool isPlaced = false;
  bool falling = false;
  double fallVelocity = 0;
  int bankOrder = 0;

  Vector2 bankHome = Vector2.zero();
  Vector2 targetPosition = Vector2.zero();
  double bankScale = 1.0;

  late final TextPaint _paint = TextPaint(
    style: TextStyle(
      color: Colors.white,
      fontSize: fontSize,
      fontFamily: 'Fredoka',
      fontWeight: FontWeight.w600,
    ),
  );

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(measureTileWidth(word, fontSize), tileHeight);
    targetPosition.setFrom(position);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (falling) {
      fallVelocity += 1100 * dt;
      position.y += fallVelocity * dt;
      position.x += (bankOrder.isEven ? -1 : 1) * 40 * dt;
      return;
    }
    final t = (dt * 18).clamp(0.0, 1.0);
    position.x += (targetPosition.x - position.x) * t;
    position.y += (targetPosition.y - position.y) * t;
  }

  void startFalling() {
    falling = true;
    fallVelocity = 40;
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (game.sessionBloc.state.phase != SessionPhase.playing || falling) return;
    game.onRuneTapped(this);
  }

  ui.Picture? _face;
  (bool, bool, bool)? _style;

  @override
  void render(Canvas canvas) {
    final guided = !isPlaced && game.guideFor(word);
    final style = (isPlaced, game.bridgeConfirmed, guided);
    if (_face == null || _style != style) {
      _face?.dispose();
      _style = style;
      final recorder = ui.PictureRecorder();
      _drawFace(Canvas(recorder), guided);
      _face = recorder.endRecording();
    }
    canvas.drawPicture(_face!);
  }

  @override
  void onRemove() {
    _face?.dispose();
    _face = null;
    super.onRemove();
  }

  void _drawFace(Canvas canvas, bool guided) {
    final w = size.x;
    const h = tileHeight;
    final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(15));
    final lip = RRect.fromRectAndRadius(Rect.fromLTWH(0, 5, w, h), const Radius.circular(15));

    final topColor = isPlaced
        ? (game.bridgeConfirmed ? const Color(0xFF10B981) : const Color(0xFF0284C7))
        : const Color(0xFF3730A3);
    final bottomColor = isPlaced
        ? (game.bridgeConfirmed ? const Color(0xFF047857) : const Color(0xFF075985))
        : const Color(0xFF1E1B4B);

    canvas.drawRRect(lip, Paint()..color = const Color(0xFF0F0A2A).withValues(alpha: 0.8));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          colors: [topColor, bottomColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rrect.outerRect),
    );
    canvas.drawRRect(
      rrect.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = isPlaced ? const Color(0xFF7DD3FC).withValues(alpha: 0.85) : Colors.white.withValues(alpha: 0.28),
    );

    if (guided) {
      canvas.drawRRect(rrect, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = const Color(0xFFFFED8D));
    }

    // Subtle rune notch on left
    canvas.drawCircle(
      const Offset(13, h / 2),
      2.5,
      Paint()..color = const Color(0xFF7DD3FC).withValues(alpha: 0.7),
    );

    _paint.render(canvas, word, Vector2(w / 2 + 3, h / 2 + 1), anchor: Anchor.center);
  }
}
