import 'package:flutter/material.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';

const String kHeroAssetRoot = 'assets/images/companions';
const String kHeroIconRoot = '$kHeroAssetRoot/icons';

/// Resolved SVG layer paths for a humanoid companion on the shared 360x460 rig.
@immutable
class HeroLayerSpec {
  const HeroLayerSpec({
    required this.backPath,
    required this.weaponPath,
    required this.bodyPath,
    required this.headPath,
    this.eyesPath,
    this.offhandPath,
    this.hatPath,
    this.isHalo = false,
    this.isWings = false,
    this.enableBlink = true,
  });

  final String? backPath;
  final String? weaponPath;
  final String bodyPath;
  final String headPath;
  final String? eyesPath;
  final String? offhandPath;
  final String? hatPath;
  final bool isHalo;
  final bool isWings;
  final bool enableBlink;

  List<String> get allPaths => [
    ?backPath,
    ?weaponPath,
    bodyPath,
    ?offhandPath,
    headPath,
    ?eyesPath,
    ?hatPath,
  ];
}

/// Maps domain companion & shop item IDs to layered SVG artwork and tight
/// thumbnail crop rectangles on the shared 360x460 character canvas.
abstract final class HeroVisualCatalog {
  static String iconAsset(String name) => '$kHeroIconRoot/icon_$name.svg';

  static String _asset(String stem) => '$kHeroAssetRoot/$stem.svg';

  static const Map<String, String> _headKeyById = {
    'knight_aldric': 'aldric',
    'knight_lyra': 'lyra',
  };

  /// Starter outfits are deliberately old torn clothes; all real armor sets
  /// are purchasable shop items.
  static const Map<String, String> _defaultBody = {
    'knight_aldric': 'outfit_rags_knight',
    'knight_lyra': 'outfit_rags_paladin',
  };

  static const Map<String, String> _defaultWeapon = {
    'knight_aldric': 'weapon_rusty_sword',
    'knight_lyra': 'weapon_worn_staff',
  };

  /// Shop item ID -> part stem under `assets/images/companions/`.
  static const Map<String, String> _itemStems = {
    // Weapons
    'armory_sunfire_blade': 'weapon_sunfire',
    'armory_astral_lance': 'weapon_halberd',
    'weapon_elven_bow': 'weapon_elven_bow',
    'weapon_azure_staff': 'weapon_blue_staff',
    'weapon_solar_staff': 'weapon_gold_staff',
    'weapon_shadow_daggers': 'weapon_twin_daggers',
    'weapon_frost_axe': 'weapon_frost_axe',
    'weapon_dwarf_hammer': 'weapon_war_hammer',
    'weapon_void_greatsword': 'weapon_crimson_greatsword',
    // Offhands
    'armory_aegis_shield': 'offhand_aegis_shield',
    'armory_arcane_tome': 'offhand_arcane_tome',
    'offhand_citadel_shield': 'offhand_citadel_shield',
    'offhand_oak_buckler': 'offhand_wooden_buckler',
    'offhand_mana_orb': 'offhand_mana_orb',
    'offhand_lantern': 'offhand_lantern',
    // Headgear
    'head_steel_helm': 'hat_steel_helm',
    'head_ranger_hood': 'hat_ranger_hood',
    'head_wizard_hat': 'hat_wizard_hat',
    'head_shadow_cowl': 'hat_shadow_cowl',
    'head_gold_tiara': 'hat_gold_tiara',
    'head_royal_crown': 'hat_royal_crown',
    'head_horned_helm': 'hat_horned_helm',
    // Outfits
    'outfit_citadel_plate': 'outfit_knight',
    'outfit_sylvan_garb': 'outfit_ranger',
    'outfit_archon_robes': 'outfit_mage',
    'outfit_night_garb': 'outfit_rogue',
    'outfit_dawn_regalia': 'outfit_paladin',
    'outfit_obsidian_plate': 'outfit_darklord',
    // Cloaks & aura
    'armory_royal_cloak': 'cloak_crimson',
    'armory_celestial_wings': 'wings_celestial',
    'aura_emerald_mantle': 'back_emerald',
    'aura_arcane_halo': 'aura_halo',
  };

  static String? itemAssetPath(String itemId) {
    final stem = _itemStems[itemId];
    return stem == null ? null : _asset(stem);
  }

  static String defaultWeaponAsset(String companionId) {
    final id = CompanionCatalog.resolveId(companionId);
    return _asset(_defaultWeapon[id] ?? 'weapon_rusty_sword');
  }

