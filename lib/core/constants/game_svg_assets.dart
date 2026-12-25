/// Typed catalog of vector `.svg` game assets grouped by folder under
/// `assets/images/game_elements/`.
class GameSvgAssets {
  GameSvgAssets._();

  static const String _root = 'assets/images/game_elements';
  static const String _gems = '$_root/gems';
  static const String _sky = '$_root/sky';
  static const String _terrain = '$_root/terrain';
  static const String _rewards = '$_root/rewards';
  static const String _props = '$_root/props';

  // Elemental gems
  static const String gemBlue = '$_gems/gem_blue.svg';
  static const String gemRed = '$_gems/gem_red.svg';
  static const String gemGreen = '$_gems/gem_green.svg';
  static const String gemOrange = '$_gems/gem_orange.svg';
  static const List<String> gems = [gemBlue, gemGreen, gemOrange, gemRed];

  // Sky & atmosphere
  static const String cloud1 = '$_sky/cloud_1.svg';
  static const String cloud2 = '$_sky/cloud_2.svg';
  static const String cloud3 = '$_sky/cloud_3.svg';
  static const String moonFull = '$_sky/moon_full.svg';
  static const String moonCrescent = '$_sky/moon_crescent.svg';

  // Nature & terrain
  static const String tree1 = '$_terrain/tree_1.svg';
  static const String tree2 = '$_terrain/tree_2.svg';
  static const String tree3 = '$_terrain/tree_3.svg';
  static const String rockLow = '$_terrain/rock_low.svg';
  static const String rockPeak = '$_terrain/rock_peak.svg';

  // Trophies & rewards
  static const String trophyGold = '$_rewards/trophy_gold.svg';
  static const String trophySilver = '$_rewards/trophy_silver.svg';
  static const String trophyBronze = '$_rewards/trophy_bronze.svg';
  static const String coin = '$_rewards/coin.svg';
  static const String star = '$_rewards/star.svg';
  static const String heart = '$_rewards/heart.svg';
  static const String coinBag = '$_rewards/coin_bag.svg';

  // Interactive quest props
  static const String crateMystery = '$_props/crate_mystery.svg';
  static const String crateDanger = '$_props/crate_danger.svg';
  static const String crateWood = '$_props/crate_wood.svg';
  static const String signArrow = '$_props/sign_arrow.svg';
  static const String signBoard = '$_props/sign_board.svg';
  static const String skull = '$_props/skull.svg';
  static const String sword = '$_props/sword.svg';
}
