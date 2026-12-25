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

  String mapName(String mapId, {String? fallback}) => switch (mapId) {
    'wildpaw_isle' => mapWildpawIsle,
    'feast_harbor' => mapFeastHarbor,
    'emerald_wilds' => mapEmeraldWilds,
    'prism_reef' => mapPrismReef,
    'hearthstone_village' => mapHearthstoneVillage,
    'tailors_cove' => mapTailorsCove,
    'cobble_cottage_isle' => mapCobbleCottageIsle,
    'wayfarers_archipelago' => mapWayfarersArchipelago,
    'clockwork_quay' => mapClockworkQuay,
    'apothecary_atoll' => mapApothecaryAtoll,
    'artisans_dockyard' => mapArtisansDockyard,
    'scholars_spire' => mapScholarsSpire,
    'merchant_guild_isle' => mapMerchantGuildIsle,
    'parley_point' => mapParleyPoint,
    'summit_of_trials' => mapSummitOfTrials,
    'crown_of_honor' => mapCrownOfHonor,
    'isle_of_riddles' => mapIsleOfRiddles,
    'astral_observatory' => mapAstralObservatory,
    _ => fallback ?? mapId,
  };

  String mapSubtitle(String mapId, {String? fallback}) => switch (mapId) {
    'wildpaw_isle' => mapWildpawIsleSub,
    'feast_harbor' => mapFeastHarborSub,
    'emerald_wilds' => mapEmeraldWildsSub,
    'prism_reef' => mapPrismReefSub,
    'hearthstone_village' => mapHearthstoneVillageSub,
    'tailors_cove' => mapTailorsCoveSub,
    'cobble_cottage_isle' => mapCobbleCottageIsleSub,
    'wayfarers_archipelago' => mapWayfarersArchipelagoSub,
    'clockwork_quay' => mapClockworkQuaySub,
    'apothecary_atoll' => mapApothecaryAtollSub,
    'artisans_dockyard' => mapArtisansDockyardSub,
    'scholars_spire' => mapScholarsSpireSub,
    'merchant_guild_isle' => mapMerchantGuildIsleSub,
    'parley_point' => mapParleyPointSub,
    'summit_of_trials' => mapSummitOfTrialsSub,
    'crown_of_honor' => mapCrownOfHonorSub,
    'isle_of_riddles' => mapIsleOfRiddlesSub,
    'astral_observatory' => mapAstralObservatorySub,
    _ => fallback ?? mapId,
  };

  String stageTitle(String? stageId, {String? fallback}) => switch (stageId) {
    'wildpaw_isle_1' => stageWildpawIsle1,
    'wildpaw_isle_2' => stageWildpawIsle2,
    'wildpaw_isle_3' => stageWildpawIsle3,
    'wildpaw_isle_4' => stageWildpawIsle4,
    'wildpaw_isle_5' => stageWildpawIsle5,
    'wildpaw_isle_6' => stageWildpawIsle6,
    'wildpaw_isle_7' => stageWildpawIsle7,
    'wildpaw_isle_8' => stageWildpawIsle8,
    'wildpaw_isle_9' => stageWildpawIsle9,
    'wildpaw_isle_10' => stageWildpawIsle10,
    'feast_harbor_1' => stageFeastHarbor1,
    'feast_harbor_2' => stageFeastHarbor2,
    'feast_harbor_3' => stageFeastHarbor3,
    'feast_harbor_4' => stageFeastHarbor4,
    'feast_harbor_5' => stageFeastHarbor5,
    'feast_harbor_6' => stageFeastHarbor6,
    'feast_harbor_7' => stageFeastHarbor7,
    'feast_harbor_8' => stageFeastHarbor8,
    'feast_harbor_9' => stageFeastHarbor9,
    'feast_harbor_10' => stageFeastHarbor10,
    'emerald_wilds_1' => stageEmeraldWilds1,
    'emerald_wilds_2' => stageEmeraldWilds2,
    'emerald_wilds_3' => stageEmeraldWilds3,
    'emerald_wilds_4' => stageEmeraldWilds4,
    'emerald_wilds_5' => stageEmeraldWilds5,
    'emerald_wilds_6' => stageEmeraldWilds6,
    'emerald_wilds_7' => stageEmeraldWilds7,
    'emerald_wilds_8' => stageEmeraldWilds8,
    'emerald_wilds_9' => stageEmeraldWilds9,
    'emerald_wilds_10' => stageEmeraldWilds10,
    'prism_reef_1' => stagePrismReef1,
    'prism_reef_2' => stagePrismReef2,
    'prism_reef_3' => stagePrismReef3,
    'prism_reef_4' => stagePrismReef4,
    'prism_reef_5' => stagePrismReef5,
    'prism_reef_6' => stagePrismReef6,
    'prism_reef_7' => stagePrismReef7,
    'prism_reef_8' => stagePrismReef8,
    'prism_reef_9' => stagePrismReef9,
    'prism_reef_10' => stagePrismReef10,
    'hearthstone_village_1' => stageHearthstoneVillage1,
    'hearthstone_village_2' => stageHearthstoneVillage2,
    'hearthstone_village_3' => stageHearthstoneVillage3,
    'hearthstone_village_4' => stageHearthstoneVillage4,
    'hearthstone_village_5' => stageHearthstoneVillage5,
    'hearthstone_village_6' => stageHearthstoneVillage6,
    'hearthstone_village_7' => stageHearthstoneVillage7,
    'hearthstone_village_8' => stageHearthstoneVillage8,
    'hearthstone_village_9' => stageHearthstoneVillage9,
    'hearthstone_village_10' => stageHearthstoneVillage10,
    'tailors_cove_1' => stageTailorsCove1,
    'tailors_cove_2' => stageTailorsCove2,
    'tailors_cove_3' => stageTailorsCove3,
    'tailors_cove_4' => stageTailorsCove4,
    'tailors_cove_5' => stageTailorsCove5,
    'tailors_cove_6' => stageTailorsCove6,
    'tailors_cove_7' => stageTailorsCove7,
    'tailors_cove_8' => stageTailorsCove8,
    'tailors_cove_9' => stageTailorsCove9,
    'tailors_cove_10' => stageTailorsCove10,
    'cobble_cottage_isle_1' => stageCobbleCottageIsle1,
    'cobble_cottage_isle_2' => stageCobbleCottageIsle2,
    'cobble_cottage_isle_3' => stageCobbleCottageIsle3,
    'cobble_cottage_isle_4' => stageCobbleCottageIsle4,
    'cobble_cottage_isle_5' => stageCobbleCottageIsle5,
    'cobble_cottage_isle_6' => stageCobbleCottageIsle6,
    'cobble_cottage_isle_7' => stageCobbleCottageIsle7,
    'cobble_cottage_isle_8' => stageCobbleCottageIsle8,
    'cobble_cottage_isle_9' => stageCobbleCottageIsle9,
    'cobble_cottage_isle_10' => stageCobbleCottageIsle10,
    'wayfarers_archipelago_1' => stageWayfarersArchipelago1,
    'wayfarers_archipelago_2' => stageWayfarersArchipelago2,
    'wayfarers_archipelago_3' => stageWayfarersArchipelago3,
    'wayfarers_archipelago_4' => stageWayfarersArchipelago4,
    'wayfarers_archipelago_5' => stageWayfarersArchipelago5,
    'wayfarers_archipelago_6' => stageWayfarersArchipelago6,
    'wayfarers_archipelago_7' => stageWayfarersArchipelago7,
    'wayfarers_archipelago_8' => stageWayfarersArchipelago8,
    'wayfarers_archipelago_9' => stageWayfarersArchipelago9,
    'wayfarers_archipelago_10' => stageWayfarersArchipelago10,
    'clockwork_quay_1' => stageClockworkQuay1,
    'clockwork_quay_2' => stageClockworkQuay2,
    'clockwork_quay_3' => stageClockworkQuay3,
    'clockwork_quay_4' => stageClockworkQuay4,
    'clockwork_quay_5' => stageClockworkQuay5,
    'clockwork_quay_6' => stageClockworkQuay6,
    'clockwork_quay_7' => stageClockworkQuay7,
    'clockwork_quay_8' => stageClockworkQuay8,
    'clockwork_quay_9' => stageClockworkQuay9,
    'clockwork_quay_10' => stageClockworkQuay10,
    'apothecary_atoll_1' => stageApothecaryAtoll1,
    'apothecary_atoll_2' => stageApothecaryAtoll2,
    'apothecary_atoll_3' => stageApothecaryAtoll3,
    'apothecary_atoll_4' => stageApothecaryAtoll4,
    'apothecary_atoll_5' => stageApothecaryAtoll5,
    'apothecary_atoll_6' => stageApothecaryAtoll6,
    'apothecary_atoll_7' => stageApothecaryAtoll7,
    'apothecary_atoll_8' => stageApothecaryAtoll8,
    'apothecary_atoll_9' => stageApothecaryAtoll9,
    'apothecary_atoll_10' => stageApothecaryAtoll10,
    'artisans_dockyard_1' => stageArtisansDockyard1,
    'artisans_dockyard_2' => stageArtisansDockyard2,
    'artisans_dockyard_3' => stageArtisansDockyard3,
    'artisans_dockyard_4' => stageArtisansDockyard4,
    'artisans_dockyard_5' => stageArtisansDockyard5,
    'artisans_dockyard_6' => stageArtisansDockyard6,
    'artisans_dockyard_7' => stageArtisansDockyard7,
    'artisans_dockyard_8' => stageArtisansDockyard8,
    'artisans_dockyard_9' => stageArtisansDockyard9,
    'artisans_dockyard_10' => stageArtisansDockyard10,
    'scholars_spire_1' => stageScholarsSpire1,
    'scholars_spire_2' => stageScholarsSpire2,
    'scholars_spire_3' => stageScholarsSpire3,
    'scholars_spire_4' => stageScholarsSpire4,
    'scholars_spire_5' => stageScholarsSpire5,
    'scholars_spire_6' => stageScholarsSpire6,
    'scholars_spire_7' => stageScholarsSpire7,
    'scholars_spire_8' => stageScholarsSpire8,
    'scholars_spire_9' => stageScholarsSpire9,
    'scholars_spire_10' => stageScholarsSpire10,
    'merchant_guild_isle_1' => stageMerchantGuildIsle1,
    'merchant_guild_isle_2' => stageMerchantGuildIsle2,
    'merchant_guild_isle_3' => stageMerchantGuildIsle3,
    'merchant_guild_isle_4' => stageMerchantGuildIsle4,
    'merchant_guild_isle_5' => stageMerchantGuildIsle5,
    'merchant_guild_isle_6' => stageMerchantGuildIsle6,
    'merchant_guild_isle_7' => stageMerchantGuildIsle7,
    'merchant_guild_isle_8' => stageMerchantGuildIsle8,
    'merchant_guild_isle_9' => stageMerchantGuildIsle9,
    'merchant_guild_isle_10' => stageMerchantGuildIsle10,
    'parley_point_1' => stageParleyPoint1,
    'parley_point_2' => stageParleyPoint2,
    'parley_point_3' => stageParleyPoint3,
    'parley_point_4' => stageParleyPoint4,
    'parley_point_5' => stageParleyPoint5,
    'parley_point_6' => stageParleyPoint6,
    'parley_point_7' => stageParleyPoint7,
    'parley_point_8' => stageParleyPoint8,
    'parley_point_9' => stageParleyPoint9,
    'parley_point_10' => stageParleyPoint10,
    'summit_of_trials_1' => stageSummitOfTrials1,
    'summit_of_trials_2' => stageSummitOfTrials2,
    'summit_of_trials_3' => stageSummitOfTrials3,
    'summit_of_trials_4' => stageSummitOfTrials4,
    'summit_of_trials_5' => stageSummitOfTrials5,
    'summit_of_trials_6' => stageSummitOfTrials6,
    'summit_of_trials_7' => stageSummitOfTrials7,
    'summit_of_trials_8' => stageSummitOfTrials8,
    'summit_of_trials_9' => stageSummitOfTrials9,
    'summit_of_trials_10' => stageSummitOfTrials10,
    'crown_of_honor_1' => stageCrownOfHonor1,
    'crown_of_honor_2' => stageCrownOfHonor2,
    'crown_of_honor_3' => stageCrownOfHonor3,
    'crown_of_honor_4' => stageCrownOfHonor4,
    'crown_of_honor_5' => stageCrownOfHonor5,
    'crown_of_honor_6' => stageCrownOfHonor6,
    'crown_of_honor_7' => stageCrownOfHonor7,
    'crown_of_honor_8' => stageCrownOfHonor8,
    'crown_of_honor_9' => stageCrownOfHonor9,
    'crown_of_honor_10' => stageCrownOfHonor10,
    'isle_of_riddles_1' => stageIsleOfRiddles1,
    'isle_of_riddles_2' => stageIsleOfRiddles2,
    'isle_of_riddles_3' => stageIsleOfRiddles3,
    'isle_of_riddles_4' => stageIsleOfRiddles4,
    'isle_of_riddles_5' => stageIsleOfRiddles5,
    'isle_of_riddles_6' => stageIsleOfRiddles6,
    'isle_of_riddles_7' => stageIsleOfRiddles7,
    'isle_of_riddles_8' => stageIsleOfRiddles8,
    'isle_of_riddles_9' => stageIsleOfRiddles9,
    'isle_of_riddles_10' => stageIsleOfRiddles10,
    'astral_observatory_1' => stageAstralObservatory1,
    'astral_observatory_2' => stageAstralObservatory2,
    'astral_observatory_3' => stageAstralObservatory3,
    'astral_observatory_4' => stageAstralObservatory4,
    'astral_observatory_5' => stageAstralObservatory5,
    'astral_observatory_6' => stageAstralObservatory6,
    'astral_observatory_7' => stageAstralObservatory7,
    'astral_observatory_8' => stageAstralObservatory8,
    'astral_observatory_9' => stageAstralObservatory9,
    'astral_observatory_10' => stageAstralObservatory10,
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
    'Grumbleclaw' => bossGrumbleclaw,
    'Chef Marrowbone' => bossChefMarrowbone,
    'Thornback' => bossThornback,
    'Lady Chroma' => bossLadyChroma,
    'Matriarch Mira' => bossMatriarchMira,
    'Baron Buttonhook' => bossBaronButtonhook,
    'Madame Mantelpiece' => bossMadameMantelpiece,
    'Captain Wayfarer' => bossCaptainWayfarer,
    'Clockwork Quill' => bossClockworkQuill,
    'Doctor Doldrum' => bossDoctorDoldrum,
    'Foreman Ironhand' => bossForemanIronhand,
    'Professor Ponder' => bossProfessorPonder,
    'Guildmaster Goldscale' => bossGuildmasterGoldscale,
    'Signalmaster Echo' => bossSignalmasterEcho,
    'Summit Sage' => bossSummitSage,
    'The Hollow Crown' => bossTheHollowCrown,
    'The Sphinx of Ink' => bossTheSphinxOfInk,
    'Astral Archon' => bossAstralArchon,
    null || '' => babelTitan,
    _ => canonical,
  };

  String bossTitle(String? canonical) => switch (canonical) {
    'Guardian of the Wildpaw Grove' => bossTitleGrumbleclaw,
    'Sovereign of the Spice Cauldron' => bossTitleChefMarrowbone,
    'Keeper of the Emerald Heart' => bossTitleThornback,
    'Mistress of the Prism Storm' => bossTitleLadyChroma,
    'Warden of Hearthstone' => bossTitleMatriarchMira,
    'Master of the Tailor\'s Loom' => bossTitleBaronButtonhook,
    'Spirit of the Old Cottage' => bossTitleMadameMantelpiece,
    'Admiral of the Endless Compass' => bossTitleCaptainWayfarer,
    'Overseer of the Busy Quay' => bossTitleClockworkQuill,
    'Apothecary of Aching Hearts' => bossTitleDoctorDoldrum,
    'Boss of the Artisan Dockyard' => bossTitleForemanIronhand,
    'Headmaster of the Scholar\'s Spire' => bossTitleProfessorPonder,
    'Treasurer of the Merchant Isle' => bossTitleGuildmasterGoldscale,
    'Voice of Parley Point' => bossTitleSignalmasterEcho,
    'Trial-Maker of the Rising Peak' => bossTitleSummitSage,
    'Warden of the Honor Keep' => bossTitleTheHollowCrown,
    'Weaver of the Isle\'s Riddles' => bossTitleTheSphinxOfInk,
    'Keeper of the Cosmic Observatory' => bossTitleAstralArchon,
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
