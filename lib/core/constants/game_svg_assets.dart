import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:material_ui/material_ui.dart';

enum GameIcon {
  armor,
  bolt,
  cape,
  chest,
  coin,
  crown,
  gem,
  heart,
  helmet,
  shield,
  star,
  sword,
}

/// Resolve the world once, before selecting an icon, sprite sheet or scene.
enum GameArt {
  adult,
  kid;

  static GameArt forMode(WorldMode mode) => mode.isChildren ? kid : adult;
  static GameArt of(BuildContext context) => forMode(context.worldPalette.mode);

  String get root => 'assets/images/$name';
  String get _elements => '$root/game_elements';
  String get _props => '$_elements/props';
  String icon(GameIcon icon) => '$root/icons/icon_${icon.name}.svg';
  String get coin => icon(GameIcon.coin);

  String get gemBlue => '$_elements/gems/gem_blue.svg';
  String get gemRed => '$_elements/gems/gem_red.svg';
  String get gemGreen => '$_elements/gems/gem_green.svg';
  String get gemOrange => '$_elements/gems/gem_orange.svg';
  List<String> get gems => [gemBlue, gemGreen, gemOrange, gemRed];
  String get rockPeak => '$_elements/terrain/rock_peak.svg';
  String get trophyGold => '$_elements/rewards/trophy_gold.svg';
  String get trophySilver => '$_elements/rewards/trophy_silver.svg';
  String get trophyBronze => '$_elements/rewards/trophy_bronze.svg';

  String get crateMystery => '$_props/crate_mystery.svg';
  String get crateDanger =>
      this == kid ? chestClosed : '$_props/crate_danger.svg';
  String get chestClosed => '$_props/chest_closed.svg';
  String get chestOpen => '$_props/chest_open.svg';
  String get magicAnvil => '$_props/magic_anvil.svg';
  String get prismAtlas => '$_props/prism_putt.webp';
  String get orchardAtlas => '$_props/orchard.webp';
}
