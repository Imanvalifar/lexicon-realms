import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/games/shared/components/layered_character_rig.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:material_ui/material_ui.dart';

/// The player's active customized hero crossing the completed bridge.
class HeroRunner extends PositionComponent {
  HeroRunner({PlayerProfile? profile, WorldMode worldMode = WorldMode.adult})
    : _rig = LayeredCharacterRig.hero(
        profile ?? PlayerProfile.initial(),
        worldMode: worldMode,
      ),
      super(size: Vector2(98, 126), anchor: Anchor.bottomCenter, priority: 60);

  final LayeredCharacterRig _rig;
  bool isWalking = false;
  double _time = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _rig.warmUp();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final bob = isWalking
        ? math.sin(_time * 20).abs() * 8
        : math.sin(_time * 3) * 2;
    final tilt = isWalking ? math.sin(_time * 20) * 0.07 : 0.0;
    final w = size.x;
    final h = size.y;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h - 2), width: 58, height: 11),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );

    canvas.save();
    canvas.translate(w / 2, h - bob);
    canvas.rotate(tilt);
    _rig.paint(
      canvas,
      Rect.fromLTWH(-w / 2, -h, w, h),
      timeSec: _time,
      showPedestal: false,
    );
    canvas.restore();
  }
}