  static HeroLayerSpec resolveLayers(
    String companionId,
    Map<String, String> equipped,
  ) {
    final canonicalId = CompanionCatalog.resolveId(companionId);
    final headKey = _headKeyById[canonicalId] ?? 'aldric';

    String? fromItem(String? itemId) {
      if (itemId == null || itemId == 'none') return null;
      return itemAssetPath(itemId);
    }

    final defaultWeapon = defaultWeaponAsset(canonicalId);
    final weaponRaw = equipped[CompanionItemSlot.weaponOrToy.storageKey];
    final weaponPath = weaponRaw == null || weaponRaw == 'none'
        ? defaultWeapon
        : (fromItem(weaponRaw) ?? defaultWeapon);

    final outfitRaw = equipped[CompanionItemSlot.outfit.storageKey];
    final bodyPath =
        (outfitRaw == null ? null : fromItem(outfitRaw)) ??
        _asset(_defaultBody[canonicalId] ?? 'outfit_rags_knight');

    final offhandPath = fromItem(
      equipped[CompanionItemSlot.shieldOrBadge.storageKey],
    );
    final hatPath = fromItem(equipped[CompanionItemSlot.headgear.storageKey]);
    final backPath = fromItem(
      equipped[CompanionItemSlot.cloakOrAura.storageKey],
    );

    return HeroLayerSpec(
      backPath: backPath,
      weaponPath: weaponPath,
      bodyPath: bodyPath,
      offhandPath: offhandPath,
      headPath: _asset('head_$headKey'),
      eyesPath: _asset('eyes_$headKey'),
      hatPath: hatPath,
      isHalo: backPath != null && backPath.endsWith('aura_halo.svg'),
      isWings: backPath != null && backPath.endsWith('wings_celestial.svg'),
    );
  }

  /// Tight source crop rectangles on the 360x460 canvas for crisp item icons.
  static Rect thumbRect(String itemId) {
    final stem = _itemStems[itemId] ?? '';
    if (stem.startsWith('hat_')) {
      return switch (stem) {
        'hat_wizard_hat' => const Rect.fromLTWH(60, 2, 240, 130),
        'hat_gold_tiara' => const Rect.fromLTWH(118, 60, 124, 54),
        'hat_royal_crown' => const Rect.fromLTWH(102, 44, 156, 94),
        'hat_horned_helm' => const Rect.fromLTWH(80, 8, 200, 184),
        _ => const Rect.fromLTWH(98, 28, 164, 164),
      };
    }
    if (stem.startsWith('offhand_')) {
      return switch (stem) {
        'offhand_lantern' => const Rect.fromLTWH(50, 262, 74, 98),
        'offhand_mana_orb' => const Rect.fromLTWH(30, 184, 108, 104),
        'offhand_wooden_buckler' => const Rect.fromLTWH(28, 214, 108, 108),
        'offhand_arcane_tome' => const Rect.fromLTWH(28, 184, 114, 140),
        _ => const Rect.fromLTWH(24, 200, 116, 138),
      };
    }
    if (stem.startsWith('outfit_')) {
      return const Rect.fromLTWH(76, 196, 208, 206);
    }
    if (itemId == 'armory_celestial_wings') {
      return const Rect.fromLTWH(12, 88, 336, 214);
    }
    if (itemId == 'aura_arcane_halo') {
      return const Rect.fromLTWH(30, 74, 300, 300);
    }
    if (itemId == 'aura_emerald_mantle') {
      return const Rect.fromLTWH(92, 132, 166, 224);
    }
    if (itemId == 'armory_royal_cloak') {
      return const Rect.fromLTWH(66, 202, 210, 180);
    }
    return switch (stem) {
      'weapon_elven_bow' => const Rect.fromLTWH(212, 118, 124, 284),
      'weapon_twin_daggers' => const Rect.fromLTWH(224, 186, 120, 134),
      'weapon_crimson_greatsword' => const Rect.fromLTWH(198, 28, 178, 322),
      'weapon_sunfire' => const Rect.fromLTWH(192, 40, 172, 308),
      'weapon_halberd' => const Rect.fromLTWH(204, 32, 138, 342),
      'weapon_blue_staff' ||
      'weapon_gold_staff' => const Rect.fromLTWH(198, 34, 138, 340),
      'weapon_frost_axe' ||
      'weapon_war_hammer' => const Rect.fromLTWH(192, 134, 160, 238),
      _ => const Rect.fromLTWH(200, 48, 158, 286),
    };
  }
}
