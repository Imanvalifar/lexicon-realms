import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/games/shared/game_theme.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:material_ui/material_ui.dart';

/// The player's active customized hero with arcane circle and SVG rig.
class HeroMage extends PositionComponent {
  HeroMage({PlayerProfile? profile, WorldMode worldMode = WorldMode.adult})
    : _rig = LayeredCharacterRig.hero(
        profile ?? PlayerProfile.initial(),
        worldMode: worldMode,
      ),
      super(size: Vector2(168, 216), anchor: Anchor.bottomCenter, priority: 40);

  final LayeredCharacterRig _rig;
  double _time = 0;
  double _castGlow = 0;
  double _hurtFlash = 0;
  double _lunge = 0;

  void cast() {
    _castGlow = 1.0;
    _lunge = 1.0;
  }

  void takeDamage() => _hurtFlash = 1.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _rig.warmUp();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_castGlow > 0) _castGlow = (_castGlow - dt * 1.5).clamp(0.0, 1.0);
    if (_hurtFlash > 0) _hurtFlash = (_hurtFlash - dt * 2.6).clamp(0.0, 1.0);
    if (_lunge > 0) _lunge = (_lunge - dt * 2.4).clamp(0.0, 1.0);
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final cx = w / 2;
    final lungeX = math.sin(_lunge * math.pi) * 22;

    canvas.save();
    canvas.translate(lungeX, 0);

    // Rotating arcane circle under the active hero
    final circleCenter = Offset(cx - lungeX, h - 4);
    canvas.drawOval(
      Rect.fromCenter(center: circleCenter, width: 136, height: 30),
      Paint()
        ..color = GamePalette.cyan.withValues(alpha: 0.28 + _castGlow * 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.save();
    canvas.translate(circleCenter.dx, circleCenter.dy);
    canvas.scale(1, 0.21);
    canvas.rotate(_time * 1.2);
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawCircle(
        Offset(math.cos(a) * 58, math.sin(a) * 58),
        5.5,
        Paint()..color = GamePalette.cyan,
      );
    }
    canvas.restore();

    if (_castGlow > 0) {
      canvas.drawCircle(
        Offset(cx + 34, h * 0.18),
        28 + _castGlow * 28,
        Paint()..color = GamePalette.cyan.withValues(alpha: _castGlow * 0.34),
      );
    }

    _rig.paint(
      canvas,
      Rect.fromLTWH(0, -8, w, h + 2),
      timeSec: _time,
      reactionProgress: _lunge > 0 ? (1 - _lunge).clamp(0.0, 0.99) : 0,
      reactionKind: HeroReaction.cast,
      showPedestal: false,
    );

    if (_hurtFlash > 0) {
      canvas.drawCircle(
        Offset(cx, h * 0.5),
        86,
        Paint()..color = GamePalette.coral.withValues(alpha: _hurtFlash * 0.4),
      );
    }

    canvas.restore();
  }
}
