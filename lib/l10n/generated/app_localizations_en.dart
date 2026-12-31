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
  String get navRealms => 'Map';

  @override
  String get navLibrary => 'Library';

  @override
  String get navLexicon => 'Lexicon';

  @override
  String get navTrophies => 'Trophies';

  @override
  String get settings => 'Settings';

  @override
  String get environmentQuality => 'Environment quality';

  @override
  String get qualityAutomatic => 'Automatic';

  @override
  String get qualityLow => 'Low';

  @override
  String get qualityMedium => 'Medium';

  @override
  String get qualityHigh => 'High';

  @override
  String get qualityUltra => 'Ultra';

  @override
  String get profile => 'Profile';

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
  String get totalStars => 'Total Stars';

  @override
  String get wordsSeen => 'Words Seen';

  @override
  String get longestStreak => 'Longest Streak';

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
  String get modeOrchardRush => 'Orchard Rush';

  @override
  String get modeOrchardRushTagline =>
      'Sweep through the orchard and gather glowing stars';

  @override
  String get modeOrchardRushInstruction =>
      'Swipe or tap the matching fruit. Collect the star first for bonus points.';

  @override
  String get modeSpellForge => 'Spell Forge';

  @override
  String get modeSpellForgeTagline =>
      'Tap letter crystals to forge the hidden word';

  @override
  String get modeSpellForgeInstruction =>
      'Tap or trace letters. Tap a slot to undo. A clean word earns +35.';

  @override
  String get modeRuneBridge => 'Rune Bridge';

  @override
  String get modeRuneBridgeTagline =>
      'Arrange word runes to build a grammar bridge';

  @override
  String get modeRuneBridgeInstruction =>
      'Tap or trace words in order. Undo by tapping a rune. Clean bridge +35.';

  @override
  String get modeBossBattle => 'Boss Battle';

  @override
  String get modeBossBattleTagline =>
      'Cast English spells to vanquish the boss';

  @override
  String get modeBossBattleInstruction =>
      'Tap the star when the ring turns gold, then answer for +50.';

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
  String get kindPickTheFruit => 'PICK THE FRUIT';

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

  @override
  String get treasureAtlas => 'Treasure Atlas';

  @override
  String get atlasShort => 'Atlas';

  @override
  String get treasureAtlasSub =>
      'Every category is an island. Master one map to reveal the next.';

  @override
  String mapCounter(int index, int total) {
    return 'Map $index of $total';
  }

  @override
  String mapPlacesProgress(int found, int total) {
    return '$found/$total places';
  }

  @override
  String get mapStatusMastered => 'Mastered';

  @override
  String get mapStatusExploring => 'Exploring';

  @override
  String get mapStatusLocked => 'Locked';

  @override
  String get mapCurrent => 'Current';

  @override
  String get returnToCurrentMap => 'Back to current map';

  @override
  String get newMapUnlocked => 'New map unlocked!';

  @override
  String get categoryMastered => 'Category mastered!';

  @override
  String get startHere => 'START HERE';

  @override
  String get stageGameHeading => 'Game you\'ll play';

  @override
  String get studyKeyWords => 'Key words on this map';

  @override
  String playGame(String mode) {
    return 'Play $mode';
  }

  @override
  String get stageGoalsShort => 'goals';

  @override
  String get heartsShort => 'hearts';

  @override
  String get mapWildpawIsle => 'Wildpaw Isle';

  @override
  String get mapWildpawIsleSub => 'Track the creatures of the tangled jungle';

  @override
  String get stageWildpawIsle1 => 'Pawprint Shore';

  @override
  String get stageWildpawIsle2 => 'Chittering Canopy';

  @override
  String get stageWildpawIsle3 => 'Mossy Burrow';

  @override
  String get bossGrumbleclaw => 'Grumbleclaw';

  @override
  String get bossTitleGrumbleclaw => 'Guardian of the Wildpaw Grove';

  @override
  String get mapFeastHarbor => 'Feast Harbor';

  @override
  String get mapFeastHarborSub => 'Sail to the island of sizzling flavors';

  @override
  String get stageFeastHarbor1 => 'Sizzle Dock';

  @override
  String get stageFeastHarbor2 => 'Spice Market Row';

  @override
  String get stageFeastHarbor3 => 'Apple Orchard';

  @override
  String get bossChefMarrowbone => 'Chef Marrowbone';

  @override
  String get bossTitleChefMarrowbone => 'Sovereign of the Spice Cauldron';

  @override
  String get mapEmeraldWilds => 'Emerald Wilds';

  @override
  String get mapEmeraldWildsSub => 'Follow the rivers through ancient woods';

  @override
  String get stageEmeraldWilds1 => 'Mossy Landing';

  @override
  String get stageEmeraldWilds2 => 'Whispering Falls';

  @override
  String get stageEmeraldWilds3 => 'Fern Trail';

  @override
  String get bossThornback => 'Thornback';

  @override
  String get bossTitleThornback => 'Keeper of the Emerald Heart';

  @override
  String get mapPrismReef => 'Prism Reef';

  @override
  String get mapPrismReefSub => 'Chase colors across the painted lagoon';

  @override
  String get stagePrismReef1 => 'Painted Shoals';

  @override
  String get stagePrismReef2 => 'Rainbow Lagoon';

  @override
  String get stagePrismReef3 => 'Coral Garden';

  @override
  String get bossLadyChroma => 'Lady Chroma';

  @override
  String get bossTitleLadyChroma => 'Mistress of the Prism Storm';

  @override
  String get mapHearthstoneVillage => 'Hearthstone Village';

  @override
  String get mapHearthstoneVillageSub =>
      'Find the warm hearts of the old village';

  @override
  String get stageHearthstoneVillage1 => 'Welcome Gate';

  @override
  String get stageHearthstoneVillage2 => 'Kinfolk Square';

  @override
  String get stageHearthstoneVillage3 => 'Apple Cart';

  @override
  String get bossMatriarchMira => 'Matriarch Mira';

  @override
  String get bossTitleMatriarchMira => 'Warden of Hearthstone';

  @override
  String get mapTailorsCove => 'Tailor\'s Cove';

  @override
  String get mapTailorsCoveSub => 'Unravel the secrets of the velvet vault';

  @override
  String get stageTailorsCove1 => 'Threadneedle Beach';

  @override
  String get stageTailorsCove2 => 'Patchwork Bazaar';

  @override
  String get stageTailorsCove3 => 'Satin Shop';

  @override
  String get bossBaronButtonhook => 'Baron Buttonhook';

  @override
  String get bossTitleBaronButtonhook => 'Master of the Tailor\'s Loom';

  @override
  String get mapCobbleCottageIsle => 'Cobble Cottage Isle';

  @override
  String get mapCobbleCottageIsleSub =>
      'Search every cozy corner of the cottage';

  @override
  String get stageCobbleCottageIsle1 => 'Copper Kettle Pier';

  @override
  String get stageCobbleCottageIsle2 => 'Lantern Lane';

  @override
  String get stageCobbleCottageIsle3 => 'Garden Gate';

  @override
  String get bossMadameMantelpiece => 'Madame Mantelpiece';

  @override
  String get bossTitleMadameMantelpiece => 'Spirit of the Old Cottage';

  @override
  String get mapWayfarersArchipelago => 'Wayfarer\'s Archipelago';

  @override
  String get mapWayfarersArchipelagoSub =>
      'Chart a course across uncharted isles';

  @override
  String get stageWayfarersArchipelago1 => 'Departure Quay';

  @override
  String get stageWayfarersArchipelago2 => 'Compass Crossing';

  @override
  String get stageWayfarersArchipelago3 => 'Anchor Bay';

  @override
  String get bossCaptainWayfarer => 'Captain Wayfarer';

  @override
  String get bossTitleCaptainWayfarer => 'Admiral of the Endless Compass';

  @override
  String get mapClockworkQuay => 'Clockwork Quay';

  @override
  String get mapClockworkQuaySub => 'Keep pace with the bustling harbor town';

  @override
  String get stageClockworkQuay1 => 'Morning Wharf';

  @override
  String get stageClockworkQuay2 => 'Hustle & Bustle Row';

  @override
  String get stageClockworkQuay3 => 'Courier Alley';

  @override
  String get bossClockworkQuill => 'Clockwork Quill';

  @override
  String get bossTitleClockworkQuill => 'Overseer of the Busy Quay';

  @override
  String get mapApothecaryAtoll => 'Apothecary Atoll';

  @override
  String get mapApothecaryAtollSub => 'Gather remedies for body and heart';

  @override
  String get stageApothecaryAtoll1 => 'Calmwater Cove';

  @override
  String get stageApothecaryAtoll2 => 'Herb Garden Terraces';

  @override
  String get stageApothecaryAtoll3 => 'Mint Brook';

  @override
  String get bossDoctorDoldrum => 'Doctor Doldrum';

  @override
  String get bossTitleDoctorDoldrum => 'Apothecary of Aching Hearts';

  @override
  String get mapArtisansDockyard => 'Artisan\'s Dockyard';

  @override
  String get mapArtisansDockyardSub =>
      'Learn the trades of the master builders';

  @override
  String get stageArtisansDockyard1 => 'Hammerhead Pier';

  @override
  String get stageArtisansDockyard2 => 'Toolmaker\'s Row';

  @override
  String get stageArtisansDockyard3 => 'Copper Yard';

  @override
  String get bossForemanIronhand => 'Foreman Ironhand';

  @override
  String get bossTitleForemanIronhand => 'Boss of the Artisan Dockyard';

  @override
  String get mapScholarsSpire => 'Scholar\'s Spire';

  @override
  String get mapScholarsSpireSub => 'Climb the tower of books and lessons';

  @override
  String get stageScholarsSpire1 => 'Library Landing';

  @override
  String get stageScholarsSpire2 => 'Lecture Hall Steps';

  @override
  String get stageScholarsSpire3 => 'Quill Square';

  @override
  String get bossProfessorPonder => 'Professor Ponder';

  @override
  String get bossTitleProfessorPonder => 'Headmaster of the Scholar\'s Spire';

  @override
  String get mapMerchantGuildIsle => 'Merchant Guild Isle';

  @override
  String get mapMerchantGuildIsleSub =>
      'Strike a bargain at the guild\'s vault';

  @override
  String get stageMerchantGuildIsle1 => 'Coinpurse Quay';

  @override
  String get stageMerchantGuildIsle2 => 'Bargain Bazaar';

  @override
  String get stageMerchantGuildIsle3 => 'Weighhouse Pier';

  @override
  String get bossGuildmasterGoldscale => 'Guildmaster Goldscale';

  @override
  String get bossTitleGuildmasterGoldscale => 'Treasurer of the Merchant Isle';

  @override
  String get mapParleyPoint => 'Parley Point';

  @override
  String get mapParleyPointSub => 'Send your voice across the echoing bay';

  @override
  String get stageParleyPoint1 => 'Signal Fire Shore';

  @override
  String get stageParleyPoint2 => 'Echoing Cliffs';

  @override
  String get stageParleyPoint3 => 'Drum Beach';

  @override
  String get bossSignalmasterEcho => 'Signalmaster Echo';

  @override
  String get bossTitleSignalmasterEcho => 'Voice of Parley Point';

  @override
  String get mapSummitOfTrials => 'Summit of Trials';

  @override
  String get mapSummitOfTrialsSub => 'Climb higher and sharpen every skill';

  @override
  String get stageSummitOfTrials1 => 'Basecamp Landing';

  @override
  String get stageSummitOfTrials2 => 'The Climbing Rungs';

  @override
  String get stageSummitOfTrials3 => 'Stone Steps';

  @override
  String get bossSummitSage => 'Summit Sage';

  @override
  String get bossTitleSummitSage => 'Trial-Maker of the Rising Peak';

  @override
  String get mapCrownOfHonor => 'Crown of Honor';

  @override
  String get mapCrownOfHonorSub => 'Prove your mettle in the halls of honor';

  @override
  String get stageCrownOfHonor1 => 'Oathkeeper Gate';

  @override
  String get stageCrownOfHonor2 => 'Hall of Banners';

  @override
  String get stageCrownOfHonor3 => 'Banner Court';

  @override
  String get bossTheHollowCrown => 'The Hollow Crown';

  @override
  String get bossTitleTheHollowCrown => 'Warden of the Honor Keep';

  @override
  String get mapIsleOfRiddles => 'Isle of Riddles';

  @override
  String get mapIsleOfRiddlesSub =>
      'Outsmart the maze and its ink-black sphinx';

  @override
  String get stageIsleOfRiddles1 => 'Question Mark Bay';

  @override
  String get stageIsleOfRiddles2 => 'The Twisting Maze';

  @override
  String get stageIsleOfRiddles3 => 'Puzzle Gate';

  @override
  String get bossTheSphinxOfInk => 'The Sphinx of Ink';

  @override
  String get bossTitleTheSphinxOfInk => 'Weaver of the Isle\'s Riddles';

  @override
  String get mapAstralObservatory => 'Astral Observatory';

  @override
  String get mapAstralObservatorySub =>
      'Decode the stars above the observatory';

  @override
  String get stageAstralObservatory1 => 'Starlight Pier';

  @override
  String get stageAstralObservatory2 => 'Orbit Gardens';

  @override
  String get stageAstralObservatory3 => 'Meteor Beach';

  @override
  String get bossAstralArchon => 'Astral Archon';

  @override
  String get bossTitleAstralArchon => 'Keeper of the Cosmic Observatory';

  @override
  String get bossChallengeSuffix => '• Boss Challenge';

  @override
  String get bossesSlain => 'Bosses Slain';

  @override
  String realmStars(int earned, int total) {
    return '$earned/$total Stars';
  }

  @override
  String get stageWildpawIsle5 => 'Honey Hollow';

  @override
  String get stageWildpawIsle4 => 'Feather Falls';

  @override
  String get stageFeastHarbor5 => 'Spice Mill';

  @override
  String get stageFeastHarbor4 => 'Cheese Cellar';

  @override
  String get stageEmeraldWilds5 => 'Sunlit Meadow';

  @override
  String get stageEmeraldWilds4 => 'Willow Brook';

  @override
  String get stagePrismReef5 => 'Indigo Bay';

  @override
  String get stagePrismReef4 => 'Amber Cove';

  @override
  String get stageHearthstoneVillage5 => 'Wellside Lane';

  @override
  String get stageHearthstoneVillage4 => 'Bakery Corner';

  @override
  String get stageTailorsCove5 => 'Loom House';

  @override
  String get stageTailorsCove4 => 'Button Bridge';

  @override
  String get stageCobbleCottageIsle5 => 'Broomstick Yard';

  @override
  String get stageCobbleCottageIsle4 => 'Pantry Row';

  @override
  String get stageWayfarersArchipelago5 => 'Turtle Reef';

  @override
  String get stageWayfarersArchipelago4 => 'Sailmaker\'s Dock';

  @override
  String get stageClockworkQuay5 => 'Tea Break Square';

  @override
  String get stageClockworkQuay4 => 'Bell Foundry';

  @override
  String get stageApothecaryAtoll5 => 'Rosehip Path';

  @override
  String get stageApothecaryAtoll4 => 'Willow Shade';

  @override
  String get stageArtisansDockyard5 => 'Shipwright Pier';

  @override
  String get stageArtisansDockyard4 => 'Sawmill Lane';

  @override
  String get stageScholarsSpire5 => 'Bookbinder Lane';

  @override
  String get stageScholarsSpire4 => 'Map Room';

  @override
  String get stageMerchantGuildIsle5 => 'Tally House';

  @override
  String get stageMerchantGuildIsle4 => 'Silk Road Quay';

  @override
  String get stageParleyPoint5 => 'Megaphone Rock';

  @override
  String get stageParleyPoint4 => 'Pigeon Loft';

  @override
  String get stageSummitOfTrials5 => 'Eagle Ledge';

  @override
  String get stageSummitOfTrials4 => 'Pine Camp';

  @override
  String get stageCrownOfHonor5 => 'Shield Gallery';

  @override
  String get stageCrownOfHonor4 => 'Squire\'s Yard';

  @override
  String get stageIsleOfRiddles5 => 'Number Obelisks';

  @override
  String get stageIsleOfRiddles4 => 'Mirror Maze';

  @override
  String get stageAstralObservatory5 => 'Star Chart Hall';

  @override
  String get stageAstralObservatory4 => 'Lunar Steps';

  @override
  String get stageWildpawIsle6 => 'Deer Track Path';

  @override
  String get stageWildpawIsle7 => 'Owl Roost';

  @override
  String get stageWildpawIsle8 => 'Tall Grass Field';

  @override
  String get stageWildpawIsle9 => 'Moonlit Clearing';

  @override
  String get stageWildpawIsle10 => 'The Great Beast\'s Den';

  @override
  String get stageFeastHarbor6 => 'Bread Oven Lane';

  @override
  String get stageFeastHarbor7 => 'Fishing Pier';

  @override
  String get stageFeastHarbor8 => 'Honey Tavern';

  @override
  String get stageFeastHarbor9 => 'Citrus Grove';

  @override
  String get stageFeastHarbor10 => 'The Gilded Galley';

  @override
  String get stageEmeraldWilds6 => 'Pine Ridge';

  @override
  String get stageEmeraldWilds7 => 'Lily Pond';

  @override
  String get stageEmeraldWilds8 => 'Cedar Pass';

  @override
  String get stageEmeraldWilds9 => 'Stargazer Hill';

  @override
  String get stageEmeraldWilds10 => 'Heart of the Grove';

  @override
  String get stagePrismReef6 => 'Cotton Candy Reef';

  @override
  String get stagePrismReef7 => 'Sapphire Pool';

  @override
  String get stagePrismReef8 => 'Sunset Dunes';

  @override
  String get stagePrismReef9 => 'Opal Steps';

  @override
  String get stagePrismReef10 => 'The Prism Grotto';

  @override
  String get stageHearthstoneVillage6 => 'Grandma\'s Porch';

  @override
  String get stageHearthstoneVillage7 => 'Lantern Bridge';

  @override
  String get stageHearthstoneVillage8 => 'Harvest Barn';

  @override
  String get stageHearthstoneVillage9 => 'Festival Green';

  @override
  String get stageHearthstoneVillage10 => 'The Longhouse Feast';

  @override
  String get stageTailorsCove6 => 'Silk Market';

  @override
  String get stageTailorsCove7 => 'Dyer\'s Basin';

  @override
  String get stageTailorsCove8 => 'Velvet Stairs';

  @override
  String get stageTailorsCove9 => 'Ribbon Pier';

  @override
  String get stageTailorsCove10 => 'The Velvet Vault';

  @override
  String get stageCobbleCottageIsle6 => 'Clockwork Nook';

  @override
  String get stageCobbleCottageIsle7 => 'Bookshelf Lane';

  @override
  String get stageCobbleCottageIsle8 => 'Windowbox Walk';

  @override
  String get stageCobbleCottageIsle9 => 'Tea Rose Path';

  @override
  String get stageCobbleCottageIsle10 => 'The Attic Vault';

  @override
  String get stageWayfarersArchipelago6 => 'Trade Winds Point';

  @override
  String get stageWayfarersArchipelago7 => 'Shell Beach';

  @override
  String get stageWayfarersArchipelago8 => 'Compass Reef';

  @override
  String get stageWayfarersArchipelago9 => 'Horizon Cape';

  @override
  String get stageWayfarersArchipelago10 => 'The Edge of the Map';

  @override
  String get stageClockworkQuay6 => 'Bicycle Wharf';

  @override
  String get stageClockworkQuay7 => 'Newspaper Stand';

  @override
  String get stageClockworkQuay8 => 'Tram Turn';

  @override
  String get stageClockworkQuay9 => 'Evening Market';

  @override
  String get stageClockworkQuay10 => 'The Great Clocktower';

  @override
  String get stageApothecaryAtoll6 => 'Crystal Spring';

  @override
  String get stageApothecaryAtoll7 => 'Lavender Field';

  @override
  String get stageApothecaryAtoll8 => 'Chamomile Bay';

  @override
  String get stageApothecaryAtoll9 => 'Moonflower Dock';

  @override
  String get stageApothecaryAtoll10 => 'The Remedy Grotto';

  @override
  String get stageArtisansDockyard6 => 'Ropewalk Quay';

  @override
  String get stageArtisansDockyard7 => 'Gearhouse Court';

  @override
  String get stageArtisansDockyard8 => 'Lantern Foundry';

  @override
  String get stageArtisansDockyard9 => 'Flagmast Point';

  @override
  String get stageArtisansDockyard10 => 'The Master\'s Drydock';

  @override
  String get stageScholarsSpire6 => 'Observatory Steps';

  @override
  String get stageScholarsSpire7 => 'Ink Fountain';

  @override
  String get stageScholarsSpire8 => 'Latin Courtyard';

  @override
  String get stageScholarsSpire9 => 'Sundial Lawn';

  @override
  String get stageScholarsSpire10 => 'The Astronomer\'s Tower';

  @override
  String get stageMerchantGuildIsle6 => 'Spice Bourse';

  @override
  String get stageMerchantGuildIsle7 => 'Anchor Treasury';

  @override
  String get stageMerchantGuildIsle8 => 'Caravan Court';

  @override
  String get stageMerchantGuildIsle9 => 'Crown Auction';

  @override
  String get stageMerchantGuildIsle10 => 'The Vault of Scales';

  @override
  String get stageParleyPoint6 => 'Mirror Beacon';

  @override
  String get stageParleyPoint7 => 'Story Circle';

  @override
  String get stageParleyPoint8 => 'Horn Cliff';

  @override
  String get stageParleyPoint9 => 'Voice Gallery';

  @override
  String get stageParleyPoint10 => 'The Lighthouse of Voices';

  @override
  String get stageSummitOfTrials6 => 'Bridge of Nerves';

  @override
  String get stageSummitOfTrials7 => 'Icefall Pass';

  @override
  String get stageSummitOfTrials8 => 'Mist Ridge';

  @override
  String get stageSummitOfTrials9 => 'Star Camp';

  @override
  String get stageSummitOfTrials10 => 'The Peak of Mastery';

  @override
  String get stageCrownOfHonor6 => 'Swordsmith Hall';

  @override
  String get stageCrownOfHonor7 => 'Falcon Mews';

  @override
  String get stageCrownOfHonor8 => 'Crown Bridge';

  @override
  String get stageCrownOfHonor9 => 'Laurel Arch';

  @override
  String get stageCrownOfHonor10 => 'The Throne of Honor';

  @override
  String get stageIsleOfRiddles6 => 'Riddle Fountain';

  @override
  String get stageIsleOfRiddles7 => 'Cipher Library';

  @override
  String get stageIsleOfRiddles8 => 'Sphinx Causeway';

  @override
  String get stageIsleOfRiddles9 => 'Logic Spire';

  @override
  String get stageIsleOfRiddles10 => 'The Sphinx\'s Library';

  @override
  String get stageAstralObservatory6 => 'Comet Bridge';

  @override
  String get stageAstralObservatory7 => 'Planet Ring';

  @override
  String get stageAstralObservatory8 => 'Eclipse Plaza';

  @override
  String get stageAstralObservatory9 => 'Galaxy Gate';

  @override
  String get stageAstralObservatory10 => 'The Cosmos Dome';

  @override
  String get mapFrostboundFjord => 'Frostbound Fjord';

  @override
  String get mapFrostboundFjordSub =>
      'Follow the lights through the ice and test your survival skills';

  @override
  String get bossFrostboundFjord => 'Veyra';

  @override
  String get bossTitleFrostboundFjord => 'Guardian of the Polar Lights';

  @override
  String get stageFrostboundFjord1 => 'Bluewater Landing';

  @override
  String get stageFrostboundFjord2 => 'Snowshoe Trail';

  @override
  String get stageFrostboundFjord3 => 'Pinewatch';

  @override
  String get stageFrostboundFjord4 => 'Mirror Lake';

  @override
  String get stageFrostboundFjord5 => 'Seal Rock';

  @override
  String get stageFrostboundFjord6 => 'Aurora Pass';

  @override
  String get stageFrostboundFjord7 => 'Glacier Steps';

  @override
  String get stageFrostboundFjord8 => 'The Lost Beacon';

  @override
  String get stageFrostboundFjord9 => 'Winter Gate';

  @override
  String get stageFrostboundFjord10 => 'Palace of Rime';

  @override
  String get mapHourglassSands => 'Hourglass Sands';

  @override
  String get mapHourglassSandsSub =>
      'Trade stories and negotiate a path through the caravan cities';

  @override
  String get bossHourglassSands => 'Samir of the Glass';

  @override
  String get bossTitleHourglassSands => 'Keeper of Borrowed Time';

  @override
  String get stageHourglassSands1 => 'Salt Road';

  @override
  String get stageHourglassSands2 => 'Caravan Wells';

  @override
  String get stageHourglassSands3 => 'Silk Bazaar';

  @override
  String get stageHourglassSands4 => 'Whispering Courtyard';

  @override
  String get stageHourglassSands5 => 'Sunken Forum';

  @override
  String get stageHourglassSands6 => 'The Lost Treaty';

  @override
  String get stageHourglassSands7 => 'Mirage Steps';

  @override
  String get stageHourglassSands8 => 'Dune Library';

  @override
  String get stageHourglassSands9 => 'The Last Grain';

  @override
  String get stageHourglassSands10 => 'Court of Hours';

  @override
  String get mapWyrmfireForge => 'Wyrmfire Forge';

  @override
  String get mapWyrmfireForgeSub =>
      'Put the foundry back to work before the mountain erupts';

  @override
  String get bossWyrmfireForge => 'Korr the Red';

  @override
  String get bossTitleWyrmfireForge => 'Smith of the First Flame';

  @override
  String get stageWyrmfireForge1 => 'Coal Wharf';

  @override
  String get stageWyrmfireForge2 => 'Hammer Alley';

  @override
  String get stageWyrmfireForge3 => 'Copperworks';

  @override
  String get stageWyrmfireForge4 => 'The Broken Lift';

  @override
  String get stageWyrmfireForge5 => 'Magma Channel';

  @override
  String get stageWyrmfireForge6 => 'Cinder Market';

  @override
  String get stageWyrmfireForge7 => 'The Bellows';

  @override
  String get stageWyrmfireForge8 => 'Basalt Bridge';

  @override
  String get stageWyrmfireForge9 => 'Anvil Spire';

  @override
  String get stageWyrmfireForge10 => 'Heart of the Furnace';

  @override
  String get mapCelestialArchive => 'Celestial Archive';

  @override
  String get mapCelestialArchiveSub =>
      'Piece together the final argument to restore the atlas';

  @override
  String get bossCelestialArchive => 'Eidolon';

  @override
  String get bossTitleCelestialArchive => 'Archivist of Unwritten Words';

  @override
  String get stageCelestialArchive1 => 'Moonlit Stacks';

  @override
  String get stageCelestialArchive2 => 'Inkfall';

  @override
  String get stageCelestialArchive3 => 'The Quiet Gallery';

  @override
  String get stageCelestialArchive4 => 'Vault of Questions';

  @override
  String get stageCelestialArchive5 => 'Feather Bridge';

  @override
  String get stageCelestialArchive6 => 'Orbit of Ideas';

  @override
  String get stageCelestialArchive7 => 'The Hidden Index';

  @override
  String get stageCelestialArchive8 => 'Hall of Proof';

  @override
  String get stageCelestialArchive9 => 'The Final Page';

  @override
  String get stageCelestialArchive10 => 'The Unwritten Sky';

  @override
  String get prismAim => 'Drag to aim';

  @override
  String get prismRoll => 'Roll';

  @override
  String get prismRetry => 'Try again';

  @override
  String get prismAssist => 'Tap a word to line up a shot';

  @override
  String get prismGuided => 'Assisted';

  @override
  String get modePrismPutt => 'Prism Putt';

  @override
  String get modePrismPuttTagline =>
      'Roll through starlight to the matching pocket';

  @override
  String get modePrismPuttInstruction =>
      'Drag to aim and release to roll. Bounce off a rail for +30 and collect a star for +20.';

  @override
  String get modeTreasureQuest => 'Treasure Quest';

  @override
  String get modeTreasureQuestTagline => 'Find a path through the jewel garden';

  @override
  String get modeTreasureQuestInstruction =>
      'Trace a trail to the right chest. Pick up jewels on the way.';

  @override
  String get storeFree => 'Learning is free. Purchases are optional.';

  @override
  String get storeDisabled =>
      'Purchases are unavailable in this version. You can still use a gift code.';

  @override
  String get storeSibDisabled =>
      'SibApp purchases aren’t available yet. Gift codes still work.';

  @override
  String get storeSibMissing =>
      'Open or install SibApp to buy. You can still restore purchases.';

  @override
  String get storeSibNote =>
      'SibApp handles payment. Manage renewals and cancellations in SibApp. Overlapping plans don’t add extra time.';

  @override
  String get storeEmpty => 'No items are available right now.';

  @override
  String get storePending =>
      'Payment verification is pending. Check again before buying another item.';

  @override
  String get storeCheck => 'Check again';

  @override
  String get storeDismiss => 'Stop waiting';

  @override
  String get storeDismissNote =>
      'Closing this message won’t cancel a payment. You can restore later.';

  @override
  String get storeChecked => 'Purchase history checked.';

  @override
  String get storeCanceled => 'Checkout closed.';

  @override
  String get storeConsent => 'Verify with SibApp';

  @override
  String get storeConsentBody =>
      'To buy or restore, the billing service needs to verify your phone number and check your SibApp purchases for this app. You can keep learning without sharing a number.';

  @override
  String get storeConsentContinue => 'Continue';

  @override
  String get storeCancel => 'Cancel';

  @override
  String get storeLifetime => 'Lifetime Premium';

  @override
  String storeTerm(Object months) {
    return 'Premium for $months months';
  }

  @override
  String get storeMonth => 'Premium for one month';

  @override
  String storeCoins(Object count) {
    return '$count coins';
  }

  @override
  String storeGems(Object count) {
    return '$count gems';
  }

  @override
  String storeUntil(Object date) {
    return 'Access until $date';
  }

  @override
  String get storeNonRenewing => 'Renewal off';

  @override
  String get storeCache =>
      'Last verified access is shown while offline. Reconnect within 24 hours to refresh it.';

  @override
  String get storeVerifyFailed =>
      'Couldn’t check purchases. Check your connection and try again.';

  @override
  String get storeTitle => 'Realm Store';

  @override
  String get storeSubtitle => 'Support the adventure and unlock extras';

  @override
  String get storePremiumActive => 'Premium Active';

  @override
  String get storePremiumBadge => 'PREMIUM';

  @override
  String get storeBuy => 'Buy';

  @override
  String get storeOwned => 'Owned';

  @override
  String get storeRestore => 'Restore Purchases';

  @override
  String get storeRedeemCode => 'Gift Code';

  @override
  String get storeRedeemHint => 'Have a gift code? Activate it here';

  @override
  String get storeRedeemSubmit => 'Activate';

  @override
  String get storeCodeLabel => 'Enter gift code';

  @override
  String get storeUnavailable =>
      'CafeBazaar billing is unavailable on this device';

  @override
  String get storeFailure => 'Could not load the store';

  @override
  String get storePurchaseSuccess => 'Purchase complete. Enjoy your reward!';

  @override
  String get storeRestoreComplete => 'Purchases restored';

  @override
  String get storeRedeemSuccess => 'Gift code activated';

  @override
  String get storeRedeemInvalid => 'Invalid gift code';

  @override
  String get storeRedeemExpired => 'This gift code has expired';

  @override
  String get storeRedeemUsed => 'This gift code was already used';

  @override
  String get storePriceUnavailable => 'Price unavailable';

  @override
  String get storeOpen => 'Store & Premium';

  @override
  String get storeOpenSub => 'Unlock extras or use a gift code';

  @override
  String get storeBazaarNote => 'Payments are processed securely by CafeBazaar';

  @override
  String get cloudTitle => 'Cloud Sync';

  @override
  String get cloudGuestStatus => 'Guest — playing offline';

  @override
  String get cloudGuestSubtitle =>
      'Play offline anytime. Sign in to back up your progress and continue on another device.';

  @override
  String get cloudSignIn => 'Sign in';

  @override
  String get cloudCreateAccount => 'Create account';

  @override
  String get cloudSignOut => 'Sign out';

  @override
  String get cloudSyncNow => 'Sync now';

  @override
  String get cloudSyncing => 'Syncing…';

  @override
  String get cloudSynced => 'All changes saved';

  @override
  String get cloudSyncFailed => 'Sync failed — tap to retry';

  @override
  String get cloudNeverSynced => 'Not synced yet';

  @override
  String cloudLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String cloudSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get cloudChangePassword => 'Change password';

  @override
  String get cloudChangePasswordTitle => 'Change password';

  @override
  String get cloudNewPasswordHint =>
      'Enter a new password (at least 6 characters)';

  @override
  String get cloudSave => 'Save';

  @override
  String get authSignInTitle => 'Sign in to Cloud Sync';

  @override
  String get authSignUpTitle => 'Create your account';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authIdentifierLabel => 'Email or phone number';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPasswordHint => 'Use at least 6 characters.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authUseCodeInstead => 'Use a one-time code instead';

  @override
  String get authUsePasswordInstead => 'Use password instead';

  @override
  String get authPasswordMethod => 'Password';

  @override
  String get authOtpMethod => 'One-time code';

  @override
  String get authOtpSignInHint =>
      'We\'ll send a 6-digit code to your email or phone so you can sign in without a password.';

  @override
  String get authOtpSignUpHint =>
      'We\'ll send a 6-digit code to your email or phone to create your account.';

  @override
  String get authSubmitSendCode => 'Send code';

  @override
  String get authNewPasswordLabel => 'New password';

  @override
  String get authResetHint =>
      'Enter your email and we will send you a recovery link.';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authNoAccount => 'New here? Create an account';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authSubmitSignIn => 'Sign in';

  @override
  String get authSubmitSignUp => 'Create account';

  @override
  String get authSubmitReset => 'Send recovery link';

  @override
  String get authErrorEmailRequired => 'Enter your email or phone number';

  @override
  String get authErrorEmailInvalid => 'Enter a valid email address';

  @override
  String get authErrorInvalidIdentifier =>
      'Enter a valid email or Iranian phone number (09xxxxxxxxx)';

  @override
  String get authErrorAccountNotFound =>
      'No account found for this email or phone. Create an account first.';

  @override
  String get authErrorOtpNotSent =>
      'We couldn\'t send the SMS. Please wait a moment and try again.';

  @override
  String get authCreateAccountSendCode => 'Create account & send code';

  @override
  String get authErrorPasswordRequired => 'Enter your password';

  @override
  String get authErrorPasswordShort => 'Password must be at least 6 characters';

  @override
  String get authErrorInvalidCredentials =>
      'Email/phone or password is incorrect';

  @override
  String get authErrorEmailNotConfirmed => 'Your email isn\'t confirmed yet';

  @override
  String get authErrorPhoneNotConfirmed =>
      'Your phone number isn\'t confirmed yet';

  @override
  String get authErrorEmailInUse =>
      'An account with this email or phone already exists';

  @override
  String get authErrorWeakPassword => 'Password is too weak';

  @override
  String get authErrorCodeInvalid =>
      'That code is invalid or has expired. Request a new one and try again.';

  @override
  String get authErrorEmailLimit =>
      'The monthly email limit was reached. Please try again later.';

  @override
  String get authErrorNetwork =>
      'No internet connection. Check your connection and try again.';

  @override
  String get authErrorRateLimit =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get authErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get authVerifyTitle => 'Confirm your code';

  @override
  String authVerifyHint(String identifier) {
    return 'We sent a 6-digit code to $identifier. Enter it below to continue.';
  }

  @override
  String get authCodeLabel => '6-digit code';

  @override
  String get authSubmitVerify => 'Verify code';

  @override
  String get authResendEmail => 'Resend code';

  @override
  String authResendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get authEnterCode => 'Enter confirmation code';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get cloudSignedInNotice =>
      'Signed in. Your progress will be backed up.';

  @override
  String get cloudSignedOutNotice => 'Signed out. Your local progress is safe.';

  @override
  String get cloudSyncSuccessNotice => 'Progress synced';

  @override
  String get cloudSyncMergedNotice => 'Device and cloud progress were merged';

  @override
  String get cloudSignUpConfirmNotice =>
      'We sent a confirmation code to your email or phone. Enter it below to activate your account.';

  @override
  String get cloudConfirmationResentNotice =>
      'Confirmation code sent. Check your inbox or messages.';

  @override
  String get cloudOtpSentNotice => 'Code sent. Enter it below to continue.';

  @override
  String get cloudPasswordResetNotice =>
      'If that email exists, a recovery link was sent.';

  @override
  String get cloudPasswordChangedNotice => 'Password updated';

  @override
  String get cloudAddPhone => 'Add phone for SMS alerts';

  @override
  String get cloudPhoneAlertsOn => 'SMS alerts on';

  @override
  String get authPhoneTitle => 'Add phone number';

  @override
  String get authPhoneHint =>
      'Enter your Iranian mobile number to receive login SMS along with email.';

  @override
  String get authPhoneLabel => 'Mobile number';

  @override
  String get authPhoneSubmit => 'Send SMS code';

  @override
  String authPhoneCodeHint(String phone) {
    return 'Enter the 6-digit code sent to $phone.';
  }

  @override
  String get authPhoneVerify => 'Confirm number';

  @override
  String get authErrorInvalidPhone =>
      'Enter a valid Iranian mobile number (09xxxxxxxxx).';

  @override
  String get cloudPhoneCodeSentNotice =>
      'SMS code sent. Enter it to activate SMS alerts.';

  @override
  String get cloudPhoneVerifiedNotice =>
      'Phone confirmed. SMS alerts are enabled.';

  @override
  String get libraryTitle => 'Books & Stories';

  @override
  String get librarySearch => 'Search titles and authors';

  @override
  String get libraryOtherEditions => 'Other editions';

  @override
  String get libraryCatalogOnly =>
      'Catalog only. This edition has no verified text and audio pair available here.';

  @override
  String get librarySearchOnline => 'Search online';

  @override
  String get libraryNoResults => 'No matching titles';

  @override
  String get librarySearchHint => 'Try another title or author.';

  @override
  String get libraryRefresh => 'Refresh catalog';

  @override
  String get libraryBooks => 'Books';

  @override
  String get libraryContinue => 'Continue';

  @override
  String get libraryLastRead => 'Last activity · Reading';

  @override
  String get libraryLastListen => 'Last activity · Listening';

  @override
  String get librarySetupUnavailable =>
      'Speech settings are unavailable. Open Text-to-speech in device settings.';

  @override
  String get librarySpeechSettings => 'Speech settings';

  @override
  String get libraryInstallVoices => 'Install voices';

  @override
  String get libraryVoiceOptions => 'Voice controls';

  @override
  String get libraryPacing => 'Narration pauses';

  @override
  String get libraryFeatured => 'Featured books';

  @override
  String get librarySpotlight => 'Story spotlight';

  @override
  String get libraryRecommended => 'Recommended for you';

  @override
  String get libraryCollections => 'Collections';

  @override
  String get libraryCategories => 'Categories';

  @override
  String get libraryDownloads => 'Downloads';

  @override
  String get libraryRecordings => 'Audiobooks';

  @override
  String get libraryAll => 'All titles';

  @override
  String get libraryExplore => 'Explore';

  @override
  String get libraryViewAll => 'See all';

  @override
  String get libraryIncluded => 'Included offline';

  @override
  String get librarySaved => 'On this device';

  @override
  String get libraryOnline => 'Online';

  @override
  String get libraryText => 'Text';

  @override
  String get libraryRecording => 'Recorded narration';

  @override
  String get libraryPrevious => 'Previous';

  @override
  String get libraryNext => 'Next';

  @override
  String get libraryOpen => 'View details';

  @override
  String get libraryEmpty => 'Your library is waiting';

  @override
  String get libraryEmptyHint =>
      'Connect to load titles. Saved editions can be read offline.';

  @override
  String get libraryNoDownloads => 'No downloads yet';

  @override
  String get libraryNoDownloadsHint =>
      'Open a title and download its text or audio to keep it here.';

  @override
  String get libraryUnavailable =>
      'Some online titles couldn’t be refreshed. Saved books are still available.';

  @override
  String get libraryLoading => 'Looking up titles…';

  @override
  String get libraryStorageError =>
      'Couldn’t access local storage. Check available space and retry.';

  @override
  String get libraryAbout => 'About this edition';

  @override
  String get libraryCredits => 'Rights & licenses';

  @override
  String get libraryDownloadPersian => 'Download Persian edition';

  @override
  String get libraryTranslationFailed =>
      'Couldn’t load the matching Persian edition. English is still available.';

  @override
  String get libraryNoTranslation =>
      'This edition has no paired translation. Tap English words for Persian meanings.';

  @override
  String libraryTranslatedBy(String name) {
    return 'Translated by $name';
  }

  @override
  String libraryIllustratedBy(String name) {
    return 'Illustrated by $name';
  }

  @override
  String libraryNarratedBy(String name) {
    return 'Read by $name';
  }

  @override
  String get librarySections => 'Sections';

  @override
  String librarySection(int number) {
    return 'Section $number';
  }

  @override
  String libraryChapterCount(int count) {
    return '$count chapters';
  }

  @override
  String get libraryReading => 'Reading';

  @override
  String get libraryListening => 'Listening';

  @override
  String get libraryDownloadNote =>
      'Reading or listening saves the text on this device.';

  @override
  String get libraryRemoveTitle => 'Remove this download?';

  @override
  String get libraryRemoveAll => 'Remove all downloads';

  @override
  String get libraryRemoveHint =>
      'Only downloaded text and audio will be removed. Your vocabulary, bookmarks and progress will stay.';

  @override
  String get libraryRemove => 'Remove';

  @override
  String get libraryCancel => 'Cancel';

  @override
  String get libraryCancelled => 'Download cancelled';

  @override
  String get libraryCancelling => 'Cancelling…';

  @override
  String get librarySavedWord => 'Saved to vocabulary';

  @override
  String get librarySaveWord => 'Save to vocabulary';

  @override
  String get librarySettings => 'Voices & reading';

  @override
  String get librarySettingsHint => 'Reading style, text size and narration';

  @override
  String get libraryStyle => 'Reading style';

  @override
  String get libraryMatchWorld => 'Match my world';

  @override
  String get libraryKids => 'Kids';

  @override
  String get libraryTeen => 'Teen';

  @override
  String get libraryClassic => 'Classic';

  @override
  String get libraryLineHeight => 'Line spacing';

  @override
  String get libraryHighlight => 'Highlight new words';

  @override
  String get libraryReadingMode => 'Reading language';

  @override
  String get libraryEnglish => 'English';

  @override
  String get libraryPersian => 'Persian';

  @override
  String get libraryBilingual => 'Bilingual';

  @override
  String get libraryNarration => 'Narration';

  @override
  String get libraryVoices => 'Device voices';

  @override
  String get librarySystemVoice => 'System default';

  @override
  String get libraryPreview => 'Preview';

  @override
  String get libraryRefreshVoices => 'Refresh voices';

  @override
  String get libraryVoiceHint =>
      'Choose an installed voice and accent for each language.';

  @override
  String get libraryVoiceMissing =>
      'No compatible voice found. Check the installed voices in settings.';

  @override
  String get libraryVoiceRemoved =>
      'Your saved voice is no longer available. Choose another voice.';

  @override
  String get libraryVoiceFailed =>
      'Speech couldn’t start. Check your voice settings and connection.';

  @override
  String get libraryDisabled =>
      'Turn on pronunciation in Settings to use device voices.';

  @override
  String get voicePacks => 'Offline voice packs';

  @override
  String get voicePackHint =>
      'Optional English and Persian voices. Download once to listen offline. Data charges may apply.';

  @override
  String get voicePauseDownload => 'Pause download';

  @override
  String get voiceDiscard => 'Discard partial download';

  @override
  String get voiceOnDisk => 'on disk';

  @override
  String get voicePackFailed =>
      'The voice pack could not be verified. Check the files and retry.';

  @override
  String get voiceResume => 'Resume installation';

  @override
  String get voiceInstall => 'Install voice pack';

  @override
  String get voiceCache => 'Narration cache';

  @override
  String get voiceClear => 'Clear generated audio';

  @override
  String get voiceCacheOff => 'Off';

  @override
  String get voiceAuto => 'Automatic';

  @override
  String get voiceNarrators => 'Narrators';

  @override
  String get librarySampleEn => 'Open the small blue box.';

  @override
  String get librarySampleFa => 'جعبهٔ آبیِ کوچک را باز کن.';

  @override
  String get libraryPitch => 'Pitch';

  @override
  String get libraryGap => 'Pause between languages';

  @override
  String get libraryDualVoice => 'English, then Persian';

  @override
  String get libraryPersianFirst => 'Persian, then English';

  @override
  String get libraryVoiceOrder => 'Bilingual narration';

  @override
  String get librarySentenceGap => 'Pause between sentences';

  @override
  String get libraryEnglishUnavailable =>
      'English audio is currently unavailable';

  @override
  String get libraryPersianUnavailable =>
      'Persian audio is currently unavailable';

  @override
  String get libraryPairUnavailable =>
      'The sentences in this section don’t match one to one. Playing English only.';

  @override
  String get libraryRepeatPart => 'Repeat this section';

  @override
  String get libraryRepeatSentence => 'Repeat this sentence';

  @override
  String get libraryOfflineVoices =>
      'Only installed offline voices are shown. Language support depends on your speech engine.';

  @override
  String get libraryGapHint =>
      'In bilingual mode, play each sentence and its translation in the chosen order.';

  @override
  String get libraryPlayer => 'Now playing';

  @override
  String get libraryPlay => 'Play';

  @override
  String get libraryPause => 'Pause';

  @override
  String get libraryExpand => 'Open full player';

  @override
  String get libraryCollapse => 'Minimize player';

  @override
  String get libraryClose => 'Close';

  @override
  String get libraryRewind => 'Back 15 seconds';

  @override
  String get libraryForward => 'Forward 15 seconds';

  @override
  String get libraryNextSentence => 'Next sentence';

  @override
  String get libraryPreviousSentence => 'Previous sentence';

  @override
  String get librarySeek => 'Playback position';

  @override
  String librarySentence(int number) {
    return 'Sentence $number';
  }

  @override
  String get libraryBuffering => 'Buffering…';

  @override
  String get libraryPreparing => 'Preparing audio…';

  @override
  String get libraryFinished => 'Finished';

  @override
  String get libraryWellDone => 'Great reading!';

  @override
  String get libraryTimer => 'Sleep timer';

  @override
  String get libraryEndPart => 'End of this section or chapter';

  @override
  String libraryMinutes(int count) {
    return '$count min';
  }

  @override
  String get libraryStopTimer => 'Turn off timer';

  @override
  String get libraryBookmarks => 'Bookmarks';

  @override
  String get libraryNewBookmark => 'Add bookmark';

  @override
  String get libraryBookmarkAdded => 'Bookmark added';

  @override
  String get libraryNoBookmarks => 'No bookmarks for this title yet.';

  @override
  String get libraryDeleteBookmark => 'Remove bookmark';

  @override
  String get libraryWordHint => 'Tap a word for its meaning and pronunciation.';

  @override
  String get libraryFollow => 'Follow narration';

  @override
  String get libraryUnavailableItem =>
      'Couldn’t open this edition. Refresh the library or download it again.';

  @override
  String get libraryDownloadText => 'Download text';

  @override
  String get libraryReadAlong => 'Read along';

  @override
  String get libraryAudioError =>
      'The recording is unavailable or doesn’t match this text. Try a device voice.';

  @override
  String get libraryOpening => 'Opening lines';

  @override
  String get libraryToStart => 'Back to the beginning';

  @override
  String get libraryRemoveFailed => 'Couldn’t remove the files. Try again.';

  @override
  String get libraryPaused => 'Paused';

  @override
  String get libraryNature => 'Nature';

  @override
  String get libraryEveryday => 'Everyday English';

  @override
  String get libraryLives => 'Life stories';

  @override
  String get libraryFolktales => 'Folktales';

  @override
  String get libraryIllustrated => 'Picture books';

  @override
  String libraryLevel(int number) {
    return 'Level $number';
  }

  @override
  String get libraryEdited =>
      'The narration uses the original section recordings with non-speech margins trimmed for this edition. Text and illustrations are displayed in a new layout.';

  @override
  String get libraryLayoutNote =>
      'Text and illustrations are displayed in a new layout.';

  @override
  String get libraryVoiceOnly => 'Device narration';

  @override
  String get libraryFinish => 'Finish reading';

  @override
  String get libraryOfflineAudio => 'Audio saved';

  @override
  String get libraryMore => 'Show more';

  @override
  String get libraryLess => 'Show less';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingStepLanguage => 'Language';

  @override
  String get onboardingStepWorld => 'World';

  @override
  String get onboardingStepHero => 'Hero';

  @override
  String get onboardingStepLevel => 'Level';

  @override
  String get onboardingStepAccount => 'Account';

  @override
  String get onboardingSaveError =>
      'Couldn’t save your choices. Please try again.';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingComingSoon => 'Coming soon';

  @override
  String get onboardingFree => 'Free';

  @override
  String get onboardingReady => 'Ready';

  @override
  String get onboardingLanguageEyebrow => 'Welcome, traveller';

  @override
  String get onboardingLanguageTitle => 'Learn English through play';

  @override
  String get onboardingLanguageSubtitle =>
      'Choose your first course. Each quest teaches new words.';

  @override
  String get onboardingNativeLabel => 'I speak';

  @override
  String get onboardingNativeHint => 'Your mother tongue';

  @override
  String get onboardingLearningLabel => 'I want to learn';

  @override
  String get onboardingLearningHint => 'Your learning adventure';

  @override
  String get onboardingLanguageReady =>
      'Great choice! Persian to English is our first fully crafted path.';

  @override
  String get onboardingLanguageMoreSoon =>
      'Persian to English works offline. More courses are coming soon.';

  @override
  String get onboardingSelectBothHint => 'Select both languages to continue';

  @override
  String get onboardingWorldEyebrow => 'Make it yours';

  @override
  String get onboardingWorldTitle => 'Choose your world';

  @override
  String get onboardingWorldSubtitle =>
      'Both worlds teach the same English lessons. Switch anytime in Settings.';

  @override
  String get onboardingWorldAdultTag => 'Teens and adults';

  @override
  String get onboardingWorldAdultTitle => 'Knight’s Citadel';

  @override
  String get onboardingWorldAdultDescription =>
      'Win word battles and earn gear for your hero.';

  @override
  String get onboardingWorldAdultFeature1 => 'Tactical RPG progression';

  @override
  String get onboardingWorldAdultFeature2 => 'Full hero armory';

  @override
  String get onboardingWorldAdultFeature3 => 'Epic illustrated stories';

  @override
  String get onboardingWorldChildTag => 'Kids';

  @override
  String get onboardingWorldChildTitle => 'Animal Kingdom';

  @override
  String get onboardingWorldChildDescription =>
      'Play word games and dress up your animal friend.';

  @override
  String get onboardingWorldChildFeature1 => 'Playful learning games';

  @override
  String get onboardingWorldChildFeature2 => 'Cuddly companions';

  @override
  String get onboardingWorldChildFeature3 => 'Gentle illustrated tales';

  @override
  String get onboardingWorldSelected => 'Selected';

  @override
  String get onboardingWorldChoose => 'Choose this world';

  @override
  String get onboardingWorldSwitchLater =>
      'You can switch worlds anytime in Settings.';

  @override
  String get onboardingSelectWorldHint => 'Choose a world to continue';

  @override
  String get onboardingHeroEyebrow => 'Your legend starts here';

  @override
  String get onboardingHeroTitle => 'Choose your companion';

  @override
  String get onboardingHeroSubtitle =>
      'Pick one of eight for free and give them a name.';

  @override
  String get onboardingNameLabel => 'Name';

  @override
  String get onboardingNameHint => '2 to 20 characters';

  @override
  String get onboardingNameIdea => 'Surprise me';

  @override
  String get onboardingNameError => 'Use 2 to 20 characters.';

  @override
  String get onboardingChooseCharacter => 'Choose your character';

  @override
  String get onboardingCharacterFreeNote =>
      'All 8 characters are free. Only outfits and gear are purchasable in the Armory.';

  @override
  String get onboardingSelectedCharacter => 'Your companion';

  @override
  String onboardingContinueAs(String name) {
    return 'Continue as $name';
  }

  @override
  String get onboardingNameRequiredHint =>
      'Enter a name and choose a character';

  @override
  String get onboardingPlacementEyebrow => 'Tailored to your level';

  @override
  String get onboardingPlacementTitle => 'Find your starting level';

  @override
  String get onboardingPlacementSubtitle =>
      'Answer up to 10 questions to find your English level, from A1 to C1. It takes about 3 minutes.';

  @override
  String get onboardingPlacementBullet1 => '10 adaptive questions across A1–C1';

  @override
  String get onboardingPlacementBullet2 => 'Takes about 3 minutes';

  @override
  String get onboardingPlacementBullet3 => 'Personalizes your starting level';

  @override
  String get onboardingPlacementStart => 'Start placement exam';

  @override
  String get onboardingPlacementSkip => 'Skip and start at A1';

  @override
  String get onboardingPlacementSkipNote =>
      'You can take the test again in Settings.';

  @override
  String get onboardingPlacementDoneTitle => 'Your level is ready';

  @override
  String onboardingPlacementDoneSubtitle(String level) {
    return 'We’ll start your journey at $level and unlock harder words as you grow.';
  }

  @override
  String get onboardingPlacementCurrent => 'Current level';

  @override
  String get onboardingAccountEyebrow => 'Almost there';

  @override
  String get onboardingAccountTitle => 'Save your legend in the cloud';

  @override
  String get onboardingAccountSubtitle =>
      'Sign in to sync your progress across devices, or play offline as a guest.';

  @override
  String get onboardingAccountBenefit1Title => 'Cloud backup';

  @override
  String get onboardingAccountBenefit1Body =>
      'Never lose your XP, stars or wardrobe.';

  @override
  String get onboardingAccountBenefit2Title => 'Play anywhere';

  @override
  String get onboardingAccountBenefit2Body =>
      'Continue on phone, tablet or web.';

  @override
  String get onboardingAccountBenefit3Title => 'Private by design';

  @override
  String get onboardingAccountBenefit3Body =>
      'Guest progress stays on this device.';

  @override
  String get onboardingAccountCreate => 'Create free account';

  @override
  String get onboardingAccountSignIn => 'Sign in';

  @override
  String get onboardingAccountSkip => 'Play as a guest';

  @override
  String get onboardingAccountGuestNote =>
      'Guest progress stays on this device. Sign in later from your profile.';

  @override
  String get placementExamTitle => 'Placement exam';

  @override
  String placementQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get placementQuestionPrompt => 'What does this word mean?';

  @override
  String placementResultTitle(String level) {
    return 'Your level: $level';
  }

  @override
  String placementResultScore(int correct, int total) {
    return 'You answered $correct of $total correctly.';
  }

  @override
  String placementPreviousTitle(String levels) {
    return 'Earlier levels ($levels)';
  }

  @override
  String placementPreviousBody(int count, String levels, String level) {
    return 'There are $count words in $levels. If you already know them, mark them as Learned so we focus on $level+ words.';
  }

  @override
  String placementMarkKnown(String levels) {
    return 'I know $levels words — mark as learned';
  }

  @override
  String get placementMarkedKnown => 'Marked as learned ✓';

  @override
  String placementKeepPrevious(String levels) {
    return 'Keep $levels words for review';
  }

  @override
  String get placementStartA1 => 'Start learning at A1';

  @override
  String get parentalGateSignInTitle => 'Parent sign-in required';

  @override
  String get parentalGateSignInSubtitle =>
      'A parent must sign in with their account password to switch from Kid mode to Adult mode.';

  @override
  String get parentalGateConfirmTitle => 'Parent confirmation';

  @override
  String get parentalGateConfirmSubtitle =>
      'Enter your account password to switch to Adult mode.';

  @override
  String get parentalGateConfirmAction => 'Confirm';

  @override
  String get parentalGateIncorrectPassword => 'Incorrect password. Try again.';

  @override
  String get parentalGateVerifyFailed =>
      'Couldn\'t verify your password. Check your connection and try again.';

  @override
  String get parentalGateSessionExpired =>
      'Your session expired. Sign in again to continue.';

  @override
  String get homeBackdrops => 'Home scenery';

  @override
  String get homeReachIsland => 'Reach this island to unlock';

  @override
  String get homeTerrace => 'Lightkeeper’s Terrace';

  @override
  String get homeSaffron => 'Saffron Court';

  @override
  String get homeSkydock => 'Cloud Atlas';

  @override
  String get homeButtonberry => 'Buttonberry Garden';

  @override
  String get homeFirefly => 'Firefly Picnic';

  @override
  String get homeSnowbell => 'Snowbell Station';

  @override
  String get homeTalkHero => 'Tap your hero to talk';

  @override
  String get homeTalkBuddy => 'Tap your buddy to talk';

  @override
  String homeWordsDue(int count) {
    return '$count words to review';
  }

  @override
  String homeUpgrade(int coins) {
    return 'Upgrade · $coins';
  }

  @override
  String get homeLevelUp => 'Level up! I feel stronger already!';

  @override
  String get openPlayBox => 'Open Play Box';

  @override
  String get openArmory => 'Customize Hero';

  @override
  String get lookHart => 'Keeper of the Glen';

  @override
  String get lookWeaponHart => 'Briar Lance';

  @override
  String get lookOutfitHart => 'Oakleaf Mail';

  @override
  String get lookHatHart => 'Stag Antlers';

  @override
  String get lookOffhandHart => 'Heartwood Guard';

  @override
  String get lookBackHart => 'Fern Mantle';

  @override
  String get lookGarnet => 'Banquet Marshal';

  @override
  String get lookWeaponGarnet => 'Garnet Rapier';

  @override
  String get lookOutfitGarnet => 'Feast Doublet';

  @override
  String get lookHatGarnet => 'Pomegranate Wreath';

  @override
  String get lookOffhandGarnet => 'Gilded Platter';

  @override
  String get lookBackGarnet => 'Silk Banners';

  @override
  String get lookOrchid => 'Orchid Alchemist';

  @override
  String get lookWeaponOrchid => 'Bloom Scepter';

  @override
  String get lookOutfitOrchid => 'Vine Wrap';

  @override
  String get lookHatOrchid => 'Orchid Turban';

  @override
  String get lookOffhandOrchid => 'Dew Flask';

  @override
  String get lookBackOrchid => 'Jewel Beetle Wings';

  @override
  String get lookTriton => 'Reef Sovereign';

  @override
  String get lookWeaponTriton => 'Tidal Trident';

  @override
  String get lookOutfitTriton => 'Pearl Scale Coat';

  @override
  String get lookHatTriton => 'Coral Diadem';

  @override
  String get lookOffhandTriton => 'Opal Shell';

  @override
  String get lookBackTriton => 'Manta Fins';

  @override
  String get lookMaple => 'Lantern Watch';

  @override
  String get lookWeaponMaple => 'Beacon Glaive';

  @override
  String get lookOutfitMaple => 'Maple Haori';

  @override
  String get lookHatMaple => 'Festival Fox Mask';

  @override
  String get lookOffhandMaple => 'Autumn Fan';

  @override
  String get lookBackMaple => 'Crane Feathers';

  @override
  String get lookDaisy => 'Daisy Gardener';

  @override
  String get lookKidToyDaisy => 'Sprout Spade';

  @override
  String get lookKidOutfitDaisy => 'Garden Dungarees';

  @override
  String get lookKidHatDaisy => 'Straw Bonnet';

  @override
  String get lookKidPocketDaisy => 'Watering Can';

  @override
  String get lookKidBackDaisy => 'Clover Wings';

  @override
  String get lookSundae => 'Sundae Chef';

  @override
  String get lookKidToySundae => 'Ribbon Whisk';

  @override
  String get lookKidOutfitSundae => 'Icing Apron';

  @override
  String get lookKidHatSundae => 'Meringue Toque';

  @override
  String get lookKidPocketSundae => 'Cherry Cupcake';

  @override
  String get lookKidBackSundae => 'Wafer Hearts';

  @override
  String get lookPuddle => 'Puddle Jumper';

  @override
  String get lookKidToyPuddle => 'Breezy Pinwheel';

  @override
  String get lookKidOutfitPuddle => 'Rain Slicker';

  @override
  String get lookKidHatPuddle => 'Froggy Hat';

  @override
  String get lookKidPocketPuddle => 'Bath Duck';

  @override
  String get lookKidBackPuddle => 'Rainbow Arch';

  @override
  String get lookDiver => 'Bubble Diver';

  @override
  String get lookKidToyDiver => 'Bubble Wand';

  @override
  String get lookKidOutfitDiver => 'Dive Suit';

  @override
  String get lookKidHatDiver => 'Splash Goggles';

  @override
  String get lookKidPocketDiver => 'Goldfish Bowl';

  @override
  String get lookKidBackDiver => 'Flying Fins';

  @override
  String get lookNest => 'Little Homesteader';

  @override
  String get lookKidToyNest => 'Patchwork Kite';

  @override
  String get lookKidOutfitNest => 'Gingham Pinafore';

  @override
  String get lookKidHatNest => 'Chimney Cap';

  @override
  String get lookKidPocketNest => 'Birdhouse';

  @override
  String get lookKidBackNest => 'Quilt Cape';

  @override
  String get lookBrocade => 'Peacock Tailor';

  @override
  String get lookWeaponBrocade => 'Golden Needle';

  @override
  String get lookOutfitBrocade => 'Brocade Frock';

  @override
  String get lookHatBrocade => 'Plumed Cap';

  @override
  String get lookOffhandBrocade => 'Silk Spool';

  @override
  String get lookBackBrocade => 'Peacock Train';

  @override
  String get lookCopper => 'Coppersmith';

  @override
  String get lookWeaponCopper => 'Kettle Mallet';

  @override
  String get lookOutfitCopper => 'Copper Apron';

  @override
  String get lookHatCopper => 'Furnace Goggles';

  @override
  String get lookOffhandCopper => 'Coal Scuttle';

  @override
  String get lookBackCopper => 'Chimney Pack';

  @override
  String get lookSkipper => 'Channel Captain';

  @override
  String get lookWeaponSkipper => 'Wave Cutlass';

  @override
  String get lookOutfitSkipper => 'Captain’s Coat';

  @override
  String get lookHatSkipper => 'Three-corner Hat';

  @override
  String get lookOffhandSkipper => 'Sea Compass';

  @override
  String get lookBackSkipper => 'Twin Sails';

  @override
  String get lookDial => 'Hour Keeper';

  @override
  String get lookWeaponDial => 'Key of Hours';

  @override
  String get lookOutfitDial => 'Clockwork Suit';

  @override
  String get lookHatDial => 'Brass Top Hat';

  @override
  String get lookOffhandDial => 'Pocket Watch';

  @override
  String get lookBackDial => 'Pendulum Wings';

  @override
  String get lookSage => 'Wild Herb Doctor';

  @override
  String get lookWeaponSage => 'Viper Staff';

  @override
  String get lookOutfitSage => 'Sage Smock';

  @override
  String get lookHatSage => 'Lavender Hood';

  @override
  String get lookOffhandSage => 'Herb Satchel';

  @override
  String get lookBackSage => 'Foxglove Sprigs';

  @override
  String get lookRiveter => 'Dock Engineer';

  @override
  String get lookWeaponRiveter => 'Rivet Wrench';

  @override
  String get lookOutfitRiveter => 'Shipyard Harness';

  @override
  String get lookHatRiveter => 'Copper Hard Hat';

  @override
  String get lookOffhandRiveter => 'Iron Tool Case';

  @override
  String get lookBackRiveter => 'Twin Cranes';

  @override
  String get lookQuill => 'Royal Scribe';

  @override
  String get lookWeaponQuill => 'Swan Quill';

  @override
  String get lookOutfitQuill => 'Academy Gown';

  @override
  String get lookHatQuill => 'Scholar’s Cap';

  @override
  String get lookOffhandQuill => 'Inkbound Codex';

  @override
  String get lookBackQuill => 'Parchment Cape';

  @override
  String get lookBalance => 'Lapis Merchant';

  @override
  String get lookWeaponBalance => 'Guild Scales';

  @override
  String get lookOutfitBalance => 'Lapis Kaftan';

  @override
  String get lookHatBalance => 'Bazaar Headdress';

  @override
  String get lookOffhandBalance => 'Guild Seal';

  @override
  String get lookBackBalance => 'Floating Ingots';

  @override
  String get lookHarp => 'Song Envoy';

  @override
  String get lookWeaponHarp => 'Chorus Chimes';

  @override
  String get lookOutfitHarp => 'Troubadour Vest';

  @override
  String get lookHatHarp => 'Velvet Beret';

  @override
  String get lookOffhandHarp => 'Rose Lyre';

  @override
  String get lookBackHarp => 'Staff Ribbons';

  @override
  String get lookFalcon => 'Summit Falcon';

  @override
  String get lookWeaponFalcon => 'Climbing Axe';

  @override
  String get lookOutfitFalcon => 'Guide Jacket';

  @override
  String get lookHatFalcon => 'Falcon Helm';

  @override
  String get lookOffhandFalcon => 'Rescue Rope';

  @override
  String get lookBackFalcon => 'Ridge Glider';

  @override
  String get lookCotton => 'Woolly Stitcher';

  @override
  String get lookKidToyCotton => 'Yarn Ball';

  @override
  String get lookKidOutfitCotton => 'Patch Pocket Vest';

  @override
  String get lookKidHatCotton => 'Thimble Cap';

  @override
  String get lookKidPocketCotton => 'Button Cushion';

  @override
  String get lookKidBackCotton => 'Button Butterfly';

  @override
  String get lookTeapot => 'Tea Party';

  @override
  String get lookKidToyTeapot => 'Sugar Spoon';

  @override
  String get lookKidOutfitTeapot => 'Porcelain Dress';

  @override
  String get lookKidHatTeapot => 'Kettle Hat';

  @override
  String get lookKidPocketTeapot => 'Rose Teacup';

  @override
  String get lookKidBackTeapot => 'Biscuit Wreath';

  @override
  String get lookPost => 'Sky Post';

  @override
  String get lookKidToyPost => 'Letter Plane';

  @override
  String get lookKidOutfitPost => 'Postie Jacket';

  @override
  String get lookKidHatPost => 'Pilot Cap';

  @override
  String get lookKidPocketPost => 'Love Letter';

  @override
  String get lookKidBackPost => 'Parcel Wings';

  @override
  String get lookSandcastle => 'Beach Builder';

  @override
  String get lookKidToySandcastle => 'Crabby Friend';

  @override
  String get lookKidOutfitSandcastle => 'Seashell Romper';

  @override
  String get lookKidHatSandcastle => 'Sand Fort Hat';

  @override
  String get lookKidPocketSandcastle => 'Star Bucket';

  @override
  String get lookKidBackSandcastle => 'Foamy Waves';

  @override
  String get lookLime => 'Mint Lemonade';

  @override
  String get lookKidToyLime => 'Lime Ice Pop';

  @override
  String get lookKidOutfitLime => 'Citrus Shirt';

  @override
  String get lookKidHatLime => 'Lemon Slice Hat';

  @override
  String get lookKidPocketLime => 'Mint Cooler';

  @override
  String get lookKidBackLime => 'Spearmint Leaves';

  @override
  String get lookTug => 'Toy Shipwright';

  @override
  String get lookKidToyTug => 'Little Tugboat';

  @override
  String get lookKidOutfitTug => 'Deck Bib';

  @override
  String get lookKidHatTug => 'Boat Cap';

  @override
  String get lookKidPocketTug => 'Repair Kit';

  @override
  String get lookKidBackTug => 'Anchor Flags';

  @override
  String get lookFable => 'Fable Friend';

  @override
  String get lookKidToyFable => 'Dragon Puppet';

  @override
  String get lookKidOutfitFable => 'Storytime Robe';

  @override
  String get lookKidHatFable => 'Paper Crown';

  @override
  String get lookKidPocketFable => 'Tiny Tales';

  @override
  String get lookKidBackFable => 'Book Wings';

  @override
  String get lookPiggy => 'Penny Saver';

  @override
  String get lookKidToyPiggy => 'Lucky Coin';

  @override
  String get lookKidOutfitPiggy => 'Pocket Jacket';

  @override
  String get lookKidHatPiggy => 'Piglet Cap';

  @override
  String get lookKidPocketPiggy => 'Piggy Bank';

  @override
  String get lookKidBackPiggy => 'Purse Bows';

  @override
  String get lookChime => 'Parade Leader';

  @override
  String get lookKidToyChime => 'Party Horn';

  @override
  String get lookKidOutfitChime => 'Band Uniform';

  @override
  String get lookKidHatChime => 'Marching Hat';

  @override
  String get lookKidPocketChime => 'Tambourine';

  @override
  String get lookKidBackChime => 'Musical Streamers';

  @override
  String get lookPeak => 'Little Skier';

  @override
  String get lookKidToyPeak => 'Snow Poles';

  @override
  String get lookKidOutfitPeak => 'Ski Parka';

  @override
  String get lookKidHatPeak => 'Pompom Goggles';

  @override
  String get lookKidPocketPeak => 'Warm Mug';

  @override
  String get lookKidBackPeak => 'Crossed Skis';

  @override
  String get armoryTitle => 'Hero Armory';

  @override
  String get armoryBox => 'Play Box';

  @override
  String get armoryClose => 'Close';

  @override
  String get armoryHeroes => 'Heroes';

  @override
  String get armoryBuddies => 'Buddies';

  @override
  String get armorySets => 'Looks';

  @override
  String get armoryWeapons => 'Handhelds';

  @override
  String get armoryToys => 'Toys';

  @override
  String get armoryOutfits => 'Outfits';

  @override
  String get armoryHeadgear => 'Headgear';

  @override
  String get armoryHats => 'Hats';

  @override
  String get armoryShields => 'Accessories';

  @override
  String get armoryTreasures => 'Treasures';

  @override
  String get armoryCloaks => 'Cloaks';

  @override
  String get armoryWings => 'Wings';

  @override
  String get armoryMax => 'Max Level';

  @override
  String armoryLevel(int level) {
    return 'Level $level';
  }

  @override
  String armoryUpgrade(int coins) {
    return 'Upgrade · $coins';
  }

  @override
  String get armorySelect => 'Select Hero';

  @override
  String get armoryPick => 'Pick buddy';

  @override
  String get armoryActive => 'Active';

  @override
  String get armoryChoose => 'Select';

  @override
  String armoryCost(int coins) {
    return '$coins coins';
  }

  @override
  String armoryBuy(int coins) {
    return 'Buy · $coins';
  }

  @override
  String armoryBonus(int xp, int gold) {
    return '+$xp% XP · +$gold% Coins';
  }

  @override
  String get armoryWear => 'Equip';

  @override
  String get armoryTakeOff => 'Put away';

  @override
  String get armoryDefault => 'Default';

  @override
  String get armoryNoHat => 'No Headgear';

  @override
  String get armoryNoCloak => 'No Cape';

  @override
  String get armoryNoShield => 'Empty Hand';

  @override
  String get armoryTry => 'Try on';

  @override
  String get armoryPiece => 'This piece';

  @override
  String get armoryWhole => 'Full look';

  @override
  String get armoryEquipped => 'Equipped';

  @override
  String armoryOwned(int count) {
    return '$count of 5 owned';
  }

  @override
  String armoryMissing(int coins) {
    return 'Need $coins more coins';
  }

  @override
  String get armoryPreview => 'Preview';

  @override
  String get armoryEquipSet => 'Equip full look';

  @override
  String get armoryPurchased => 'Owned';

  @override
  String get armoryOwnedOnly => 'Owned only';

  @override
  String get armoryShowAll => 'Show all';

  @override
  String get armoryEmpty => 'No pieces owned here yet';

  @override
  String get armoryHeroKnightAldric => 'Sir Aldric';

  @override
  String get armoryHeroKnightLyra => 'Lady Lyra';

  @override
  String get armoryHeroRangerSylva => 'Sylva';

  @override
  String get armoryHeroMageOrin => 'Orin';

  @override
  String get armoryHeroRogueKael => 'Kael';

  @override
  String get armoryHeroWardenEira => 'Eira';

  @override
  String get armoryHeroWeaverNima => 'Nima';

  @override
  String get armoryHeroSmithAzra => 'Azra';

  @override
  String get armoryHeroAnimalBear => 'Pip';

  @override
  String get armoryHeroAnimalFox => 'Maple';

  @override
  String get armoryHeroAnimalOwl => 'Lumi';

  @override
  String get armoryHeroAnimalBunny => 'Clover';

  @override
  String get armoryHeroAnimalPanda => 'Boba';

  @override
  String get armoryHeroAnimalLion => 'Sunny';

  @override
  String get armoryHeroAnimalElephant => 'Puddle';

  @override
  String get armoryHeroAnimalKitten => 'Peaches';

  @override
  String get armoryTitleKnightAldric => 'Knight of the Citadel';

  @override
  String get armoryTitleKnightLyra => 'Paladin of the Dawn';

  @override
  String get armoryTitleRangerSylva => 'Keeper of the Wilds';

  @override
  String get armoryTitleMageOrin => 'Moonlit Archivist';

  @override
  String get armoryTitleRogueKael => 'Rooftop Courier';

  @override
  String get armoryTitleWardenEira => 'Warden of the Fjord';

  @override
  String get armoryTitleWeaverNima => 'Keeper of Hours';

  @override
  String get armoryTitleSmithAzra => 'Keeper of the Flame';

  @override
  String get armoryTitleAnimalBear => 'Picnic Planner';

  @override
  String get armoryTitleAnimalFox => 'Leaf Collector';

  @override
  String get armoryTitleAnimalOwl => 'Bedtime Reader';

  @override
  String get armoryTitleAnimalBunny => 'Garden Helper';

  @override
  String get armoryTitleAnimalPanda => 'Bamboo Baker';

  @override
  String get armoryTitleAnimalLion => 'Giggle Leader';

  @override
  String get armoryTitleAnimalElephant => 'Bubble Artist';

  @override
  String get armoryTitleAnimalKitten => 'Cloud Watcher';

  @override
  String get armoryTierSquire => 'Squire';

  @override
  String get armoryTierPaladin => 'Paladin';

  @override
  String get armoryTierGrandmaster => 'Grandmaster';

  @override
  String get armoryTierMythicSovereign => 'Mythic Sovereign';

  @override
  String get armoryTierLittleCub => 'Little Cub';

  @override
  String get armoryTierTrailScout => 'Trail Scout';

  @override
  String get armoryTierForestGuardian => 'Forest Guardian';

  @override
  String get armoryTierWonderLegend => 'Wonder Legend';

  @override
  String get armoryGearArmorySunfireBlade => 'Sunfire Greatsword';

  @override
  String get armoryGearArmoryAstralLance => 'Astral Halberd';

  @override
  String get armoryGearWeaponElvenBow => 'Elven Longbow';

  @override
  String get armoryGearWeaponAzureStaff => 'Azure Orb Staff';

  @override
  String get armoryGearWeaponSolarStaff => 'Solar Scepter';

  @override
  String get armoryGearWeaponShadowDaggers => 'Shadowfang Daggers';

  @override
  String get armoryGearWeaponFrostAxe => 'Frostbite Greataxe';

  @override
  String get armoryGearWeaponDwarfHammer => 'Runed Warhammer';

  @override
  String get armoryGearWeaponVoidGreatsword => 'Voidbringer Greatsword';

  @override
  String get armoryGearArmoryAegisShield => 'Aegis of Dawn';

  @override
  String get armoryGearArmoryArcaneTome => 'Runed Grimoire';

  @override
  String get armoryGearOffhandCitadelShield => 'Citadel Kite Shield';

  @override
  String get armoryGearOffhandOakBuckler => 'Oak & Iron Buckler';

  @override
  String get armoryGearOffhandManaOrb => 'Levitating Mana Orb';

  @override
  String get armoryGearOffhandLantern => 'Firefly Lantern';

  @override
  String get armoryGearHeadSteelHelm => 'Vanguard Greathelm';

  @override
  String get armoryGearHeadRangerHood => 'Sylvan Ranger Hood';

  @override
  String get armoryGearHeadWizardHat => 'Archmage\'s Hat';

  @override
  String get armoryGearHeadShadowCowl => 'Nightstalker Cowl';

  @override
  String get armoryGearHeadGoldTiara => 'Celestial Tiara';

  @override
  String get armoryGearHeadRoyalCrown => 'Sovereign Crown';

  @override
  String get armoryGearHeadHornedHelm => 'Dreadhorn Helm';

  @override
  String get armoryGearOutfitCitadelPlate => 'Citadel Vanguard Plate';

  @override
  String get armoryGearOutfitSylvanGarb => 'Sylvan Ranger Leathers';

  @override
  String get armoryGearOutfitArchonRobes => 'Archon Starweave Robes';

  @override
  String get armoryGearOutfitNightGarb => 'Nightstalker Leathers';

  @override
  String get armoryGearOutfitDawnRegalia => 'Dawn Paladin Regalia';

  @override
  String get armoryGearOutfitObsidianPlate => 'Obsidian Warplate';

  @override
  String get armoryGearArmoryRoyalCloak => 'Crimson Sovereign Mantle';

  @override
  String get armoryGearArmoryCelestialWings => 'Celestial Aura Wings';

  @override
  String get armoryGearAuraEmeraldMantle => 'Ranger Mantle & Quiver';

  @override
  String get armoryGearAuraArcaneHalo => 'Arcane Rune Halo';

  @override
  String get armoryGearWeaponFrost => 'Rimeglass Blade';

  @override
  String get armoryGearOutfitFrost => 'Aurora Mail';

  @override
  String get armoryGearHatFrost => 'Glacier Crown';

  @override
  String get armoryGearOffhandFrost => 'Polar Aegis';

  @override
  String get armoryGearBackFrost => 'Prism Wings';

  @override
  String get armoryGearWeaponDunes => 'Sandsickle';

  @override
  String get armoryGearOutfitDunes => 'Caravan Silks';

  @override
  String get armoryGearHatDunes => 'Sunset Turban';

  @override
  String get armoryGearOffhandDunes => 'Chronometer';

  @override
  String get armoryGearBackDunes => 'Trade Winds';

  @override
  String get armoryGearWeaponForge => 'Caldera Maul';

  @override
  String get armoryGearOutfitForge => 'Cinder Plate';

  @override
  String get armoryGearHatForge => 'Basalt Horns';

  @override
  String get armoryGearOffhandForge => 'Furnace Guard';

  @override
  String get armoryGearBackForge => 'Drake Wings';

  @override
  String get armoryGearWeaponArchive => 'Quill of Orbits';

  @override
  String get armoryGearOutfitArchive => 'Starlit Robes';

  @override
  String get armoryGearHatArchive => 'Astral Diadem';

  @override
  String get armoryGearOffhandArchive => 'Living Atlas';

  @override
  String get armoryGearBackArchive => 'Orrery Halo';

  @override
  String get armoryGearKidToyPicnic => 'Berry Plush';

  @override
  String get armoryGearKidOutfitPicnic => 'Picnic Apron';

  @override
  String get armoryGearKidHatPicnic => 'Daisy Sunhat';

  @override
  String get armoryGearKidPocketPicnic => 'Berry Basket';

  @override
  String get armoryGearKidBackPicnic => 'Ribbon Bow';

  @override
  String get armoryGearKidToyOcean => 'Paper Boat';

  @override
  String get armoryGearKidOutfitOcean => 'Sailor Shirt';

  @override
  String get armoryGearKidHatOcean => 'Minnow Cap';

  @override
  String get armoryGearKidPocketOcean => 'Pearl Shell';

  @override
  String get armoryGearKidBackOcean => 'Bubble Fins';

  @override
  String get armoryGearKidToyBerry => 'Beach Ball';

  @override
  String get armoryGearKidOutfitBerry => 'Pocket Hoodie';

  @override
  String get armoryGearKidHatBerry => 'Berry Beret';

  @override
  String get armoryGearKidPocketBerry => 'Rainbow Bag';

  @override
  String get armoryGearKidBackBerry => 'Butterfly Wings';

  @override
  String get armoryGearKidToyHoney => 'Rubber Duck';

  @override
  String get armoryGearKidOutfitHoney => 'Bee Sweater';

  @override
  String get armoryGearKidHatHoney => 'Bumble Band';

  @override
  String get armoryGearKidPocketHoney => 'Honey Jar';

  @override
  String get armoryGearKidBackHoney => 'Cloud Wings';

  @override
  String get armoryCurrentScene => 'Current Home scene';

  @override
  String get armoryUnlockHomeScene => 'Unlock this scenery from Home';

  @override
  String get armoryUseScene => 'Use as Home scenery';

  @override
  String get lookLeonine => 'Lion Regent';

  @override
  String get lookWeaponLeonine => 'Sunlit Scepter';

  @override
  String get lookOutfitLeonine => 'Coronation Robe';

  @override
  String get lookHatLeonine => 'Regent’s Crown';

  @override
  String get lookOffhandLeonine => 'Lion Rampart';

  @override
  String get lookBackLeonine => 'Ermine Train';

  @override
  String get lookCipher => 'Warden of Keys';

  @override
  String get lookWeaponCipher => 'Labyrinth Key';

  @override
  String get lookOutfitCipher => 'Gatekeeper’s Coat';

  @override
  String get lookHatCipher => 'Gatehouse Helm';

  @override
  String get lookOffhandCipher => 'Puzzle Lock';

  @override
  String get lookBackCipher => 'Hidden Stair';

  @override
  String get lookUmbra => 'Eclipse Seer';

  @override
  String get lookWeaponUmbra => 'Solstice Staff';

  @override
  String get lookOutfitUmbra => 'Midnight Vestments';

  @override
  String get lookHatUmbra => 'Moon Tiara';

  @override
  String get lookOffhandUmbra => 'Pocket Orrery';

  @override
  String get lookBackUmbra => 'Planetary Rings';

  @override
  String get lookNarwhal => 'Aurora Voyager';

  @override
  String get lookWeaponNarwhal => 'Glacier Pick';

  @override
  String get lookOutfitNarwhal => 'Fjord Parka';

  @override
  String get lookHatNarwhal => 'Tusked Hood';

  @override
  String get lookOffhandNarwhal => 'Narwhal Shield';

  @override
  String get lookBackNarwhal => 'Northern Lights';

  @override
  String get lookKhepri => 'Dune Sentinel';

  @override
  String get lookWeaponKhepri => 'Sun Crook';

  @override
  String get lookOutfitKhepri => 'Turquoise Scales';

  @override
  String get lookHatKhepri => 'Sun Disk';

  @override
  String get lookOffhandKhepri => 'Scarab Guard';

  @override
  String get lookBackKhepri => 'Falcon Pinions';

  @override
  String get lookRibbon => 'Little Champion';

  @override
  String get lookKidToyRibbon => 'Winner’s Cup';

  @override
  String get lookKidOutfitRibbon => 'Rosette Jacket';

  @override
  String get lookKidHatRibbon => 'Victory Wreath';

  @override
  String get lookKidPocketRibbon => 'First Medal';

  @override
  String get lookKidBackRibbon => 'Prize Ribbons';

  @override
  String get lookTinker => 'Puzzle Pal';

  @override
  String get lookKidToyTinker => 'Magic Cube';

  @override
  String get lookKidOutfitTinker => 'Jigsaw Jumper';

  @override
  String get lookKidHatTinker => 'Puzzle Cap';

  @override
  String get lookKidPocketTinker => 'Shape Sorter';

  @override
  String get lookKidBackTinker => 'Tangram Wings';

  @override
  String get lookSlumber => 'Moonbeam Nap';

  @override
  String get lookKidToySlumber => 'Star Plush';

  @override
  String get lookKidOutfitSlumber => 'Striped Pajamas';

  @override
  String get lookKidHatSlumber => 'Nightcap';

  @override
  String get lookKidPocketSlumber => 'Little Moon';

  @override
  String get lookKidBackSlumber => 'Bedtime Blanket';

  @override
  String get lookWaddle => 'Penguin Club';

  @override
  String get lookKidToyWaddle => 'Snow Globe';

  @override
  String get lookKidOutfitWaddle => 'Penguin Suit';

  @override
  String get lookKidHatWaddle => 'Chick Hood';

  @override
  String get lookKidPocketWaddle => 'Fish Pillow';

  @override
  String get lookKidBackWaddle => 'Ice Fans';

  @override
  String get lookTaffy => 'Caramel Swirl';

  @override
  String get lookKidToyTaffy => 'Candy Pop';

  @override
  String get lookKidOutfitTaffy => 'Toffee Apron';

  @override
  String get lookKidHatTaffy => 'Pudding Hat';

  @override
  String get lookKidPocketTaffy => 'Wrapped Sweet';

  @override
  String get lookKidBackTaffy => 'Wafer Bows';

  @override
  String get wordBuddy => 'Word Buddy';

  @override
  String get mapStormglassReach => 'Stormglass Reach';

  @override
  String get mapStormglassReachSub => 'Read the winds and guide the fleet home';

  @override
  String get bossStormglassReach => 'Vesper Gale';

  @override
  String get bossTitleStormglassReach => 'Keeper of the Stormglass';

  @override
  String get stageStormglassReach1 => 'The Last Mooring';

  @override
  String get stageStormglassReach2 => 'A Change in the Wind';

  @override
  String get stageStormglassReach3 => 'Signal Flags';

  @override
  String get stageStormglassReach4 => 'The Rising Gauge';

  @override
  String get stageStormglassReach5 => 'Catch the Rain';

  @override
  String get stageStormglassReach6 => 'The Broken Forecast';

  @override
  String get stageStormglassReach7 => 'Between Two Fronts';

  @override
  String get stageStormglassReach8 => 'A Flash to the East';

  @override
  String get stageStormglassReach9 => 'The All-Clear';

  @override
  String get stageStormglassReach10 => 'Eye of the Storm';

  @override
  String get mapLanternOpera => 'Lantern Opera';

  @override
  String get mapLanternOperaSub =>
      'Find the missing verses before the curtain rises';

  @override
  String get bossLanternOpera => 'Miranel';

  @override
  String get bossTitleLanternOpera => 'Maestro of the Twin Masks';

  @override
  String get stageLanternOpera1 => 'Orchestra Call';

  @override
  String get stageLanternOpera2 => 'Tuning the Strings';

  @override
  String get stageLanternOpera3 => 'The Missing Verses';

  @override
  String get stageLanternOpera4 => 'A Mask for Two';

  @override
  String get stageLanternOpera5 => 'Backstage Whispers';

  @override
  String get stageLanternOpera6 => 'The Understudy';

  @override
  String get stageLanternOpera7 => 'Light the Lanterns';

  @override
  String get stageLanternOpera8 => 'A Voice in the Wings';

  @override
  String get stageLanternOpera9 => 'The Last Rehearsal';

  @override
  String get stageLanternOpera10 => 'Duet at Daybreak';

  @override
  String get lookCaldera => 'Phoenix Sentinel';

  @override
  String get lookWeaponCaldera => 'Magma Glaive';

  @override
  String get lookOutfitCaldera => 'Tempered Mail';

  @override
  String get lookHatCaldera => 'Firebird Crest';

  @override
  String get lookOffhandCaldera => 'Crucible Shield';

  @override
  String get lookBackCaldera => 'Ember Pinions';

  @override
  String get lookFolio => 'Keeper of Ink';

  @override
  String get lookWeaponFolio => 'Cloud Brush';

  @override
  String get lookOutfitFolio => 'Script Robe';

  @override
  String get lookHatFolio => 'Paper Crane Cap';

  @override
  String get lookOffhandFolio => 'Jade Inkwell';

  @override
  String get lookBackFolio => 'Scroll Case';

  @override
  String get lookVolt => 'Storm Surveyor';

  @override
  String get lookWeaponVolt => 'Arc Rod';

  @override
  String get lookOutfitVolt => 'Squall Plate';

  @override
  String get lookHatVolt => 'Vane Helm';

  @override
  String get lookOffhandVolt => 'Pressure Gauge';

  @override
  String get lookBackVolt => 'Storm Kites';

  @override
  String get lookEncore => 'First Conductor';

  @override
  String get lookWeaponEncore => 'Ivory Baton';

  @override
  String get lookOutfitEncore => 'Overture Coat';

  @override
  String get lookHatEncore => 'Gilded Comb';

  @override
  String get lookOffhandEncore => 'Festival Fan';

  @override
  String get lookBackEncore => 'Curtain Tails';

  @override
  String get lookWisteria => 'Wisteria Warden';

  @override
  String get lookWeaponWisteria => 'Blossom Crook';

  @override
  String get lookOutfitWisteria => 'Petal Robe';

  @override
  String get lookHatWisteria => 'Garden Coronet';

  @override
  String get lookOffhandWisteria => 'Wisteria Guard';

  @override
  String get lookBackWisteria => 'Cascading Vines';

  @override
  String get lookAzure => 'Mosaic Artisan';

  @override
  String get lookWeaponAzure => 'Rose Scepter';

  @override
  String get lookOutfitAzure => 'Tiled Kaftan';

  @override
  String get lookHatAzure => 'Turquoise Turban';

  @override
  String get lookOffhandAzure => 'Rosewater Ewer';

  @override
  String get lookBackAzure => 'Mosaic Pennants';

  @override
  String get lookZephyr => 'Cloud Navigator';

  @override
  String get lookWeaponZephyr => 'Brass Spyglass';

  @override
  String get lookOutfitZephyr => 'Flight Jacket';

  @override
  String get lookHatZephyr => 'Aviator Goggles';

  @override
  String get lookOffhandZephyr => 'Wind Chart';

  @override
  String get lookBackZephyr => 'Twin Propellers';

  @override
  String get lookToast => 'Little Hatchling';

  @override
  String get lookKidToyToast => 'Toasty Marshmallow';

  @override
  String get lookKidOutfitToast => 'Dragon Romper';

  @override
  String get lookKidHatToast => 'Tiny Horn Hood';

  @override
  String get lookKidPocketToast => 'Hatching Egg';

  @override
  String get lookKidBackToast => 'Dragonlet Wings';

  @override
  String get lookBookmark => 'Library Helper';

  @override
  String get lookKidToyBookmark => 'Happy Pencil';

  @override
  String get lookKidOutfitBookmark => 'Notebook Vest';

  @override
  String get lookKidHatBookmark => 'Pencil Cap';

  @override
  String get lookKidPocketBookmark => 'Owl Diary';

  @override
  String get lookKidBackBookmark => 'School Satchel';

  @override
  String get lookShower => 'Duck Parade';

  @override
  String get lookKidToyShower => 'Heart Umbrella';

  @override
  String get lookKidOutfitShower => 'Duck Poncho';

  @override
  String get lookKidHatShower => 'Duckling Hat';

  @override
  String get lookKidPocketShower => 'Flower Boot';

  @override
  String get lookKidBackShower => 'Cloud Mobile';

  @override
  String get lookMarquee => 'Puppet Parade';

  @override
  String get lookKidToyMarquee => 'Fox Hand Puppet';

  @override
  String get lookKidOutfitMarquee => 'Harlequin Suit';

  @override
  String get lookKidHatMarquee => 'Jingle Cap';

  @override
  String get lookKidPocketMarquee => 'Music Box';

  @override
  String get lookKidBackMarquee => 'Pocket Theater';

  @override
  String get lookShortbread => 'Berry Baker';

  @override
  String get lookKidToyShortbread => 'Smiling Tart';

  @override
  String get lookKidOutfitShortbread => 'Berry Apron';

  @override
  String get lookKidHatShortbread => 'Strawberry Bonnet';

  @override
  String get lookKidPocketShortbread => 'Harvest Basket';

  @override
  String get lookKidBackShortbread => 'Orchard Wings';

  @override
  String get lookGlowcap => 'Twilight Scout';

  @override
  String get lookKidToyGlowcap => 'Firefly Lantern';

  @override
  String get lookKidOutfitGlowcap => 'Woodland Tunic';

  @override
  String get lookKidHatGlowcap => 'Mushroom Cap';

  @override
  String get lookKidPocketGlowcap => 'Little Toadstool';

  @override
  String get lookKidBackGlowcap => 'Glow Wings';

  @override
  String get lookWhistle => 'Snowbell Express';

  @override
  String get lookKidToyWhistle => 'Toy Locomotive';

  @override
  String get lookKidOutfitWhistle => 'Railway Jacket';

  @override
  String get lookKidHatWhistle => 'Conductor Cap';

  @override
  String get lookKidPocketWhistle => 'Station Watch';

  @override
  String get lookKidBackWhistle => 'Rolling Luggage';

  @override
  String get mapAmberBasin => 'Amber Basin';

  @override
  String get mapAmberBasinSub =>
      'Trace a vanished herd from one footprint to a hall of bones';

  @override
  String get bossAmberBasin => 'Talas';

  @override
  String get bossTitleAmberBasin => 'Curator of Lost Ages';

  @override
  String get stageAmberBasin1 => 'Footprints in the Sand';

  @override
  String get stageAmberBasin2 => 'The Amber Hoist';

  @override
  String get stageAmberBasin3 => 'A Dragonfly in Time';

  @override
  String get stageAmberBasin4 => 'Circles in Stone';

  @override
  String get stageAmberBasin5 => 'A Tent of Clues';

  @override
  String get stageAmberBasin6 => 'Brush Away the Dust';

  @override
  String get stageAmberBasin7 => 'The Field Journal';

  @override
  String get stageAmberBasin8 => 'The Missing Horn';

  @override
  String get stageAmberBasin9 => 'A Herd Reunited';

  @override
  String get stageAmberBasin10 => 'Hall of Giants';

  @override
  String get mapJadeHighlands => 'Jade Highlands';

  @override
  String get mapJadeHighlandsSub =>
      'Carry the first tea of spring to the mountain pavilion';

  @override
  String get bossJadeHighlands => 'Meilin';

  @override
  String get bossTitleJadeHighlands => 'Keeper of the Spring Harvest';

  @override
  String get stageJadeHighlands1 => 'A Cart at Sunrise';

  @override
  String get stageJadeHighlands2 => 'The First Picking';

  @override
  String get stageJadeHighlands3 => 'Leaves on the Wind';

  @override
  String get stageJadeHighlands4 => 'Across the Terraces';

  @override
  String get stageJadeHighlands5 => 'Wake the Waterwheel';

  @override
  String get stageJadeHighlands6 => 'A Hint of Jasmine';

  @override
  String get stageJadeHighlands7 => 'The Porcelain Seal';

  @override
  String get stageJadeHighlands8 => 'Guests in the Mist';

  @override
  String get stageJadeHighlands9 => 'Three Quiet Breaths';

  @override
  String get stageJadeHighlands10 => 'The First Cup';

  @override
  String get lookRelic => 'Amber Curator';

  @override
  String get lookWeaponRelic => 'Fern Lens';

  @override
  String get lookOutfitRelic => 'Field Coat';

  @override
  String get lookHatRelic => 'Horned Sun Hat';

  @override
  String get lookOffhandRelic => 'Ammonite Guard';

  @override
  String get lookBackRelic => 'Survey Pack';

  @override
  String get lookSencha => 'Tea Envoy';

  @override
  String get lookWeaponSencha => 'Spring Blossom Staff';

  @override
  String get lookOutfitSencha => 'Jade Robe';

  @override
  String get lookHatSencha => 'Bamboo Hat';

  @override
  String get lookOffhandSencha => 'Jasmine Teapot';

  @override
  String get lookBackSencha => 'Camellia Parasol';

  @override
  String get lookHatch => 'Dino Daycare';

  @override
  String get lookKidToyHatch => 'Dinosaur Puppet';

  @override
  String get lookKidOutfitHatch => 'Striped Romper';

  @override
  String get lookKidHatHatch => 'Baby Bronto Hat';

  @override
  String get lookKidPocketHatch => 'Speckled Egg';

  @override
  String get lookKidBackHatch => 'Plush Spines';

  @override
  String get lookMacaron => 'Picnic Host';

  @override
  String get lookKidToyMacaron => 'Macaron Stack';

  @override
  String get lookKidOutfitMacaron => 'Icing Apron';

  @override
  String get lookKidHatMacaron => 'Sugar Bonnet';

  @override
  String get lookKidPocketMacaron => 'Smiling Teacup';

  @override
  String get lookKidBackMacaron => 'Picnic Treats';

  @override
  String get mapMoonfenCrossing => 'Moonfen Crossing';

  @override
  String get mapMoonfenCrossingSub =>
      'Carry a lost lullaby across the water to the moon tree';

  @override
  String get bossMoonfenCrossing => 'Neyra';

  @override
  String get bossTitleMoonfenCrossing => 'Ferrywoman of Songs';

  @override
  String get stageMoonfenCrossing1 => 'The Silent Boat';

  @override
  String get stageMoonfenCrossing2 => 'A Song Beneath the Reeds';

  @override
  String get stageMoonfenCrossing3 => 'The Lantern Code';

  @override
  String get stageMoonfenCrossing4 => 'Under the Wisteria';

  @override
  String get stageMoonfenCrossing5 => 'An Echo in the Arch';

  @override
  String get stageMoonfenCrossing6 => 'The Heron’s Reply';

  @override
  String get stageMoonfenCrossing7 => 'A Trail of Fireflies';

  @override
  String get stageMoonfenCrossing8 => 'Through the Tangled Roots';

  @override
  String get stageMoonfenCrossing9 => 'The Missing Note';

  @override
  String get stageMoonfenCrossing10 => 'Lullaby for the Moon';

  @override
  String get mapKitewindBluffs => 'Kitewind Bluffs';

  @override
  String get mapKitewindBluffsSub =>
      'Follow a runaway kite to the harvest fair above the cliffs';

  @override
  String get bossKitewindBluffs => 'Avel';

  @override
  String get bossTitleKitewindBluffs => 'Master of Tailwinds';

  @override
  String get stageKitewindBluffs1 => 'The Broken Spool';

  @override
  String get stageKitewindBluffs2 => 'A Red Wing Rises';

  @override
  String get stageKitewindBluffs3 => 'Ribbons in the Wheat';

  @override
  String get stageKitewindBluffs4 => 'Beyond the Stone Wall';

  @override
  String get stageKitewindBluffs5 => 'Four Turning Sails';

  @override
  String get stageKitewindBluffs6 => 'Wind Through the Mill';

  @override
  String get stageKitewindBluffs7 => 'A Basket of Apples';

  @override
  String get stageKitewindBluffs8 => 'The Cart at Rest';

  @override
  String get stageKitewindBluffs9 => 'Caught in the Oak';

  @override
  String get stageKitewindBluffs10 => 'The Harvest Fair';

  @override
  String get bossBuddyOtter => 'Ripple';

  @override
  String get bossBuddyLamb => 'Tufty';

  @override
  String get lookLullaby => 'Moon Ferrykeeper';

  @override
  String get lookWeaponLullaby => 'Crescent Oar';

  @override
  String get lookOutfitLullaby => 'Ripple Robes';

  @override
  String get lookHatLullaby => 'Heron Diadem';

  @override
  String get lookOffhandLullaby => 'River Lyre';

  @override
  String get lookBackLullaby => 'Mist Veil';

  @override
  String get lookKestrel => 'Kite Marshal';

  @override
  String get lookWeaponKestrel => 'Falcon Standard';

  @override
  String get lookOutfitKestrel => 'Harvest Jacket';

  @override
  String get lookHatKestrel => 'Wind Rider Cap';

  @override
  String get lookOffhandKestrel => 'Brass Reel';

  @override
  String get lookBackKestrel => 'Scarlet Pinions';

  @override
  String get lookLotus => 'Pond Player';

  @override
  String get lookKidToyLotus => 'Lily Banjo';

  @override
  String get lookKidOutfitLotus => 'Lotus Smock';

  @override
  String get lookKidHatLotus => 'Frog Cap';

  @override
  String get lookKidPocketLotus => 'Rubber Duckling';

  @override
  String get lookKidBackLotus => 'Cattail Pack';

  @override
  String get lookWhirl => 'Cloud Scout';

  @override
  String get lookKidToyWhirl => 'Whirligig';

  @override
  String get lookKidOutfitWhirl => 'Aviator Suit';

  @override
  String get lookKidHatWhirl => 'Goggle Beanie';

  @override
  String get lookKidPocketWhirl => 'Toy Biplane';

  @override
  String get lookKidBackWhirl => 'Cloud Wings';

  @override
  String get lookRosalie => 'Rose Garden';

  @override
  String get lookWeaponRosalie => 'Wrapped Roses';

  @override
  String get lookOutfitRosalie => 'Rosebud Ball Gown';

  @override
  String get lookHatRosalie => 'Garden Rose Crown';

  @override
  String get lookOffhandRosalie => 'Quilted Handbag';

  @override
  String get lookBackRosalie => 'Blush Satin Bow';

  @override
  String get lookCinnamon => 'Cinnamon Café';

  @override
  String get lookWeaponCinnamon => 'Hot Chocolate';

  @override
  String get lookOutfitCinnamon => 'Cable Knit & Plaid';

  @override
  String get lookHatCinnamon => 'Pom-pom Beret';

  @override
  String get lookOffhandCinnamon => 'Croissant Bag';

  @override
  String get lookBackCinnamon => 'Fireside Scarf';

  @override
  String get lookLagoon => 'Sea Glass Waltz';

  @override
  String get lookWeaponLagoon => 'Tidepool Mirror';

  @override
  String get lookOutfitLagoon => 'Mermaid Gown';

  @override
  String get lookHatLagoon => 'Pearl Hair Chain';

  @override
  String get lookOffhandLagoon => 'Scallop Clutch';

  @override
  String get lookBackLagoon => 'Seafoam Stole';

  @override
  String get lookMarigold => 'Summer Stroll';

  @override
  String get lookWeaponMarigold => 'Lace Parasol';

  @override
  String get lookOutfitMarigold => 'Poppy Sundress';

  @override
  String get lookHatMarigold => 'Ribbon Sun Hat';

  @override
  String get lookOffhandMarigold => 'Lemon Satchel';

  @override
  String get lookBackMarigold => 'Meadow Sash';

  @override
  String get lookNocturne => 'Midnight Ballet';

  @override
  String get lookWeaponNocturne => 'Feather Fan';

  @override
  String get lookOutfitNocturne => 'Twilight Tutu';

  @override
  String get lookHatNocturne => 'Prima Tiara';

  @override
  String get lookOffhandNocturne => 'Velvet Music Box';

  @override
  String get lookBackNocturne => 'Black Swan Wings';

  @override
  String get lookLunaria => 'Bellflower Fairy';

  @override
  String get lookWeaponLunaria => 'Lily Lantern';

  @override
  String get lookOutfitLunaria => 'Woodland Petals';

  @override
  String get lookHatLunaria => 'Bellflower Garland';

  @override
  String get lookOffhandLunaria => 'Acorn Purse';

  @override
  String get lookBackLunaria => 'Luna Moth Wings';

  @override
  String get lookJubilee => 'Cherry Twirl';

  @override
  String get lookKidToyJubilee => 'Cherry Twins';

  @override
  String get lookKidOutfitJubilee => 'Polka Dot Dress';

  @override
  String get lookKidHatJubilee => 'Gingham Bow';

  @override
  String get lookKidPocketJubilee => 'Cake Slice Bag';

  @override
  String get lookKidBackJubilee => 'Party Ribbon';

  @override
  String get lookBiscuit => 'Bunny Cuddles';

  @override
  String get lookKidToyBiscuit => 'Bunny Plush';

  @override
  String get lookKidOutfitBiscuit => 'Lavender Cardigan';

  @override
  String get lookKidHatBiscuit => 'Floppy Ear Hat';

  @override
  String get lookKidPocketBiscuit => 'Cookie Pocket';

  @override
  String get lookKidBackBiscuit => 'Snuggle Wrap';

  @override
  String get lookMinnow => 'Coral Carousel';

  @override
  String get lookKidToyMinnow => 'Seahorse Plush';

  @override
  String get lookKidOutfitMinnow => 'Lagoon Scales';

  @override
  String get lookKidHatMinnow => 'Starfish Band';

  @override
  String get lookKidPocketMinnow => 'Little Conch';

  @override
  String get lookKidBackMinnow => 'Ribbon Fins';

  @override
  String get lookViolet => 'Violet Pixie';

  @override
  String get lookKidToyViolet => 'Bumble Buddy';

  @override
  String get lookKidOutfitViolet => 'Violet Skirt';

  @override
  String get lookKidHatViolet => 'Daisy Boppers';

  @override
  String get lookKidPocketViolet => 'Ladybug Bag';

  @override
  String get lookKidBackViolet => 'Dragonfly Wings';

  @override
  String get lookJellybean => 'Rainbow Roller';

  @override
  String get lookKidToyJellybean => 'Dance Ribbon';

  @override
  String get lookKidOutfitJellybean => 'Skating Dress';

  @override
  String get lookKidHatJellybean => 'Heart Visor';

  @override
  String get lookKidPocketJellybean => 'Roller Skate Bag';

  @override
  String get lookKidBackJellybean => 'Rainbow Streamers';

  @override
  String get lookCygnet => 'Little Swan';

  @override
  String get lookKidToyCygnet => 'Swan Plush';

  @override
  String get lookKidOutfitCygnet => 'Snowdrop Tutu';

  @override
  String get lookKidHatCygnet => 'Swan Bow';

  @override
  String get lookKidPocketCygnet => 'Satin Slippers';

  @override
  String get lookKidBackCygnet => 'Downy Wings';

  @override
  String get guideCenter => 'Guides & practice';

  @override
  String get guideOpen => 'Show me';

  @override
  String get guideDismissTip => 'Dismiss this tip';

  @override
  String get guideSkip => 'Skip guide';

  @override
  String get guideNext => 'Next';

  @override
  String get guideBack => 'Back';

  @override
  String get guideDone => 'Done';

  @override
  String get guideReplay => 'Replay';

  @override
  String get guideResume => 'Continue';

  @override
  String get guideReset => 'Reset guides';

  @override
  String get guideConfirm =>
      'Start the guides again in this world? Your coins, progress, settings and downloads will stay as they are.';

  @override
  String get guideCancel => 'Cancel';

  @override
  String get guideNew => 'New';

  @override
  String get guideStarted => 'In progress';

  @override
  String get guideSkipped => 'Skipped';

  @override
  String get guideCompleted => 'Completed';

  @override
  String get guidePlay => 'Play now';

  @override
  String get guideTry => 'Try it';

  @override
  String get guideAgain => 'Try again';

  @override
  String get guideSafe => 'Untimed practice · No points or costs';

  @override
  String get guideSuccess => 'You did it!';

  @override
  String get guideRetry => 'Almost! Check the clue and try again.';

  @override
  String get guideLocked => 'Locked';

  @override
  String get guideUnlocked => 'Open';

  @override
  String get guideLockReason => 'Earn a star just before this place first.';

  @override
  String get guideSampleHat => 'Try the hat';

  @override
  String get guideSampleOff => 'Take it off';

  @override
  String get guideReveal => 'Show meaning';

  @override
  String get guideForget => 'Still learning';

  @override
  String get guideRecall => 'I knew it';

  @override
  String get guideSoon => 'Review sooner while the word is fresh.';

  @override
  String get guideLater => 'A longer gap helps test your memory.';

  @override
  String get guidePair => 'English, then Persian';

  @override
  String get guideReverse => 'Persian, then English';

  @override
  String get guidePairCorrect => 'First “sun”, then “خورشید”.';

  @override
  String get guideListen => 'Hear “sun”';

  @override
  String get guideMuted =>
      'Pronunciation is off. You can enable it in Settings.';

  @override
  String get guideSun => 'sun · خورشید';

  @override
  String get guideError => 'Guide progress could not be saved on this device.';

  @override
  String get guideKidWelcome =>
      'Tap your buddy for a tip! Watch your level grow as you play.';

  @override
  String get guideAdultStore =>
      'Learning is free. Store extras are optional. Check the price and terms before choosing anything.';

  @override
  String get guideKidArmory =>
      'Pick a buddy you own. A new friend or a level up can cost coins. Check the number first!';

  @override
  String get guideKidBoss =>
      'Help your word buddy finish the sentence. In a live round, tap the star inside its ring for a boost.';

  @override
  String get guideHint =>
      'Your level grows as you earn XP. Tap the compass to learn how to play and upgrade your hero.';

  @override
  String get guideControls => 'Answer buttons';

  @override
  String get guideKidTry => 'Let’s try!';

  @override
  String get guideIntro =>
      'Tap the compass on a screen for a guided visit. Practise here without using coins or changing progress.';

  @override
  String get guidePlaces => 'Explore the app';

  @override
  String get guideGames => 'Practise the games';

  @override
  String get guideExample => 'Practice only';

  @override
  String get guideDoneOrSkip => 'Skip to game';

  @override
  String get guideJourneyTitle => 'Your journey';

  @override
  String get guideJourney1 =>
      'Tap your hero for a tip. The level beside your coins grows as you earn XP.';

  @override
  String get guideJourney2 =>
      'Check the coin cost by the upgrade arrows. Open the outfit button to compare gear first.';

  @override
  String get guideJourney3 =>
      'Continue Adventure takes you to the next open stage. To replay an earlier one, open the map.';

  @override
  String get guideProfileTitle => 'Make it yours';

  @override
  String get guideProfile1 =>
      'Edit your name here and confirm it. Your name is separate from your sign-in details.';

  @override
  String get guideProfile2 =>
      'Pick an unlocked character to bring them Home. Your equipment stays with this world.';

  @override
  String get guideSceneryTitle => 'A view for Home';

  @override
  String get guideScenery1 =>
      'Choose an available view for Home. Reaching an island adds its scenery to your choices.';

  @override
  String get guideScenery2 =>
      'Check the lock or coin price first. A matching outfit does not unlock its background.';

  @override
  String get guideMapTitle => 'Follow the trail';

  @override
  String get guideMap1 =>
      'Scroll along the path and tap an open place to see its challenge. Which marker can you visit?';

  @override
  String get guideMap2 =>
      'Earn a star on the previous stage to open the next one. Use Atlas to revisit an island.';

  @override
  String get guideAtlasTitle => 'Island atlas';

  @override
  String get guideAtlas1 =>
      'Choose any open island. Earn at least one star at every place on it to reach the next island.';

  @override
  String get guideStageTitle => 'Before you play';

  @override
  String get guideStage1 =>
      'Check the goal and your hearts. If there are study words, tap a speaker to hear one before you start.';

  @override
  String get guideStage2 =>
      'Play starts the activity shown here. Each game offers a safe first try. Open Pause to practise it again.';

  @override
  String get guideArmoryTitle => 'Your team and gear';

  @override
  String get guideArmory1 =>
      'Pick a character you own. A price means recruiting costs coins. Upgrades raise your companion’s level.';

  @override
  String get guideArmory2 =>
      'Open Looks to try a full set. Pick a gear tab to mix individual pieces.';

  @override
  String get guideFittingTitle => 'The fitting room';

  @override
  String get guideFitting1 =>
      'Switch between one piece and the full look. Try the sample hat here. Your real outfit stays put.';

  @override
  String get guideFitting2 =>
      'Select a piece to check its bonus and price. Buying spends coins. Once you own all five, you can equip the set.';

  @override
  String get guideLexiconTitle => 'Find a word';

  @override
  String get guideLexicon1 =>
      'Search a word or pick a category. Narrow your list by English level or learning status.';

  @override
  String get guideLexicon2 =>
      'Use the speaker on a word card to hear it. Try hearing “sun” here if speech is on.';

  @override
  String get guideLexicon3 =>
      'Review appears when cards are due. Correct recalls space your next reviews farther apart.';

  @override
  String get guideReviewTitle => 'Smart review';

  @override
  String get guideReview1 =>
      'Recall “sun” before revealing it. Mark how you did here without changing your review schedule.';

  @override
  String get guideReview2 =>
      'Pick a game to practise due words first. Spelling trains recall without answer choices.';

  @override
  String get guideTrophiesTitle => 'Track your progress';

  @override
  String get guideTrophies1 =>
      'Compare your stars and accuracy. Replay a stage on the map to improve your best result.';

  @override
  String get guideTrophies2 =>
      'Scroll to the achievements. Read a locked goal and choose one to work toward today.';

  @override
  String get guideResultTitle => 'Learn from a round';

  @override
  String get guideResult1 =>
      'Check your accuracy and rewards. Replay a stage to improve your best score.';

  @override
  String get guideResult2 =>
      'Review any mistakes and listen to the answers. Play again to improve or move on when the next stage opens.';

  @override
  String get guideLibraryTitle => 'Find your next read';

  @override
  String get guideLibrary1 =>
      'Use search for a title or author. Browse the collections or genres to discover something new.';

  @override
  String get guideLibrary2 =>
      'Open a cover for details. Continue brings you back to a recent read or listen. Downloads lists saved files.';

  @override
  String get guideDownloadsTitle => 'Pack for offline use';

  @override
  String get guideDownloads1 =>
      'Open a title to save available text, translations or audio. Wait for the download to finish before going offline.';

  @override
  String get guideDownloads2 =>
      'Check what is saved here. Removing downloads frees space, but you will need to fetch those files again.';

  @override
  String get guideDetailsTitle => 'Inside a title';

  @override
  String get guideDetails1 =>
      'Read opens the text. Listen uses a recording or a supported voice. Choose a part below to start there.';

  @override
  String get guideDetails2 =>
      'Check the downloads for this edition. Only available tracks and translations can be saved.';

  @override
  String get guideReaderTitle => 'Read with a word guide';

  @override
  String get guideReader1 =>
      'Tap an English word to explore its meaning without leaving the page. Try the word below.';

  @override
  String get guideReader2 =>
      'Add a bookmark at a favourite line. Open the bookmark list to jump back. Continue also remembers your place.';

  @override
  String get guideReader3 =>
      'Use headphones to listen or open reading settings to change text size and language where available.';

  @override
  String get guideWordTitle => 'Remember a word';

  @override
  String get guideWord1 =>
      'Listen to the word. Save it when available, or choose Known if you already understand it.';

  @override
  String get guideWord2 =>
      'In Learn or Review, recall first. Reveal the meaning and rate yourself honestly. Try a sample.';

  @override
  String get guidePlayerTitle => 'Listen your way';

  @override
  String get guidePlayer1 =>
      'Use play or pause and jump between available parts. The bookmark action saves a spot for later.';

  @override
  String get guidePlayer2 =>
      'Use the narration menu to switch tracks. With both languages available, try English first, then Persian.';

  @override
  String get guidePlayer3 =>
      'Minimise to keep listening while you browse. Stop closes the player. Read along opens the text.';

  @override
  String get guideMiniTitle => 'Keep listening';

  @override
  String get guideMini1 =>
      'Tap the title to expand the player. Pause here to keep your place or close the bar to stop.';

  @override
  String get guideVoicesTitle => 'Reading and voices';

  @override
  String get guideVoices1 =>
      'Choose English or Persian to check the available voices. Preview one with speech enabled.';

  @override
  String get guideVoices2 =>
      'A language may need a device voice. Check voice settings before installing anything. Text is still readable without sound.';

  @override
  String get guideVoices3 =>
      'Adjust text size, pauses and speed to suit you. Paired listening needs a translation and both voices.';

  @override
  String get guideSettingsTitle => 'Make it comfortable';

  @override
  String get guideSettings1 =>
      'Choose a world and light or dark colours. Lower scenery quality for a lighter workload. Device reduced motion also works.';

  @override
  String get guideSettings2 =>
      'Change the app language here. Persian hints and spoken pronunciation each have their own switch.';

  @override
  String get guideSettings3 =>
      'Use Guides to replay a lesson. Reset clears guides only for this learner in this world.';

  @override
  String get guidePlacementTitle => 'Find your level';

  @override
  String get guidePlacement1 =>
      'Choose the answer that seems right. Your result helps match word difficulty. You can retake placement in Settings.';

  @override
  String get guideAccountTitle => 'Keep a cloud copy';

  @override
  String get guideAccount1 =>
      'You can learn offline as a guest. To sync progress, use your own account on each device.';

  @override
  String get guideAccount2 =>
      'When signed in, check the last sync before changing devices. Sync again online if needed.';

  @override
  String get guideStoreTitle => 'Free and optional';

  @override
  String get guideStore1 =>
      'Learning is free. Store extras are optional. If a price appears, check it with a grown-up before buying.';

  @override
  String get guideStore2 =>
      'A pending purchase needs verification. Check its status before trying again. This guide never starts a purchase.';

  @override
  String get guideOrchard1 =>
      'Read the clue and tap or swipe through the matching fruit. A slow option helps you aim.';

  @override
  String get guideOrchard2 => 'Which fruit says “apple”? Tap or swipe it.';

  @override
  String get guideForge1 =>
      'Build a word from left to right. Tap crystals or trace through them in order. Undo a letter before the last slot fills.';

  @override
  String get guideForge2 => 'Spell “cat” with C, A, T.';

  @override
  String get guideBridge1 =>
      'Each stone is a word. Put the subject before the verb to build a bridge. Tap a placed word to take it back.';

  @override
  String get guideBridge2 => 'Build “I like cats” in order.';

  @override
  String get guideBoss1 =>
      'Choose the missing word to land a hit. In a live round, catch the star in its ring for an extra boost.';

  @override
  String get guideBoss2 => 'I ___ happy. Choose the verb that goes with “I”.';

  @override
  String get guidePrism1 =>
      'Tap an answer to line up a shot. Check the path, then roll. You can also drag to aim and release.';

  @override
  String get guidePrism2 =>
      'Aim for “blue”, the colour of the sky. Roll the ball.';

  @override
  String get guideTreasure1 =>
      'Trace a path through nearby squares for gems, avoiding rocks. The path is optional. The chest you open is your answer.';

  @override
  String get guideJourneyBonus =>
      'Your companion levels up separately. These two percentages show the extra XP and coins you can earn.';

  @override
  String get guideGearTitle => 'Mix and match';

  @override
  String get guideGear1 =>
      'Filter to owned pieces. Equip one, or take it off to restore the default for that slot.';

  @override
  String get guideGearKid =>
      'Find the things you own. Put one on, then take it off to change your buddy’s look.';

  @override
  String get guideGear2 =>
      'Tap a picture to preview. Which sample button lets you try a piece without spending coins?';

  @override
  String get guideGearCost =>
      'A price means buying costs coins. Try the preview instead. No coins were spent here.';

  @override
  String get guideGoals =>
      'Daily quests award coins automatically. Choose a goal to check today’s progress.';

  @override
  String get guideBookmarks1 =>
      'Tap a saved place to return. Which symbol takes you back to the audio?';

  @override
  String get guideBookmarks2 =>
      'Delete removes just that bookmark. Your latest reading and listening positions are saved separately.';

  @override
  String get guidePlayerOptions =>
      'Set a sleep timer to stop at the end of a part. Change speed if available, or use repeat to hear a part again.';

  @override
  String get guideSettingsOffline =>
      'Your dictionary works offline. In Vocabulary Data, check for an update when you’re online.';

  @override
  String get guideListeningNow =>
      'Pause your audiobook before trying pronunciation. You can keep reading the sample here.';

  @override
  String get guideCoinAction => 'Buy with coins';

  @override
  String get guideTreasure2 => 'Open the chest with the opposite of “hot”.';

  @override
  String get lookConsul => 'The Diplomat';

  @override
  String get lookWeaponConsul => 'Fountain Pen';

  @override
  String get lookOutfitConsul => 'Pinstripe Three-Piece';

  @override
  String get lookHatConsul => 'Silk-Band Fedora';

  @override
  String get lookOffhandConsul => 'Leather Briefcase';

  @override
  String get lookBackConsul => 'Burgundy Scarf';

  @override
  String get lookOverture => 'Opening Night';

  @override
  String get lookWeaponOverture => 'Vintage Microphone';

  @override
  String get lookOutfitOverture => 'Ivory Tuxedo';

  @override
  String get lookHatOverture => 'Satin Top Hat';

  @override
  String get lookOffhandOverture => 'Opera Glasses';

  @override
  String get lookBackOverture => 'Concert Tails';

  @override
  String get lookAtelier => 'The Architect';

  @override
  String get lookWeaponAtelier => 'Rolled Plans';

  @override
  String get lookOutfitAtelier => 'Jade Pantsuit';

  @override
  String get lookHatAtelier => 'Deco Hair Comb';

  @override
  String get lookOffhandAtelier => 'Frame Bag';

  @override
  String get lookBackAtelier => 'Pleated Chiffon';

  @override
  String get lookDean => 'The Chancellor';

  @override
  String get lookWeaponDean => 'Scroll of Honour';

  @override
  String get lookOutfitDean => 'Doctoral Robe';

  @override
  String get lookHatDean => 'Velvet Bonnet';

  @override
  String get lookOffhandDean => 'Leatherbound Thesis';

  @override
  String get lookBackDean => 'Faculty Hood';

  @override
  String get lookGazette => 'The Editor';

  @override
  String get lookWeaponGazette => 'Reading Lens';

  @override
  String get lookOutfitGazette => 'Tweed Skirt Suit';

  @override
  String get lookHatGazette => 'Pillbox Hat';

  @override
  String get lookOffhandGazette => 'Press Camera';

  @override
  String get lookBackGazette => 'Checked Wrap';

  @override
  String get lookPrefect => 'Class Captain';

  @override
  String get lookKidToyPrefect => 'Big Pencil';

  @override
  String get lookKidOutfitPrefect => 'School Blazer';

  @override
  String get lookKidHatPrefect => 'School Cap';

  @override
  String get lookKidPocketPrefect => 'Apple Satchel';

  @override
  String get lookKidBackPrefect => 'Book Pack';

  @override
  String get lookGrad => 'Star Graduate';

  @override
  String get lookKidToyGrad => 'First Diploma';

  @override
  String get lookKidOutfitGrad => 'Little Graduation Gown';

  @override
  String get lookKidHatGrad => 'Tassel Cap';

  @override
  String get lookKidPocketGrad => 'Owl Plush';

  @override
  String get lookKidBackGrad => 'Star Stole';

  @override
  String get lookChoir => 'Concert Club';

  @override
  String get lookKidToyChoir => 'Choir Bell';

  @override
  String get lookKidOutfitChoir => 'Pleated Choir Dress';

  @override
  String get lookKidHatChoir => 'Treble Headband';

  @override
  String get lookKidPocketChoir => 'Songbook';

  @override
  String get lookKidBackChoir => 'Recital Ribbons';
}
