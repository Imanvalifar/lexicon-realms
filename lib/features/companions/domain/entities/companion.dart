import 'package:equatable/equatable.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:material_ui/material_ui.dart';

enum CompanionItemSlot {
  weaponOrToy,
  shieldOrBadge,
  cloakOrAura,
  headgear,
  outfit;

  String get storageKey => name;
}

class CompanionSpec extends Equatable {
  const CompanionSpec({
    required this.id,
    required this.worldMode,
    required this.name,
    required this.title,
    required this.lore,
    required this.primaryColor,
    required this.secondaryColor,
    required this.unlockCostCoins,
    required this.baseXpBonusPercent,
    required this.baseCoinBonusPercent,
  });

  final String id;
  final WorldMode worldMode;
  final String name;
  final String title;
  final String lore;
  final Color primaryColor;
  final Color secondaryColor;
  final int unlockCostCoins;
  final int baseXpBonusPercent;
  final int baseCoinBonusPercent;

  static int tierForLevel(int level) {
    if (level >= 9) return 4;
    if (level >= 6) return 3;
    if (level >= 3) return 2;
    return 1;
  }

  static String tierTitle(int level, WorldMode mode) {
    final tier = tierForLevel(level);
    if (mode.isAdult) {
      return switch (tier) {
        1 => 'Squire',
        2 => 'Paladin',
        3 => 'Grandmaster',
        _ => 'Mythic Sovereign',
      };
    }
    return switch (tier) {
      1 => 'Little Cub',
      2 => 'Trail Scout',
      3 => 'Forest Guardian',
      _ => 'Wonder Legend',
    };
  }

  static int upgradeCostCoins(int currentLevel) => 80 * currentLevel;

  static int xpBonusPercent(CompanionSpec spec, int level) =>
      spec.baseXpBonusPercent + (level - 1) * 4;

  static int coinBonusPercent(CompanionSpec spec, int level) =>
      spec.baseCoinBonusPercent + (level - 1) * 3;

  @override
  List<Object?> get props => [id, worldMode, name, unlockCostCoins];
}

class CompanionShopItem extends Equatable {
  const CompanionShopItem({
    required this.id,
    required this.worldMode,
    required this.slot,
    required this.name,
    required this.description,
    required this.costCoins,
    required this.xpBonusPercent,
    required this.coinBonusPercent,
    required this.primaryColor,
    required this.accentColor,
  });

  final String id;
  final WorldMode worldMode;
  final CompanionItemSlot slot;
  final String name;
  final String description;
  final int costCoins;
  final int xpBonusPercent;
  final int coinBonusPercent;
  final Color primaryColor;
  final Color accentColor;

  String get bonusLabel {
    final parts = <String>[];
    if (xpBonusPercent > 0) parts.add('+$xpBonusPercent% XP');
    if (coinBonusPercent > 0) parts.add('+$coinBonusPercent% Coins');
    return parts.join(' • ');
  }

  @override
  List<Object?> get props => [id, worldMode, slot, costCoins];
}
