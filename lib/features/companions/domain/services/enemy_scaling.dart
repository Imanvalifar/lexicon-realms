import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';
import 'package:material_ui/material_ui.dart';

import '../entities/hero_layer_spec.dart';
import 'companion_artwork.dart';
import 'companion_catalog.dart';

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
    this.costumePath,
    this.toyPath,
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
  final String? costumePath;
  final String? toyPath;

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
        'stormglass_reach_10' => ('bunny', 'Clover', 'puddle'),
        'lantern_opera_10' => ('kitten', 'Peaches', 'ribbon'),
        'amber_basin_10' => ('bear', 'Pip', 'hatch'),
        'jade_highlands_10' => ('panda', 'Boba', 'macaron'),
        'moonfen_crossing_10' => ('otter', 'Ripple', 'lotus'),
        'kitewind_bluffs_10' => ('lamb', 'Tufty', 'whirl'),
        _ => switch (stats.tier) {
          1 => ('bunny', 'Clover', 'picnic'),
          2 => ('kitten', 'Peaches', 'ocean'),
          3 => ('panda', 'Boba', 'berry'),
          _ => ('bear', 'Pip', 'honey'),
        },
      };
      // Legacy challengers wear a hat and back piece. Coordinated wardrobe
      // sets also fit the three front layers on the same animal rig.
      final dressed = CompanionCatalog.setsByItem.containsKey('kid_hat_$set');
      return EnemyScaling(
        playerLevel: stats.playerLevel,
        costumePath: dressed
            ? CompanionArtwork.assetForStem('kid_outfit_$set')
            : null,
        toyPath: dressed ? CompanionArtwork.assetForStem('kid_toy_$set') : null,
        offhandPath: dressed
            ? CompanionArtwork.assetForStem('kid_pocket_$set')
            : null,
        tier: stats.tier,
        power: stats.power,
        speedFactor: stats.speedFactor,
        turnTimeFactor: stats.turnTimeFactor,
        sizeScale: 1,
        name: name,
        suitLabel: 'Word Buddy',
        primaryColor: const Color(0xFF75D8CF),
        secondaryColor: const Color(0xFFFFCF78),
        headPath: CompanionArtwork.assetForStem('pet_face_$species'),
        bodyPath: CompanionArtwork.assetForStem('pet_body_$species'),
        eyesPath: CompanionArtwork.petEyes(species),
        hatPath: CompanionArtwork.assetForStem('kid_hat_$set'),
        backPath: CompanionArtwork.assetForStem('kid_back_$set'),
      );
    }
    final look = switch (stageId) {
      'frostbound_fjord_10' => ('frost', 'Veyra', 0xFF36AFE1, 0xFFD8FCFF),
      'hourglass_sands_10' => (
        'dunes',
        'Samir of the Glass',
        0xFF0EB7AC,
        0xFFFFBE49,
      ),
      'wyrmfire_forge_10' => ('forge', 'Korr the Red', 0xFFEB473B, 0xFFFFBF4C),
      'celestial_archive_10' => ('archive', 'Eidolon', 0xFF9764F7, 0xFFFFDC88),
      'stormglass_reach_10' => (
        'skipper',
        'Vesper Gale',
        0xFF276DB4,
        0xFF5FF7FA,
      ),
      'lantern_opera_10' => ('harp', 'Miranel', 0xFFBB405D, 0xFFFFCA45),
      'amber_basin_10' => ('relic', 'Talas', 0xFF116F76, 0xFFFFBB38),
      'jade_highlands_10' => ('sencha', 'Meilin', 0xFF186956, 0xFFFFB996),
      'moonfen_crossing_10' => ('lullaby', 'Neyra', 0xFF2A396C, 0xFF54EFD0),
      'kitewind_bluffs_10' => ('kestrel', 'Avel', 0xFFC53531, 0xFFFFCC4B),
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
      bodyPath: CompanionArtwork.assetForStem('outfit_$set'),
      weaponPath: CompanionArtwork.assetForStem('weapon_$set'),
      backPath: CompanionArtwork.assetForStem('back_$set'),
      offhandPath: CompanionArtwork.assetForStem('offhand_$set'),
      hatPath: CompanionArtwork.assetForStem('hat_$set'),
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
        headPath: CompanionArtwork.assetForStem('head_malakor'),
        eyesPath: CompanionArtwork.assetForStem('eyes_malakor'),
        bodyPath: CompanionArtwork.assetForStem('outfit_darklord'),
        weaponPath: CompanionArtwork.assetForStem('weapon_crimson_greatsword'),
        backPath: CompanionArtwork.assetForStem('back_crimson'),
        hatPath: CompanionArtwork.assetForStem('hat_horned_helm'),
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
        backPath: CompanionArtwork.assetForStem('cloak_crimson'),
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
        offhandPath: CompanionArtwork.assetForStem('offhand_wooden_buckler'),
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
    costumePath: costumePath,
    toyPath: toyPath,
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
