import 'package:flutter/material.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';
import 'package:lexicon_realms/l10n/generated/app_localizations.dart';

export 'generated/app_localizations.dart';

/// Ergonomic access to the active [AppLocalizations] and typed lookups for
/// domain-identified content (rank titles, achievements, quests, modes).
///
/// Keeping these lookups here means domain entities stay pure Dart with stable
/// identifiers while every user-facing word lives in the ARB catalogs.
extension AppL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension LocalizedStrings on AppLocalizations {
  bool get isPersian => localeName == 'fa' || localeName.startsWith('fa_');

  String rankTitle(int level) {
    if (level >= 25) return rankGrandLinguist;
    if (level >= 20) return rankLexiconLegend;
    if (level >= 15) return rankGrammarSage;
    if (level >= 10) return rankWordKnight;
    if (level >= 6) return rankSpellWeaver;
    if (level >= 3) return rankWordApprentice;
    return rankNoviceExplorer;
  }

  String modeLabel(GameMode mode) => switch (mode) {
    GameMode.wordCatcher => modeWordCatcher,
    GameMode.spellForge => modeSpellForge,
    GameMode.runeBridge => modeRuneBridge,
    GameMode.bossBattle => modeBossBattle,
    GameMode.starMatch => 'Star Match',
    GameMode.skyHop => 'Sky Hopper',
    GameMode.treasureQuest => 'Treasure Quest',
  };

  String modeTagline(GameMode mode) => switch (mode) {
    GameMode.wordCatcher => modeWordCatcherTagline,
    GameMode.spellForge => modeSpellForgeTagline,
    GameMode.runeBridge => modeRuneBridgeTagline,
    GameMode.bossBattle => modeBossBattleTagline,
    GameMode.starMatch => 'Flip & match word pairs!',
    GameMode.skyHop => 'Pop the rising word balloons!',
    GameMode.treasureQuest => 'Crack crates to collect elemental gems!',
  };

  String modeInstruction(GameMode mode) => switch (mode) {
    GameMode.wordCatcher => modeWordCatcherInstruction,
    GameMode.spellForge => modeSpellForgeInstruction,
    GameMode.runeBridge => modeRuneBridgeInstruction,
    GameMode.bossBattle => modeBossBattleInstruction,
    GameMode.starMatch => 'Tap cards to flip them and match each English word with its meaning.',
    GameMode.skyHop => 'Tap the rising balloon that matches the prompt before it floats away!',
    GameMode.treasureQuest => 'Tap the mystery crate matching the prompt to unlock gems & coin combos!',
  };

  String achievementTitle(String id) => switch (id) {
    'first_words' => achFirstWordsTitle,
    'combo_5' => achCombo5Title,
    'stage_clear' => achStageClearTitle,
    'perfect_stage' => achPerfectStageTitle,
    'boss_slayer' => achBossSlayerTitle,
    'word_hunter_50' => achWordHunter50Title,
    'word_hunter_150' => achWordHunter150Title,
    'level_5' => achLevel5Title,
    'level_10' => achLevel10Title,
    'star_collector' => achStarCollectorTitle,
    'combo_10' => achCombo10Title,
    'streak_3' => achStreak3Title,
    _ => id,
  };

  String achievementDescription(String id) => switch (id) {
    'first_words' => achFirstWordsDesc,
    'combo_5' => achCombo5Desc,
    'stage_clear' => achStageClearDesc,
    'perfect_stage' => achPerfectStageDesc,
    'boss_slayer' => achBossSlayerDesc,
    'word_hunter_50' => achWordHunter50Desc,
    'word_hunter_150' => achWordHunter150Desc,
    'level_5' => achLevel5Desc,
    'level_10' => achLevel10Desc,
    'star_collector' => achStarCollectorDesc,
    'combo_10' => achCombo10Desc,
    'streak_3' => achStreak3Desc,
    _ => id,
  };

  String masteryLabel(ReviewCard? card) {
    if (card == null) return masteryNew;
    if (card.repetitions == 0 && card.totalReviews == 0) return masteryNew;
    if (card.repetitions == 0) return learning;
    if (card.repetitions <= 2) return familiar;
    if (card.repetitions <= 4) return strong;
    return mastered;
  }

  String questTitle(String id) => switch (id) {
    'daily_correct_20' => questCorrect20,
    'daily_complete_2' => questComplete2,
    'daily_review_5' => questReview5,
    _ => id,
  };

  /// Resolves a domain-emitted canonical English quest title to the active locale.
  String questTitleByText(String canonicalTitle) => switch (canonicalTitle) {
    'Answer 20 challenges correctly' => questCorrect20,
    'Win 2 game sessions (stages or reviews)' => questComplete2,
    'Practice 5 unique words' => questReview5,
    _ => canonicalTitle,
  };

  // ---------------------------------------------------------------------------
  // Campaign content (realms, stages, bosses) — keyed by stable JSON ids so the
  // domain stays locale-agnostic while every visible name is translated.
  // ---------------------------------------------------------------------------

  String realmName(String realmId, {String? fallback}) => switch (realmId) {
    'verdant_woods' => realmVerdantWoods,
    'crystal_caverns' => realmCrystalCaverns,
    'sky_citadel' => realmSkyCitadel,
    'babel_citadel' => realmBabelCitadel,
    _ => fallback ?? realmId,
  };

