import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:material_ui/material_ui.dart';

import 'companion.dart';

/// Five separate purchases sharing a look. Previewing one never grants gear
/// or a bonus. The price bands reuse the existing per-slot economy.
class WardrobeSet {
  const WardrobeSet({
    required this.key,
    required this.world,
    required this.setting,
    required this.band,
    required this.primary,
    required this.accent,
    required this.name,
    required this.names,
  }) : assert(band >= 0 && band <= 3);

  final String key;
  final WorldMode world;
  final String setting;
  final int band;
  final Color primary, accent;
  final String name;
  final Map<CompanionItemSlot, String> names;

  String idFor(CompanionItemSlot slot) {
    final prefix = switch (slot) {
      CompanionItemSlot.weaponOrToy => world.isChildren ? 'kid_toy' : 'weapon',
      CompanionItemSlot.outfit => world.isChildren ? 'kid_outfit' : 'outfit',
      CompanionItemSlot.headgear => world.isChildren ? 'kid_hat' : 'hat',
      CompanionItemSlot.shieldOrBadge =>
        world.isChildren ? 'kid_pocket' : 'offhand',
      CompanionItemSlot.cloakOrAura => world.isChildren ? 'kid_back' : 'back',
    };
    return '${prefix}_$key';
  }

  Map<String, String> get equipment => {
    for (final slot in names.keys) slot.storageKey: idFor(slot),
  };

  Iterable<CompanionShopItem> get pieces sync* {
    for (final entry in names.entries) {
      final slot = entry.key;
      final (price, xp, coins) = _stats(slot);
      yield CompanionShopItem(
        id: idFor(slot),
        slot: slot,
        worldMode: world,
        name: entry.value,
        description: name,
        costCoins: price,
        xpBonusPercent: xp,
        coinBonusPercent: coins,
        primaryColor: primary,
        accentColor: accent,
      );
    }
  }

  (int, int, int) _stats(CompanionItemSlot slot) {
    if (world.isChildren) {
      final (price, xp, coins) = switch (slot) {
        CompanionItemSlot.weaponOrToy => (60, 8, 5),
        CompanionItemSlot.outfit => (95, 5, 8),
        CompanionItemSlot.headgear => (70, 6, 6),
        CompanionItemSlot.shieldOrBadge => (80, 6, 7),
        CompanionItemSlot.cloakOrAura => (120, 7, 7),
      };
      return (price + 50 * band, xp + 2 * band, coins + 2 * band);
    }
    final prices = switch (slot) {
      CompanionItemSlot.weaponOrToy => const [
        (140, 8, 4),
        (210, 13, 7),
        (380, 22, 12),
        (510, 12, 15),
      ],
      CompanionItemSlot.outfit => const [
        (150, 8, 6),
        (200, 12, 9),
        (340, 22, 15),
        (540, 10, 16),
      ],
      CompanionItemSlot.headgear => const [
        (120, 5, 4),
        (150, 9, 6),
        (280, 16, 14),
        (455, 7, 14),
      ],
      CompanionItemSlot.shieldOrBadge => const [
        (90, 4, 6),
        (190, 12, 8),
        (400, 15, 9),
        (475, 9, 16),
      ],
      CompanionItemSlot.cloakOrAura => const [
        (130, 7, 6),
        (160, 6, 10),
        (340, 16, 16),
        (565, 11, 17),
      ],
    };
    return prices[band];
  }
}
