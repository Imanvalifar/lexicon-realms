import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';
import 'package:material_ui/material_ui.dart';

import '../../presentation/catalog/hero_visual_catalog.dart';

/// Enemy progression tier derived from the player's level.
///
/// Enemies start weak in plain ragged clothes and graduate through leather,
/// blackened plate and obsidian warlord suits while their real-time pressure
/// (wave speed and answer timer) scales up with them.
@immutable
class EnemyScaling {
  const EnemyScaling({
    required this.playerLevel,
    required this.tier,
    required this.name,
    required this.suitLabel,
    required this.power,
    required this.speedFactor,
    required this.turnTimeFactor,
    required this.sizeScale,
    required this.primaryColor,
    required this.secondaryColor,
    required this.headPath,
    required this.bodyPath,
    this.weaponPath,
    this.eyesPath,
    this.offhandPath,
    this.backPath,
    this.hatPath,
  });

  final int playerLevel;
  final int tier;
  final String name;
  final String suitLabel;
  final int power;

  /// Multiplier applied to falling-word / wave speed and boss pressure.
  final double speedFactor;

  /// Multiplier applied to answer turn duration (higher = more time).
  final double turnTimeFactor;

  /// Relative visual stature on screen.
  final double sizeScale;
  final Color primaryColor;
  final Color secondaryColor;
  final String headPath;
  final String bodyPath;
  final String? weaponPath;
  final String? eyesPath;
  final String? offhandPath;
  final String? backPath;
  final String? hatPath;

  static const String _enemiesRoot = 'assets/images/adult/enemies';
  static const String _enemyBosses = '$_enemiesRoot/bosses';
  static const String _enemyBodies = '$_enemiesRoot/bodies';
  static const String _enemyHeads = '$_enemiesRoot/heads';
  static const String _enemyShields = '$_enemiesRoot/shields';
  static const String _enemyWeapons = '$_enemiesRoot/weapons';

  /// A boss may have a signature costume without changing the level curve.
  static EnemyScaling forEncounter(
    int level,
    String? stageId, {
    bool children = false,
  }) {
    final stats = forLevel(level);
    if (children) {
      final (species, name, set) = switch (stageId) {
        'frostbound_fjord_10' => ('elephant', 'Puddle', 'ocean'),
        'hourglass_sands_10' => ('fox', 'Maple', 'picnic'),
        'wyrmfire_forge_10' => ('lion', 'Sunny', 'honey'),
        'celestial_archive_10' => ('owl', 'Lumi', 'berry'),
        _ => switch (stats.tier) {
          1 => ('bunny', 'Clover', 'picnic'),
          2 => ('kitten', 'Peaches', 'ocean'),
          3 => ('panda', 'Boba', 'berry'),
          _ => ('bear', 'Pip', 'honey'),
        },
      };
      return EnemyScaling(
        playerLevel: stats.playerLevel,
        tier: stats.tier,
        power: stats.power,
        speedFactor: stats.speedFactor,
        turnTimeFactor: stats.turnTimeFactor,
        sizeScale: 1,
        name: name,
        suitLabel: 'Word Buddy',
        primaryColor: const Color(0xFF75D8CF),
        secondaryColor: const Color(0xFFFFCF78),
        headPath: HeroVisualCatalog.assetForStem('pet_face_$species'),
        bodyPath: HeroVisualCatalog.assetForStem('pet_body_$species'),
        eyesPath: HeroVisualCatalog.assetForStem('pet_eyes_$species'),
        hatPath: HeroVisualCatalog.assetForStem('kid_hat_$set'),
        backPath: HeroVisualCatalog.assetForStem('kid_back_$set'),
      );
    }
    final look = switch (stageId) {
      'frostbound_fjord_10' => ('frost', 'Veyra', 0xFF36AFE1, 0xFFD8FCFF),
      'hourglass_sands_10' => ('dunes', 'Samir of the Glass', 0xFF0EB7AC, 0xFFFFBE49),
      'wyrmfire_forge_10' => ('forge', 'Korr the Red', 0xFFEB473B, 0xFFFFBF4C),
      'celestial_archive_10' => ('archive', 'Eidolon', 0xFF9764F7, 0xFFFFDC88),
      _ => null,
    };
    if (look == null) return stats;
    final (set, name, primary, secondary) = look;
    return EnemyScaling(
      playerLevel: stats.playerLevel,
      tier: stats.tier,
      power: stats.power,
      speedFactor: stats.speedFactor,
      turnTimeFactor: stats.turnTimeFactor,
      sizeScale: stats.sizeScale,
      name: name,
      suitLabel: name,
      primaryColor: Color(primary),
      secondaryColor: Color(secondary),
      headPath: '$_enemyBosses/mask_$set.svg',
      bodyPath: HeroVisualCatalog.assetForStem('outfit_$set'),
      weaponPath: HeroVisualCatalog.assetForStem('weapon_$set'),
      backPath: HeroVisualCatalog.assetForStem('back_$set'),
      offhandPath: HeroVisualCatalog.assetForStem('offhand_$set'),
      hatPath: HeroVisualCatalog.assetForStem('hat_$set'),
    );
  }

