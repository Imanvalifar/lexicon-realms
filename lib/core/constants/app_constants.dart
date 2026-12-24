abstract final class AppConstants {
  static const String appName = 'Lexicon Realms';
  static const String tagline = 'Master English Through Adventure';

  // Storage keys
  static const String kPlayerProfileKey = 'player_profile_v1';
  static const String kSrsCardsKey = 'srs_cards_v1';
  static const String kStageProgressKey = 'stage_progress_v1';
  static const String kSettingsKey = 'app_settings_v1';

  // Progression math
  static int xpRequiredForLevel(int level) => 100 + (level - 1) * 50;

  static String rankTitleForLevel(int level) {
    if (level >= 25) return 'Grand Linguist';
    if (level >= 20) return 'Lexicon Legend';
    if (level >= 15) return 'Grammar Sage';
    if (level >= 10) return 'Word Knight';
    if (level >= 6) return 'Spell Weaver';
    if (level >= 3) return 'Word Apprentice';
    return 'Novice Explorer';
  }

  // Virtual canvas resolution shared by all Flame worlds
  static const double gameWidth = 1280;
  static const double gameHeight = 720;
}
