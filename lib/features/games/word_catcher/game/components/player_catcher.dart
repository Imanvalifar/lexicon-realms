import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/extensions.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:material_ui/material_ui.dart';

import '../word_catcher_game.dart';

/// The active customized hero standing on a magic hover-disc, catching words.
class PlayerCatcher extends PositionComponent
    with HasGameReference<WordCatcherGame>, CollisionCallbacks {
  PlayerCatcher({PlayerProfile? profile, WorldMode worldMode = WorldMode.adult})
    : _rig = LayeredCharacterRig.hero(
        profile ?? PlayerProfile.initial(),
        worldMode: worldMode,
      ),
      super(size: Vector2(190, 174), anchor: Anchor.bottomCenter, priority: 20);

  final LayeredCharacterRig _rig;
  double targetX = 640;
  int keyboardDirection = 0;
  double _time = 0;
  double _happyPulse = 0;
  double _tiltAngle = 0;

  void celebrate() => _happyPulse = 0.65;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _rig.warmUp();
    await add(
      RectangleHitbox(
        size: Vector2(size.x * 0.72, size.y * 0.66),
        position: Vector2(size.x * 0.14, size.y * 0.28),
        collisionType: CollisionType.active,
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_happyPulse > 0) _happyPulse = (_happyPulse - dt).clamp(0.0, 1.0);

    if (keyboardDirection != 0) {
      targetX += keyboardDirection * 760 * dt;
    }
    targetX = targetX.clamp(size.x * 0.5, game.size.x - size.x * 0.5);
    final prevX = position.x;
    final factor = 1 - math.exp(-dt * 18);
    position.x += (targetX - position.x) * factor;
    final vx = dt > 0 ? (position.x - prevX) / dt : 0.0;
    final desiredTilt = (vx / 1500).clamp(-0.14, 0.14);
    _tiltAngle += (desiredTilt - _tiltAngle) * (dt * 14).clamp(0.0, 1.0);
    angle = _tiltAngle;
    position.y = game.layout.groundY + 6 + math.sin(_time * 3.4) * 3.0;
  }

  @override
  void render(Canvas canvas) {
    final cx = size.x / 2;
    final bob = math.sin(_time * 4) * 2;

    // Ground shadow & hover disc beneath the hero's feet
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, size.y - 2), width: 152, height: 20),
      Paint()..color = Colors.black.withValues(alpha: 0.32),
    );
    final discRect = Rect.fromCenter(
      center: Offset(cx, size.y - 14),
      width: 136,
      height: 24,
    );
    canvas.drawOval(discRect, Paint()..color = const Color(0xFF1E3A8A));
    canvas.drawOval(
      discRect.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = Color.lerp(
          const Color(0xFF22D3EE),
          const Color(0xFF34D399),
          _happyPulse,
        )!,
    );

    // Catching energy field around the hero's reach
    final fieldRect = Rect.fromCenter(
      center: Offset(cx, size.y * 0.48 + bob),
      width: 164,
      height: 128,
    );
    canvas.drawArc(
      fieldRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF22D3EE),
          const Color(0xFF10B981),
          _happyPulse,
        )!.withValues(alpha: 0.16 + _happyPulse * 0.25),
    );
    canvas.drawArc(
      fieldRect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF67E8F9).withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    _rig.paint(
      canvas,
      Rect.fromLTWH(8, -2, size.x - 16, size.y - 10),
      timeSec: _time,
      reactionProgress: _happyPulse > 0
          ? (1 - _happyPulse / 0.65).clamp(0.0, 0.99)
          : 0,
      reactionKind: 1,
      showPedestal: false,
    );
  }
}