  static EnemyScaling forLevel(int rawLevel) {
    final level = rawLevel < 1 ? 1 : rawLevel;
    final power = 10 + level * 8;

    if (level >= 10) {
      return EnemyScaling(
        playerLevel: level,
        tier: 4,
        name: 'Crimson Warlord',
        suitLabel: 'Obsidian Warlord Suit',
        power: power,
        speedFactor: 1.32,
        turnTimeFactor: 0.78,
        sizeScale: 1.2,
        primaryColor: const Color(0xFFEF4444),
        secondaryColor: const Color(0xFFFCA5A5),
        headPath: HeroVisualCatalog.assetForStem('head_malakor'),
        eyesPath: HeroVisualCatalog.assetForStem('eyes_malakor'),
        bodyPath: HeroVisualCatalog.assetForStem('outfit_darklord'),
        weaponPath: HeroVisualCatalog.assetForStem('weapon_crimson_greatsword'),
        backPath: HeroVisualCatalog.assetForStem('back_crimson'),
        hatPath: HeroVisualCatalog.assetForStem('hat_horned_helm'),
      );
    }
    if (level >= 6) {
      return EnemyScaling(
        playerLevel: level,
        tier: 3,
        name: 'Iron Dark Knight',
        suitLabel: 'Blackened Plate Suit',
        power: power,
        speedFactor: 1.16,
        turnTimeFactor: 0.88,
        sizeScale: 1.08,
        primaryColor: const Color(0xFFDC2626),
        secondaryColor: const Color(0xFF94A3B8),
        headPath: '$_enemyHeads/enemy_head_t3.svg',
        bodyPath: '$_enemyBodies/enemy_body_t3.svg',
        weaponPath: '$_enemyWeapons/enemy_weapon_dark_sword.svg',
        offhandPath: '$_enemyShields/enemy_shield_t3.svg',
        backPath: HeroVisualCatalog.assetForStem('cloak_crimson'),
      );
    }
    if (level >= 3) {
      return EnemyScaling(
        playerLevel: level,
        tier: 2,
        name: 'Leather Raider',
        suitLabel: 'Leather Raider Suit',
        power: power,
        speedFactor: 1.0,
        turnTimeFactor: 1.0,
        sizeScale: 1.0,
        primaryColor: const Color(0xFFD97706),
        secondaryColor: const Color(0xFFCBD5E1),
        headPath: '$_enemyHeads/enemy_head_t2.svg',
        bodyPath: '$_enemyBodies/enemy_body_t2.svg',
        weaponPath: '$_enemyWeapons/enemy_weapon_axe.svg',
        offhandPath: HeroVisualCatalog.assetForStem('offhand_wooden_buckler'),
      );
    }
    return EnemyScaling(
      playerLevel: level,
      tier: 1,
      name: 'Ragged Scout',
      suitLabel: 'Plain Torn Clothes',
      power: power,
      speedFactor: 0.9,
      turnTimeFactor: 1.14,
      sizeScale: 0.92,
      primaryColor: const Color(0xFF78716C),
      secondaryColor: const Color(0xFFFCD34D),
      headPath: '$_enemyHeads/enemy_head_t1.svg',
      bodyPath: '$_enemyBodies/enemy_body_t1.svg',
      weaponPath: '$_enemyWeapons/enemy_weapon_club.svg',
    );
  }

  /// Layer spec consumed by [HeroCharacterPainter] and Flame rigs.
  HeroLayerSpec toLayerSpec() => HeroLayerSpec(
    backPath: backPath,
    weaponPath: weaponPath,
    bodyPath: bodyPath,
    offhandPath: offhandPath,
    headPath: headPath,
    eyesPath: eyesPath,
    hatPath: hatPath,
    enableBlink: eyesPath != null,
  );

  List<String> get assetPaths => toLayerSpec().allPaths;

  /// Scales flow-adapted difficulty with level progression.
  DifficultyProfile applyToDifficulty(DifficultyProfile base) =>
      base.scaledBy(speedFactor: speedFactor, turnFactor: turnTimeFactor);
}
