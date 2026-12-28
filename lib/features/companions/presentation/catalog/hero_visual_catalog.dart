import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:material_ui/material_ui.dart';

const String kImagesRoot = 'assets/images';

/// Resolved SVG layer paths for a humanoid companion on the shared 360x460 rig.
@immutable
class HeroLayerSpec {
  const HeroLayerSpec({
    required this.backPath,
    required this.weaponPath,
    required this.bodyPath,
    required this.headPath,
    this.eyesPath,
    this.costumePath,
    this.toyPath,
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
  final String? costumePath;
  final String? toyPath;

  bool get isAnimal => headPath.contains('/pet_face_');
  final String? offhandPath;
  final String? hatPath;
  final bool isHalo;
  final bool isWings;
  final bool enableBlink;

  List<String> get allPaths => [
    ?backPath,
    ?weaponPath,
    bodyPath,
    ?costumePath,
    ?toyPath,
    ?offhandPath,
    headPath,
    ?eyesPath,
    ?hatPath,
  ];
}

/// Maps domain companion & shop item IDs to layered SVG artwork and tight
/// thumbnail crop rectangles on the shared 360x460 character canvas.
abstract final class HeroVisualCatalog {
  /// Part stem prefix -> folder under [kImagesRoot]. The first folder is the
  /// world (`adult` or `kid`), the rest is the category path.
  static const Map<String, String> _stemFolders = {
    'kid_back_': 'kid/companions/backs',
    'kid_hat_': 'kid/companions/hats',
    'kid_outfit_': 'kid/companions/outfits',
    'kid_pocket_': 'kid/companions/pockets',
    'kid_toy_': 'kid/companions/toys',
    'pet_': 'kid/companions/pets',
    'outfit_': 'adult/companions/outfits',
    'weapon_': 'adult/companions/weapons',
    'offhand_': 'adult/companions/offhands',
    'hat_': 'adult/companions/hats',
    'head_': 'adult/companions/heads',
    'eyes_': 'adult/companions/eyes',
    'back_': 'adult/companions/backs',
    'cloak_': 'adult/companions/backs',
    'aura_': 'adult/companions/auras',
    'wings_': 'adult/companions/auras',
  };

  /// Maps a part stem (for example `head_aldric`) to the SVG inside its
  /// world and kind folders under `assets/images/`.
  static String assetForStem(String stem) {
    for (final entry in _stemFolders.entries) {
      if (stem.startsWith(entry.key)) {
        return '$kImagesRoot/${entry.value}/$stem.svg';
      }
    }
    return '$kImagesRoot/$stem.svg';
  }

  static String petEyes(String species) => assetForStem(switch (species) {
    'bunny' || 'kitten' || 'owl' => 'pet_eyes_lashes',
    _ => 'pet_eyes_round',
  });

  static const Map<String, String> _headKeyById = {
    'ranger_sylva': 'sylva',
    'mage_orin': 'orin',
    'rogue_kael': 'kael',
    'warden_eira': 'eira',
    'weaver_nima': 'nima',
    'smith_azra': 'azra',
    'knight_aldric': 'aldric',
    'knight_lyra': 'lyra',
  };

  /// Used when a shared equipment slot is empty.
  static const Map<String, String> _defaultBody = {
    'ranger_sylva': 'outfit_ranger',
    'mage_orin': 'outfit_mage',
    'rogue_kael': 'outfit_rogue',
    'warden_eira': 'outfit_frost',
    'weaver_nima': 'outfit_dunes',
    'smith_azra': 'outfit_forge',
    'knight_aldric': 'outfit_rags_knight',
    'knight_lyra': 'outfit_rags_paladin',
  };

  static const Map<String, String> _defaultWeapon = {
    'ranger_sylva': 'weapon_elven_bow',
    'mage_orin': 'weapon_blue_staff',
    'rogue_kael': 'weapon_twin_daggers',
    'warden_eira': 'weapon_frost',
    'weaver_nima': 'weapon_dunes',
    'smith_azra': 'weapon_forge',
    'knight_aldric': 'weapon_rusty_sword',
    'knight_lyra': 'weapon_worn_staff',
  };

  /// Shop item ID -> part stem under `assets/images/<world>/companions/<kind>/`.
  static const Map<String, String> _itemStems = {
    'weapon_frost': 'weapon_frost',
    'outfit_frost': 'outfit_frost',
    'hat_frost': 'hat_frost',
    'offhand_frost': 'offhand_frost',
    'back_frost': 'back_frost',
    'weapon_dunes': 'weapon_dunes',
    'outfit_dunes': 'outfit_dunes',
    'hat_dunes': 'hat_dunes',
    'offhand_dunes': 'offhand_dunes',
    'back_dunes': 'back_dunes',
    'weapon_forge': 'weapon_forge',
    'outfit_forge': 'outfit_forge',
    'hat_forge': 'hat_forge',
    'offhand_forge': 'offhand_forge',
    'back_forge': 'back_forge',
    'weapon_archive': 'weapon_archive',
    'outfit_archive': 'outfit_archive',
    'hat_archive': 'hat_archive',
    'offhand_archive': 'offhand_archive',
    'back_archive': 'back_archive',
    'kid_toy_picnic': 'kid_toy_picnic',
    'kid_outfit_picnic': 'kid_outfit_picnic',
    'kid_hat_picnic': 'kid_hat_picnic',
    'kid_pocket_picnic': 'kid_pocket_picnic',
    'kid_back_picnic': 'kid_back_picnic',
    'kid_toy_ocean': 'kid_toy_ocean',
    'kid_outfit_ocean': 'kid_outfit_ocean',
    'kid_hat_ocean': 'kid_hat_ocean',
    'kid_pocket_ocean': 'kid_pocket_ocean',
    'kid_back_ocean': 'kid_back_ocean',
    'kid_toy_berry': 'kid_toy_berry',
    'kid_outfit_berry': 'kid_outfit_berry',
    'kid_hat_berry': 'kid_hat_berry',
    'kid_pocket_berry': 'kid_pocket_berry',
    'kid_back_berry': 'kid_back_berry',
    'kid_toy_honey': 'kid_toy_honey',
    'kid_outfit_honey': 'kid_outfit_honey',
    'kid_hat_honey': 'kid_hat_honey',
    'kid_pocket_honey': 'kid_pocket_honey',
    'kid_back_honey': 'kid_back_honey',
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
    return stem == null ? null : assetForStem(stem);
  }

  static String? defaultWeaponAsset(String companionId) {
    final id = CompanionCatalog.resolveId(companionId);
    if (CompanionCatalog.byId(id).worldMode.isChildren) return null;
    return assetForStem(_defaultWeapon[id] ?? 'weapon_rusty_sword');
  }

  static HeroLayerSpec resolveLayers(
    String companionId,
    Map<String, String> equipped,
  ) {
    final canonicalId = CompanionCatalog.resolveId(companionId);
    final world = CompanionCatalog.byId(canonicalId).worldMode;
    if (world.isChildren) {
      final species = canonicalId.substring('animal_'.length);
      String? part(CompanionItemSlot slot) {
        final id = equipped[slot.storageKey];
        if (id == null) return null;
        final item = CompanionCatalog.itemById(id);
        if (item == null || item.worldMode != world || item.slot != slot) {
          return null;
        }
        return itemAssetPath(id);
      }

      return HeroLayerSpec(
        backPath: part(CompanionItemSlot.cloakOrAura),
        weaponPath: null,
        toyPath: part(CompanionItemSlot.weaponOrToy),
        bodyPath: assetForStem('pet_body_$species'),
        costumePath: part(CompanionItemSlot.outfit),
        offhandPath: part(CompanionItemSlot.shieldOrBadge),
        headPath: assetForStem('pet_face_$species'),
        eyesPath: petEyes(species),
        hatPath: part(CompanionItemSlot.headgear),
      );
    }
    final headKey = _headKeyById[canonicalId] ?? 'aldric';

    String? fromItem(String? itemId) {
      if (itemId == null || itemId == 'none') return null;
      if (CompanionCatalog.itemById(itemId)?.worldMode != world) return null;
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
        assetForStem(_defaultBody[canonicalId] ?? 'outfit_rags_knight');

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
      headPath: assetForStem('head_$headKey'),
      eyesPath: assetForStem('eyes_$headKey'),
      hatPath: hatPath,
      isHalo: backPath != null && backPath.endsWith('aura_halo.svg'),
      isWings: backPath != null && backPath.endsWith('wings_celestial.svg'),
    );
  }

  /// Padded bounds for the illustrated gear, including glints and plumes.
  static Rect thumbRect(String itemId) {
    final stem = _itemStems[itemId] ?? '';
    if (stem.startsWith('outfit_')) {
      return const Rect.fromLTWH(54, 136, 244, 284);
    }
    return switch (stem) {
      'kid_toy_picnic' => const Rect.fromLTWH(237, 222, 102, 117),
      'kid_outfit_picnic' => const Rect.fromLTWH(81, 197, 198, 170),
      'kid_hat_picnic' => const Rect.fromLTWH(83, 14, 194, 80),
      'kid_pocket_picnic' => const Rect.fromLTWH(27, 216, 102, 118),
      'kid_back_picnic' => const Rect.fromLTWH(27, 183, 306, 201),
      'kid_toy_ocean' => const Rect.fromLTWH(236, 210, 102, 118),
      'kid_outfit_ocean' => const Rect.fromLTWH(94, 197, 171, 157),
      'kid_hat_ocean' => const Rect.fromLTWH(105, 4, 149, 89),
      'kid_pocket_ocean' => const Rect.fromLTWH(21, 216, 112, 110),
      'kid_back_ocean' => const Rect.fromLTWH(18, 152, 324, 176),
      'kid_toy_berry' => const Rect.fromLTWH(234, 232, 98, 98),
      'kid_outfit_berry' => const Rect.fromLTWH(84, 197, 192, 172),
      'kid_hat_berry' => const Rect.fromLTWH(113, 5, 140, 87),
      'kid_pocket_berry' => const Rect.fromLTWH(29, 223, 98, 109),
      'kid_back_berry' => const Rect.fromLTWH(14, 179, 332, 174),
      'kid_toy_honey' => const Rect.fromLTWH(236, 227, 103, 95),
      'kid_outfit_honey' => const Rect.fromLTWH(93, 197, 174, 168),
      'kid_hat_honey' => const Rect.fromLTWH(99, 3, 162, 99),
      'kid_pocket_honey' => const Rect.fromLTWH(34, 228, 87, 103),
      'kid_back_honey' => const Rect.fromLTWH(13, 162, 334, 165),
      'weapon_frost' => const Rect.fromLTWH(216, 39, 119, 304),
      'hat_frost' => const Rect.fromLTWH(56, 28, 248, 92),
      'offhand_frost' => const Rect.fromLTWH(29, 212, 128, 147),
      'back_frost' => const Rect.fromLTWH(7, 94, 346, 241),
      'weapon_dunes' => const Rect.fromLTWH(225, 54, 123, 338),
      'hat_dunes' => const Rect.fromLTWH(82, 6, 205, 113),
      'offhand_dunes' => const Rect.fromLTWH(45, 215, 96, 148),
      'back_dunes' => const Rect.fromLTWH(25, 165, 310, 252),
      'weapon_forge' => const Rect.fromLTWH(199, 73, 158, 270),
      'hat_forge' => const Rect.fromLTWH(61, 8, 238, 111),
      'offhand_forge' => const Rect.fromLTWH(39, 215, 108, 137),
      'back_forge' => const Rect.fromLTWH(0, 66, 360, 302),
      'weapon_archive' => const Rect.fromLTWH(228, 27, 111, 365),
      'hat_archive' => const Rect.fromLTWH(66, 0, 228, 119),
      'offhand_archive' => const Rect.fromLTWH(29, 202, 125, 148),
      'back_archive' => const Rect.fromLTWH(0, 9, 360, 373),
      'hat_wizard_hat' => const Rect.fromLTWH(44, 0, 264, 120),
      'hat_gold_tiara' => const Rect.fromLTWH(82, 24, 196, 94),
      'hat_royal_crown' => const Rect.fromLTWH(86, 10, 188, 106),
      'hat_horned_helm' => const Rect.fromLTWH(36, 0, 288, 204),
      'hat_steel_helm' => const Rect.fromLTWH(68, 4, 224, 192),
      'hat_ranger_hood' ||
      'hat_shadow_cowl' => const Rect.fromLTWH(56, 0, 248, 210),
      'offhand_lantern' => const Rect.fromLTWH(38, 260, 94, 120),
      'offhand_mana_orb' => const Rect.fromLTWH(22, 178, 126, 106),
      'offhand_wooden_buckler' => const Rect.fromLTWH(16, 200, 134, 136),
      'offhand_arcane_tome' => const Rect.fromLTWH(8, 162, 160, 162),
      'offhand_citadel_shield' ||
      'offhand_aegis_shield' => const Rect.fromLTWH(18, 182, 142, 176),
      'wings_celestial' => const Rect.fromLTWH(2, 54, 356, 266),
      'aura_halo' => const Rect.fromLTWH(4, 48, 352, 352),
      'back_emerald' => const Rect.fromLTWH(6, 46, 324, 348),
      'cloak_crimson' => const Rect.fromLTWH(6, 172, 324, 222),
      'weapon_elven_bow' => const Rect.fromLTWH(226, 104, 120, 314),
      'weapon_twin_daggers' => const Rect.fromLTWH(214, 136, 142, 196),
      'weapon_crimson_greatsword' ||
      'weapon_sunfire' => const Rect.fromLTWH(218, 24, 138, 320),
      'weapon_halberd' => const Rect.fromLTWH(230, 10, 122, 372),
      'weapon_blue_staff' ||
      'weapon_gold_staff' => const Rect.fromLTWH(214, 32, 144, 366),
      'weapon_frost_axe' ||
      'weapon_war_hammer' => const Rect.fromLTWH(206, 86, 154, 286),
      _ => const Rect.fromLTWH(0, 0, 360, 460),
    };
  }
}
