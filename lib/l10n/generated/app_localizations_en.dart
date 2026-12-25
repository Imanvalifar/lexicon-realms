// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lexicon Realms';

  @override
  String get appTagline => 'Master English Through Adventure';

  @override
  String get navJourney => 'Journey';

  @override
  String get navRealms => 'Realms';

  @override
  String get navLexicon => 'Lexicon';

  @override
  String get navTrophies => 'Trophies';

  @override
  String get settings => 'Settings';

  @override
  String get retry => 'Retry';

  @override
  String get done => 'Done';

  @override
  String helloHero(String name, int level) {
    return 'Hello, $name • Lv $level';
  }

  @override
  String heroLevelProgress(int level) {
    return 'Level $level Progress';
  }

  @override
  String xpOf(int xp, int req) {
    return '$xp / $req XP';
  }

  @override
  String get stars => 'Stars';

  @override
  String get stages => 'Stages';

  @override
  String get bestCombo => 'Best Combo';

  @override
  String get accuracy => 'Accuracy';

  @override
  String get continueAdventure => 'Continue Adventure';

  @override
  String get loadingAdventure => 'Loading your adventure...';

  @override
  String stageSummary(String mode, int index, String levels) {
    return '$mode • Stage $index • $levels';
  }

  @override
  String get bossChallengeSuffix => '• Boss Challenge';

  @override
  String get smartReviewDojo => 'Smart Review Dojo';

  @override
  String get allCaughtUp => 'All caught up!';

  @override
  String dueCount(int count) {
    return '$count due';
  }

  @override
  String masteredCount(int count) {
    return '$count mastered';
  }

  @override
  String trackedCount(int count) {
    return '$count tracked';
  }

  @override
  String reviewPromptDue(int count) {
    return 'Spaced repetition found $count words ready for review. Reviewing them now locks them into long-term memory.';
  }

  @override
  String get reviewPromptNone =>
      'No overdue flashcards. Start a Smart Review warm-up to discover and reinforce new words across your level.';

  @override
  String get startSmartReview => 'Start Smart Review';

  @override
  String get openReviewDojo => 'Open Review Dojo';

  @override
  String dueWordsToday(int count) {
    return '$count words due for review today';
  }

  @override
  String get noDueCardsWarmup => 'No due cards — great warm-up session!';

  @override
  String get dailyQuests => 'Daily Quests';

  @override
  String get todaysQuests => 'Today’s Quests';

  @override
  String get quickPractice => 'Quick Practice';

  @override
  String get quickPracticeSubtitle =>
      'Jump straight into any mini-game at your level.';

  @override
  String practiceMode(String mode) {
    return '$mode Practice';
  }

  @override
  String searchWords(int count) {
    return 'Search $count words (English or فارسی)...';
  }

  @override
  String get all => 'All';

  @override
  String get allCategories => 'All Categories';

  @override
  String wordsCount(int count) {
    return '$count words';
  }

  @override
  String srsSummary(int mastered, int due) {
    return '$mastered mastered • $due due today';
  }

  @override
  String wordMeta(String phonetic, String pos, String level, String category) {
    return '$phonetic  •  $pos  •  $level  •  $category';
  }

  @override
  String get masteryNew => 'New';

  @override
  String get learning => 'Learning';

  @override
  String get familiar => 'Familiar';

  @override
  String get strong => 'Strong';

  @override
  String get mastered => 'Mastered';

  @override
  String get synonyms => 'Synonyms';

  @override
  String get antonyms => 'Antonyms';

  @override
  String get collocations => 'Collocations';

  @override
  String get memoryMastery => 'Memory Mastery (SM-2)';

  @override
  String get noMatchingWords => 'No matching words found.';

  @override
  String get notYetReviewed =>
      'Not yet reviewed — play games to train this word!';

  @override
  String get achievements => 'Achievements';

  @override
  String get stagesWon => 'Stages Won';

  @override
  String get perfectRuns => 'Perfect Runs';

  @override
  String get bossesSlain => 'Bosses Slain';

  @override
  String get totalStars => 'Total Stars';

  @override
  String get wordsSeen => 'Words Seen';

  @override
  String get longestStreak => 'Longest Streak';

  @override
  String realmStars(int earned, int total) {
    return '$earned/$total Stars';
  }

  @override
  String unlockRealmWithStars(String realm, int stars) {
    return 'Unlock $realm with $stars stars.';
  }

  @override
  String completeStageFirst(int index) {
    return 'Complete stage $index in this realm first.';
  }

  @override
  String stageGoals(
    String mode,
    int index,
    String levels,
    int goals,
    int hearts,
  ) {
    return '$mode • Stage $index • $levels • $goals goals • $hearts hearts';
  }

  @override
  String xpReward(int xp) {
    return '+$xp XP';
  }

  @override
  String get heroName => 'Hero Name';

  @override
  String get soundEffects => 'Sound Effects';

  @override
  String get soundEffectsSub => 'Chimes, pops, spells and impacts';

  @override
  String get backgroundMusic => 'Background Music';

  @override
  String get backgroundMusicSub => 'Ambient fantasy music loop';

  @override
  String get pronunciationTts => 'Pronunciation (TTS)';

  @override
  String get pronunciationTtsSub => 'Speak words and sentences aloud';

  @override
  String get persianHints => 'Persian Hints (فارسی)';

  @override
  String get persianHintsSub => 'Bilingual translations & grammar tips';

  @override
  String get language => 'Interface Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get modeWordCatcher => 'Word Catcher';

  @override
  String get modeWordCatcherTagline =>
      'Steer your spirit catcher and catch the right word';

  @override
  String get modeWordCatcherInstruction =>
      'Drag anywhere or use ← → / A D keys to catch the matching word bubble';

  @override
  String get modeSpellForge => 'Spell Forge';

  @override
  String get modeSpellForgeTagline =>
      'Tap letter crystals to forge the hidden word';

  @override
  String get modeSpellForgeInstruction =>
      'Tap letter crystals (or type on keyboard) to spell the word. Tap a socket to remove it.';

  @override
  String get modeRuneBridge => 'Rune Bridge';

  @override
  String get modeRuneBridgeTagline =>
      'Arrange word runes to build a grammar bridge';

  @override
  String get modeRuneBridgeInstruction =>
      'Tap runes in order to form the sentence. Tap a placed rune to return it.';

  @override
  String get modeBossBattle => 'Boss Battle';

  @override
  String get modeBossBattleTagline =>
      'Cast English spells to vanquish the boss';

  @override
  String get modeBossBattleInstruction =>
      'Choose the correct answer before the turn timer runs out. Hints remove wrong runes.';

  @override
  String modeTaglineLine(String mode, String tagline) {
    return '$mode — $tagline';
  }

  @override
  String get rankGrandLinguist => 'Grand Linguist';

  @override
  String get rankLexiconLegend => 'Lexicon Legend';

  @override
  String get rankGrammarSage => 'Grammar Sage';

  @override
  String get rankWordKnight => 'Word Knight';

  @override
  String get rankSpellWeaver => 'Spell Weaver';

  @override
  String get rankWordApprentice => 'Word Apprentice';

  @override
  String get rankNoviceExplorer => 'Novice Explorer';

  @override
  String get achFirstWordsTitle => 'First Steps';

  @override
  String get achFirstWordsDesc => 'Answer 10 challenges correctly';

  @override
  String get achCombo5Title => 'On Fire';

  @override
  String get achCombo5Desc => 'Reach a 5x combo streak';

  @override
  String get achStageClearTitle => 'Pathfinder';

  @override
  String get achStageClearDesc => 'Complete your first stage';

  @override
  String get achPerfectStageTitle => 'Flawless Victory';

  @override
  String get achPerfectStageDesc =>
      'Finish a stage with full hearts and 0 mistakes';

  @override
  String get achBossSlayerTitle => 'Boss Slayer';

  @override
  String get achBossSlayerDesc => 'Defeat your first realm boss';

  @override
  String get achWordHunter50Title => 'Word Hunter';

  @override
  String get achWordHunter50Desc => 'Encounter 50 unique vocabulary words';

  @override
  String get achWordHunter150Title => 'Lexicon Collector';

  @override
  String get achWordHunter150Desc => 'Encounter 150 unique vocabulary words';

  @override
  String get achLevel5Title => 'Rising Scholar';

  @override
  String get achLevel5Desc => 'Reach player level 5';

  @override
  String get achLevel10Title => 'Word Knight';

  @override
  String get achLevel10Desc => 'Reach player level 10';

  @override
  String get achStarCollectorTitle => 'Star Collector';

  @override
  String get achStarCollectorDesc => 'Earn 20 stars across the realms';

  @override
  String get achCombo10Title => 'Unstoppable';

  @override
  String get achCombo10Desc => 'Reach a 10x combo streak';

  @override
  String get achStreak3Title => 'Daily Devotion';

  @override
  String get achStreak3Desc => 'Keep a 3-day learning streak';

  @override
  String get questCorrect20 => 'Answer 20 challenges correctly';

  @override
  String get questComplete2 => 'Win 2 game sessions (stages or reviews)';

  @override
  String get questReview5 => 'Practice 5 unique words';

  @override
  String get adventurePaused => 'Adventure Paused';

  @override
  String get resume => 'Resume';

  @override
  String get restart => 'Restart';

  @override
  String get exitToMap => 'Exit to Map';

  @override
  String get heroMage => 'HERO MAGE';

  @override
  String get enraged => 'ENRAGED!';

  @override
  String get babelTitan => 'Babel Titan';

  @override
  String get getReady => 'GET READY!';

  @override
  String get listen => 'Listen';

  @override
  String get hint => 'Hint';

  @override
  String get backspace => 'Backspace';

  @override
  String get clearBridge => 'Clear bridge';

  @override
  String get kindCatchTheWord => 'CATCH THE WORD';

  @override
  String get kindFindTheWord => 'FIND THE WORD';

  @override
  String kindSpellTheWord(int count) {
    return 'SPELL THE WORD • $count LETTERS';
  }

  @override
  String kindGrammarTopic(String topic) {
    return 'GRAMMAR TOPIC • $topic';
  }

  @override
  String get kindSynonymSpell => 'SYNONYM SPELL';

  @override
  String get kindOppositeHex => 'OPPOSITE HEX';

  @override
  String get kindWordTranslation => 'WORD TRANSLATION';

  @override
  String get kindGrammarScroll => 'GRAMMAR SCROLL • FILL THE BLANK';

  @override
  String get arrangeRunesPrompt =>
      'Arrange the runes to build an English sentence';

  @override
  String get feedbackCorrect => 'Correct!';

  @override
  String feedbackAmazingStreak(int combo) {
    return 'Amazing! ${combo}x Streak!';
  }

  @override
  String get feedbackNotQuite => 'Not quite — here is the answer';

  @override
  String get praisePerfect => 'Perfect!';

  @override
  String get praiseExcellent => 'Excellent!';

  @override
  String get praiseSpotOn => 'Spot on!';

  @override
  String get praiseWellDone => 'Well done!';

  @override
  String get praiseNiceCatch => 'Nice catch!';

  @override
  String praiseBrilliant(int combo) {
    return 'Brilliant! ${combo}x streak!';
  }

  @override
  String praiseLegendary(int combo) {
    return 'LEGENDARY! ${combo}x streak!';
  }

  @override
  String praiseUnstoppable(int combo) {
    return 'UNSTOPPABLE! ${combo}x combo!';
  }

  @override
  String correctAnswerPrefix(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get errorFailedCurriculum => 'Failed to load curriculum data.';

  @override
  String get errorNoChallenges => 'No challenges available.';

  @override
  String get stageComplete => 'Stage Complete!';

  @override
  String get reviewComplete => 'Review Complete!';

  @override
  String get tryAgainHero => 'Try Again, Hero!';

  @override
  String get score => 'Score';

  @override
  String get xpEarned => 'XP Earned';

  @override
  String get coins => 'Coins';

  @override
  String levelUpBanner(int level, String rank) {
    return 'LEVEL UP! Now Level $level • $rank';
  }

  @override
  String achievementBanner(String title, int coins) {
    return 'Achievement: $title (+$coins coins)';
  }

  @override
  String questDoneBanner(String title) {
    return 'Quest Done: $title';
  }

  @override
  String learnFromMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
    );
    return 'Learn from your $_temp0';
  }

  @override
  String get home => 'Home';

  @override
  String get playAgain => 'Play Again';

  @override
  String get nextStage => 'Next Stage';

  @override
  String get reviewEncouragement =>
      'You can use the Smart Review Dojo for extra practice.';

  @override
  String get floatMissed => 'Missed!';

  @override
  String get floatCatchThis => 'Catch this one!';

  @override
  String floatForged(int points) {
    return 'FORGED! +$points';
  }

  @override
  String floatPerfectBridge(int points) {
    return 'Perfect Bridge! +$points';
  }

  @override
  String get floatBridgeCollapsed => 'Bridge collapsed!';

  @override
  String floatCrit(int damage) {
    return 'CRIT! -$damage';
  }

  @override
  String get floatTimeUp => 'Time up! -1';

  @override
  String get floatHeartLost => '-1 Heart';

  @override
  String get realmVerdantWoods => 'Verdant Woods';

  @override
  String get realmCrystalCaverns => 'Crystal Caverns';

  @override
  String get realmSkyCitadel => 'Sky Citadel';

  @override
  String get realmBabelCitadel => 'Citadel of Babel';

  @override
  String get realmVerdantWoodsSub => 'Catch the falling words of nature';

  @override
  String get realmCrystalCavernsSub => 'Forge letters into powerful words';

  @override
  String get realmSkyCitadelSub => 'Build bridges of perfect grammar';

  @override
  String get realmBabelCitadelSub => 'Defeat the word bosses in battle';

  @override
  String get stageVerdantWoods1 => 'First Light';

  @override
  String get stageVerdantWoods2 => 'Picnic Glade';

  @override
  String get stageVerdantWoods3 => 'Forest Family';

  @override
  String get stageVerdantWoods4 => 'Village Roads';

  @override
  String get stageVerdantWoods5 => 'Canyon Winds';

  @override
  String get stageVerdantWoods6 => 'Grove Guardian';

  @override
  String get stageCrystalCaverns1 => 'Spark Stones';

  @override
  String get stageCrystalCaverns2 => 'Ruby Runes';

  @override
  String get stageCrystalCaverns3 => 'Amethyst Hall';

  @override
  String get stageCrystalCaverns4 => 'Obsidian Depths';

  @override
  String get stageCrystalCaverns5 => 'Prism Labyrinth';

  @override
  String get stageCrystalCaverns6 => 'The Crystal Titan';

  @override
  String get stageSkyCitadel1 => 'Meadow Steps';

  @override
  String get stageSkyCitadel2 => 'River Crossing';

  @override
  String get stageSkyCitadel3 => 'Cloud Walk';

  @override
  String get stageSkyCitadel4 => 'Echo Canyon';

  @override
  String get stageSkyCitadel5 => 'Starlit Arch';

  @override
  String get stageSkyCitadel6 => 'Archon of Order';

  @override
  String get stageBabelCitadel1 => 'Lexical Scout';

  @override
  String get stageBabelCitadel2 => 'Collocation Keep';

  @override
  String get stageBabelCitadel3 => 'Tense Tower';

  @override
  String get stageBabelCitadel4 => 'Idiom Sanctum';

  @override
  String get stageBabelCitadel5 => 'Subjunctive Spire';

  @override
  String get stageBabelCitadel6 => 'Emperor of Babel';

  @override
  String get bossBrambleBeast => 'Bramble Beast';

  @override
  String get bossPrismGolem => 'Prism Golem';

  @override
  String get bossLordSyntax => 'Lord Syntax';

  @override
  String get bossCaptainVocab => 'Captain Vocab';

  @override
  String get bossColonelCollocate => 'Colonel Collocate';

  @override
  String get bossChronoWraith => 'Chrono Wraith';

  @override
  String get bossMadameMetaphor => 'Madame Metaphor';

  @override
  String get bossDukeDoubt => 'Duke Doubt';

  @override
  String get bossEmperorBabel => 'Emperor Babel';

  @override
  String get bossTitleBrambleBeast => 'Keeper of the Whispering Woods';

  @override
  String get bossTitlePrismGolem => 'Guardian of the Molten Anvil';

  @override
  String get bossTitleLordSyntax => 'Architect of the Sky Bridges';

  @override
  String get bossTitleCaptainVocab => 'Scout of the Lexicon Guard';

  @override
  String get bossTitleColonelCollocate => 'Master of Fixed Phrases';

  @override
  String get bossTitleChronoWraith => 'Twister of Verb Tenses';

  @override
  String get bossTitleMadameMetaphor => 'Weaver of Phrasal Magic';

  @override
  String get bossTitleDukeDoubt => 'Sovereign of Conditionals';

  @override
  String get bossTitleEmperorBabel => 'Final Sovereign of the English Tongue';

  @override
  String get categoryAdvancedConcepts => 'Advanced Concepts';

  @override
  String get categoryAnimals => 'Animals';

  @override
  String get categoryBodyClothes => 'Body & Clothes';

  @override
  String get categoryCharacter => 'Character';

  @override
  String get categoryColorsAdjectives => 'Colors & Adjectives';

  @override
  String get categoryCommunication => 'Communication';

  @override
  String get categoryDailyActions => 'Daily Actions';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryEmotionsMind => 'Emotions & Mind';

  @override
  String get categoryEnvironment => 'Environment';

  @override
  String get categoryFoodDrink => 'Food & Drink';

  @override
  String get categoryGrowthSkills => 'Growth & Skills';

  @override
  String get categoryHealthFeelings => 'Health & Feelings';

  @override
  String get categoryHistoryCulture => 'History & Culture';

  @override
  String get categoryHomeCity => 'Home & City';

  @override
  String get categoryHomeObjects => 'Home & Objects';

  @override
  String get categoryNature => 'Nature';

  @override
  String get categoryPeopleFamily => 'People & Family';

  @override
  String get categoryPlacesTravel => 'Places & Travel';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryShoppingMoney => 'Shopping & Money';

  @override
  String get categorySociety => 'Society';

  @override
  String get categorySportsHobbies => 'Sports & Hobbies';

  @override
  String get categoryTechnology => 'Technology';

  @override
  String get categoryThinking => 'Thinking';

  @override
  String get categoryTimePlans => 'Time & Plans';

  @override
  String get categoryTravel => 'Travel';

  @override
  String get categoryWorkBusiness => 'Work & Business';

  @override
  String get categoryWorkJobs => 'Work & Jobs';

  @override
  String get posNoun => 'noun';

  @override
  String get posAdjective => 'adjective';

  @override
  String get posVerb => 'verb';

  @override
  String get posAdverb => 'adverb';

  @override
  String get srsReviewTitle => 'Smart SRS Review';

  @override
  String srsIntervalDetails(int days, int reviews, String ease) {
    return 'Interval: $days days • Reviews: $reviews • Ease: $ease';
  }

  @override
  String get vocabularyData => 'Vocabulary Data';

  @override
  String datasetVersionLabel(String version) {
    return 'Dataset v$version';
  }

  @override
  String wordsAvailable(int count) {
    return '$count words';
  }

  @override
  String lastSyncLabel(String status) {
    return 'Last sync: $status';
  }

  @override
  String get checkForUpdates => 'Check for Updates';

  @override
  String updateAvailableMsg(String version) {
    return 'Update available: v$version';
  }

  @override
  String get datasetUpToDate => 'Vocabulary is up to date';

  @override
  String get datasetOffline => 'Offline — using local vocabulary';

  @override
  String get datasetUpdating => 'Updating vocabulary…';

  @override
  String datasetUpdated(String version) {
    return 'Vocabulary updated to v$version';
  }

  @override
  String get datasetUpdateFailed => 'Update failed — local vocabulary kept';

  @override
  String get neverSynced => 'Never';

  @override
  String get meanings => 'Meanings';

  @override
  String get exampleLabel => 'Example';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get reportTranslation => 'Report translation';

  @override
  String get reportSubmitted => 'Thanks — your report was saved.';

  @override
  String get posPronoun => 'pronoun';

  @override
  String get posPreposition => 'preposition';

  @override
  String get posConjunction => 'conjunction';

  @override
  String get posDeterminer => 'determiner';

  @override
  String get posNumeral => 'numeral';

  @override
  String get posInterjection => 'interjection';

  @override
  String get storiesTitle => 'Stories';

  @override
  String get storiesSubtitle => 'Read with personalized word highlights';

  @override
  String get storyOfflineTab => 'Downloaded';

  @override
  String get storyCatalogTab => 'Online Stories';

  @override
  String get storyDownload => 'Download';

  @override
  String get storyDownloadAudio => 'Download audio offline';

  @override
  String get storyDownloadedBadge => 'Offline ready';

  @override
  String get storyAudioOfflineBadge => 'Audio offline';

  @override
  String get storyBuiltInBadge => 'Built-in';

  @override
  String get storyLicenseLabel => 'License';

  @override
  String storySectionsCount(int count) {
    return '$count sections';
  }

  @override
  String get storyPlayNarration => 'Play narration';

  @override
  String get storyStop => 'Stop';

  @override
  String get storyReadSpeed => 'Speed';

  @override
  String get storyDownloadAudioDone =>
      'Narration audio saved for offline playback.';

  @override
  String get storyDownloadAudioPartial =>
      'Some audio files could not be saved. Story text remains available offline.';

  @override
  String get storyDownloadTextDone => 'Story saved — ready offline.';

  @override
  String get storyNoAudioNotice =>
      'Recorded audio is not available for this section. Reading is unaffected.';

  @override
  String get storyAudioFailedNotice =>
      'Audio playback failed (network or source restriction). You can keep reading or use device voice.';

  @override
  String get storyUseTts => 'Read with device voice';

  @override
  String get storyLegendUnknown => 'New / to learn';

  @override
  String get storyLegendLearning => 'Learning';

  @override
  String get storyLegendKnown => 'Known';

  @override
  String get storyMarkKnown => 'Mark as known';

  @override
  String get storyLearnOrReview => 'Review / Learn';

  @override
  String get storyIgnore => 'Ignore';

  @override
  String get storyResetStatus => 'Auto from progress';

  @override
  String get storyShowMeaning => 'Reveal meaning';

  @override
  String get storyIKnewIt => 'I knew it';

  @override
  String get storyStillLearning => 'Still learning';

  @override
  String get storyMeaningInContext => 'Best match in context';

  @override
  String get storyAllSenses => 'Meanings';

  @override
  String get storyOriginalForm => 'Form in story';

  @override
  String get storyExpressionLabel => 'Expression';

  @override
  String get storyAlternativeLemmas => 'Alternative base words';

  @override
  String get storyNotInDict =>
      'Not linked to a dictionary lemma (e.g. proper noun). Shown in normal color.';

  @override
  String get storyStatusUpdatedAll =>
      'Status updated for every occurrence of this lemma.';

  @override
  String get storyStatusLabel => 'Status';

  @override
  String get storyStatusUnknown => 'Unknown / New';

  @override
  String get storyStatusLearning => 'Learning';

  @override
  String get storyStatusKnown => 'Known';

  @override
  String get storyStatusIgnored => 'Ignored';

  @override
  String get storyEmptyOffline =>
      'No downloaded stories yet. Open Online Stories and download a story to keep it offline.';

  @override
  String get storyTextSize => 'Font size';

  @override
  String get storyDeleteOffline => 'Remove offline copy';

  @override
  String get storyDownloadFailed =>
      'Download failed. Check internet and try again.';

  @override
  String get storyOpenReader => 'Read';

  @override
  String get storyNoAudioBadge =>
      'No narration for this story yet — device voice available';

  @override
  String get storyPlaySection => 'Play section';

  @override
  String get storyRetry => 'Try again';

  @override
  String get storyDownloadedOnly =>
      'Stories you download are saved on this device and work offline.';

  @override
  String get storyRefreshCatalog => 'Refresh catalog';

  @override
  String get storyEmptyCatalog =>
      'No catalog loaded yet. Connect to the internet to load stories from LIDA and Global Storybooks.';

  @override
  String get storyDeleteAllDownloads => 'Delete all downloaded stories';

  @override
  String get storyDeleteAllConfirm =>
      'Remove all downloaded stories and their audio from this device? Vocabulary progress is kept.';

  @override
  String get booksTitle => 'Books & Audiobooks';

  @override
  String get booksSubtitle => 'Discover real books with matching narrations';

  @override
  String get booksSearchHint =>
      'Search title or author (e.g. Alice in Wonderland)';

  @override
  String get booksSearch => 'Search';

  @override
  String get booksTabSearch => 'Discover';

  @override
  String get booksTabDownloaded => 'My Books';

  @override
  String get booksDownloadText => 'Download book text';

  @override
  String get booksDownloadChapter => 'Download chapter audio';

  @override
  String get booksReadChapter => 'Read chapter';

  @override
  String get booksChapters => 'Chapters';

  @override
  String get booksLegalInfo => 'License & attribution';

  @override
  String get booksMatchedBySource => 'Matched by source text';

  @override
  String get booksEditionWarning => 'Edition check needed';

  @override
  String get booksNoAudio => 'No chapter audio';

  @override
  String get booksAudioDownloadFailed =>
      'Audio download failed — tap again to resume from saved progress.';

  @override
  String get booksPlaybackFailed =>
      'Audio playback failed. Reading and vocabulary highlights still work; use device voice.';

  @override
  String get booksNoAudioSource =>
      'No narration recorded for this chapter. Read offline or use device voice.';

  @override
  String get booksOfflineOnly => 'Saved on device — available offline';

  @override
  String get booksEmptyDownloaded =>
      'No downloaded books yet. Search for a book and download its text to read offline.';

  @override
  String get booksEmptySearch =>
      'Search for a classic title or author to discover live Gutenberg texts and LibriVox recordings.';

  @override
  String get booksSourceGutenberg => 'Gutenberg';

  @override
  String get booksSourceLibrivox => 'LibriVox';

  @override
  String get booksReader => 'Reader';

  @override
  String get booksDuration => 'Duration';

  @override
  String get booksCopyrightStatus => 'Copyright status';

  @override
  String get booksLicenseStatus => 'License verification';

  @override
  String get booksAttribution => 'Attribution';

  @override
  String get booksRecordingUrl => 'Recording URL';

  @override
  String get booksSourceTextUrl => 'Source text URL';

  @override
  String get booksDeleteBook => 'Delete downloaded book';

  @override
  String get booksDeleteConfirm =>
      'Remove this book text and all its downloaded chapter audio from this device? Vocabulary progress is kept.';

  @override
  String get booksTtsSpeak => 'Read with device voice';

  @override
  String booksChapterLabel(int number) {
    return 'Chapter $number';
  }

  @override
  String booksMatchScore(int score) {
    return 'Match $score%';
  }

  @override
  String get booksNetworkHint =>
      'Gutendex is a third-party catalog; official Gutenberg OPDS is used as fallback.';

  @override
  String get booksRefresh => 'Refresh search';

  @override
  String get booksTextDownloadFailed =>
      'Could not download book text from Project Gutenberg (network or TLS restriction). Check your connection and try again.';
}
