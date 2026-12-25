import 'package:flutter/material.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';

import '../entities/companion.dart';

abstract final class CompanionCatalog {
  static const String defaultAdultId = 'knight_aldric';
  static const String defaultChildId = 'animal_bear';

  static const List<CompanionSpec> allCompanions = [
    // Adult World: Knights
    CompanionSpec(
      id: 'knight_aldric',
      worldMode: WorldMode.adult,
      name: 'Sir Aldric',
      title: 'Vanguard of the Citadel',
      lore: 'A steadfast paladin whose rune-etched blade grows brighter with every mastered word.',
      primaryColor: Color(0xFF3B82F6),
      secondaryColor: Color(0xFFF59E0B),
      unlockCostCoins: 0,
      baseXpBonusPercent: 5,
      baseCoinBonusPercent: 5,
    ),
    CompanionSpec(
      id: 'knight_lyra',
      worldMode: WorldMode.adult,
      name: 'Lady Lyra',
      title: 'Arcane Spell-Knight',
      lore: 'Master of celestial lexicons, channeling sapphire starlight through her crystal halberd.',
      primaryColor: Color(0xFF8B5CF6),
      secondaryColor: Color(0xFF38BDF8),
      unlockCostCoins: 240,
      baseXpBonusPercent: 12,
      baseCoinBonusPercent: 8,
    ),
    CompanionSpec(
      id: 'knight_kael',
      worldMode: WorldMode.adult,
      name: 'Shadowblade Kael',
      title: 'Emerald Ranger',
      lore: 'Swift sentinel of the Whispering Woods who strikes with twin emerald-forged daggers.',
      primaryColor: Color(0xFF10B981),
      secondaryColor: Color(0xFF34D399),
      unlockCostCoins: 420,
      baseXpBonusPercent: 15,
      baseCoinBonusPercent: 15,
    ),

    // Children World: Animals
    CompanionSpec(
      id: 'animal_bear',
      worldMode: WorldMode.children,
      name: 'Barnaby',
      title: 'Brave Explorer Bear',
      lore: 'A warm-hearted bear cub who loves collecting shiny stars and new English words!',
      primaryColor: Color(0xFFD97706),
      secondaryColor: Color(0xFF0EA5E9),
      unlockCostCoins: 0,
      baseXpBonusPercent: 5,
      baseCoinBonusPercent: 5,
    ),
    CompanionSpec(
      id: 'animal_fox',
      worldMode: WorldMode.children,
      name: 'Pip',
      title: 'Clever Sky Fox',
      lore: 'Zippy orange fox with brass explorer goggles who spots hidden words in a flash!',
      primaryColor: Color(0xFFF97316),
      secondaryColor: Color(0xFF14B8A6),
      unlockCostCoins: 220,
      baseXpBonusPercent: 12,
      baseCoinBonusPercent: 10,
    ),
    CompanionSpec(
      id: 'animal_owl',
      worldMode: WorldMode.children,
      name: 'Luna',
      title: 'Starlight Owl',
      lore: 'A wise little owl with a starry wizard hat who knows every bedtime story.',
      primaryColor: Color(0xFF8B5CF6),
      secondaryColor: Color(0xFFFBBF24),
      unlockCostCoins: 380,
      baseXpBonusPercent: 16,
      baseCoinBonusPercent: 14,
    ),
  ];

