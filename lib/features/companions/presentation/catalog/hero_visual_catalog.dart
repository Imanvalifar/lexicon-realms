import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/entities/hero_layer_spec.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_artwork.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:material_ui/material_ui.dart';

import 'wardrobe_artwork.g.dart';

export '../../domain/entities/hero_layer_spec.dart';
export '../../domain/services/companion_artwork.dart' show kImagesRoot;

/// Maps domain companion & shop item IDs to layered SVG artwork and tight
/// thumbnail crop rectangles on the shared 360x460 character canvas.
abstract final class HeroVisualCatalog {
  static String assetForStem(String stem) =>
      CompanionArtwork.assetForStem(stem);

  static String petEyes(String species) => CompanionArtwork.petEyes(species);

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
    final stem =
        _itemStems[itemId] ??
        (CompanionCatalog.setsByItem.containsKey(itemId) ? itemId : null);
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
    final ids = <CompanionItemSlot, String>{};
    final parts = <CompanionItemSlot, String>{};
    for (final slot in CompanionItemSlot.values) {
      final id = equipped[slot.storageKey];
      if (id == null) continue;
      final item = CompanionCatalog.itemById(id);
      if (item == null || item.worldMode != world || item.slot != slot) {
        continue;
      }
      final path = itemAssetPath(id);
      if (path == null) continue;
      ids[slot] = id;
      parts[slot] = path;
    }
    final accents = {
      for (final entry in parts.entries)
        entry.value: ?wardrobeAccents[ids[entry.key]],
    };
    final back = ids[CompanionItemSlot.cloakOrAura];
    final wings =
        wardrobeWings.contains(back) || back == 'armory_celestial_wings';
    final tool = parts[CompanionItemSlot.weaponOrToy];
    final outfit = parts[CompanionItemSlot.outfit];
    if (world.isChildren) {
      final species = canonicalId.substring('animal_'.length);
      return HeroLayerSpec(
        backPath: parts[CompanionItemSlot.cloakOrAura],
        weaponPath: null,
        toyPath: tool,
        bodyPath: assetForStem('pet_body_$species'),
        costumePath: outfit,
        offhandPath: parts[CompanionItemSlot.shieldOrBadge],
        headPath: assetForStem('pet_face_$species'),
        eyesPath: petEyes(species),
        hatPath: parts[CompanionItemSlot.headgear],
        isWings: wings,
        accents: accents,
      );
    }
    final headKey = _headKeyById[canonicalId] ?? 'aldric';
    // Nima's default goggles occupy the same hairline as equipped hats.
    final hat = parts[CompanionItemSlot.headgear];
    final head = hat != null && headKey == 'nima' ? 'nima_curls' : headKey;
    final offhand = ids[CompanionItemSlot.shieldOrBadge];
    return HeroLayerSpec(
      backPath: parts[CompanionItemSlot.cloakOrAura],
      weaponPath: tool ?? defaultWeaponAsset(canonicalId),
      steadyGrip: steadyHandhelds.contains(ids[CompanionItemSlot.weaponOrToy]),
      bodyPath:
          outfit ??
          assetForStem(_defaultBody[canonicalId] ?? 'outfit_rags_knight'),
      offhandPath: parts[CompanionItemSlot.shieldOrBadge],
      headPath: assetForStem('head_$head'),
      eyesPath: assetForStem('eyes_$headKey'),
      hatPath: hat,
      isHalo: back == 'aura_arcane_halo',
      isWings: wings,
      floatingOffhand:
          offhand == 'armory_arcane_tome' || offhand == 'offhand_mana_orb',
      accents: accents,
    );
  }

  /// Padded bounds for the illustrated gear, including glints and plumes.
  static Rect thumbRect(String itemId) {
    if (CompanionCatalog.setsByItem.containsKey(itemId)) {
      final item = CompanionCatalog.itemById(itemId)!;
      final child = item.worldMode.isChildren;
      return switch (item.slot) {
        CompanionItemSlot.weaponOrToy =>
          child
              ? const Rect.fromLTWH(221, 171, 137, 195)
              : const Rect.fromLTWH(188, 4, 172, 395),
        CompanionItemSlot.shieldOrBadge => const Rect.fromLTWH(
          1,
          166,
          167,
          214,
        ),
        CompanionItemSlot.cloakOrAura => const Rect.fromLTWH(0, 14, 360, 401),
        CompanionItemSlot.headgear => const Rect.fromLTWH(35, 0, 290, 128),
        CompanionItemSlot.outfit =>
          child
              ? const Rect.fromLTWH(52, 182, 256, 193)
              : const Rect.fromLTWH(47, 138, 266, 286),
      };
    }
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
