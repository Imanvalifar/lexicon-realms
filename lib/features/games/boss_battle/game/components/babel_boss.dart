import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/games/shared/game_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The enemy opponent in Boss Battle. Its suit/armor, stature and aura evolve
/// with [playerLevel] — weak ragged scout at level 1, warlord suit at high level.
class BabelBoss extends PositionComponent {
  BabelBoss({
    double hpRatio = 1.0,
    int playerLevel = 1,
    String? stageId,
    bool children = false,
  }) : this._(
    EnemyScaling.forEncounter(playerLevel, stageId, children: children),
    hpRatio,
  );

  BabelBoss._(this.enemy, this.hpRatio)
    : _rig = LayeredCharacterRig.enemy(enemy),
      super(size: Vector2(230, 260), anchor: Anchor.bottomCenter, priority: 45);

  final EnemyScaling enemy;
  final LayeredCharacterRig _rig;
  double hpRatio;
  double _time = 0;
  double _hitFlash = 0;
  double _recoil = 0;
  double _castPulse = 0;

  bool get isEnraged => hpRatio < 0.5;

  void takeHit() {
    _hitFlash = 1.0;
    _recoil = 1.0;
  }

  void performAttack() => _castPulse = 1.0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _rig.warmUp();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_hitFlash > 0) _hitFlash = (_hitFlash - dt * 3.2).clamp(0.0, 1.0);
    if (_recoil > 0) _recoil = (_recoil - dt * 2.8).clamp(0.0, 1.0);
    if (_castPulse > 0) _castPulse = (_castPulse - dt * 1.6).clamp(0.0, 1.0);
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final cx = w / 2;
    final speed = isEnraged ? 5.0 : 2.2;
    final bob = math.sin(_time * speed) * 5;
    final recoilX = _recoil * 22;
    final accent = Color.lerp(
      enemy.primaryColor,
      GamePalette.coral,
      isEnraged ? 1.0 : 0.2,
    )!;

    canvas.save();
    canvas.translate(recoilX, bob);

    // Ground shadow & aura (stronger enemies project a larger aura)
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - recoilX, h - 2 - bob),
        width: 176 * enemy.sizeScale,
        height: 24,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(cx, h * 0.55),
      (96 + enemy.tier * 12) + _castPulse * 28,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                accent.withValues(
                  alpha:
                      0.22 +
                      (isEnraged ? 0.14 : 0) +
                      _castPulse * 0.2 +
                      enemy.tier * 0.03,
                ),
                accent.withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(cx, h * 0.55), radius: 150),
            ),
    );

    // Orbiting rune shards (appear from Raider tier upward)
    if (enemy.tier >= 2) {
      final count = enemy.tier >= 3 ? 3 : 2;
      for (var i = 0; i < count; i++) {
        final angle =
            _time * (isEnraged ? 2.4 : 1.2) + i * (2 * math.pi / count);
        final ox = cx + math.cos(angle) * 96;
        final oy = h * 0.44 + math.sin(angle) * 44;
        canvas.save();
        canvas.translate(ox, oy);
        canvas.rotate(angle);
        final shard = Path()
          ..moveTo(0, -11)
          ..lineTo(7, 0)
          ..lineTo(0, 11)
          ..lineTo(-7, 0)
          ..close();
        canvas.drawPath(shard, Paint()..color = accent);
        canvas.restore();
      }
    }

    // Layered enemy suit & weapon, scaled by progression tier around the feet
    final drawW = w * enemy.sizeScale;
    final drawH = h * enemy.sizeScale;
    _rig.paint(
      canvas,
      Rect.fromLTWH((w - drawW) / 2, h - drawH - 6, drawW, drawH),
      timeSec: _time,
      reactionProgress: _castPulse > 0
          ? (1 - _castPulse).clamp(0.0, 0.99)
          : (_recoil > 0 ? (1 - _recoil).clamp(0.0, 0.99) : 0),
      reactionKind: _recoil > 0 ? HeroReaction.hop : HeroReaction.cast,
      showPedestal: false,
    );

    if (_castPulse > 0) {
      canvas.drawCircle(
        Offset(cx - 82, h * 0.42),
        24 + _castPulse * 20,
        Paint()..color = GamePalette.coral.withValues(alpha: _castPulse * 0.85),
      );
    }

    if (_hitFlash > 0) {
      canvas.drawCircle(
        Offset(cx, h * 0.5),
        100,
        Paint()..color = Colors.white.withValues(alpha: _hitFlash * 0.32),
      );
    }

    canvas.restore();
  }
}