  static const List<CompanionShopItem> allItems = [
    // Adult Armory Items
    CompanionShopItem(
      id: 'armory_sunfire_blade',
      worldMode: WorldMode.adult,
      slot: CompanionItemSlot.weaponOrToy,
      name: 'Sunfire Greatsword',
      description: 'Forged in solar embers. Illuminates your knight with golden flame.',
      costCoins: 140,
      xpBonusPercent: 8,
      coinBonusPercent: 4,
      primaryColor: Color(0xFFF59E0B),
      accentColor: Color(0xFFEF4444),
    ),
    CompanionShopItem(
      id: 'armory_astral_lance',
      worldMode: WorldMode.adult,
      slot: CompanionItemSlot.weaponOrToy,
      name: 'Astral Halberd',
      description: 'Starlight-infused polearm from the Babel Spire.',
      costCoins: 260,
      xpBonusPercent: 14,
      coinBonusPercent: 6,
      primaryColor: Color(0xFF38BDF8),
      accentColor: Color(0xFF8B5CF6),
    ),
    CompanionShopItem(
      id: 'armory_aegis_shield',
      worldMode: WorldMode.adult,
      slot: CompanionItemSlot.shieldOrBadge,
      name: 'Aegis of Dawn',
      description: 'Crested royal shield that radiates a protective golden rim.',
      costCoins: 130,
      xpBonusPercent: 4,
      coinBonusPercent: 8,
      primaryColor: Color(0xFFFBBF24),
      accentColor: Color(0xFF3B82F6),
    ),
    CompanionShopItem(
      id: 'armory_arcane_tome',
      worldMode: WorldMode.adult,
      slot: CompanionItemSlot.shieldOrBadge,
      name: 'Runed Grimoire',
      description: 'Orbiting lexicon tome that boosts wisdom and coin rewards.',
      costCoins: 240,
      xpBonusPercent: 10,
      coinBonusPercent: 12,
      primaryColor: Color(0xFFA855F7),
      accentColor: Color(0xFF22D3EE),
    ),
    CompanionShopItem(
      id: 'armory_royal_cloak',
      worldMode: WorldMode.adult,
      slot: CompanionItemSlot.cloakOrAura,
      name: 'Crimson Sovereign Mantle',
      description: 'Regal flowing cape worn by knights of the high citadel.',
      costCoins: 160,
      xpBonusPercent: 6,
      coinBonusPercent: 10,
      primaryColor: Color(0xFFDC2626),
      accentColor: Color(0xFFF59E0B),
    ),
    CompanionShopItem(
      id: 'armory_celestial_wings',
      worldMode: WorldMode.adult,
      slot: CompanionItemSlot.cloakOrAura,
      name: 'Celestial Aura Wings',
      description: 'Luminous arcane wings that shimmer behind your knight.',
      costCoins: 340,
      xpBonusPercent: 16,
      coinBonusPercent: 16,
      primaryColor: Color(0xFF38BDF8),
      accentColor: Color(0xFFFDE68A),
    ),

    // Children Treasure Chest Items
    CompanionShopItem(
      id: 'toy_star_wand',
      worldMode: WorldMode.children,
      slot: CompanionItemSlot.weaponOrToy,
      name: 'Starlight Wand',
      description: 'Waves a trail of happy golden stars!',
      costCoins: 120,
      xpBonusPercent: 8,
      coinBonusPercent: 6,
      primaryColor: Color(0xFFFBBF24),
      accentColor: Color(0xFFEC4899),
    ),
    CompanionShopItem(
      id: 'toy_compass',
      worldMode: WorldMode.children,
      slot: CompanionItemSlot.weaponOrToy,
      name: 'Rainbow Spyglass',
      description: 'Helps your animal buddy spot bonus coins!',
      costCoins: 220,
      xpBonusPercent: 12,
      coinBonusPercent: 10,
      primaryColor: Color(0xFF0EA5E9),
      accentColor: Color(0xFF10B981),
    ),
    CompanionShopItem(
      id: 'badge_explorer_hat',
      worldMode: WorldMode.children,
      slot: CompanionItemSlot.shieldOrBadge,
      name: 'Sunny Explorer Crown',
      description: 'A cheerful golden crown for top word explorers.',
      costCoins: 140,
      xpBonusPercent: 6,
      coinBonusPercent: 8,
      primaryColor: Color(0xFFF59E0B),
      accentColor: Color(0xFFFEF08A),
    ),
    CompanionShopItem(
      id: 'badge_wizard_hat',
      worldMode: WorldMode.children,
      slot: CompanionItemSlot.shieldOrBadge,
      name: 'Comet Wizard Hat',
      description: 'Sparkling starry hat filled with word magic!',
      costCoins: 240,
      xpBonusPercent: 14,
      coinBonusPercent: 10,
      primaryColor: Color(0xFF8B5CF6),
      accentColor: Color(0xFFFBBF24),
    ),
    CompanionShopItem(
      id: 'aura_firefly_glow',
      worldMode: WorldMode.children,
      slot: CompanionItemSlot.cloakOrAura,
      name: 'Firefly Cape',
      description: 'Cozy emerald cape surrounded by friendly fireflies.',
      costCoins: 150,
      xpBonusPercent: 8,
      coinBonusPercent: 8,
      primaryColor: Color(0xFF10B981),
      accentColor: Color(0xFFA7F3D0),
    ),
    CompanionShopItem(
      id: 'aura_rainbow_halo',
      worldMode: WorldMode.children,
      slot: CompanionItemSlot.cloakOrAura,
      name: 'Rainbow Sparkle Wings',
      description: 'Magical pastel wings that shimmer with every jump!',
      costCoins: 320,
      xpBonusPercent: 16,
      coinBonusPercent: 16,
      primaryColor: Color(0xFFEC4899),
      accentColor: Color(0xFF38BDF8),
    ),
  ];

  static List<CompanionSpec> companionsFor(WorldMode mode) =>
      allCompanions.where((c) => c.worldMode == mode).toList(growable: false);

  static List<CompanionShopItem> itemsFor(WorldMode mode) =>
      allItems.where((i) => i.worldMode == mode).toList(growable: false);

  static CompanionSpec byId(String id) => allCompanions.firstWhere(
        (c) => c.id == id,
        orElse: () => allCompanions.first,
      );

  static CompanionShopItem? itemById(String id) {
    for (final item in allItems) {
      if (item.id == id) return item;
    }
    return null;
  }
}