  String realmSubtitle(String realmId, {String? fallback}) => switch (realmId) {
    'verdant_woods' => realmVerdantWoodsSub,
    'crystal_caverns' => realmCrystalCavernsSub,
    'sky_citadel' => realmSkyCitadelSub,
    'babel_citadel' => realmBabelCitadelSub,
    _ => fallback ?? realmId,
  };

  String stageTitle(String? stageId, {String? fallback}) => switch (stageId) {
    'verdant_woods_1' => stageVerdantWoods1,
    'verdant_woods_2' => stageVerdantWoods2,
    'verdant_woods_3' => stageVerdantWoods3,
    'verdant_woods_4' => stageVerdantWoods4,
    'verdant_woods_5' => stageVerdantWoods5,
    'verdant_woods_6' => stageVerdantWoods6,
    'crystal_caverns_1' => stageCrystalCaverns1,
    'crystal_caverns_2' => stageCrystalCaverns2,
    'crystal_caverns_3' => stageCrystalCaverns3,
    'crystal_caverns_4' => stageCrystalCaverns4,
    'crystal_caverns_5' => stageCrystalCaverns5,
    'crystal_caverns_6' => stageCrystalCaverns6,
    'sky_citadel_1' => stageSkyCitadel1,
    'sky_citadel_2' => stageSkyCitadel2,
    'sky_citadel_3' => stageSkyCitadel3,
    'sky_citadel_4' => stageSkyCitadel4,
    'sky_citadel_5' => stageSkyCitadel5,
    'sky_citadel_6' => stageSkyCitadel6,
    'babel_citadel_1' => stageBabelCitadel1,
    'babel_citadel_2' => stageBabelCitadel2,
    'babel_citadel_3' => stageBabelCitadel3,
    'babel_citadel_4' => stageBabelCitadel4,
    'babel_citadel_5' => stageBabelCitadel5,
    'babel_citadel_6' => stageBabelCitadel6,
    _ => fallback ?? stageId ?? '',
  };

  /// Localized display title for a session: stage name, or the SRS review title.
  String sessionTitle(
    String? stageId,
    String fallback, {
    bool isSrsReview = false,
  }) {
    if (isSrsReview) return srsReviewTitle;
    if (stageId == null) return fallback;
    return stageTitle(stageId, fallback: fallback);
  }

  String bossName(String? canonical) => switch (canonical) {
    'Bramble Beast' => bossBrambleBeast,
    'Prism Golem' => bossPrismGolem,
    'Lord Syntax' => bossLordSyntax,
    'Captain Vocab' => bossCaptainVocab,
    'Colonel Collocate' => bossColonelCollocate,
    'Chrono Wraith' => bossChronoWraith,
    'Madame Metaphor' => bossMadameMetaphor,
    'Duke Doubt' => bossDukeDoubt,
    'Emperor Babel' => bossEmperorBabel,
    null || '' => babelTitan,
    _ => canonical,
  };

  String bossTitle(String? canonical) => switch (canonical) {
    'Keeper of the Whispering Woods' => bossTitleBrambleBeast,
    'Guardian of the Molten Anvil' => bossTitlePrismGolem,
    'Architect of the Sky Bridges' => bossTitleLordSyntax,
    'Scout of the Lexicon Guard' => bossTitleCaptainVocab,
    'Master of Fixed Phrases' => bossTitleColonelCollocate,
    'Twister of Verb Tenses' => bossTitleChronoWraith,
    'Weaver of Phrasal Magic' => bossTitleMadameMetaphor,
    'Sovereign of Conditionals' => bossTitleDukeDoubt,
    'Final Sovereign of the English Tongue' => bossTitleEmperorBabel,
    _ => canonical ?? '',
  };

  String categoryLabel(String canonical) => switch (canonical) {
    'Advanced Concepts' => categoryAdvancedConcepts,
    'Animals' => categoryAnimals,
    'Body & Clothes' => categoryBodyClothes,
    'Character' => categoryCharacter,
    'Colors & Adjectives' => categoryColorsAdjectives,
    'Communication' => categoryCommunication,
    'Daily Actions' => categoryDailyActions,
    'Education' => categoryEducation,
    'Emotions & Mind' => categoryEmotionsMind,
    'Environment' => categoryEnvironment,
    'Food & Drink' => categoryFoodDrink,
    'Growth & Skills' => categoryGrowthSkills,
    'Health & Feelings' => categoryHealthFeelings,
    'History & Culture' => categoryHistoryCulture,
    'Home & City' => categoryHomeCity,
    'Home & Objects' => categoryHomeObjects,
    'Nature' => categoryNature,
    'People & Family' => categoryPeopleFamily,
    'Places & Travel' => categoryPlacesTravel,
    'Shopping' => categoryShopping,
    'Shopping & Money' => categoryShoppingMoney,
    'Society' => categorySociety,
    'Sports & Hobbies' => categorySportsHobbies,
    'Technology' => categoryTechnology,
    'Thinking' => categoryThinking,
    'Time & Plans' => categoryTimePlans,
    'Travel' => categoryTravel,
    'Work & Business' => categoryWorkBusiness,
    'Work & Jobs' => categoryWorkJobs,
    _ => canonical,
  };

  String posLabel(String pos) => switch (pos) {
    'noun' => posNoun,
    'adjective' => posAdjective,
    'verb' => posVerb,
    'adverb' => posAdverb,
    'pronoun' => posPronoun,
    'preposition' => posPreposition,
    'conjunction' => posConjunction,
    'determiner' => posDeterminer,
    'numeral' => posNumeral,
    'interjection' => posInterjection,
    _ => pos,
  };
}
