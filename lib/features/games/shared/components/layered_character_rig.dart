import 'package:flame/components.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/hero_character_painter.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:material_ui/material_ui.dart';

/// Paints a layered SVG character (player hero or enemy) inside any Flame
/// component's `render` method using the exact same rig and gear resolution
/// as the Home sanctuary.
class LayeredCharacterRig {
  LayeredCharacterRig({
    required this.layer,
    required this.level,
    required this.primaryColor,
    required this.secondaryColor,
  });

  factory LayeredCharacterRig.hero(
    PlayerProfile profile, {
    WorldMode worldMode = WorldMode.adult,
  }) {
    final id = profile.activeCompanionIdFor(worldMode);
    final spec = CompanionCatalog.byId(id);
    final equipped = profile.equippedItemsFor(id);
    return LayeredCharacterRig(
      layer: HeroVisualCatalog.resolveLayers(id, equipped),
      level: profile.companionLevel(id),
      primaryColor: spec.primaryColor,
      secondaryColor: spec.secondaryColor,
    );
  }

  factory LayeredCharacterRig.enemy(EnemyScaling enemy) {
    return LayeredCharacterRig(
      layer: enemy.toLayerSpec(),
      level: enemy.playerLevel,
      primaryColor: enemy.primaryColor,
      secondaryColor: enemy.secondaryColor,
    );
  }

  final HeroLayerSpec layer;
  final int level;
  final Color primaryColor;
  final Color secondaryColor;
  late final _paths = layer.allPaths;
  Map<String, ParsedSvg>? _parts;

  Future<void> preload() async {
    try {
      _parts = await HeroPartCache.preload(_paths);
    } catch (_) {
      // Unit tests without asset bundle should never crash on missing assets.
    }
  }

  /// Warms SVG layers in the background without blocking Flame `onLoad`.
  /// Cached parts are available on the very first frame; uncached parts stream
  /// in as soon as [HeroPartCache] resolves them.
  void warmUp() {
    preload();
  }

  void paint(
    Canvas canvas,
    Rect bounds, {
    double timeSec = 0,
    double reactionProgress = 0,
    HeroReaction reactionKind = HeroReaction.flourish,
    bool showPedestal = false,
    Offset gaze = Offset.zero,
  }) {
    final loaded = _parts ?? HeroPartCache.peek(_paths);
    if (loaded.length < _paths.length) {
      // Soft silhouette while uncached layers finish parsing.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bounds.center.dx, bounds.bottom - 5),
          width: bounds.width * 0.5,
          height: 12,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.3),
      );
    }
    canvas.save();
    canvas.translate(bounds.left, bounds.top);
    HeroCharacterPainter(
      parts: loaded,
      layer: layer,
      timeSec: timeSec,
      level: level,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      reactionProgress: reactionProgress,
      reactionKind: reactionKind,
      gaze: gaze,
      showPedestal: showPedestal,
    ).paint(canvas, bounds.size);
    canvas.restore();
  }
}

/// Ready-to-mount Flame character component for games that previously had
/// no player avatar (such as Spell Forge).
class LayeredHeroActor extends PositionComponent {
  LayeredHeroActor({
    required PlayerProfile profile,
    WorldMode worldMode = WorldMode.adult,
    Vector2? actorSize,
  }) : _rig = LayeredCharacterRig.hero(profile, worldMode: worldMode),
       super(
         size: actorSize ?? Vector2(86, 104),
         anchor: Anchor.bottomCenter,
         priority: 35,
       );

  final LayeredCharacterRig _rig;
  double _time = 0;
  double _cheer = 0;

  void celebrate() => _cheer = 0.95;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _rig.warmUp();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    if (_cheer > 0) _cheer = (_cheer - dt * 1.1).clamp(0.0, 0.95);
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final hop = _cheer > 0 ? -8 * (1 - _cheer) : 0.0;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h - 3), width: 58, height: 12),
      Paint()..color = Colors.black.withValues(alpha: 0.32),
    );
    _rig.paint(
      canvas,
      Rect.fromLTWH(0, hop, w, h),
      timeSec: _time,
      reactionProgress: _cheer > 0 ? (1 - _cheer / 0.95).clamp(0.0, 0.99) : 0,
      reactionKind: HeroReaction.cast,
      showPedestal: false,
    );
  }
}

/// Small widget used in HUD and non-Flame game boards to show the exact active
/// customized hero.
class ActiveHeroPreview extends StatelessWidget {
  const ActiveHeroPreview({
    super.key,
    required this.profile,
    required this.size,
    this.animate = true,
    this.showPedestal = true,
  });

  final PlayerProfile profile;
  final double size;
  final bool animate;
  final bool showPedestal;

  @override
  Widget build(BuildContext context) {
    final id = profile.activeCompanionIdFor(context.worldPalette.mode);
    final level = profile.companionLevel(id);
    final equipped = profile.equippedItemsFor(id);
    return CompanionFigure(
      companionId: id,
      level: level,
      equippedItems: equipped,
      size: size,
      animate: animate,
      showPedestal: showPedestal,
    );
  }
}
