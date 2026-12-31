import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lexicon Realms'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Master English Through Adventure'**
  String get appTagline;

  /// No description provided for @navJourney.
  ///
  /// In en, this message translates to:
  /// **'Journey'**
  String get navJourney;

  /// No description provided for @navRealms.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get navRealms;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navLexicon.
  ///
  /// In en, this message translates to:
  /// **'Lexicon'**
  String get navLexicon;

  /// No description provided for @navTrophies.
  ///
  /// In en, this message translates to:
  /// **'Trophies'**
  String get navTrophies;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @environmentQuality.
  ///
  /// In en, this message translates to:
  /// **'Environment quality'**
  String get environmentQuality;

  /// No description provided for @qualityAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get qualityAutomatic;

  /// No description provided for @qualityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get qualityLow;

  /// No description provided for @qualityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get qualityMedium;

  /// No description provided for @qualityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get qualityHigh;

  /// No description provided for @qualityUltra.
  ///
  /// In en, this message translates to:
  /// **'Ultra'**
  String get qualityUltra;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @helloHero.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name} • Lv {level}'**
  String helloHero(String name, int level);

  /// No description provided for @heroLevelProgress.
  ///
  /// In en, this message translates to:
  /// **'Level {level} Progress'**
  String heroLevelProgress(int level);

  /// No description provided for @xpOf.
  ///
  /// In en, this message translates to:
  /// **'{xp} / {req} XP'**
  String xpOf(int xp, int req);

  /// No description provided for @stars.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get stars;

  /// No description provided for @stages.
  ///
  /// In en, this message translates to:
  /// **'Stages'**
  String get stages;

  /// No description provided for @bestCombo.
  ///
  /// In en, this message translates to:
  /// **'Best Combo'**
  String get bestCombo;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @continueAdventure.
  ///
  /// In en, this message translates to:
  /// **'Continue Adventure'**
  String get continueAdventure;

  /// No description provided for @loadingAdventure.
  ///
  /// In en, this message translates to:
  /// **'Loading your adventure...'**
  String get loadingAdventure;

  /// No description provided for @stageSummary.
  ///
  /// In en, this message translates to:
  /// **'{mode} • Stage {index} • {levels}'**
  String stageSummary(String mode, int index, String levels);

  /// No description provided for @smartReviewDojo.
  ///
  /// In en, this message translates to:
  /// **'Smart Review Dojo'**
  String get smartReviewDojo;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up!'**
  String get allCaughtUp;

  /// No description provided for @dueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String dueCount(int count);

  /// No description provided for @masteredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} mastered'**
  String masteredCount(int count);

  /// No description provided for @trackedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tracked'**
  String trackedCount(int count);

  /// No description provided for @reviewPromptDue.
  ///
  /// In en, this message translates to:
  /// **'Spaced repetition found {count} words ready for review. Reviewing them now locks them into long-term memory.'**
  String reviewPromptDue(int count);

  /// No description provided for @reviewPromptNone.
  ///
  /// In en, this message translates to:
  /// **'No overdue flashcards. Start a Smart Review warm-up to discover and reinforce new words across your level.'**
  String get reviewPromptNone;

  /// No description provided for @startSmartReview.
  ///
  /// In en, this message translates to:
  /// **'Start Smart Review'**
  String get startSmartReview;

  /// No description provided for @openReviewDojo.
  ///
  /// In en, this message translates to:
  /// **'Open Review Dojo'**
  String get openReviewDojo;

  /// No description provided for @dueWordsToday.
  ///
  /// In en, this message translates to:
  /// **'{count} words due for review today'**
  String dueWordsToday(int count);

  /// No description provided for @noDueCardsWarmup.
  ///
  /// In en, this message translates to:
  /// **'No due cards — great warm-up session!'**
  String get noDueCardsWarmup;

  /// No description provided for @dailyQuests.
  ///
  /// In en, this message translates to:
  /// **'Daily Quests'**
  String get dailyQuests;

  /// No description provided for @todaysQuests.
  ///
  /// In en, this message translates to:
  /// **'Today’s Quests'**
  String get todaysQuests;

  /// No description provided for @quickPractice.
  ///
  /// In en, this message translates to:
  /// **'Quick Practice'**
  String get quickPractice;

  /// No description provided for @quickPracticeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Jump straight into any mini-game at your level.'**
  String get quickPracticeSubtitle;

  /// No description provided for @practiceMode.
  ///
  /// In en, this message translates to:
  /// **'{mode} Practice'**
  String practiceMode(String mode);

  /// No description provided for @searchWords.
  ///
  /// In en, this message translates to:
  /// **'Search {count} words (English or فارسی)...'**
  String searchWords(int count);

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @wordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String wordsCount(int count);

  /// No description provided for @srsSummary.
  ///
  /// In en, this message translates to:
  /// **'{mastered} mastered • {due} due today'**
  String srsSummary(int mastered, int due);

  /// No description provided for @wordMeta.
  ///
  /// In en, this message translates to:
  /// **'{phonetic}  •  {pos}  •  {level}  •  {category}'**
  String wordMeta(String phonetic, String pos, String level, String category);

  /// No description provided for @masteryNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get masteryNew;

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @familiar.
  ///
  /// In en, this message translates to:
  /// **'Familiar'**
  String get familiar;

  /// No description provided for @strong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strong;

  /// No description provided for @mastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get mastered;

  /// No description provided for @synonyms.
  ///
  /// In en, this message translates to:
  /// **'Synonyms'**
  String get synonyms;

  /// No description provided for @antonyms.
  ///
  /// In en, this message translates to:
  /// **'Antonyms'**
  String get antonyms;

  /// No description provided for @collocations.
  ///
  /// In en, this message translates to:
  /// **'Collocations'**
  String get collocations;

  /// No description provided for @memoryMastery.
  ///
  /// In en, this message translates to:
  /// **'Memory Mastery (SM-2)'**
  String get memoryMastery;

  /// No description provided for @noMatchingWords.
  ///
  /// In en, this message translates to:
  /// **'No matching words found.'**
  String get noMatchingWords;

  /// No description provided for @notYetReviewed.
  ///
  /// In en, this message translates to:
  /// **'Not yet reviewed — play games to train this word!'**
  String get notYetReviewed;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @stagesWon.
  ///
  /// In en, this message translates to:
  /// **'Stages Won'**
  String get stagesWon;

  /// No description provided for @perfectRuns.
  ///
  /// In en, this message translates to:
  /// **'Perfect Runs'**
  String get perfectRuns;

  /// No description provided for @totalStars.
  ///
  /// In en, this message translates to:
  /// **'Total Stars'**
  String get totalStars;

  /// No description provided for @wordsSeen.
  ///
  /// In en, this message translates to:
  /// **'Words Seen'**
  String get wordsSeen;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest Streak'**
  String get longestStreak;

  /// No description provided for @unlockRealmWithStars.
  ///
  /// In en, this message translates to:
  /// **'Unlock {realm} with {stars} stars.'**
  String unlockRealmWithStars(String realm, int stars);

  /// No description provided for @completeStageFirst.
  ///
  /// In en, this message translates to:
  /// **'Complete stage {index} in this realm first.'**
  String completeStageFirst(int index);

  /// No description provided for @stageGoals.
  ///
  /// In en, this message translates to:
  /// **'{mode} • Stage {index} • {levels} • {goals} goals • {hearts} hearts'**
  String stageGoals(
    String mode,
    int index,
    String levels,
    int goals,
    int hearts,
  );

  /// No description provided for @xpReward.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String xpReward(int xp);

  /// No description provided for @heroName.
  ///
  /// In en, this message translates to:
  /// **'Hero Name'**
  String get heroName;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get soundEffects;

  /// No description provided for @soundEffectsSub.
  ///
  /// In en, this message translates to:
  /// **'Chimes, pops, spells and impacts'**
  String get soundEffectsSub;

  /// No description provided for @backgroundMusic.
  ///
  /// In en, this message translates to:
  /// **'Background Music'**
  String get backgroundMusic;

  /// No description provided for @backgroundMusicSub.
  ///
  /// In en, this message translates to:
  /// **'Ambient fantasy music loop'**
  String get backgroundMusicSub;

  /// No description provided for @pronunciationTts.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation (TTS)'**
  String get pronunciationTts;

  /// No description provided for @pronunciationTtsSub.
  ///
  /// In en, this message translates to:
  /// **'Speak words and sentences aloud'**
  String get pronunciationTtsSub;

  /// No description provided for @persianHints.
  ///
  /// In en, this message translates to:
  /// **'Persian Hints (فارسی)'**
  String get persianHints;

  /// No description provided for @persianHintsSub.
  ///
  /// In en, this message translates to:
  /// **'Bilingual translations & grammar tips'**
  String get persianHintsSub;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Interface Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePersian.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get languagePersian;

  /// No description provided for @modeOrchardRush.
  ///
  /// In en, this message translates to:
  /// **'Orchard Rush'**
  String get modeOrchardRush;

  /// No description provided for @modeOrchardRushTagline.
  ///
  /// In en, this message translates to:
  /// **'Sweep through the orchard and gather glowing stars'**
  String get modeOrchardRushTagline;

  /// No description provided for @modeOrchardRushInstruction.
  ///
  /// In en, this message translates to:
  /// **'Swipe or tap the matching fruit. Collect the star first for bonus points.'**
  String get modeOrchardRushInstruction;

  /// No description provided for @modeSpellForge.
  ///
  /// In en, this message translates to:
  /// **'Spell Forge'**
  String get modeSpellForge;

  /// No description provided for @modeSpellForgeTagline.
  ///
  /// In en, this message translates to:
  /// **'Tap letter crystals to forge the hidden word'**
  String get modeSpellForgeTagline;

  /// No description provided for @modeSpellForgeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap or trace letters. Tap a slot to undo. A clean word earns +35.'**
  String get modeSpellForgeInstruction;

  /// No description provided for @modeRuneBridge.
  ///
  /// In en, this message translates to:
  /// **'Rune Bridge'**
  String get modeRuneBridge;

  /// No description provided for @modeRuneBridgeTagline.
  ///
  /// In en, this message translates to:
  /// **'Arrange word runes to build a grammar bridge'**
  String get modeRuneBridgeTagline;

  /// No description provided for @modeRuneBridgeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap or trace words in order. Undo by tapping a rune. Clean bridge +35.'**
  String get modeRuneBridgeInstruction;

  /// No description provided for @modeBossBattle.
  ///
  /// In en, this message translates to:
  /// **'Boss Battle'**
  String get modeBossBattle;

  /// No description provided for @modeBossBattleTagline.
  ///
  /// In en, this message translates to:
  /// **'Cast English spells to vanquish the boss'**
  String get modeBossBattleTagline;

  /// No description provided for @modeBossBattleInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap the star when the ring turns gold, then answer for +50.'**
  String get modeBossBattleInstruction;

  /// No description provided for @modeTaglineLine.
  ///
  /// In en, this message translates to:
  /// **'{mode} — {tagline}'**
  String modeTaglineLine(String mode, String tagline);

  /// No description provided for @rankGrandLinguist.
  ///
  /// In en, this message translates to:
  /// **'Grand Linguist'**
  String get rankGrandLinguist;

  /// No description provided for @rankLexiconLegend.
  ///
  /// In en, this message translates to:
  /// **'Lexicon Legend'**
  String get rankLexiconLegend;

  /// No description provided for @rankGrammarSage.
  ///
  /// In en, this message translates to:
  /// **'Grammar Sage'**
  String get rankGrammarSage;

  /// No description provided for @rankWordKnight.
  ///
  /// In en, this message translates to:
  /// **'Word Knight'**
  String get rankWordKnight;

  /// No description provided for @rankSpellWeaver.
  ///
  /// In en, this message translates to:
  /// **'Spell Weaver'**
  String get rankSpellWeaver;

  /// No description provided for @rankWordApprentice.
  ///
  /// In en, this message translates to:
  /// **'Word Apprentice'**
  String get rankWordApprentice;

  /// No description provided for @rankNoviceExplorer.
  ///
  /// In en, this message translates to:
  /// **'Novice Explorer'**
  String get rankNoviceExplorer;

  /// No description provided for @achFirstWordsTitle.
  ///
  /// In en, this message translates to:
  /// **'First Steps'**
  String get achFirstWordsTitle;

  /// No description provided for @achFirstWordsDesc.
  ///
  /// In en, this message translates to:
  /// **'Answer 10 challenges correctly'**
  String get achFirstWordsDesc;

  /// No description provided for @achCombo5Title.
  ///
  /// In en, this message translates to:
  /// **'On Fire'**
  String get achCombo5Title;

  /// No description provided for @achCombo5Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 5x combo streak'**
  String get achCombo5Desc;

  /// No description provided for @achStageClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Pathfinder'**
  String get achStageClearTitle;

  /// No description provided for @achStageClearDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete your first stage'**
  String get achStageClearDesc;

  /// No description provided for @achPerfectStageTitle.
  ///
  /// In en, this message translates to:
  /// **'Flawless Victory'**
  String get achPerfectStageTitle;

  /// No description provided for @achPerfectStageDesc.
  ///
  /// In en, this message translates to:
  /// **'Finish a stage with full hearts and 0 mistakes'**
  String get achPerfectStageDesc;

  /// No description provided for @achBossSlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Boss Slayer'**
  String get achBossSlayerTitle;

  /// No description provided for @achBossSlayerDesc.
  ///
  /// In en, this message translates to:
  /// **'Defeat your first realm boss'**
  String get achBossSlayerDesc;

  /// No description provided for @achWordHunter50Title.
  ///
  /// In en, this message translates to:
  /// **'Word Hunter'**
  String get achWordHunter50Title;

  /// No description provided for @achWordHunter50Desc.
  ///
  /// In en, this message translates to:
  /// **'Encounter 50 unique vocabulary words'**
  String get achWordHunter50Desc;

  /// No description provided for @achWordHunter150Title.
  ///
  /// In en, this message translates to:
  /// **'Lexicon Collector'**
  String get achWordHunter150Title;

  /// No description provided for @achWordHunter150Desc.
  ///
  /// In en, this message translates to:
  /// **'Encounter 150 unique vocabulary words'**
  String get achWordHunter150Desc;

  /// No description provided for @achLevel5Title.
  ///
  /// In en, this message translates to:
  /// **'Rising Scholar'**
  String get achLevel5Title;

  /// No description provided for @achLevel5Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach player level 5'**
  String get achLevel5Desc;

  /// No description provided for @achLevel10Title.
  ///
  /// In en, this message translates to:
  /// **'Word Knight'**
  String get achLevel10Title;

  /// No description provided for @achLevel10Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach player level 10'**
  String get achLevel10Desc;

  /// No description provided for @achStarCollectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Star Collector'**
  String get achStarCollectorTitle;

  /// No description provided for @achStarCollectorDesc.
  ///
  /// In en, this message translates to:
  /// **'Earn 20 stars across the realms'**
  String get achStarCollectorDesc;

  /// No description provided for @achCombo10Title.
  ///
  /// In en, this message translates to:
  /// **'Unstoppable'**
  String get achCombo10Title;

  /// No description provided for @achCombo10Desc.
  ///
  /// In en, this message translates to:
  /// **'Reach a 10x combo streak'**
  String get achCombo10Desc;

  /// No description provided for @achStreak3Title.
  ///
  /// In en, this message translates to:
  /// **'Daily Devotion'**
  String get achStreak3Title;

  /// No description provided for @achStreak3Desc.
  ///
  /// In en, this message translates to:
  /// **'Keep a 3-day learning streak'**
  String get achStreak3Desc;

  /// No description provided for @questCorrect20.
  ///
  /// In en, this message translates to:
  /// **'Answer 20 challenges correctly'**
  String get questCorrect20;

  /// No description provided for @questComplete2.
  ///
  /// In en, this message translates to:
  /// **'Win 2 game sessions (stages or reviews)'**
  String get questComplete2;

  /// No description provided for @questReview5.
  ///
  /// In en, this message translates to:
  /// **'Practice 5 unique words'**
  String get questReview5;

  /// No description provided for @adventurePaused.
  ///
  /// In en, this message translates to:
  /// **'Adventure Paused'**
  String get adventurePaused;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @exitToMap.
  ///
  /// In en, this message translates to:
  /// **'Exit to Map'**
  String get exitToMap;

  /// No description provided for @heroMage.
  ///
  /// In en, this message translates to:
  /// **'HERO MAGE'**
  String get heroMage;

  /// No description provided for @enraged.
  ///
  /// In en, this message translates to:
  /// **'ENRAGED!'**
  String get enraged;

  /// No description provided for @babelTitan.
  ///
  /// In en, this message translates to:
  /// **'Babel Titan'**
  String get babelTitan;

  /// No description provided for @getReady.
  ///
  /// In en, this message translates to:
  /// **'GET READY!'**
  String get getReady;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @backspace.
  ///
  /// In en, this message translates to:
  /// **'Backspace'**
  String get backspace;

  /// No description provided for @clearBridge.
  ///
  /// In en, this message translates to:
  /// **'Clear bridge'**
  String get clearBridge;

  /// No description provided for @kindPickTheFruit.
  ///
  /// In en, this message translates to:
  /// **'PICK THE FRUIT'**
  String get kindPickTheFruit;

  /// No description provided for @kindFindTheWord.
  ///
  /// In en, this message translates to:
  /// **'FIND THE WORD'**
  String get kindFindTheWord;

  /// No description provided for @kindSpellTheWord.
  ///
  /// In en, this message translates to:
  /// **'SPELL THE WORD • {count} LETTERS'**
  String kindSpellTheWord(int count);

  /// No description provided for @kindGrammarTopic.
  ///
  /// In en, this message translates to:
  /// **'GRAMMAR TOPIC • {topic}'**
  String kindGrammarTopic(String topic);

  /// No description provided for @kindSynonymSpell.
  ///
  /// In en, this message translates to:
  /// **'SYNONYM SPELL'**
  String get kindSynonymSpell;

  /// No description provided for @kindOppositeHex.
  ///
  /// In en, this message translates to:
  /// **'OPPOSITE HEX'**
  String get kindOppositeHex;

  /// No description provided for @kindWordTranslation.
  ///
  /// In en, this message translates to:
  /// **'WORD TRANSLATION'**
  String get kindWordTranslation;

  /// No description provided for @kindGrammarScroll.
  ///
  /// In en, this message translates to:
  /// **'GRAMMAR SCROLL • FILL THE BLANK'**
  String get kindGrammarScroll;

  /// No description provided for @arrangeRunesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Arrange the runes to build an English sentence'**
  String get arrangeRunesPrompt;

  /// No description provided for @feedbackCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get feedbackCorrect;

  /// No description provided for @feedbackAmazingStreak.
  ///
  /// In en, this message translates to:
  /// **'Amazing! {combo}x Streak!'**
  String feedbackAmazingStreak(int combo);

  /// No description provided for @feedbackNotQuite.
  ///
  /// In en, this message translates to:
  /// **'Not quite — here is the answer'**
  String get feedbackNotQuite;

  /// No description provided for @praisePerfect.
  ///
  /// In en, this message translates to:
  /// **'Perfect!'**
  String get praisePerfect;

  /// No description provided for @praiseExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent!'**
  String get praiseExcellent;

  /// No description provided for @praiseSpotOn.
  ///
  /// In en, this message translates to:
  /// **'Spot on!'**
  String get praiseSpotOn;

  /// No description provided for @praiseWellDone.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get praiseWellDone;

  /// No description provided for @praiseNiceCatch.
  ///
  /// In en, this message translates to:
  /// **'Nice catch!'**
  String get praiseNiceCatch;

  /// No description provided for @praiseBrilliant.
  ///
  /// In en, this message translates to:
  /// **'Brilliant! {combo}x streak!'**
  String praiseBrilliant(int combo);

  /// No description provided for @praiseLegendary.
  ///
  /// In en, this message translates to:
  /// **'LEGENDARY! {combo}x streak!'**
  String praiseLegendary(int combo);

  /// No description provided for @praiseUnstoppable.
  ///
  /// In en, this message translates to:
  /// **'UNSTOPPABLE! {combo}x combo!'**
  String praiseUnstoppable(int combo);

  /// No description provided for @correctAnswerPrefix.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String correctAnswerPrefix(String answer);

  /// No description provided for @errorFailedCurriculum.
  ///
  /// In en, this message translates to:
  /// **'Failed to load curriculum data.'**
  String get errorFailedCurriculum;

  /// No description provided for @errorNoChallenges.
  ///
  /// In en, this message translates to:
  /// **'No challenges available.'**
  String get errorNoChallenges;

  /// No description provided for @stageComplete.
  ///
  /// In en, this message translates to:
  /// **'Stage Complete!'**
  String get stageComplete;

  /// No description provided for @reviewComplete.
  ///
  /// In en, this message translates to:
  /// **'Review Complete!'**
  String get reviewComplete;

  /// No description provided for @tryAgainHero.
  ///
  /// In en, this message translates to:
  /// **'Try Again, Hero!'**
  String get tryAgainHero;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @xpEarned.
  ///
  /// In en, this message translates to:
  /// **'XP Earned'**
  String get xpEarned;

  /// No description provided for @coins.
  ///
  /// In en, this message translates to:
  /// **'Coins'**
  String get coins;

  /// No description provided for @levelUpBanner.
  ///
  /// In en, this message translates to:
  /// **'LEVEL UP! Now Level {level} • {rank}'**
  String levelUpBanner(int level, String rank);

  /// No description provided for @achievementBanner.
  ///
  /// In en, this message translates to:
  /// **'Achievement: {title} (+{coins} coins)'**
  String achievementBanner(String title, int coins);

  /// No description provided for @questDoneBanner.
  ///
  /// In en, this message translates to:
  /// **'Quest Done: {title}'**
  String questDoneBanner(String title);

  /// No description provided for @learnFromMistakes.
  ///
  /// In en, this message translates to:
  /// **'Learn from your {count, plural, one{1 mistake} other{{count} mistakes}}'**
  String learnFromMistakes(int count);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get playAgain;

  /// No description provided for @nextStage.
  ///
  /// In en, this message translates to:
  /// **'Next Stage'**
  String get nextStage;

  /// No description provided for @reviewEncouragement.
  ///
  /// In en, this message translates to:
  /// **'You can use the Smart Review Dojo for extra practice.'**
  String get reviewEncouragement;

  /// No description provided for @floatMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed!'**
  String get floatMissed;

  /// No description provided for @floatCatchThis.
  ///
  /// In en, this message translates to:
  /// **'Catch this one!'**
  String get floatCatchThis;

  /// No description provided for @floatForged.
  ///
  /// In en, this message translates to:
  /// **'FORGED! +{points}'**
  String floatForged(int points);

  /// No description provided for @floatPerfectBridge.
  ///
  /// In en, this message translates to:
  /// **'Perfect Bridge! +{points}'**
  String floatPerfectBridge(int points);

  /// No description provided for @floatBridgeCollapsed.
  ///
  /// In en, this message translates to:
  /// **'Bridge collapsed!'**
  String get floatBridgeCollapsed;

  /// No description provided for @floatCrit.
  ///
  /// In en, this message translates to:
  /// **'CRIT! -{damage}'**
  String floatCrit(int damage);

  /// No description provided for @floatTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time up! -1'**
  String get floatTimeUp;

  /// No description provided for @floatHeartLost.
  ///
  /// In en, this message translates to:
  /// **'-1 Heart'**
  String get floatHeartLost;

  /// No description provided for @categoryAdvancedConcepts.
  ///
  /// In en, this message translates to:
  /// **'Advanced Concepts'**
  String get categoryAdvancedConcepts;

  /// No description provided for @categoryAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get categoryAnimals;

  /// No description provided for @categoryBodyClothes.
  ///
  /// In en, this message translates to:
  /// **'Body & Clothes'**
  String get categoryBodyClothes;

  /// No description provided for @categoryCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get categoryCharacter;

  /// No description provided for @categoryColorsAdjectives.
  ///
  /// In en, this message translates to:
  /// **'Colors & Adjectives'**
  String get categoryColorsAdjectives;

  /// No description provided for @categoryCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get categoryCommunication;

  /// No description provided for @categoryDailyActions.
  ///
  /// In en, this message translates to:
  /// **'Daily Actions'**
  String get categoryDailyActions;

  /// No description provided for @categoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// No description provided for @categoryEmotionsMind.
  ///
  /// In en, this message translates to:
  /// **'Emotions & Mind'**
  String get categoryEmotionsMind;

  /// No description provided for @categoryEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get categoryEnvironment;

  /// No description provided for @categoryFoodDrink.
  ///
  /// In en, this message translates to:
  /// **'Food & Drink'**
  String get categoryFoodDrink;

  /// No description provided for @categoryGrowthSkills.
  ///
  /// In en, this message translates to:
  /// **'Growth & Skills'**
  String get categoryGrowthSkills;

  /// No description provided for @categoryHealthFeelings.
  ///
  /// In en, this message translates to:
  /// **'Health & Feelings'**
  String get categoryHealthFeelings;

  /// No description provided for @categoryHistoryCulture.
  ///
  /// In en, this message translates to:
  /// **'History & Culture'**
  String get categoryHistoryCulture;

  /// No description provided for @categoryHomeCity.
  ///
  /// In en, this message translates to:
  /// **'Home & City'**
  String get categoryHomeCity;

  /// No description provided for @categoryHomeObjects.
  ///
  /// In en, this message translates to:
  /// **'Home & Objects'**
  String get categoryHomeObjects;

  /// No description provided for @categoryNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get categoryNature;

  /// No description provided for @categoryPeopleFamily.
  ///
  /// In en, this message translates to:
  /// **'People & Family'**
  String get categoryPeopleFamily;

  /// No description provided for @categoryPlacesTravel.
  ///
  /// In en, this message translates to:
  /// **'Places & Travel'**
  String get categoryPlacesTravel;

  /// No description provided for @categoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get categoryShopping;

  /// No description provided for @categoryShoppingMoney.
  ///
  /// In en, this message translates to:
  /// **'Shopping & Money'**
  String get categoryShoppingMoney;

  /// No description provided for @categorySociety.
  ///
  /// In en, this message translates to:
  /// **'Society'**
  String get categorySociety;

  /// No description provided for @categorySportsHobbies.
  ///
  /// In en, this message translates to:
  /// **'Sports & Hobbies'**
  String get categorySportsHobbies;

  /// No description provided for @categoryTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get categoryTechnology;

  /// No description provided for @categoryThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get categoryThinking;

  /// No description provided for @categoryTimePlans.
  ///
  /// In en, this message translates to:
  /// **'Time & Plans'**
  String get categoryTimePlans;

  /// No description provided for @categoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get categoryTravel;

  /// No description provided for @categoryWorkBusiness.
  ///
  /// In en, this message translates to:
  /// **'Work & Business'**
  String get categoryWorkBusiness;

  /// No description provided for @categoryWorkJobs.
  ///
  /// In en, this message translates to:
  /// **'Work & Jobs'**
  String get categoryWorkJobs;

  /// No description provided for @posNoun.
  ///
  /// In en, this message translates to:
  /// **'noun'**
  String get posNoun;

  /// No description provided for @posAdjective.
  ///
  /// In en, this message translates to:
  /// **'adjective'**
  String get posAdjective;

  /// No description provided for @posVerb.
  ///
  /// In en, this message translates to:
  /// **'verb'**
  String get posVerb;

  /// No description provided for @posAdverb.
  ///
  /// In en, this message translates to:
  /// **'adverb'**
  String get posAdverb;

  /// No description provided for @srsReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart SRS Review'**
  String get srsReviewTitle;

  /// No description provided for @srsIntervalDetails.
  ///
  /// In en, this message translates to:
  /// **'Interval: {days} days • Reviews: {reviews} • Ease: {ease}'**
  String srsIntervalDetails(int days, int reviews, String ease);

  /// No description provided for @vocabularyData.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary Data'**
  String get vocabularyData;

  /// No description provided for @datasetVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Dataset v{version}'**
  String datasetVersionLabel(String version);

  /// No description provided for @wordsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String wordsAvailable(int count);

  /// No description provided for @lastSyncLabel.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {status}'**
  String lastSyncLabel(String status);

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates'**
  String get checkForUpdates;

  /// No description provided for @updateAvailableMsg.
  ///
  /// In en, this message translates to:
  /// **'Update available: v{version}'**
  String updateAvailableMsg(String version);

  /// No description provided for @datasetUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary is up to date'**
  String get datasetUpToDate;

  /// No description provided for @datasetOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — using local vocabulary'**
  String get datasetOffline;

  /// No description provided for @datasetUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating vocabulary…'**
  String get datasetUpdating;

  /// No description provided for @datasetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary updated to v{version}'**
  String datasetUpdated(String version);

  /// No description provided for @datasetUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed — local vocabulary kept'**
  String get datasetUpdateFailed;

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get neverSynced;

  /// No description provided for @meanings.
  ///
  /// In en, this message translates to:
  /// **'Meanings'**
  String get meanings;

  /// No description provided for @exampleLabel.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get exampleLabel;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @reportTranslation.
  ///
  /// In en, this message translates to:
  /// **'Report translation'**
  String get reportTranslation;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks — your report was saved.'**
  String get reportSubmitted;

  /// No description provided for @posPronoun.
  ///
  /// In en, this message translates to:
  /// **'pronoun'**
  String get posPronoun;

  /// No description provided for @posPreposition.
  ///
  /// In en, this message translates to:
  /// **'preposition'**
  String get posPreposition;

  /// No description provided for @posConjunction.
  ///
  /// In en, this message translates to:
  /// **'conjunction'**
  String get posConjunction;

  /// No description provided for @posDeterminer.
  ///
  /// In en, this message translates to:
  /// **'determiner'**
  String get posDeterminer;

  /// No description provided for @posNumeral.
  ///
  /// In en, this message translates to:
  /// **'numeral'**
  String get posNumeral;

  /// No description provided for @posInterjection.
  ///
  /// In en, this message translates to:
  /// **'interjection'**
  String get posInterjection;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesTitle;

  /// No description provided for @storiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read with personalized word highlights'**
  String get storiesSubtitle;

  /// No description provided for @storyOfflineTab.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get storyOfflineTab;

  /// No description provided for @storyCatalogTab.
  ///
  /// In en, this message translates to:
  /// **'Online Stories'**
  String get storyCatalogTab;

  /// No description provided for @storyDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get storyDownload;

  /// No description provided for @storyDownloadAudio.
  ///
  /// In en, this message translates to:
  /// **'Download audio offline'**
  String get storyDownloadAudio;

  /// No description provided for @storyDownloadedBadge.
  ///
  /// In en, this message translates to:
  /// **'Offline ready'**
  String get storyDownloadedBadge;

  /// No description provided for @storyAudioOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'Audio offline'**
  String get storyAudioOfflineBadge;

  /// No description provided for @storyBuiltInBadge.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get storyBuiltInBadge;

  /// No description provided for @storyLicenseLabel.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get storyLicenseLabel;

  /// No description provided for @storySectionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sections'**
  String storySectionsCount(int count);

  /// No description provided for @storyPlayNarration.
  ///
  /// In en, this message translates to:
  /// **'Play narration'**
  String get storyPlayNarration;

  /// No description provided for @storyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get storyStop;

  /// No description provided for @storyReadSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get storyReadSpeed;

  /// No description provided for @storyDownloadAudioDone.
  ///
  /// In en, this message translates to:
  /// **'Narration audio saved for offline playback.'**
  String get storyDownloadAudioDone;

  /// No description provided for @storyDownloadAudioPartial.
  ///
  /// In en, this message translates to:
  /// **'Some audio files could not be saved. Story text remains available offline.'**
  String get storyDownloadAudioPartial;

  /// No description provided for @storyDownloadTextDone.
  ///
  /// In en, this message translates to:
  /// **'Story saved — ready offline.'**
  String get storyDownloadTextDone;

  /// No description provided for @storyNoAudioNotice.
  ///
  /// In en, this message translates to:
  /// **'Recorded audio is not available for this section. Reading is unaffected.'**
  String get storyNoAudioNotice;

  /// No description provided for @storyAudioFailedNotice.
  ///
  /// In en, this message translates to:
  /// **'Audio playback failed (network or source restriction). You can keep reading or use device voice.'**
  String get storyAudioFailedNotice;

  /// No description provided for @storyUseTts.
  ///
  /// In en, this message translates to:
  /// **'Read with device voice'**
  String get storyUseTts;

  /// No description provided for @storyLegendUnknown.
  ///
  /// In en, this message translates to:
  /// **'New / to learn'**
  String get storyLegendUnknown;

  /// No description provided for @storyLegendLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get storyLegendLearning;

  /// No description provided for @storyLegendKnown.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get storyLegendKnown;

  /// No description provided for @storyMarkKnown.
  ///
  /// In en, this message translates to:
  /// **'Mark as known'**
  String get storyMarkKnown;

  /// No description provided for @storyLearnOrReview.
  ///
  /// In en, this message translates to:
  /// **'Review / Learn'**
  String get storyLearnOrReview;

  /// No description provided for @storyIgnore.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get storyIgnore;

  /// No description provided for @storyResetStatus.
  ///
  /// In en, this message translates to:
  /// **'Auto from progress'**
  String get storyResetStatus;

  /// No description provided for @storyShowMeaning.
  ///
  /// In en, this message translates to:
  /// **'Reveal meaning'**
  String get storyShowMeaning;

  /// No description provided for @storyIKnewIt.
  ///
  /// In en, this message translates to:
  /// **'I knew it'**
  String get storyIKnewIt;

  /// No description provided for @storyStillLearning.
  ///
  /// In en, this message translates to:
  /// **'Still learning'**
  String get storyStillLearning;

  /// No description provided for @storyMeaningInContext.
  ///
  /// In en, this message translates to:
  /// **'Best match in context'**
  String get storyMeaningInContext;

  /// No description provided for @storyAllSenses.
  ///
  /// In en, this message translates to:
  /// **'Meanings'**
  String get storyAllSenses;

  /// No description provided for @storyOriginalForm.
  ///
  /// In en, this message translates to:
  /// **'Form in story'**
  String get storyOriginalForm;

  /// No description provided for @storyExpressionLabel.
  ///
  /// In en, this message translates to:
  /// **'Expression'**
  String get storyExpressionLabel;

  /// No description provided for @storyAlternativeLemmas.
  ///
  /// In en, this message translates to:
  /// **'Alternative base words'**
  String get storyAlternativeLemmas;

  /// No description provided for @storyNotInDict.
  ///
  /// In en, this message translates to:
  /// **'Not linked to a dictionary lemma (e.g. proper noun). Shown in normal color.'**
  String get storyNotInDict;

  /// No description provided for @storyStatusUpdatedAll.
  ///
  /// In en, this message translates to:
  /// **'Status updated for every occurrence of this lemma.'**
  String get storyStatusUpdatedAll;

  /// No description provided for @storyStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get storyStatusLabel;

  /// No description provided for @storyStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown / New'**
  String get storyStatusUnknown;

  /// No description provided for @storyStatusLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get storyStatusLearning;

  /// No description provided for @storyStatusKnown.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get storyStatusKnown;

  /// No description provided for @storyStatusIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignored'**
  String get storyStatusIgnored;

  /// No description provided for @storyEmptyOffline.
  ///
  /// In en, this message translates to:
  /// **'No downloaded stories yet. Open Online Stories and download a story to keep it offline.'**
  String get storyEmptyOffline;

  /// No description provided for @storyTextSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get storyTextSize;

  /// No description provided for @storyDeleteOffline.
  ///
  /// In en, this message translates to:
  /// **'Remove offline copy'**
  String get storyDeleteOffline;

  /// No description provided for @storyDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check internet and try again.'**
  String get storyDownloadFailed;

  /// No description provided for @storyOpenReader.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get storyOpenReader;

  /// No description provided for @storyNoAudioBadge.
  ///
  /// In en, this message translates to:
  /// **'No narration for this story yet — device voice available'**
  String get storyNoAudioBadge;

  /// No description provided for @storyPlaySection.
  ///
  /// In en, this message translates to:
  /// **'Play section'**
  String get storyPlaySection;

  /// No description provided for @storyRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get storyRetry;

  /// No description provided for @storyDownloadedOnly.
  ///
  /// In en, this message translates to:
  /// **'Stories you download are saved on this device and work offline.'**
  String get storyDownloadedOnly;

  /// No description provided for @storyRefreshCatalog.
  ///
  /// In en, this message translates to:
  /// **'Refresh catalog'**
  String get storyRefreshCatalog;

  /// No description provided for @storyEmptyCatalog.
  ///
  /// In en, this message translates to:
  /// **'No catalog loaded yet. Connect to the internet to load stories from LIDA and Global Storybooks.'**
  String get storyEmptyCatalog;

  /// No description provided for @storyDeleteAllDownloads.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloaded stories'**
  String get storyDeleteAllDownloads;

  /// No description provided for @storyDeleteAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all downloaded stories and their audio from this device? Vocabulary progress is kept.'**
  String get storyDeleteAllConfirm;

  /// No description provided for @booksTitle.
  ///
  /// In en, this message translates to:
  /// **'Books & Audiobooks'**
  String get booksTitle;

  /// No description provided for @booksSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover real books with matching narrations'**
  String get booksSubtitle;

  /// No description provided for @booksSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search title or author (e.g. Alice in Wonderland)'**
  String get booksSearchHint;

  /// No description provided for @booksSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get booksSearch;

  /// No description provided for @booksTabSearch.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get booksTabSearch;

  /// No description provided for @booksTabDownloaded.
  ///
  /// In en, this message translates to:
  /// **'My Books'**
  String get booksTabDownloaded;

  /// No description provided for @booksDownloadText.
  ///
  /// In en, this message translates to:
  /// **'Download book text'**
  String get booksDownloadText;

  /// No description provided for @booksDownloadChapter.
  ///
  /// In en, this message translates to:
  /// **'Download chapter audio'**
  String get booksDownloadChapter;

  /// No description provided for @booksReadChapter.
  ///
  /// In en, this message translates to:
  /// **'Read chapter'**
  String get booksReadChapter;

  /// No description provided for @booksChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get booksChapters;

  /// No description provided for @booksLegalInfo.
  ///
  /// In en, this message translates to:
  /// **'License & attribution'**
  String get booksLegalInfo;

  /// No description provided for @booksMatchedBySource.
  ///
  /// In en, this message translates to:
  /// **'Matched by source text'**
  String get booksMatchedBySource;

  /// No description provided for @booksEditionWarning.
  ///
  /// In en, this message translates to:
  /// **'Edition check needed'**
  String get booksEditionWarning;

  /// No description provided for @booksNoAudio.
  ///
  /// In en, this message translates to:
  /// **'No chapter audio'**
  String get booksNoAudio;

  /// No description provided for @booksAudioDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Audio download failed — tap again to resume from saved progress.'**
  String get booksAudioDownloadFailed;

  /// No description provided for @booksPlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'Audio playback failed. Reading and vocabulary highlights still work; use device voice.'**
  String get booksPlaybackFailed;

  /// No description provided for @booksNoAudioSource.
  ///
  /// In en, this message translates to:
  /// **'No narration recorded for this chapter. Read offline or use device voice.'**
  String get booksNoAudioSource;

  /// No description provided for @booksOfflineOnly.
  ///
  /// In en, this message translates to:
  /// **'Saved on device — available offline'**
  String get booksOfflineOnly;

  /// No description provided for @booksEmptyDownloaded.
  ///
  /// In en, this message translates to:
  /// **'No downloaded books yet. Search for a book and download its text to read offline.'**
  String get booksEmptyDownloaded;

  /// No description provided for @booksEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'Search for a classic title or author to discover live Gutenberg texts and LibriVox recordings.'**
  String get booksEmptySearch;

  /// No description provided for @booksSourceGutenberg.
  ///
  /// In en, this message translates to:
  /// **'Gutenberg'**
  String get booksSourceGutenberg;

  /// No description provided for @booksSourceLibrivox.
  ///
  /// In en, this message translates to:
  /// **'LibriVox'**
  String get booksSourceLibrivox;

  /// No description provided for @booksReader.
  ///
  /// In en, this message translates to:
  /// **'Reader'**
  String get booksReader;

  /// No description provided for @booksDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get booksDuration;

  /// No description provided for @booksCopyrightStatus.
  ///
  /// In en, this message translates to:
  /// **'Copyright status'**
  String get booksCopyrightStatus;

  /// No description provided for @booksLicenseStatus.
  ///
  /// In en, this message translates to:
  /// **'License verification'**
  String get booksLicenseStatus;

  /// No description provided for @booksAttribution.
  ///
  /// In en, this message translates to:
  /// **'Attribution'**
  String get booksAttribution;

  /// No description provided for @booksRecordingUrl.
  ///
  /// In en, this message translates to:
  /// **'Recording URL'**
  String get booksRecordingUrl;

  /// No description provided for @booksSourceTextUrl.
  ///
  /// In en, this message translates to:
  /// **'Source text URL'**
  String get booksSourceTextUrl;

  /// No description provided for @booksDeleteBook.
  ///
  /// In en, this message translates to:
  /// **'Delete downloaded book'**
  String get booksDeleteBook;

  /// No description provided for @booksDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this book text and all its downloaded chapter audio from this device? Vocabulary progress is kept.'**
  String get booksDeleteConfirm;

  /// No description provided for @booksTtsSpeak.
  ///
  /// In en, this message translates to:
  /// **'Read with device voice'**
  String get booksTtsSpeak;

  /// No description provided for @booksChapterLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String booksChapterLabel(int number);

  /// No description provided for @booksMatchScore.
  ///
  /// In en, this message translates to:
  /// **'Match {score}%'**
  String booksMatchScore(int score);

  /// No description provided for @booksNetworkHint.
  ///
  /// In en, this message translates to:
  /// **'Gutendex is a third-party catalog; official Gutenberg OPDS is used as fallback.'**
  String get booksNetworkHint;

  /// No description provided for @booksRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh search'**
  String get booksRefresh;

  /// No description provided for @booksTextDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download book text from Project Gutenberg (network or TLS restriction). Check your connection and try again.'**
  String get booksTextDownloadFailed;

  /// No description provided for @treasureAtlas.
  ///
  /// In en, this message translates to:
  /// **'Treasure Atlas'**
  String get treasureAtlas;

  /// No description provided for @atlasShort.
  ///
  /// In en, this message translates to:
  /// **'Atlas'**
  String get atlasShort;

  /// No description provided for @treasureAtlasSub.
  ///
  /// In en, this message translates to:
  /// **'Every category is an island. Master one map to reveal the next.'**
  String get treasureAtlasSub;

  /// No description provided for @mapCounter.
  ///
  /// In en, this message translates to:
  /// **'Map {index} of {total}'**
  String mapCounter(int index, int total);

  /// No description provided for @mapPlacesProgress.
  ///
  /// In en, this message translates to:
  /// **'{found}/{total} places'**
  String mapPlacesProgress(int found, int total);

  /// No description provided for @mapStatusMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get mapStatusMastered;

  /// No description provided for @mapStatusExploring.
  ///
  /// In en, this message translates to:
  /// **'Exploring'**
  String get mapStatusExploring;

  /// No description provided for @mapStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get mapStatusLocked;

  /// No description provided for @mapCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get mapCurrent;

  /// No description provided for @returnToCurrentMap.
  ///
  /// In en, this message translates to:
  /// **'Back to current map'**
  String get returnToCurrentMap;

  /// No description provided for @newMapUnlocked.
  ///
  /// In en, this message translates to:
  /// **'New map unlocked!'**
  String get newMapUnlocked;

  /// No description provided for @categoryMastered.
  ///
  /// In en, this message translates to:
  /// **'Category mastered!'**
  String get categoryMastered;

  /// No description provided for @startHere.
  ///
  /// In en, this message translates to:
  /// **'START HERE'**
  String get startHere;

  /// No description provided for @stageGameHeading.
  ///
  /// In en, this message translates to:
  /// **'Game you\'ll play'**
  String get stageGameHeading;

  /// No description provided for @studyKeyWords.
  ///
  /// In en, this message translates to:
  /// **'Key words on this map'**
  String get studyKeyWords;

  /// No description provided for @playGame.
  ///
  /// In en, this message translates to:
  /// **'Play {mode}'**
  String playGame(String mode);

  /// No description provided for @stageGoalsShort.
  ///
  /// In en, this message translates to:
  /// **'goals'**
  String get stageGoalsShort;

  /// No description provided for @heartsShort.
  ///
  /// In en, this message translates to:
  /// **'hearts'**
  String get heartsShort;

  /// No description provided for @mapWildpawIsle.
  ///
  /// In en, this message translates to:
  /// **'Wildpaw Isle'**
  String get mapWildpawIsle;

  /// No description provided for @mapWildpawIsleSub.
  ///
  /// In en, this message translates to:
  /// **'Track the creatures of the tangled jungle'**
  String get mapWildpawIsleSub;

  /// No description provided for @stageWildpawIsle1.
  ///
  /// In en, this message translates to:
  /// **'Pawprint Shore'**
  String get stageWildpawIsle1;

  /// No description provided for @stageWildpawIsle2.
  ///
  /// In en, this message translates to:
  /// **'Chittering Canopy'**
  String get stageWildpawIsle2;

  /// No description provided for @stageWildpawIsle3.
  ///
  /// In en, this message translates to:
  /// **'Mossy Burrow'**
  String get stageWildpawIsle3;

  /// No description provided for @bossGrumbleclaw.
  ///
  /// In en, this message translates to:
  /// **'Grumbleclaw'**
  String get bossGrumbleclaw;

  /// No description provided for @bossTitleGrumbleclaw.
  ///
  /// In en, this message translates to:
  /// **'Guardian of the Wildpaw Grove'**
  String get bossTitleGrumbleclaw;

  /// No description provided for @mapFeastHarbor.
  ///
  /// In en, this message translates to:
  /// **'Feast Harbor'**
  String get mapFeastHarbor;

  /// No description provided for @mapFeastHarborSub.
  ///
  /// In en, this message translates to:
  /// **'Sail to the island of sizzling flavors'**
  String get mapFeastHarborSub;

  /// No description provided for @stageFeastHarbor1.
  ///
  /// In en, this message translates to:
  /// **'Sizzle Dock'**
  String get stageFeastHarbor1;

  /// No description provided for @stageFeastHarbor2.
  ///
  /// In en, this message translates to:
  /// **'Spice Market Row'**
  String get stageFeastHarbor2;

  /// No description provided for @stageFeastHarbor3.
  ///
  /// In en, this message translates to:
  /// **'Apple Orchard'**
  String get stageFeastHarbor3;

  /// No description provided for @bossChefMarrowbone.
  ///
  /// In en, this message translates to:
  /// **'Chef Marrowbone'**
  String get bossChefMarrowbone;

  /// No description provided for @bossTitleChefMarrowbone.
  ///
  /// In en, this message translates to:
  /// **'Sovereign of the Spice Cauldron'**
  String get bossTitleChefMarrowbone;

  /// No description provided for @mapEmeraldWilds.
  ///
  /// In en, this message translates to:
  /// **'Emerald Wilds'**
  String get mapEmeraldWilds;

  /// No description provided for @mapEmeraldWildsSub.
  ///
  /// In en, this message translates to:
  /// **'Follow the rivers through ancient woods'**
  String get mapEmeraldWildsSub;

  /// No description provided for @stageEmeraldWilds1.
  ///
  /// In en, this message translates to:
  /// **'Mossy Landing'**
  String get stageEmeraldWilds1;

  /// No description provided for @stageEmeraldWilds2.
  ///
  /// In en, this message translates to:
  /// **'Whispering Falls'**
  String get stageEmeraldWilds2;

  /// No description provided for @stageEmeraldWilds3.
  ///
  /// In en, this message translates to:
  /// **'Fern Trail'**
  String get stageEmeraldWilds3;

  /// No description provided for @bossThornback.
  ///
  /// In en, this message translates to:
  /// **'Thornback'**
  String get bossThornback;

  /// No description provided for @bossTitleThornback.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Emerald Heart'**
  String get bossTitleThornback;

  /// No description provided for @mapPrismReef.
  ///
  /// In en, this message translates to:
  /// **'Prism Reef'**
  String get mapPrismReef;

  /// No description provided for @mapPrismReefSub.
  ///
  /// In en, this message translates to:
  /// **'Chase colors across the painted lagoon'**
  String get mapPrismReefSub;

  /// No description provided for @stagePrismReef1.
  ///
  /// In en, this message translates to:
  /// **'Painted Shoals'**
  String get stagePrismReef1;

  /// No description provided for @stagePrismReef2.
  ///
  /// In en, this message translates to:
  /// **'Rainbow Lagoon'**
  String get stagePrismReef2;

  /// No description provided for @stagePrismReef3.
  ///
  /// In en, this message translates to:
  /// **'Coral Garden'**
  String get stagePrismReef3;

  /// No description provided for @bossLadyChroma.
  ///
  /// In en, this message translates to:
  /// **'Lady Chroma'**
  String get bossLadyChroma;

  /// No description provided for @bossTitleLadyChroma.
  ///
  /// In en, this message translates to:
  /// **'Mistress of the Prism Storm'**
  String get bossTitleLadyChroma;

  /// No description provided for @mapHearthstoneVillage.
  ///
  /// In en, this message translates to:
  /// **'Hearthstone Village'**
  String get mapHearthstoneVillage;

  /// No description provided for @mapHearthstoneVillageSub.
  ///
  /// In en, this message translates to:
  /// **'Find the warm hearts of the old village'**
  String get mapHearthstoneVillageSub;

  /// No description provided for @stageHearthstoneVillage1.
  ///
  /// In en, this message translates to:
  /// **'Welcome Gate'**
  String get stageHearthstoneVillage1;

  /// No description provided for @stageHearthstoneVillage2.
  ///
  /// In en, this message translates to:
  /// **'Kinfolk Square'**
  String get stageHearthstoneVillage2;

  /// No description provided for @stageHearthstoneVillage3.
  ///
  /// In en, this message translates to:
  /// **'Apple Cart'**
  String get stageHearthstoneVillage3;

  /// No description provided for @bossMatriarchMira.
  ///
  /// In en, this message translates to:
  /// **'Matriarch Mira'**
  String get bossMatriarchMira;

  /// No description provided for @bossTitleMatriarchMira.
  ///
  /// In en, this message translates to:
  /// **'Warden of Hearthstone'**
  String get bossTitleMatriarchMira;

  /// No description provided for @mapTailorsCove.
  ///
  /// In en, this message translates to:
  /// **'Tailor\'s Cove'**
  String get mapTailorsCove;

  /// No description provided for @mapTailorsCoveSub.
  ///
  /// In en, this message translates to:
  /// **'Unravel the secrets of the velvet vault'**
  String get mapTailorsCoveSub;

  /// No description provided for @stageTailorsCove1.
  ///
  /// In en, this message translates to:
  /// **'Threadneedle Beach'**
  String get stageTailorsCove1;

  /// No description provided for @stageTailorsCove2.
  ///
  /// In en, this message translates to:
  /// **'Patchwork Bazaar'**
  String get stageTailorsCove2;

  /// No description provided for @stageTailorsCove3.
  ///
  /// In en, this message translates to:
  /// **'Satin Shop'**
  String get stageTailorsCove3;

  /// No description provided for @bossBaronButtonhook.
  ///
  /// In en, this message translates to:
  /// **'Baron Buttonhook'**
  String get bossBaronButtonhook;

  /// No description provided for @bossTitleBaronButtonhook.
  ///
  /// In en, this message translates to:
  /// **'Master of the Tailor\'s Loom'**
  String get bossTitleBaronButtonhook;

  /// No description provided for @mapCobbleCottageIsle.
  ///
  /// In en, this message translates to:
  /// **'Cobble Cottage Isle'**
  String get mapCobbleCottageIsle;

  /// No description provided for @mapCobbleCottageIsleSub.
  ///
  /// In en, this message translates to:
  /// **'Search every cozy corner of the cottage'**
  String get mapCobbleCottageIsleSub;

  /// No description provided for @stageCobbleCottageIsle1.
  ///
  /// In en, this message translates to:
  /// **'Copper Kettle Pier'**
  String get stageCobbleCottageIsle1;

  /// No description provided for @stageCobbleCottageIsle2.
  ///
  /// In en, this message translates to:
  /// **'Lantern Lane'**
  String get stageCobbleCottageIsle2;

  /// No description provided for @stageCobbleCottageIsle3.
  ///
  /// In en, this message translates to:
  /// **'Garden Gate'**
  String get stageCobbleCottageIsle3;

  /// No description provided for @bossMadameMantelpiece.
  ///
  /// In en, this message translates to:
  /// **'Madame Mantelpiece'**
  String get bossMadameMantelpiece;

  /// No description provided for @bossTitleMadameMantelpiece.
  ///
  /// In en, this message translates to:
  /// **'Spirit of the Old Cottage'**
  String get bossTitleMadameMantelpiece;

  /// No description provided for @mapWayfarersArchipelago.
  ///
  /// In en, this message translates to:
  /// **'Wayfarer\'s Archipelago'**
  String get mapWayfarersArchipelago;

  /// No description provided for @mapWayfarersArchipelagoSub.
  ///
  /// In en, this message translates to:
  /// **'Chart a course across uncharted isles'**
  String get mapWayfarersArchipelagoSub;

  /// No description provided for @stageWayfarersArchipelago1.
  ///
  /// In en, this message translates to:
  /// **'Departure Quay'**
  String get stageWayfarersArchipelago1;

  /// No description provided for @stageWayfarersArchipelago2.
  ///
  /// In en, this message translates to:
  /// **'Compass Crossing'**
  String get stageWayfarersArchipelago2;

  /// No description provided for @stageWayfarersArchipelago3.
  ///
  /// In en, this message translates to:
  /// **'Anchor Bay'**
  String get stageWayfarersArchipelago3;

  /// No description provided for @bossCaptainWayfarer.
  ///
  /// In en, this message translates to:
  /// **'Captain Wayfarer'**
  String get bossCaptainWayfarer;

  /// No description provided for @bossTitleCaptainWayfarer.
  ///
  /// In en, this message translates to:
  /// **'Admiral of the Endless Compass'**
  String get bossTitleCaptainWayfarer;

  /// No description provided for @mapClockworkQuay.
  ///
  /// In en, this message translates to:
  /// **'Clockwork Quay'**
  String get mapClockworkQuay;

  /// No description provided for @mapClockworkQuaySub.
  ///
  /// In en, this message translates to:
  /// **'Keep pace with the bustling harbor town'**
  String get mapClockworkQuaySub;

  /// No description provided for @stageClockworkQuay1.
  ///
  /// In en, this message translates to:
  /// **'Morning Wharf'**
  String get stageClockworkQuay1;

  /// No description provided for @stageClockworkQuay2.
  ///
  /// In en, this message translates to:
  /// **'Hustle & Bustle Row'**
  String get stageClockworkQuay2;

  /// No description provided for @stageClockworkQuay3.
  ///
  /// In en, this message translates to:
  /// **'Courier Alley'**
  String get stageClockworkQuay3;

  /// No description provided for @bossClockworkQuill.
  ///
  /// In en, this message translates to:
  /// **'Clockwork Quill'**
  String get bossClockworkQuill;

  /// No description provided for @bossTitleClockworkQuill.
  ///
  /// In en, this message translates to:
  /// **'Overseer of the Busy Quay'**
  String get bossTitleClockworkQuill;

  /// No description provided for @mapApothecaryAtoll.
  ///
  /// In en, this message translates to:
  /// **'Apothecary Atoll'**
  String get mapApothecaryAtoll;

  /// No description provided for @mapApothecaryAtollSub.
  ///
  /// In en, this message translates to:
  /// **'Gather remedies for body and heart'**
  String get mapApothecaryAtollSub;

  /// No description provided for @stageApothecaryAtoll1.
  ///
  /// In en, this message translates to:
  /// **'Calmwater Cove'**
  String get stageApothecaryAtoll1;

  /// No description provided for @stageApothecaryAtoll2.
  ///
  /// In en, this message translates to:
  /// **'Herb Garden Terraces'**
  String get stageApothecaryAtoll2;

  /// No description provided for @stageApothecaryAtoll3.
  ///
  /// In en, this message translates to:
  /// **'Mint Brook'**
  String get stageApothecaryAtoll3;

  /// No description provided for @bossDoctorDoldrum.
  ///
  /// In en, this message translates to:
  /// **'Doctor Doldrum'**
  String get bossDoctorDoldrum;

  /// No description provided for @bossTitleDoctorDoldrum.
  ///
  /// In en, this message translates to:
  /// **'Apothecary of Aching Hearts'**
  String get bossTitleDoctorDoldrum;

  /// No description provided for @mapArtisansDockyard.
  ///
  /// In en, this message translates to:
  /// **'Artisan\'s Dockyard'**
  String get mapArtisansDockyard;

  /// No description provided for @mapArtisansDockyardSub.
  ///
  /// In en, this message translates to:
  /// **'Learn the trades of the master builders'**
  String get mapArtisansDockyardSub;

  /// No description provided for @stageArtisansDockyard1.
  ///
  /// In en, this message translates to:
  /// **'Hammerhead Pier'**
  String get stageArtisansDockyard1;

  /// No description provided for @stageArtisansDockyard2.
  ///
  /// In en, this message translates to:
  /// **'Toolmaker\'s Row'**
  String get stageArtisansDockyard2;

  /// No description provided for @stageArtisansDockyard3.
  ///
  /// In en, this message translates to:
  /// **'Copper Yard'**
  String get stageArtisansDockyard3;

  /// No description provided for @bossForemanIronhand.
  ///
  /// In en, this message translates to:
  /// **'Foreman Ironhand'**
  String get bossForemanIronhand;

  /// No description provided for @bossTitleForemanIronhand.
  ///
  /// In en, this message translates to:
  /// **'Boss of the Artisan Dockyard'**
  String get bossTitleForemanIronhand;

  /// No description provided for @mapScholarsSpire.
  ///
  /// In en, this message translates to:
  /// **'Scholar\'s Spire'**
  String get mapScholarsSpire;

  /// No description provided for @mapScholarsSpireSub.
  ///
  /// In en, this message translates to:
  /// **'Climb the tower of books and lessons'**
  String get mapScholarsSpireSub;

  /// No description provided for @stageScholarsSpire1.
  ///
  /// In en, this message translates to:
  /// **'Library Landing'**
  String get stageScholarsSpire1;

  /// No description provided for @stageScholarsSpire2.
  ///
  /// In en, this message translates to:
  /// **'Lecture Hall Steps'**
  String get stageScholarsSpire2;

  /// No description provided for @stageScholarsSpire3.
  ///
  /// In en, this message translates to:
  /// **'Quill Square'**
  String get stageScholarsSpire3;

  /// No description provided for @bossProfessorPonder.
  ///
  /// In en, this message translates to:
  /// **'Professor Ponder'**
  String get bossProfessorPonder;

  /// No description provided for @bossTitleProfessorPonder.
  ///
  /// In en, this message translates to:
  /// **'Headmaster of the Scholar\'s Spire'**
  String get bossTitleProfessorPonder;

  /// No description provided for @mapMerchantGuildIsle.
  ///
  /// In en, this message translates to:
  /// **'Merchant Guild Isle'**
  String get mapMerchantGuildIsle;

  /// No description provided for @mapMerchantGuildIsleSub.
  ///
  /// In en, this message translates to:
  /// **'Strike a bargain at the guild\'s vault'**
  String get mapMerchantGuildIsleSub;

  /// No description provided for @stageMerchantGuildIsle1.
  ///
  /// In en, this message translates to:
  /// **'Coinpurse Quay'**
  String get stageMerchantGuildIsle1;

  /// No description provided for @stageMerchantGuildIsle2.
  ///
  /// In en, this message translates to:
  /// **'Bargain Bazaar'**
  String get stageMerchantGuildIsle2;

  /// No description provided for @stageMerchantGuildIsle3.
  ///
  /// In en, this message translates to:
  /// **'Weighhouse Pier'**
  String get stageMerchantGuildIsle3;

  /// No description provided for @bossGuildmasterGoldscale.
  ///
  /// In en, this message translates to:
  /// **'Guildmaster Goldscale'**
  String get bossGuildmasterGoldscale;

  /// No description provided for @bossTitleGuildmasterGoldscale.
  ///
  /// In en, this message translates to:
  /// **'Treasurer of the Merchant Isle'**
  String get bossTitleGuildmasterGoldscale;

  /// No description provided for @mapParleyPoint.
  ///
  /// In en, this message translates to:
  /// **'Parley Point'**
  String get mapParleyPoint;

  /// No description provided for @mapParleyPointSub.
  ///
  /// In en, this message translates to:
  /// **'Send your voice across the echoing bay'**
  String get mapParleyPointSub;

  /// No description provided for @stageParleyPoint1.
  ///
  /// In en, this message translates to:
  /// **'Signal Fire Shore'**
  String get stageParleyPoint1;

  /// No description provided for @stageParleyPoint2.
  ///
  /// In en, this message translates to:
  /// **'Echoing Cliffs'**
  String get stageParleyPoint2;

  /// No description provided for @stageParleyPoint3.
  ///
  /// In en, this message translates to:
  /// **'Drum Beach'**
  String get stageParleyPoint3;

  /// No description provided for @bossSignalmasterEcho.
  ///
  /// In en, this message translates to:
  /// **'Signalmaster Echo'**
  String get bossSignalmasterEcho;

  /// No description provided for @bossTitleSignalmasterEcho.
  ///
  /// In en, this message translates to:
  /// **'Voice of Parley Point'**
  String get bossTitleSignalmasterEcho;

  /// No description provided for @mapSummitOfTrials.
  ///
  /// In en, this message translates to:
  /// **'Summit of Trials'**
  String get mapSummitOfTrials;

  /// No description provided for @mapSummitOfTrialsSub.
  ///
  /// In en, this message translates to:
  /// **'Climb higher and sharpen every skill'**
  String get mapSummitOfTrialsSub;

  /// No description provided for @stageSummitOfTrials1.
  ///
  /// In en, this message translates to:
  /// **'Basecamp Landing'**
  String get stageSummitOfTrials1;

  /// No description provided for @stageSummitOfTrials2.
  ///
  /// In en, this message translates to:
  /// **'The Climbing Rungs'**
  String get stageSummitOfTrials2;

  /// No description provided for @stageSummitOfTrials3.
  ///
  /// In en, this message translates to:
  /// **'Stone Steps'**
  String get stageSummitOfTrials3;

  /// No description provided for @bossSummitSage.
  ///
  /// In en, this message translates to:
  /// **'Summit Sage'**
  String get bossSummitSage;

  /// No description provided for @bossTitleSummitSage.
  ///
  /// In en, this message translates to:
  /// **'Trial-Maker of the Rising Peak'**
  String get bossTitleSummitSage;

  /// No description provided for @mapCrownOfHonor.
  ///
  /// In en, this message translates to:
  /// **'Crown of Honor'**
  String get mapCrownOfHonor;

  /// No description provided for @mapCrownOfHonorSub.
  ///
  /// In en, this message translates to:
  /// **'Prove your mettle in the halls of honor'**
  String get mapCrownOfHonorSub;

  /// No description provided for @stageCrownOfHonor1.
  ///
  /// In en, this message translates to:
  /// **'Oathkeeper Gate'**
  String get stageCrownOfHonor1;

  /// No description provided for @stageCrownOfHonor2.
  ///
  /// In en, this message translates to:
  /// **'Hall of Banners'**
  String get stageCrownOfHonor2;

  /// No description provided for @stageCrownOfHonor3.
  ///
  /// In en, this message translates to:
  /// **'Banner Court'**
  String get stageCrownOfHonor3;

  /// No description provided for @bossTheHollowCrown.
  ///
  /// In en, this message translates to:
  /// **'The Hollow Crown'**
  String get bossTheHollowCrown;

  /// No description provided for @bossTitleTheHollowCrown.
  ///
  /// In en, this message translates to:
  /// **'Warden of the Honor Keep'**
  String get bossTitleTheHollowCrown;

  /// No description provided for @mapIsleOfRiddles.
  ///
  /// In en, this message translates to:
  /// **'Isle of Riddles'**
  String get mapIsleOfRiddles;

  /// No description provided for @mapIsleOfRiddlesSub.
  ///
  /// In en, this message translates to:
  /// **'Outsmart the maze and its ink-black sphinx'**
  String get mapIsleOfRiddlesSub;

  /// No description provided for @stageIsleOfRiddles1.
  ///
  /// In en, this message translates to:
  /// **'Question Mark Bay'**
  String get stageIsleOfRiddles1;

  /// No description provided for @stageIsleOfRiddles2.
  ///
  /// In en, this message translates to:
  /// **'The Twisting Maze'**
  String get stageIsleOfRiddles2;

  /// No description provided for @stageIsleOfRiddles3.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Gate'**
  String get stageIsleOfRiddles3;

  /// No description provided for @bossTheSphinxOfInk.
  ///
  /// In en, this message translates to:
  /// **'The Sphinx of Ink'**
  String get bossTheSphinxOfInk;

  /// No description provided for @bossTitleTheSphinxOfInk.
  ///
  /// In en, this message translates to:
  /// **'Weaver of the Isle\'s Riddles'**
  String get bossTitleTheSphinxOfInk;

  /// No description provided for @mapAstralObservatory.
  ///
  /// In en, this message translates to:
  /// **'Astral Observatory'**
  String get mapAstralObservatory;

  /// No description provided for @mapAstralObservatorySub.
  ///
  /// In en, this message translates to:
  /// **'Decode the stars above the observatory'**
  String get mapAstralObservatorySub;

  /// No description provided for @stageAstralObservatory1.
  ///
  /// In en, this message translates to:
  /// **'Starlight Pier'**
  String get stageAstralObservatory1;

  /// No description provided for @stageAstralObservatory2.
  ///
  /// In en, this message translates to:
  /// **'Orbit Gardens'**
  String get stageAstralObservatory2;

  /// No description provided for @stageAstralObservatory3.
  ///
  /// In en, this message translates to:
  /// **'Meteor Beach'**
  String get stageAstralObservatory3;

  /// No description provided for @bossAstralArchon.
  ///
  /// In en, this message translates to:
  /// **'Astral Archon'**
  String get bossAstralArchon;

  /// No description provided for @bossTitleAstralArchon.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Cosmic Observatory'**
  String get bossTitleAstralArchon;

  /// No description provided for @bossChallengeSuffix.
  ///
  /// In en, this message translates to:
  /// **'• Boss Challenge'**
  String get bossChallengeSuffix;

  /// No description provided for @bossesSlain.
  ///
  /// In en, this message translates to:
  /// **'Bosses Slain'**
  String get bossesSlain;

  /// No description provided for @realmStars.
  ///
  /// In en, this message translates to:
  /// **'{earned}/{total} Stars'**
  String realmStars(int earned, int total);

  /// No description provided for @stageWildpawIsle5.
  ///
  /// In en, this message translates to:
  /// **'Honey Hollow'**
  String get stageWildpawIsle5;

  /// No description provided for @stageWildpawIsle4.
  ///
  /// In en, this message translates to:
  /// **'Feather Falls'**
  String get stageWildpawIsle4;

  /// No description provided for @stageFeastHarbor5.
  ///
  /// In en, this message translates to:
  /// **'Spice Mill'**
  String get stageFeastHarbor5;

  /// No description provided for @stageFeastHarbor4.
  ///
  /// In en, this message translates to:
  /// **'Cheese Cellar'**
  String get stageFeastHarbor4;

  /// No description provided for @stageEmeraldWilds5.
  ///
  /// In en, this message translates to:
  /// **'Sunlit Meadow'**
  String get stageEmeraldWilds5;

  /// No description provided for @stageEmeraldWilds4.
  ///
  /// In en, this message translates to:
  /// **'Willow Brook'**
  String get stageEmeraldWilds4;

  /// No description provided for @stagePrismReef5.
  ///
  /// In en, this message translates to:
  /// **'Indigo Bay'**
  String get stagePrismReef5;

  /// No description provided for @stagePrismReef4.
  ///
  /// In en, this message translates to:
  /// **'Amber Cove'**
  String get stagePrismReef4;

  /// No description provided for @stageHearthstoneVillage5.
  ///
  /// In en, this message translates to:
  /// **'Wellside Lane'**
  String get stageHearthstoneVillage5;

  /// No description provided for @stageHearthstoneVillage4.
  ///
  /// In en, this message translates to:
  /// **'Bakery Corner'**
  String get stageHearthstoneVillage4;

  /// No description provided for @stageTailorsCove5.
  ///
  /// In en, this message translates to:
  /// **'Loom House'**
  String get stageTailorsCove5;

  /// No description provided for @stageTailorsCove4.
  ///
  /// In en, this message translates to:
  /// **'Button Bridge'**
  String get stageTailorsCove4;

  /// No description provided for @stageCobbleCottageIsle5.
  ///
  /// In en, this message translates to:
  /// **'Broomstick Yard'**
  String get stageCobbleCottageIsle5;

  /// No description provided for @stageCobbleCottageIsle4.
  ///
  /// In en, this message translates to:
  /// **'Pantry Row'**
  String get stageCobbleCottageIsle4;

  /// No description provided for @stageWayfarersArchipelago5.
  ///
  /// In en, this message translates to:
  /// **'Turtle Reef'**
  String get stageWayfarersArchipelago5;

  /// No description provided for @stageWayfarersArchipelago4.
  ///
  /// In en, this message translates to:
  /// **'Sailmaker\'s Dock'**
  String get stageWayfarersArchipelago4;

  /// No description provided for @stageClockworkQuay5.
  ///
  /// In en, this message translates to:
  /// **'Tea Break Square'**
  String get stageClockworkQuay5;

  /// No description provided for @stageClockworkQuay4.
  ///
  /// In en, this message translates to:
  /// **'Bell Foundry'**
  String get stageClockworkQuay4;

  /// No description provided for @stageApothecaryAtoll5.
  ///
  /// In en, this message translates to:
  /// **'Rosehip Path'**
  String get stageApothecaryAtoll5;

  /// No description provided for @stageApothecaryAtoll4.
  ///
  /// In en, this message translates to:
  /// **'Willow Shade'**
  String get stageApothecaryAtoll4;

  /// No description provided for @stageArtisansDockyard5.
  ///
  /// In en, this message translates to:
  /// **'Shipwright Pier'**
  String get stageArtisansDockyard5;

  /// No description provided for @stageArtisansDockyard4.
  ///
  /// In en, this message translates to:
  /// **'Sawmill Lane'**
  String get stageArtisansDockyard4;

  /// No description provided for @stageScholarsSpire5.
  ///
  /// In en, this message translates to:
  /// **'Bookbinder Lane'**
  String get stageScholarsSpire5;

  /// No description provided for @stageScholarsSpire4.
  ///
  /// In en, this message translates to:
  /// **'Map Room'**
  String get stageScholarsSpire4;

  /// No description provided for @stageMerchantGuildIsle5.
  ///
  /// In en, this message translates to:
  /// **'Tally House'**
  String get stageMerchantGuildIsle5;

  /// No description provided for @stageMerchantGuildIsle4.
  ///
  /// In en, this message translates to:
  /// **'Silk Road Quay'**
  String get stageMerchantGuildIsle4;

  /// No description provided for @stageParleyPoint5.
  ///
  /// In en, this message translates to:
  /// **'Megaphone Rock'**
  String get stageParleyPoint5;

  /// No description provided for @stageParleyPoint4.
  ///
  /// In en, this message translates to:
  /// **'Pigeon Loft'**
  String get stageParleyPoint4;

  /// No description provided for @stageSummitOfTrials5.
  ///
  /// In en, this message translates to:
  /// **'Eagle Ledge'**
  String get stageSummitOfTrials5;

  /// No description provided for @stageSummitOfTrials4.
  ///
  /// In en, this message translates to:
  /// **'Pine Camp'**
  String get stageSummitOfTrials4;

  /// No description provided for @stageCrownOfHonor5.
  ///
  /// In en, this message translates to:
  /// **'Shield Gallery'**
  String get stageCrownOfHonor5;

  /// No description provided for @stageCrownOfHonor4.
  ///
  /// In en, this message translates to:
  /// **'Squire\'s Yard'**
  String get stageCrownOfHonor4;

  /// No description provided for @stageIsleOfRiddles5.
  ///
  /// In en, this message translates to:
  /// **'Number Obelisks'**
  String get stageIsleOfRiddles5;

  /// No description provided for @stageIsleOfRiddles4.
  ///
  /// In en, this message translates to:
  /// **'Mirror Maze'**
  String get stageIsleOfRiddles4;

  /// No description provided for @stageAstralObservatory5.
  ///
  /// In en, this message translates to:
  /// **'Star Chart Hall'**
  String get stageAstralObservatory5;

  /// No description provided for @stageAstralObservatory4.
  ///
  /// In en, this message translates to:
  /// **'Lunar Steps'**
  String get stageAstralObservatory4;

  /// No description provided for @stageWildpawIsle6.
  ///
  /// In en, this message translates to:
  /// **'Deer Track Path'**
  String get stageWildpawIsle6;

  /// No description provided for @stageWildpawIsle7.
  ///
  /// In en, this message translates to:
  /// **'Owl Roost'**
  String get stageWildpawIsle7;

  /// No description provided for @stageWildpawIsle8.
  ///
  /// In en, this message translates to:
  /// **'Tall Grass Field'**
  String get stageWildpawIsle8;

  /// No description provided for @stageWildpawIsle9.
  ///
  /// In en, this message translates to:
  /// **'Moonlit Clearing'**
  String get stageWildpawIsle9;

  /// No description provided for @stageWildpawIsle10.
  ///
  /// In en, this message translates to:
  /// **'The Great Beast\'s Den'**
  String get stageWildpawIsle10;

  /// No description provided for @stageFeastHarbor6.
  ///
  /// In en, this message translates to:
  /// **'Bread Oven Lane'**
  String get stageFeastHarbor6;

  /// No description provided for @stageFeastHarbor7.
  ///
  /// In en, this message translates to:
  /// **'Fishing Pier'**
  String get stageFeastHarbor7;

  /// No description provided for @stageFeastHarbor8.
  ///
  /// In en, this message translates to:
  /// **'Honey Tavern'**
  String get stageFeastHarbor8;

  /// No description provided for @stageFeastHarbor9.
  ///
  /// In en, this message translates to:
  /// **'Citrus Grove'**
  String get stageFeastHarbor9;

  /// No description provided for @stageFeastHarbor10.
  ///
  /// In en, this message translates to:
  /// **'The Gilded Galley'**
  String get stageFeastHarbor10;

  /// No description provided for @stageEmeraldWilds6.
  ///
  /// In en, this message translates to:
  /// **'Pine Ridge'**
  String get stageEmeraldWilds6;

  /// No description provided for @stageEmeraldWilds7.
  ///
  /// In en, this message translates to:
  /// **'Lily Pond'**
  String get stageEmeraldWilds7;

  /// No description provided for @stageEmeraldWilds8.
  ///
  /// In en, this message translates to:
  /// **'Cedar Pass'**
  String get stageEmeraldWilds8;

  /// No description provided for @stageEmeraldWilds9.
  ///
  /// In en, this message translates to:
  /// **'Stargazer Hill'**
  String get stageEmeraldWilds9;

  /// No description provided for @stageEmeraldWilds10.
  ///
  /// In en, this message translates to:
  /// **'Heart of the Grove'**
  String get stageEmeraldWilds10;

  /// No description provided for @stagePrismReef6.
  ///
  /// In en, this message translates to:
  /// **'Cotton Candy Reef'**
  String get stagePrismReef6;

  /// No description provided for @stagePrismReef7.
  ///
  /// In en, this message translates to:
  /// **'Sapphire Pool'**
  String get stagePrismReef7;

  /// No description provided for @stagePrismReef8.
  ///
  /// In en, this message translates to:
  /// **'Sunset Dunes'**
  String get stagePrismReef8;

  /// No description provided for @stagePrismReef9.
  ///
  /// In en, this message translates to:
  /// **'Opal Steps'**
  String get stagePrismReef9;

  /// No description provided for @stagePrismReef10.
  ///
  /// In en, this message translates to:
  /// **'The Prism Grotto'**
  String get stagePrismReef10;

  /// No description provided for @stageHearthstoneVillage6.
  ///
  /// In en, this message translates to:
  /// **'Grandma\'s Porch'**
  String get stageHearthstoneVillage6;

  /// No description provided for @stageHearthstoneVillage7.
  ///
  /// In en, this message translates to:
  /// **'Lantern Bridge'**
  String get stageHearthstoneVillage7;

  /// No description provided for @stageHearthstoneVillage8.
  ///
  /// In en, this message translates to:
  /// **'Harvest Barn'**
  String get stageHearthstoneVillage8;

  /// No description provided for @stageHearthstoneVillage9.
  ///
  /// In en, this message translates to:
  /// **'Festival Green'**
  String get stageHearthstoneVillage9;

  /// No description provided for @stageHearthstoneVillage10.
  ///
  /// In en, this message translates to:
  /// **'The Longhouse Feast'**
  String get stageHearthstoneVillage10;

  /// No description provided for @stageTailorsCove6.
  ///
  /// In en, this message translates to:
  /// **'Silk Market'**
  String get stageTailorsCove6;

  /// No description provided for @stageTailorsCove7.
  ///
  /// In en, this message translates to:
  /// **'Dyer\'s Basin'**
  String get stageTailorsCove7;

  /// No description provided for @stageTailorsCove8.
  ///
  /// In en, this message translates to:
  /// **'Velvet Stairs'**
  String get stageTailorsCove8;

  /// No description provided for @stageTailorsCove9.
  ///
  /// In en, this message translates to:
  /// **'Ribbon Pier'**
  String get stageTailorsCove9;

  /// No description provided for @stageTailorsCove10.
  ///
  /// In en, this message translates to:
  /// **'The Velvet Vault'**
  String get stageTailorsCove10;

  /// No description provided for @stageCobbleCottageIsle6.
  ///
  /// In en, this message translates to:
  /// **'Clockwork Nook'**
  String get stageCobbleCottageIsle6;

  /// No description provided for @stageCobbleCottageIsle7.
  ///
  /// In en, this message translates to:
  /// **'Bookshelf Lane'**
  String get stageCobbleCottageIsle7;

  /// No description provided for @stageCobbleCottageIsle8.
  ///
  /// In en, this message translates to:
  /// **'Windowbox Walk'**
  String get stageCobbleCottageIsle8;

  /// No description provided for @stageCobbleCottageIsle9.
  ///
  /// In en, this message translates to:
  /// **'Tea Rose Path'**
  String get stageCobbleCottageIsle9;

  /// No description provided for @stageCobbleCottageIsle10.
  ///
  /// In en, this message translates to:
  /// **'The Attic Vault'**
  String get stageCobbleCottageIsle10;

  /// No description provided for @stageWayfarersArchipelago6.
  ///
  /// In en, this message translates to:
  /// **'Trade Winds Point'**
  String get stageWayfarersArchipelago6;

  /// No description provided for @stageWayfarersArchipelago7.
  ///
  /// In en, this message translates to:
  /// **'Shell Beach'**
  String get stageWayfarersArchipelago7;

  /// No description provided for @stageWayfarersArchipelago8.
  ///
  /// In en, this message translates to:
  /// **'Compass Reef'**
  String get stageWayfarersArchipelago8;

  /// No description provided for @stageWayfarersArchipelago9.
  ///
  /// In en, this message translates to:
  /// **'Horizon Cape'**
  String get stageWayfarersArchipelago9;

  /// No description provided for @stageWayfarersArchipelago10.
  ///
  /// In en, this message translates to:
  /// **'The Edge of the Map'**
  String get stageWayfarersArchipelago10;

  /// No description provided for @stageClockworkQuay6.
  ///
  /// In en, this message translates to:
  /// **'Bicycle Wharf'**
  String get stageClockworkQuay6;

  /// No description provided for @stageClockworkQuay7.
  ///
  /// In en, this message translates to:
  /// **'Newspaper Stand'**
  String get stageClockworkQuay7;

  /// No description provided for @stageClockworkQuay8.
  ///
  /// In en, this message translates to:
  /// **'Tram Turn'**
  String get stageClockworkQuay8;

  /// No description provided for @stageClockworkQuay9.
  ///
  /// In en, this message translates to:
  /// **'Evening Market'**
  String get stageClockworkQuay9;

  /// No description provided for @stageClockworkQuay10.
  ///
  /// In en, this message translates to:
  /// **'The Great Clocktower'**
  String get stageClockworkQuay10;

  /// No description provided for @stageApothecaryAtoll6.
  ///
  /// In en, this message translates to:
  /// **'Crystal Spring'**
  String get stageApothecaryAtoll6;

  /// No description provided for @stageApothecaryAtoll7.
  ///
  /// In en, this message translates to:
  /// **'Lavender Field'**
  String get stageApothecaryAtoll7;

  /// No description provided for @stageApothecaryAtoll8.
  ///
  /// In en, this message translates to:
  /// **'Chamomile Bay'**
  String get stageApothecaryAtoll8;

  /// No description provided for @stageApothecaryAtoll9.
  ///
  /// In en, this message translates to:
  /// **'Moonflower Dock'**
  String get stageApothecaryAtoll9;

  /// No description provided for @stageApothecaryAtoll10.
  ///
  /// In en, this message translates to:
  /// **'The Remedy Grotto'**
  String get stageApothecaryAtoll10;

  /// No description provided for @stageArtisansDockyard6.
  ///
  /// In en, this message translates to:
  /// **'Ropewalk Quay'**
  String get stageArtisansDockyard6;

  /// No description provided for @stageArtisansDockyard7.
  ///
  /// In en, this message translates to:
  /// **'Gearhouse Court'**
  String get stageArtisansDockyard7;

  /// No description provided for @stageArtisansDockyard8.
  ///
  /// In en, this message translates to:
  /// **'Lantern Foundry'**
  String get stageArtisansDockyard8;

  /// No description provided for @stageArtisansDockyard9.
  ///
  /// In en, this message translates to:
  /// **'Flagmast Point'**
  String get stageArtisansDockyard9;

  /// No description provided for @stageArtisansDockyard10.
  ///
  /// In en, this message translates to:
  /// **'The Master\'s Drydock'**
  String get stageArtisansDockyard10;

  /// No description provided for @stageScholarsSpire6.
  ///
  /// In en, this message translates to:
  /// **'Observatory Steps'**
  String get stageScholarsSpire6;

  /// No description provided for @stageScholarsSpire7.
  ///
  /// In en, this message translates to:
  /// **'Ink Fountain'**
  String get stageScholarsSpire7;

  /// No description provided for @stageScholarsSpire8.
  ///
  /// In en, this message translates to:
  /// **'Latin Courtyard'**
  String get stageScholarsSpire8;

  /// No description provided for @stageScholarsSpire9.
  ///
  /// In en, this message translates to:
  /// **'Sundial Lawn'**
  String get stageScholarsSpire9;

  /// No description provided for @stageScholarsSpire10.
  ///
  /// In en, this message translates to:
  /// **'The Astronomer\'s Tower'**
  String get stageScholarsSpire10;

  /// No description provided for @stageMerchantGuildIsle6.
  ///
  /// In en, this message translates to:
  /// **'Spice Bourse'**
  String get stageMerchantGuildIsle6;

  /// No description provided for @stageMerchantGuildIsle7.
  ///
  /// In en, this message translates to:
  /// **'Anchor Treasury'**
  String get stageMerchantGuildIsle7;

  /// No description provided for @stageMerchantGuildIsle8.
  ///
  /// In en, this message translates to:
  /// **'Caravan Court'**
  String get stageMerchantGuildIsle8;

  /// No description provided for @stageMerchantGuildIsle9.
  ///
  /// In en, this message translates to:
  /// **'Crown Auction'**
  String get stageMerchantGuildIsle9;

  /// No description provided for @stageMerchantGuildIsle10.
  ///
  /// In en, this message translates to:
  /// **'The Vault of Scales'**
  String get stageMerchantGuildIsle10;

  /// No description provided for @stageParleyPoint6.
  ///
  /// In en, this message translates to:
  /// **'Mirror Beacon'**
  String get stageParleyPoint6;

  /// No description provided for @stageParleyPoint7.
  ///
  /// In en, this message translates to:
  /// **'Story Circle'**
  String get stageParleyPoint7;

  /// No description provided for @stageParleyPoint8.
  ///
  /// In en, this message translates to:
  /// **'Horn Cliff'**
  String get stageParleyPoint8;

  /// No description provided for @stageParleyPoint9.
  ///
  /// In en, this message translates to:
  /// **'Voice Gallery'**
  String get stageParleyPoint9;

  /// No description provided for @stageParleyPoint10.
  ///
  /// In en, this message translates to:
  /// **'The Lighthouse of Voices'**
  String get stageParleyPoint10;

  /// No description provided for @stageSummitOfTrials6.
  ///
  /// In en, this message translates to:
  /// **'Bridge of Nerves'**
  String get stageSummitOfTrials6;

  /// No description provided for @stageSummitOfTrials7.
  ///
  /// In en, this message translates to:
  /// **'Icefall Pass'**
  String get stageSummitOfTrials7;

  /// No description provided for @stageSummitOfTrials8.
  ///
  /// In en, this message translates to:
  /// **'Mist Ridge'**
  String get stageSummitOfTrials8;

  /// No description provided for @stageSummitOfTrials9.
  ///
  /// In en, this message translates to:
  /// **'Star Camp'**
  String get stageSummitOfTrials9;

  /// No description provided for @stageSummitOfTrials10.
  ///
  /// In en, this message translates to:
  /// **'The Peak of Mastery'**
  String get stageSummitOfTrials10;

  /// No description provided for @stageCrownOfHonor6.
  ///
  /// In en, this message translates to:
  /// **'Swordsmith Hall'**
  String get stageCrownOfHonor6;

  /// No description provided for @stageCrownOfHonor7.
  ///
  /// In en, this message translates to:
  /// **'Falcon Mews'**
  String get stageCrownOfHonor7;

  /// No description provided for @stageCrownOfHonor8.
  ///
  /// In en, this message translates to:
  /// **'Crown Bridge'**
  String get stageCrownOfHonor8;

  /// No description provided for @stageCrownOfHonor9.
  ///
  /// In en, this message translates to:
  /// **'Laurel Arch'**
  String get stageCrownOfHonor9;

  /// No description provided for @stageCrownOfHonor10.
  ///
  /// In en, this message translates to:
  /// **'The Throne of Honor'**
  String get stageCrownOfHonor10;

  /// No description provided for @stageIsleOfRiddles6.
  ///
  /// In en, this message translates to:
  /// **'Riddle Fountain'**
  String get stageIsleOfRiddles6;

  /// No description provided for @stageIsleOfRiddles7.
  ///
  /// In en, this message translates to:
  /// **'Cipher Library'**
  String get stageIsleOfRiddles7;

  /// No description provided for @stageIsleOfRiddles8.
  ///
  /// In en, this message translates to:
  /// **'Sphinx Causeway'**
  String get stageIsleOfRiddles8;

  /// No description provided for @stageIsleOfRiddles9.
  ///
  /// In en, this message translates to:
  /// **'Logic Spire'**
  String get stageIsleOfRiddles9;

  /// No description provided for @stageIsleOfRiddles10.
  ///
  /// In en, this message translates to:
  /// **'The Sphinx\'s Library'**
  String get stageIsleOfRiddles10;

  /// No description provided for @stageAstralObservatory6.
  ///
  /// In en, this message translates to:
  /// **'Comet Bridge'**
  String get stageAstralObservatory6;

  /// No description provided for @stageAstralObservatory7.
  ///
  /// In en, this message translates to:
  /// **'Planet Ring'**
  String get stageAstralObservatory7;

  /// No description provided for @stageAstralObservatory8.
  ///
  /// In en, this message translates to:
  /// **'Eclipse Plaza'**
  String get stageAstralObservatory8;

  /// No description provided for @stageAstralObservatory9.
  ///
  /// In en, this message translates to:
  /// **'Galaxy Gate'**
  String get stageAstralObservatory9;

  /// No description provided for @stageAstralObservatory10.
  ///
  /// In en, this message translates to:
  /// **'The Cosmos Dome'**
  String get stageAstralObservatory10;

  /// No description provided for @mapFrostboundFjord.
  ///
  /// In en, this message translates to:
  /// **'Frostbound Fjord'**
  String get mapFrostboundFjord;

  /// No description provided for @mapFrostboundFjordSub.
  ///
  /// In en, this message translates to:
  /// **'Follow the lights through the ice and test your survival skills'**
  String get mapFrostboundFjordSub;

  /// No description provided for @bossFrostboundFjord.
  ///
  /// In en, this message translates to:
  /// **'Veyra'**
  String get bossFrostboundFjord;

  /// No description provided for @bossTitleFrostboundFjord.
  ///
  /// In en, this message translates to:
  /// **'Guardian of the Polar Lights'**
  String get bossTitleFrostboundFjord;

  /// No description provided for @stageFrostboundFjord1.
  ///
  /// In en, this message translates to:
  /// **'Bluewater Landing'**
  String get stageFrostboundFjord1;

  /// No description provided for @stageFrostboundFjord2.
  ///
  /// In en, this message translates to:
  /// **'Snowshoe Trail'**
  String get stageFrostboundFjord2;

  /// No description provided for @stageFrostboundFjord3.
  ///
  /// In en, this message translates to:
  /// **'Pinewatch'**
  String get stageFrostboundFjord3;

  /// No description provided for @stageFrostboundFjord4.
  ///
  /// In en, this message translates to:
  /// **'Mirror Lake'**
  String get stageFrostboundFjord4;

  /// No description provided for @stageFrostboundFjord5.
  ///
  /// In en, this message translates to:
  /// **'Seal Rock'**
  String get stageFrostboundFjord5;

  /// No description provided for @stageFrostboundFjord6.
  ///
  /// In en, this message translates to:
  /// **'Aurora Pass'**
  String get stageFrostboundFjord6;

  /// No description provided for @stageFrostboundFjord7.
  ///
  /// In en, this message translates to:
  /// **'Glacier Steps'**
  String get stageFrostboundFjord7;

  /// No description provided for @stageFrostboundFjord8.
  ///
  /// In en, this message translates to:
  /// **'The Lost Beacon'**
  String get stageFrostboundFjord8;

  /// No description provided for @stageFrostboundFjord9.
  ///
  /// In en, this message translates to:
  /// **'Winter Gate'**
  String get stageFrostboundFjord9;

  /// No description provided for @stageFrostboundFjord10.
  ///
  /// In en, this message translates to:
  /// **'Palace of Rime'**
  String get stageFrostboundFjord10;

  /// No description provided for @mapHourglassSands.
  ///
  /// In en, this message translates to:
  /// **'Hourglass Sands'**
  String get mapHourglassSands;

  /// No description provided for @mapHourglassSandsSub.
  ///
  /// In en, this message translates to:
  /// **'Trade stories and negotiate a path through the caravan cities'**
  String get mapHourglassSandsSub;

  /// No description provided for @bossHourglassSands.
  ///
  /// In en, this message translates to:
  /// **'Samir of the Glass'**
  String get bossHourglassSands;

  /// No description provided for @bossTitleHourglassSands.
  ///
  /// In en, this message translates to:
  /// **'Keeper of Borrowed Time'**
  String get bossTitleHourglassSands;

  /// No description provided for @stageHourglassSands1.
  ///
  /// In en, this message translates to:
  /// **'Salt Road'**
  String get stageHourglassSands1;

  /// No description provided for @stageHourglassSands2.
  ///
  /// In en, this message translates to:
  /// **'Caravan Wells'**
  String get stageHourglassSands2;

  /// No description provided for @stageHourglassSands3.
  ///
  /// In en, this message translates to:
  /// **'Silk Bazaar'**
  String get stageHourglassSands3;

  /// No description provided for @stageHourglassSands4.
  ///
  /// In en, this message translates to:
  /// **'Whispering Courtyard'**
  String get stageHourglassSands4;

  /// No description provided for @stageHourglassSands5.
  ///
  /// In en, this message translates to:
  /// **'Sunken Forum'**
  String get stageHourglassSands5;

  /// No description provided for @stageHourglassSands6.
  ///
  /// In en, this message translates to:
  /// **'The Lost Treaty'**
  String get stageHourglassSands6;

  /// No description provided for @stageHourglassSands7.
  ///
  /// In en, this message translates to:
  /// **'Mirage Steps'**
  String get stageHourglassSands7;

  /// No description provided for @stageHourglassSands8.
  ///
  /// In en, this message translates to:
  /// **'Dune Library'**
  String get stageHourglassSands8;

  /// No description provided for @stageHourglassSands9.
  ///
  /// In en, this message translates to:
  /// **'The Last Grain'**
  String get stageHourglassSands9;

  /// No description provided for @stageHourglassSands10.
  ///
  /// In en, this message translates to:
  /// **'Court of Hours'**
  String get stageHourglassSands10;

  /// No description provided for @mapWyrmfireForge.
  ///
  /// In en, this message translates to:
  /// **'Wyrmfire Forge'**
  String get mapWyrmfireForge;

  /// No description provided for @mapWyrmfireForgeSub.
  ///
  /// In en, this message translates to:
  /// **'Put the foundry back to work before the mountain erupts'**
  String get mapWyrmfireForgeSub;

  /// No description provided for @bossWyrmfireForge.
  ///
  /// In en, this message translates to:
  /// **'Korr the Red'**
  String get bossWyrmfireForge;

  /// No description provided for @bossTitleWyrmfireForge.
  ///
  /// In en, this message translates to:
  /// **'Smith of the First Flame'**
  String get bossTitleWyrmfireForge;

  /// No description provided for @stageWyrmfireForge1.
  ///
  /// In en, this message translates to:
  /// **'Coal Wharf'**
  String get stageWyrmfireForge1;

  /// No description provided for @stageWyrmfireForge2.
  ///
  /// In en, this message translates to:
  /// **'Hammer Alley'**
  String get stageWyrmfireForge2;

  /// No description provided for @stageWyrmfireForge3.
  ///
  /// In en, this message translates to:
  /// **'Copperworks'**
  String get stageWyrmfireForge3;

  /// No description provided for @stageWyrmfireForge4.
  ///
  /// In en, this message translates to:
  /// **'The Broken Lift'**
  String get stageWyrmfireForge4;

  /// No description provided for @stageWyrmfireForge5.
  ///
  /// In en, this message translates to:
  /// **'Magma Channel'**
  String get stageWyrmfireForge5;

  /// No description provided for @stageWyrmfireForge6.
  ///
  /// In en, this message translates to:
  /// **'Cinder Market'**
  String get stageWyrmfireForge6;

  /// No description provided for @stageWyrmfireForge7.
  ///
  /// In en, this message translates to:
  /// **'The Bellows'**
  String get stageWyrmfireForge7;

  /// No description provided for @stageWyrmfireForge8.
  ///
  /// In en, this message translates to:
  /// **'Basalt Bridge'**
  String get stageWyrmfireForge8;

  /// No description provided for @stageWyrmfireForge9.
  ///
  /// In en, this message translates to:
  /// **'Anvil Spire'**
  String get stageWyrmfireForge9;

  /// No description provided for @stageWyrmfireForge10.
  ///
  /// In en, this message translates to:
  /// **'Heart of the Furnace'**
  String get stageWyrmfireForge10;

  /// No description provided for @mapCelestialArchive.
  ///
  /// In en, this message translates to:
  /// **'Celestial Archive'**
  String get mapCelestialArchive;

  /// No description provided for @mapCelestialArchiveSub.
  ///
  /// In en, this message translates to:
  /// **'Piece together the final argument to restore the atlas'**
  String get mapCelestialArchiveSub;

  /// No description provided for @bossCelestialArchive.
  ///
  /// In en, this message translates to:
  /// **'Eidolon'**
  String get bossCelestialArchive;

  /// No description provided for @bossTitleCelestialArchive.
  ///
  /// In en, this message translates to:
  /// **'Archivist of Unwritten Words'**
  String get bossTitleCelestialArchive;

  /// No description provided for @stageCelestialArchive1.
  ///
  /// In en, this message translates to:
  /// **'Moonlit Stacks'**
  String get stageCelestialArchive1;

  /// No description provided for @stageCelestialArchive2.
  ///
  /// In en, this message translates to:
  /// **'Inkfall'**
  String get stageCelestialArchive2;

  /// No description provided for @stageCelestialArchive3.
  ///
  /// In en, this message translates to:
  /// **'The Quiet Gallery'**
  String get stageCelestialArchive3;

  /// No description provided for @stageCelestialArchive4.
  ///
  /// In en, this message translates to:
  /// **'Vault of Questions'**
  String get stageCelestialArchive4;

  /// No description provided for @stageCelestialArchive5.
  ///
  /// In en, this message translates to:
  /// **'Feather Bridge'**
  String get stageCelestialArchive5;

  /// No description provided for @stageCelestialArchive6.
  ///
  /// In en, this message translates to:
  /// **'Orbit of Ideas'**
  String get stageCelestialArchive6;

  /// No description provided for @stageCelestialArchive7.
  ///
  /// In en, this message translates to:
  /// **'The Hidden Index'**
  String get stageCelestialArchive7;

  /// No description provided for @stageCelestialArchive8.
  ///
  /// In en, this message translates to:
  /// **'Hall of Proof'**
  String get stageCelestialArchive8;

  /// No description provided for @stageCelestialArchive9.
  ///
  /// In en, this message translates to:
  /// **'The Final Page'**
  String get stageCelestialArchive9;

  /// No description provided for @stageCelestialArchive10.
  ///
  /// In en, this message translates to:
  /// **'The Unwritten Sky'**
  String get stageCelestialArchive10;

  /// No description provided for @prismAim.
  ///
  /// In en, this message translates to:
  /// **'Drag to aim'**
  String get prismAim;

  /// No description provided for @prismRoll.
  ///
  /// In en, this message translates to:
  /// **'Roll'**
  String get prismRoll;

  /// No description provided for @prismRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get prismRetry;

  /// No description provided for @prismAssist.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to line up a shot'**
  String get prismAssist;

  /// No description provided for @prismGuided.
  ///
  /// In en, this message translates to:
  /// **'Assisted'**
  String get prismGuided;

  /// No description provided for @modePrismPutt.
  ///
  /// In en, this message translates to:
  /// **'Prism Putt'**
  String get modePrismPutt;

  /// No description provided for @modePrismPuttTagline.
  ///
  /// In en, this message translates to:
  /// **'Roll through starlight to the matching pocket'**
  String get modePrismPuttTagline;

  /// No description provided for @modePrismPuttInstruction.
  ///
  /// In en, this message translates to:
  /// **'Drag to aim and release to roll. Bounce off a rail for +30 and collect a star for +20.'**
  String get modePrismPuttInstruction;

  /// No description provided for @modeTreasureQuest.
  ///
  /// In en, this message translates to:
  /// **'Treasure Quest'**
  String get modeTreasureQuest;

  /// No description provided for @modeTreasureQuestTagline.
  ///
  /// In en, this message translates to:
  /// **'Find a path through the jewel garden'**
  String get modeTreasureQuestTagline;

  /// No description provided for @modeTreasureQuestInstruction.
  ///
  /// In en, this message translates to:
  /// **'Trace a trail to the right chest. Pick up jewels on the way.'**
  String get modeTreasureQuestInstruction;

  /// No description provided for @storeFree.
  ///
  /// In en, this message translates to:
  /// **'Learning is free. Purchases are optional.'**
  String get storeFree;

  /// No description provided for @storeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Purchases are unavailable in this version. You can still use a gift code.'**
  String get storeDisabled;

  /// No description provided for @storeSibDisabled.
  ///
  /// In en, this message translates to:
  /// **'SibApp purchases aren’t available yet. Gift codes still work.'**
  String get storeSibDisabled;

  /// No description provided for @storeSibMissing.
  ///
  /// In en, this message translates to:
  /// **'Open or install SibApp to buy. You can still restore purchases.'**
  String get storeSibMissing;

  /// No description provided for @storeSibNote.
  ///
  /// In en, this message translates to:
  /// **'SibApp handles payment. Manage renewals and cancellations in SibApp. Overlapping plans don’t add extra time.'**
  String get storeSibNote;

  /// No description provided for @storeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items are available right now.'**
  String get storeEmpty;

  /// No description provided for @storePending.
  ///
  /// In en, this message translates to:
  /// **'Payment verification is pending. Check again before buying another item.'**
  String get storePending;

  /// No description provided for @storeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get storeCheck;

  /// No description provided for @storeDismiss.
  ///
  /// In en, this message translates to:
  /// **'Stop waiting'**
  String get storeDismiss;

  /// No description provided for @storeDismissNote.
  ///
  /// In en, this message translates to:
  /// **'Closing this message won’t cancel a payment. You can restore later.'**
  String get storeDismissNote;

  /// No description provided for @storeChecked.
  ///
  /// In en, this message translates to:
  /// **'Purchase history checked.'**
  String get storeChecked;

  /// No description provided for @storeCanceled.
  ///
  /// In en, this message translates to:
  /// **'Checkout closed.'**
  String get storeCanceled;

  /// No description provided for @storeConsent.
  ///
  /// In en, this message translates to:
  /// **'Verify with SibApp'**
  String get storeConsent;

  /// No description provided for @storeConsentBody.
  ///
  /// In en, this message translates to:
  /// **'To buy or restore, the billing service needs to verify your phone number and check your SibApp purchases for this app. You can keep learning without sharing a number.'**
  String get storeConsentBody;

  /// No description provided for @storeConsentContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get storeConsentContinue;

  /// No description provided for @storeCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get storeCancel;

  /// No description provided for @storeLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime Premium'**
  String get storeLifetime;

  /// No description provided for @storeTerm.
  ///
  /// In en, this message translates to:
  /// **'Premium for {months} months'**
  String storeTerm(Object months);

  /// No description provided for @storeMonth.
  ///
  /// In en, this message translates to:
  /// **'Premium for one month'**
  String get storeMonth;

  /// No description provided for @storeCoins.
  ///
  /// In en, this message translates to:
  /// **'{count} coins'**
  String storeCoins(Object count);

  /// No description provided for @storeGems.
  ///
  /// In en, this message translates to:
  /// **'{count} gems'**
  String storeGems(Object count);

  /// No description provided for @storeUntil.
  ///
  /// In en, this message translates to:
  /// **'Access until {date}'**
  String storeUntil(Object date);

  /// No description provided for @storeNonRenewing.
  ///
  /// In en, this message translates to:
  /// **'Renewal off'**
  String get storeNonRenewing;

  /// No description provided for @storeCache.
  ///
  /// In en, this message translates to:
  /// **'Last verified access is shown while offline. Reconnect within 24 hours to refresh it.'**
  String get storeCache;

  /// No description provided for @storeVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check purchases. Check your connection and try again.'**
  String get storeVerifyFailed;

  /// No description provided for @storeTitle.
  ///
  /// In en, this message translates to:
  /// **'Realm Store'**
  String get storeTitle;

  /// No description provided for @storeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Support the adventure and unlock extras'**
  String get storeSubtitle;

  /// No description provided for @storePremiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium Active'**
  String get storePremiumActive;

  /// No description provided for @storePremiumBadge.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get storePremiumBadge;

  /// No description provided for @storeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get storeBuy;

  /// No description provided for @storeOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get storeOwned;

  /// No description provided for @storeRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get storeRestore;

  /// No description provided for @storeRedeemCode.
  ///
  /// In en, this message translates to:
  /// **'Gift Code'**
  String get storeRedeemCode;

  /// No description provided for @storeRedeemHint.
  ///
  /// In en, this message translates to:
  /// **'Have a gift code? Activate it here'**
  String get storeRedeemHint;

  /// No description provided for @storeRedeemSubmit.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get storeRedeemSubmit;

  /// No description provided for @storeCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter gift code'**
  String get storeCodeLabel;

  /// No description provided for @storeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'CafeBazaar billing is unavailable on this device'**
  String get storeUnavailable;

  /// No description provided for @storeFailure.
  ///
  /// In en, this message translates to:
  /// **'Could not load the store'**
  String get storeFailure;

  /// No description provided for @storePurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchase complete. Enjoy your reward!'**
  String get storePurchaseSuccess;

  /// No description provided for @storeRestoreComplete.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get storeRestoreComplete;

  /// No description provided for @storeRedeemSuccess.
  ///
  /// In en, this message translates to:
  /// **'Gift code activated'**
  String get storeRedeemSuccess;

  /// No description provided for @storeRedeemInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid gift code'**
  String get storeRedeemInvalid;

  /// No description provided for @storeRedeemExpired.
  ///
  /// In en, this message translates to:
  /// **'This gift code has expired'**
  String get storeRedeemExpired;

  /// No description provided for @storeRedeemUsed.
  ///
  /// In en, this message translates to:
  /// **'This gift code was already used'**
  String get storeRedeemUsed;

  /// No description provided for @storePriceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Price unavailable'**
  String get storePriceUnavailable;

  /// No description provided for @storeOpen.
  ///
  /// In en, this message translates to:
  /// **'Store & Premium'**
  String get storeOpen;

  /// No description provided for @storeOpenSub.
  ///
  /// In en, this message translates to:
  /// **'Unlock extras or use a gift code'**
  String get storeOpenSub;

  /// No description provided for @storeBazaarNote.
  ///
  /// In en, this message translates to:
  /// **'Payments are processed securely by CafeBazaar'**
  String get storeBazaarNote;

  /// No description provided for @cloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get cloudTitle;

  /// No description provided for @cloudGuestStatus.
  ///
  /// In en, this message translates to:
  /// **'Guest — playing offline'**
  String get cloudGuestStatus;

  /// No description provided for @cloudGuestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Play offline anytime. Sign in to back up your progress and continue on another device.'**
  String get cloudGuestSubtitle;

  /// No description provided for @cloudSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get cloudSignIn;

  /// No description provided for @cloudCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get cloudCreateAccount;

  /// No description provided for @cloudSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get cloudSignOut;

  /// No description provided for @cloudSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get cloudSyncNow;

  /// No description provided for @cloudSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get cloudSyncing;

  /// No description provided for @cloudSynced.
  ///
  /// In en, this message translates to:
  /// **'All changes saved'**
  String get cloudSynced;

  /// No description provided for @cloudSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed — tap to retry'**
  String get cloudSyncFailed;

  /// No description provided for @cloudNeverSynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get cloudNeverSynced;

  /// No description provided for @cloudLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String cloudLastSynced(String time);

  /// No description provided for @cloudSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String cloudSignedInAs(String email);

  /// No description provided for @cloudChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get cloudChangePassword;

  /// No description provided for @cloudChangePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get cloudChangePasswordTitle;

  /// No description provided for @cloudNewPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a new password (at least 6 characters)'**
  String get cloudNewPasswordHint;

  /// No description provided for @cloudSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get cloudSave;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Cloud Sync'**
  String get authSignInTitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authSignUpTitle;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authResetTitle;

  /// No description provided for @authIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or phone number'**
  String get authIdentifierLabel;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters.'**
  String get authPasswordHint;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authUseCodeInstead.
  ///
  /// In en, this message translates to:
  /// **'Use a one-time code instead'**
  String get authUseCodeInstead;

  /// No description provided for @authUsePasswordInstead.
  ///
  /// In en, this message translates to:
  /// **'Use password instead'**
  String get authUsePasswordInstead;

  /// No description provided for @authPasswordMethod.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordMethod;

  /// No description provided for @authOtpMethod.
  ///
  /// In en, this message translates to:
  /// **'One-time code'**
  String get authOtpMethod;

  /// No description provided for @authOtpSignInHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code to your email or phone so you can sign in without a password.'**
  String get authOtpSignInHint;

  /// No description provided for @authOtpSignUpHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code to your email or phone to create your account.'**
  String get authOtpSignUpHint;

  /// No description provided for @authSubmitSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authSubmitSendCode;

  /// No description provided for @authNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get authNewPasswordLabel;

  /// No description provided for @authResetHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we will send you a recovery link.'**
  String get authResetHint;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @authSubmitSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSubmitSignIn;

  /// No description provided for @authSubmitSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSubmitSignUp;

  /// No description provided for @authSubmitReset.
  ///
  /// In en, this message translates to:
  /// **'Send recovery link'**
  String get authSubmitReset;

  /// No description provided for @authErrorEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or phone number'**
  String get authErrorEmailRequired;

  /// No description provided for @authErrorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authErrorEmailInvalid;

  /// No description provided for @authErrorInvalidIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email or Iranian phone number (09xxxxxxxxx)'**
  String get authErrorInvalidIdentifier;

  /// No description provided for @authErrorAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found for this email or phone. Create an account first.'**
  String get authErrorAccountNotFound;

  /// No description provided for @authErrorOtpNotSent.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the SMS. Please wait a moment and try again.'**
  String get authErrorOtpNotSent;

  /// No description provided for @authCreateAccountSendCode.
  ///
  /// In en, this message translates to:
  /// **'Create account & send code'**
  String get authCreateAccountSendCode;

  /// No description provided for @authErrorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authErrorPasswordRequired;

  /// No description provided for @authErrorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authErrorPasswordShort;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email/phone or password is incorrect'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your email isn\'t confirmed yet'**
  String get authErrorEmailNotConfirmed;

  /// No description provided for @authErrorPhoneNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your phone number isn\'t confirmed yet'**
  String get authErrorPhoneNotConfirmed;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account with this email or phone already exists'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is invalid or has expired. Request a new one and try again.'**
  String get authErrorCodeInvalid;

  /// No description provided for @authErrorEmailLimit.
  ///
  /// In en, this message translates to:
  /// **'The monthly email limit was reached. Please try again later.'**
  String get authErrorEmailLimit;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorRateLimit;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get authErrorGeneric;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your code'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyHint.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {identifier}. Enter it below to continue.'**
  String authVerifyHint(String identifier);

  /// No description provided for @authCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authCodeLabel;

  /// No description provided for @authSubmitVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get authSubmitVerify;

  /// No description provided for @authResendEmail.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResendEmail;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String authResendIn(int seconds);

  /// No description provided for @authEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter confirmation code'**
  String get authEnterCode;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @cloudSignedInNotice.
  ///
  /// In en, this message translates to:
  /// **'Signed in. Your progress will be backed up.'**
  String get cloudSignedInNotice;

  /// No description provided for @cloudSignedOutNotice.
  ///
  /// In en, this message translates to:
  /// **'Signed out. Your local progress is safe.'**
  String get cloudSignedOutNotice;

  /// No description provided for @cloudSyncSuccessNotice.
  ///
  /// In en, this message translates to:
  /// **'Progress synced'**
  String get cloudSyncSuccessNotice;

  /// No description provided for @cloudSyncMergedNotice.
  ///
  /// In en, this message translates to:
  /// **'Device and cloud progress were merged'**
  String get cloudSyncMergedNotice;

  /// No description provided for @cloudSignUpConfirmNotice.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation code to your email or phone. Enter it below to activate your account.'**
  String get cloudSignUpConfirmNotice;

  /// No description provided for @cloudConfirmationResentNotice.
  ///
  /// In en, this message translates to:
  /// **'Confirmation code sent. Check your inbox or messages.'**
  String get cloudConfirmationResentNotice;

  /// No description provided for @cloudOtpSentNotice.
  ///
  /// In en, this message translates to:
  /// **'Code sent. Enter it below to continue.'**
  String get cloudOtpSentNotice;

  /// No description provided for @cloudPasswordResetNotice.
  ///
  /// In en, this message translates to:
  /// **'If that email exists, a recovery link was sent.'**
  String get cloudPasswordResetNotice;

  /// No description provided for @cloudPasswordChangedNotice.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get cloudPasswordChangedNotice;

  /// No description provided for @cloudAddPhone.
  ///
  /// In en, this message translates to:
  /// **'Add phone for SMS alerts'**
  String get cloudAddPhone;

  /// No description provided for @cloudPhoneAlertsOn.
  ///
  /// In en, this message translates to:
  /// **'SMS alerts on'**
  String get cloudPhoneAlertsOn;

  /// No description provided for @authPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Add phone number'**
  String get authPhoneTitle;

  /// No description provided for @authPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your Iranian mobile number to receive login SMS along with email.'**
  String get authPhoneHint;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get authPhoneLabel;

  /// No description provided for @authPhoneSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send SMS code'**
  String get authPhoneSubmit;

  /// No description provided for @authPhoneCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {phone}.'**
  String authPhoneCodeHint(String phone);

  /// No description provided for @authPhoneVerify.
  ///
  /// In en, this message translates to:
  /// **'Confirm number'**
  String get authPhoneVerify;

  /// No description provided for @authErrorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Iranian mobile number (09xxxxxxxxx).'**
  String get authErrorInvalidPhone;

  /// No description provided for @cloudPhoneCodeSentNotice.
  ///
  /// In en, this message translates to:
  /// **'SMS code sent. Enter it to activate SMS alerts.'**
  String get cloudPhoneCodeSentNotice;

  /// No description provided for @cloudPhoneVerifiedNotice.
  ///
  /// In en, this message translates to:
  /// **'Phone confirmed. SMS alerts are enabled.'**
  String get cloudPhoneVerifiedNotice;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Books & Stories'**
  String get libraryTitle;

  /// No description provided for @librarySearch.
  ///
  /// In en, this message translates to:
  /// **'Search titles and authors'**
  String get librarySearch;

  /// No description provided for @libraryOtherEditions.
  ///
  /// In en, this message translates to:
  /// **'Other editions'**
  String get libraryOtherEditions;

  /// No description provided for @libraryCatalogOnly.
  ///
  /// In en, this message translates to:
  /// **'Catalog only. This edition has no verified text and audio pair available here.'**
  String get libraryCatalogOnly;

  /// No description provided for @librarySearchOnline.
  ///
  /// In en, this message translates to:
  /// **'Search online'**
  String get librarySearchOnline;

  /// No description provided for @libraryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching titles'**
  String get libraryNoResults;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Try another title or author.'**
  String get librarySearchHint;

  /// No description provided for @libraryRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh catalog'**
  String get libraryRefresh;

  /// No description provided for @libraryBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get libraryBooks;

  /// No description provided for @libraryContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get libraryContinue;

  /// No description provided for @libraryLastRead.
  ///
  /// In en, this message translates to:
  /// **'Last activity · Reading'**
  String get libraryLastRead;

  /// No description provided for @libraryLastListen.
  ///
  /// In en, this message translates to:
  /// **'Last activity · Listening'**
  String get libraryLastListen;

  /// No description provided for @librarySetupUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Speech settings are unavailable. Open Text-to-speech in device settings.'**
  String get librarySetupUnavailable;

  /// No description provided for @librarySpeechSettings.
  ///
  /// In en, this message translates to:
  /// **'Speech settings'**
  String get librarySpeechSettings;

  /// No description provided for @libraryInstallVoices.
  ///
  /// In en, this message translates to:
  /// **'Install voices'**
  String get libraryInstallVoices;

  /// No description provided for @libraryVoiceOptions.
  ///
  /// In en, this message translates to:
  /// **'Voice controls'**
  String get libraryVoiceOptions;

  /// No description provided for @libraryPacing.
  ///
  /// In en, this message translates to:
  /// **'Narration pauses'**
  String get libraryPacing;

  /// No description provided for @libraryFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured books'**
  String get libraryFeatured;

  /// No description provided for @librarySpotlight.
  ///
  /// In en, this message translates to:
  /// **'Story spotlight'**
  String get librarySpotlight;

  /// No description provided for @libraryRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get libraryRecommended;

  /// No description provided for @libraryCollections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get libraryCollections;

  /// No description provided for @libraryCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get libraryCategories;

  /// No description provided for @libraryDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get libraryDownloads;

  /// No description provided for @libraryRecordings.
  ///
  /// In en, this message translates to:
  /// **'Audiobooks'**
  String get libraryRecordings;

  /// No description provided for @libraryAll.
  ///
  /// In en, this message translates to:
  /// **'All titles'**
  String get libraryAll;

  /// No description provided for @libraryExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get libraryExplore;

  /// No description provided for @libraryViewAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get libraryViewAll;

  /// No description provided for @libraryIncluded.
  ///
  /// In en, this message translates to:
  /// **'Included offline'**
  String get libraryIncluded;

  /// No description provided for @librarySaved.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get librarySaved;

  /// No description provided for @libraryOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get libraryOnline;

  /// No description provided for @libraryText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get libraryText;

  /// No description provided for @libraryRecording.
  ///
  /// In en, this message translates to:
  /// **'Recorded narration'**
  String get libraryRecording;

  /// No description provided for @libraryPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get libraryPrevious;

  /// No description provided for @libraryNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get libraryNext;

  /// No description provided for @libraryOpen.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get libraryOpen;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your library is waiting'**
  String get libraryEmpty;

  /// No description provided for @libraryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Connect to load titles. Saved editions can be read offline.'**
  String get libraryEmptyHint;

  /// No description provided for @libraryNoDownloads.
  ///
  /// In en, this message translates to:
  /// **'No downloads yet'**
  String get libraryNoDownloads;

  /// No description provided for @libraryNoDownloadsHint.
  ///
  /// In en, this message translates to:
  /// **'Open a title and download its text or audio to keep it here.'**
  String get libraryNoDownloadsHint;

  /// No description provided for @libraryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Some online titles couldn’t be refreshed. Saved books are still available.'**
  String get libraryUnavailable;

  /// No description provided for @libraryLoading.
  ///
  /// In en, this message translates to:
  /// **'Looking up titles…'**
  String get libraryLoading;

  /// No description provided for @libraryStorageError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t access local storage. Check available space and retry.'**
  String get libraryStorageError;

  /// No description provided for @libraryAbout.
  ///
  /// In en, this message translates to:
  /// **'About this edition'**
  String get libraryAbout;

  /// No description provided for @libraryCredits.
  ///
  /// In en, this message translates to:
  /// **'Rights & licenses'**
  String get libraryCredits;

  /// No description provided for @libraryDownloadPersian.
  ///
  /// In en, this message translates to:
  /// **'Download Persian edition'**
  String get libraryDownloadPersian;

  /// No description provided for @libraryTranslationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load the matching Persian edition. English is still available.'**
  String get libraryTranslationFailed;

  /// No description provided for @libraryNoTranslation.
  ///
  /// In en, this message translates to:
  /// **'This edition has no paired translation. Tap English words for Persian meanings.'**
  String get libraryNoTranslation;

  /// No description provided for @libraryTranslatedBy.
  ///
  /// In en, this message translates to:
  /// **'Translated by {name}'**
  String libraryTranslatedBy(String name);

  /// No description provided for @libraryIllustratedBy.
  ///
  /// In en, this message translates to:
  /// **'Illustrated by {name}'**
  String libraryIllustratedBy(String name);

  /// No description provided for @libraryNarratedBy.
  ///
  /// In en, this message translates to:
  /// **'Read by {name}'**
  String libraryNarratedBy(String name);

  /// No description provided for @librarySections.
  ///
  /// In en, this message translates to:
  /// **'Sections'**
  String get librarySections;

  /// No description provided for @librarySection.
  ///
  /// In en, this message translates to:
  /// **'Section {number}'**
  String librarySection(int number);

  /// No description provided for @libraryChapterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters'**
  String libraryChapterCount(int count);

  /// No description provided for @libraryReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get libraryReading;

  /// No description provided for @libraryListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get libraryListening;

  /// No description provided for @libraryDownloadNote.
  ///
  /// In en, this message translates to:
  /// **'Reading or listening saves the text on this device.'**
  String get libraryDownloadNote;

  /// No description provided for @libraryRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this download?'**
  String get libraryRemoveTitle;

  /// No description provided for @libraryRemoveAll.
  ///
  /// In en, this message translates to:
  /// **'Remove all downloads'**
  String get libraryRemoveAll;

  /// No description provided for @libraryRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'Only downloaded text and audio will be removed. Your vocabulary, bookmarks and progress will stay.'**
  String get libraryRemoveHint;

  /// No description provided for @libraryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get libraryRemove;

  /// No description provided for @libraryCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get libraryCancel;

  /// No description provided for @libraryCancelled.
  ///
  /// In en, this message translates to:
  /// **'Download cancelled'**
  String get libraryCancelled;

  /// No description provided for @libraryCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get libraryCancelling;

  /// No description provided for @librarySavedWord.
  ///
  /// In en, this message translates to:
  /// **'Saved to vocabulary'**
  String get librarySavedWord;

  /// No description provided for @librarySaveWord.
  ///
  /// In en, this message translates to:
  /// **'Save to vocabulary'**
  String get librarySaveWord;

  /// No description provided for @librarySettings.
  ///
  /// In en, this message translates to:
  /// **'Voices & reading'**
  String get librarySettings;

  /// No description provided for @librarySettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Reading style, text size and narration'**
  String get librarySettingsHint;

  /// No description provided for @libraryStyle.
  ///
  /// In en, this message translates to:
  /// **'Reading style'**
  String get libraryStyle;

  /// No description provided for @libraryMatchWorld.
  ///
  /// In en, this message translates to:
  /// **'Match my world'**
  String get libraryMatchWorld;

  /// No description provided for @libraryKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get libraryKids;

  /// No description provided for @libraryTeen.
  ///
  /// In en, this message translates to:
  /// **'Teen'**
  String get libraryTeen;

  /// No description provided for @libraryClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get libraryClassic;

  /// No description provided for @libraryLineHeight.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get libraryLineHeight;

  /// No description provided for @libraryHighlight.
  ///
  /// In en, this message translates to:
  /// **'Highlight new words'**
  String get libraryHighlight;

  /// No description provided for @libraryReadingMode.
  ///
  /// In en, this message translates to:
  /// **'Reading language'**
  String get libraryReadingMode;

  /// No description provided for @libraryEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get libraryEnglish;

  /// No description provided for @libraryPersian.
  ///
  /// In en, this message translates to:
  /// **'Persian'**
  String get libraryPersian;

  /// No description provided for @libraryBilingual.
  ///
  /// In en, this message translates to:
  /// **'Bilingual'**
  String get libraryBilingual;

  /// No description provided for @libraryNarration.
  ///
  /// In en, this message translates to:
  /// **'Narration'**
  String get libraryNarration;

  /// No description provided for @libraryVoices.
  ///
  /// In en, this message translates to:
  /// **'Device voices'**
  String get libraryVoices;

  /// No description provided for @librarySystemVoice.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get librarySystemVoice;

  /// No description provided for @libraryPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get libraryPreview;

  /// No description provided for @libraryRefreshVoices.
  ///
  /// In en, this message translates to:
  /// **'Refresh voices'**
  String get libraryRefreshVoices;

  /// No description provided for @libraryVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an installed voice and accent for each language.'**
  String get libraryVoiceHint;

  /// No description provided for @libraryVoiceMissing.
  ///
  /// In en, this message translates to:
  /// **'No compatible voice found. Check the installed voices in settings.'**
  String get libraryVoiceMissing;

  /// No description provided for @libraryVoiceRemoved.
  ///
  /// In en, this message translates to:
  /// **'Your saved voice is no longer available. Choose another voice.'**
  String get libraryVoiceRemoved;

  /// No description provided for @libraryVoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Speech couldn’t start. Check your voice settings and connection.'**
  String get libraryVoiceFailed;

  /// No description provided for @libraryDisabled.
  ///
  /// In en, this message translates to:
  /// **'Turn on pronunciation in Settings to use device voices.'**
  String get libraryDisabled;

  /// No description provided for @voicePacks.
  ///
  /// In en, this message translates to:
  /// **'Offline voice packs'**
  String get voicePacks;

  /// No description provided for @voicePackHint.
  ///
  /// In en, this message translates to:
  /// **'Optional English and Persian voices. Download once to listen offline. Data charges may apply.'**
  String get voicePackHint;

  /// No description provided for @voicePauseDownload.
  ///
  /// In en, this message translates to:
  /// **'Pause download'**
  String get voicePauseDownload;

  /// No description provided for @voiceDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard partial download'**
  String get voiceDiscard;

  /// No description provided for @voiceOnDisk.
  ///
  /// In en, this message translates to:
  /// **'on disk'**
  String get voiceOnDisk;

  /// No description provided for @voicePackFailed.
  ///
  /// In en, this message translates to:
  /// **'The voice pack could not be verified. Check the files and retry.'**
  String get voicePackFailed;

  /// No description provided for @voiceResume.
  ///
  /// In en, this message translates to:
  /// **'Resume installation'**
  String get voiceResume;

  /// No description provided for @voiceInstall.
  ///
  /// In en, this message translates to:
  /// **'Install voice pack'**
  String get voiceInstall;

  /// No description provided for @voiceCache.
  ///
  /// In en, this message translates to:
  /// **'Narration cache'**
  String get voiceCache;

  /// No description provided for @voiceClear.
  ///
  /// In en, this message translates to:
  /// **'Clear generated audio'**
  String get voiceClear;

  /// No description provided for @voiceCacheOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get voiceCacheOff;

  /// No description provided for @voiceAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get voiceAuto;

  /// No description provided for @voiceNarrators.
  ///
  /// In en, this message translates to:
  /// **'Narrators'**
  String get voiceNarrators;

  /// No description provided for @librarySampleEn.
  ///
  /// In en, this message translates to:
  /// **'Open the small blue box.'**
  String get librarySampleEn;

  /// No description provided for @librarySampleFa.
  ///
  /// In en, this message translates to:
  /// **'جعبهٔ آبیِ کوچک را باز کن.'**
  String get librarySampleFa;

  /// No description provided for @libraryPitch.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get libraryPitch;

  /// No description provided for @libraryGap.
  ///
  /// In en, this message translates to:
  /// **'Pause between languages'**
  String get libraryGap;

  /// No description provided for @libraryDualVoice.
  ///
  /// In en, this message translates to:
  /// **'English, then Persian'**
  String get libraryDualVoice;

  /// No description provided for @libraryPersianFirst.
  ///
  /// In en, this message translates to:
  /// **'Persian, then English'**
  String get libraryPersianFirst;

  /// No description provided for @libraryVoiceOrder.
  ///
  /// In en, this message translates to:
  /// **'Bilingual narration'**
  String get libraryVoiceOrder;

  /// No description provided for @librarySentenceGap.
  ///
  /// In en, this message translates to:
  /// **'Pause between sentences'**
  String get librarySentenceGap;

  /// No description provided for @libraryEnglishUnavailable.
  ///
  /// In en, this message translates to:
  /// **'English audio is currently unavailable'**
  String get libraryEnglishUnavailable;

  /// No description provided for @libraryPersianUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Persian audio is currently unavailable'**
  String get libraryPersianUnavailable;

  /// No description provided for @libraryPairUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The sentences in this section don’t match one to one. Playing English only.'**
  String get libraryPairUnavailable;

  /// No description provided for @libraryRepeatPart.
  ///
  /// In en, this message translates to:
  /// **'Repeat this section'**
  String get libraryRepeatPart;

  /// No description provided for @libraryRepeatSentence.
  ///
  /// In en, this message translates to:
  /// **'Repeat this sentence'**
  String get libraryRepeatSentence;

  /// No description provided for @libraryOfflineVoices.
  ///
  /// In en, this message translates to:
  /// **'Only installed offline voices are shown. Language support depends on your speech engine.'**
  String get libraryOfflineVoices;

  /// No description provided for @libraryGapHint.
  ///
  /// In en, this message translates to:
  /// **'In bilingual mode, play each sentence and its translation in the chosen order.'**
  String get libraryGapHint;

  /// No description provided for @libraryPlayer.
  ///
  /// In en, this message translates to:
  /// **'Now playing'**
  String get libraryPlayer;

  /// No description provided for @libraryPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get libraryPlay;

  /// No description provided for @libraryPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get libraryPause;

  /// No description provided for @libraryExpand.
  ///
  /// In en, this message translates to:
  /// **'Open full player'**
  String get libraryExpand;

  /// No description provided for @libraryCollapse.
  ///
  /// In en, this message translates to:
  /// **'Minimize player'**
  String get libraryCollapse;

  /// No description provided for @libraryClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get libraryClose;

  /// No description provided for @libraryRewind.
  ///
  /// In en, this message translates to:
  /// **'Back 15 seconds'**
  String get libraryRewind;

  /// No description provided for @libraryForward.
  ///
  /// In en, this message translates to:
  /// **'Forward 15 seconds'**
  String get libraryForward;

  /// No description provided for @libraryNextSentence.
  ///
  /// In en, this message translates to:
  /// **'Next sentence'**
  String get libraryNextSentence;

  /// No description provided for @libraryPreviousSentence.
  ///
  /// In en, this message translates to:
  /// **'Previous sentence'**
  String get libraryPreviousSentence;

  /// No description provided for @librarySeek.
  ///
  /// In en, this message translates to:
  /// **'Playback position'**
  String get librarySeek;

  /// No description provided for @librarySentence.
  ///
  /// In en, this message translates to:
  /// **'Sentence {number}'**
  String librarySentence(int number);

  /// No description provided for @libraryBuffering.
  ///
  /// In en, this message translates to:
  /// **'Buffering…'**
  String get libraryBuffering;

  /// No description provided for @libraryPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing audio…'**
  String get libraryPreparing;

  /// No description provided for @libraryFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get libraryFinished;

  /// No description provided for @libraryWellDone.
  ///
  /// In en, this message translates to:
  /// **'Great reading!'**
  String get libraryWellDone;

  /// No description provided for @libraryTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get libraryTimer;

  /// No description provided for @libraryEndPart.
  ///
  /// In en, this message translates to:
  /// **'End of this section or chapter'**
  String get libraryEndPart;

  /// No description provided for @libraryMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String libraryMinutes(int count);

  /// No description provided for @libraryStopTimer.
  ///
  /// In en, this message translates to:
  /// **'Turn off timer'**
  String get libraryStopTimer;

  /// No description provided for @libraryBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get libraryBookmarks;

  /// No description provided for @libraryNewBookmark.
  ///
  /// In en, this message translates to:
  /// **'Add bookmark'**
  String get libraryNewBookmark;

  /// No description provided for @libraryBookmarkAdded.
  ///
  /// In en, this message translates to:
  /// **'Bookmark added'**
  String get libraryBookmarkAdded;

  /// No description provided for @libraryNoBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks for this title yet.'**
  String get libraryNoBookmarks;

  /// No description provided for @libraryDeleteBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get libraryDeleteBookmark;

  /// No description provided for @libraryWordHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a word for its meaning and pronunciation.'**
  String get libraryWordHint;

  /// No description provided for @libraryFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow narration'**
  String get libraryFollow;

  /// No description provided for @libraryUnavailableItem.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open this edition. Refresh the library or download it again.'**
  String get libraryUnavailableItem;

  /// No description provided for @libraryDownloadText.
  ///
  /// In en, this message translates to:
  /// **'Download text'**
  String get libraryDownloadText;

  /// No description provided for @libraryReadAlong.
  ///
  /// In en, this message translates to:
  /// **'Read along'**
  String get libraryReadAlong;

  /// No description provided for @libraryAudioError.
  ///
  /// In en, this message translates to:
  /// **'The recording is unavailable or doesn’t match this text. Try a device voice.'**
  String get libraryAudioError;

  /// No description provided for @libraryOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening lines'**
  String get libraryOpening;

  /// No description provided for @libraryToStart.
  ///
  /// In en, this message translates to:
  /// **'Back to the beginning'**
  String get libraryToStart;

  /// No description provided for @libraryRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t remove the files. Try again.'**
  String get libraryRemoveFailed;

  /// No description provided for @libraryPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get libraryPaused;

  /// No description provided for @libraryNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get libraryNature;

  /// No description provided for @libraryEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday English'**
  String get libraryEveryday;

  /// No description provided for @libraryLives.
  ///
  /// In en, this message translates to:
  /// **'Life stories'**
  String get libraryLives;

  /// No description provided for @libraryFolktales.
  ///
  /// In en, this message translates to:
  /// **'Folktales'**
  String get libraryFolktales;

  /// No description provided for @libraryIllustrated.
  ///
  /// In en, this message translates to:
  /// **'Picture books'**
  String get libraryIllustrated;

  /// No description provided for @libraryLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String libraryLevel(int number);

  /// No description provided for @libraryEdited.
  ///
  /// In en, this message translates to:
  /// **'The narration uses the original section recordings with non-speech margins trimmed for this edition. Text and illustrations are displayed in a new layout.'**
  String get libraryEdited;

  /// No description provided for @libraryLayoutNote.
  ///
  /// In en, this message translates to:
  /// **'Text and illustrations are displayed in a new layout.'**
  String get libraryLayoutNote;

  /// No description provided for @libraryVoiceOnly.
  ///
  /// In en, this message translates to:
  /// **'Device narration'**
  String get libraryVoiceOnly;

  /// No description provided for @libraryFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish reading'**
  String get libraryFinish;

  /// No description provided for @libraryOfflineAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio saved'**
  String get libraryOfflineAudio;

  /// No description provided for @libraryMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get libraryMore;

  /// No description provided for @libraryLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get libraryLess;

  /// No description provided for @onboardingStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepOf(int current, int total);

  /// No description provided for @onboardingStepLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get onboardingStepLanguage;

  /// No description provided for @onboardingStepWorld.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get onboardingStepWorld;

  /// No description provided for @onboardingStepHero.
  ///
  /// In en, this message translates to:
  /// **'Hero'**
  String get onboardingStepHero;

  /// No description provided for @onboardingStepLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get onboardingStepLevel;

  /// No description provided for @onboardingStepAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get onboardingStepAccount;

  /// No description provided for @onboardingSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t save your choices. Please try again.'**
  String get onboardingSaveError;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @onboardingComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get onboardingComingSoon;

  /// No description provided for @onboardingFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get onboardingFree;

  /// No description provided for @onboardingReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get onboardingReady;

  /// No description provided for @onboardingLanguageEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Welcome, traveller'**
  String get onboardingLanguageEyebrow;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn English through play'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your first course. Each quest teaches new words.'**
  String get onboardingLanguageSubtitle;

  /// No description provided for @onboardingNativeLabel.
  ///
  /// In en, this message translates to:
  /// **'I speak'**
  String get onboardingNativeLabel;

  /// No description provided for @onboardingNativeHint.
  ///
  /// In en, this message translates to:
  /// **'Your mother tongue'**
  String get onboardingNativeHint;

  /// No description provided for @onboardingLearningLabel.
  ///
  /// In en, this message translates to:
  /// **'I want to learn'**
  String get onboardingLearningLabel;

  /// No description provided for @onboardingLearningHint.
  ///
  /// In en, this message translates to:
  /// **'Your learning adventure'**
  String get onboardingLearningHint;

  /// No description provided for @onboardingLanguageReady.
  ///
  /// In en, this message translates to:
  /// **'Great choice! Persian to English is our first fully crafted path.'**
  String get onboardingLanguageReady;

  /// No description provided for @onboardingLanguageMoreSoon.
  ///
  /// In en, this message translates to:
  /// **'Persian to English works offline. More courses are coming soon.'**
  String get onboardingLanguageMoreSoon;

  /// No description provided for @onboardingSelectBothHint.
  ///
  /// In en, this message translates to:
  /// **'Select both languages to continue'**
  String get onboardingSelectBothHint;

  /// No description provided for @onboardingWorldEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get onboardingWorldEyebrow;

  /// No description provided for @onboardingWorldTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your world'**
  String get onboardingWorldTitle;

  /// No description provided for @onboardingWorldSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Both worlds teach the same English lessons. Switch anytime in Settings.'**
  String get onboardingWorldSubtitle;

  /// No description provided for @onboardingWorldAdultTag.
  ///
  /// In en, this message translates to:
  /// **'Teens and adults'**
  String get onboardingWorldAdultTag;

  /// No description provided for @onboardingWorldAdultTitle.
  ///
  /// In en, this message translates to:
  /// **'Knight’s Citadel'**
  String get onboardingWorldAdultTitle;

  /// No description provided for @onboardingWorldAdultDescription.
  ///
  /// In en, this message translates to:
  /// **'Win word battles and earn gear for your hero.'**
  String get onboardingWorldAdultDescription;

  /// No description provided for @onboardingWorldAdultFeature1.
  ///
  /// In en, this message translates to:
  /// **'Tactical RPG progression'**
  String get onboardingWorldAdultFeature1;

  /// No description provided for @onboardingWorldAdultFeature2.
  ///
  /// In en, this message translates to:
  /// **'Full hero armory'**
  String get onboardingWorldAdultFeature2;

  /// No description provided for @onboardingWorldAdultFeature3.
  ///
  /// In en, this message translates to:
  /// **'Epic illustrated stories'**
  String get onboardingWorldAdultFeature3;

  /// No description provided for @onboardingWorldChildTag.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get onboardingWorldChildTag;

  /// No description provided for @onboardingWorldChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Animal Kingdom'**
  String get onboardingWorldChildTitle;

  /// No description provided for @onboardingWorldChildDescription.
  ///
  /// In en, this message translates to:
  /// **'Play word games and dress up your animal friend.'**
  String get onboardingWorldChildDescription;

  /// No description provided for @onboardingWorldChildFeature1.
  ///
  /// In en, this message translates to:
  /// **'Playful learning games'**
  String get onboardingWorldChildFeature1;

  /// No description provided for @onboardingWorldChildFeature2.
  ///
  /// In en, this message translates to:
  /// **'Cuddly companions'**
  String get onboardingWorldChildFeature2;

  /// No description provided for @onboardingWorldChildFeature3.
  ///
  /// In en, this message translates to:
  /// **'Gentle illustrated tales'**
  String get onboardingWorldChildFeature3;

  /// No description provided for @onboardingWorldSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get onboardingWorldSelected;

  /// No description provided for @onboardingWorldChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose this world'**
  String get onboardingWorldChoose;

  /// No description provided for @onboardingWorldSwitchLater.
  ///
  /// In en, this message translates to:
  /// **'You can switch worlds anytime in Settings.'**
  String get onboardingWorldSwitchLater;

  /// No description provided for @onboardingSelectWorldHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a world to continue'**
  String get onboardingSelectWorldHint;

  /// No description provided for @onboardingHeroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your legend starts here'**
  String get onboardingHeroEyebrow;

  /// No description provided for @onboardingHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your companion'**
  String get onboardingHeroTitle;

  /// No description provided for @onboardingHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick one of eight for free and give them a name.'**
  String get onboardingHeroSubtitle;

  /// No description provided for @onboardingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get onboardingNameLabel;

  /// No description provided for @onboardingNameHint.
  ///
  /// In en, this message translates to:
  /// **'2 to 20 characters'**
  String get onboardingNameHint;

  /// No description provided for @onboardingNameIdea.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get onboardingNameIdea;

  /// No description provided for @onboardingNameError.
  ///
  /// In en, this message translates to:
  /// **'Use 2 to 20 characters.'**
  String get onboardingNameError;

  /// No description provided for @onboardingChooseCharacter.
  ///
  /// In en, this message translates to:
  /// **'Choose your character'**
  String get onboardingChooseCharacter;

  /// No description provided for @onboardingCharacterFreeNote.
  ///
  /// In en, this message translates to:
  /// **'All 8 characters are free. Only outfits and gear are purchasable in the Armory.'**
  String get onboardingCharacterFreeNote;

  /// No description provided for @onboardingSelectedCharacter.
  ///
  /// In en, this message translates to:
  /// **'Your companion'**
  String get onboardingSelectedCharacter;

  /// No description provided for @onboardingContinueAs.
  ///
  /// In en, this message translates to:
  /// **'Continue as {name}'**
  String onboardingContinueAs(String name);

  /// No description provided for @onboardingNameRequiredHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a name and choose a character'**
  String get onboardingNameRequiredHint;

  /// No description provided for @onboardingPlacementEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Tailored to your level'**
  String get onboardingPlacementEyebrow;

  /// No description provided for @onboardingPlacementTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your starting level'**
  String get onboardingPlacementTitle;

  /// No description provided for @onboardingPlacementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answer up to 10 questions to find your English level, from A1 to C1. It takes about 3 minutes.'**
  String get onboardingPlacementSubtitle;

  /// No description provided for @onboardingPlacementBullet1.
  ///
  /// In en, this message translates to:
  /// **'10 adaptive questions across A1–C1'**
  String get onboardingPlacementBullet1;

  /// No description provided for @onboardingPlacementBullet2.
  ///
  /// In en, this message translates to:
  /// **'Takes about 3 minutes'**
  String get onboardingPlacementBullet2;

  /// No description provided for @onboardingPlacementBullet3.
  ///
  /// In en, this message translates to:
  /// **'Personalizes your starting level'**
  String get onboardingPlacementBullet3;

  /// No description provided for @onboardingPlacementStart.
  ///
  /// In en, this message translates to:
  /// **'Start placement exam'**
  String get onboardingPlacementStart;

  /// No description provided for @onboardingPlacementSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip and start at A1'**
  String get onboardingPlacementSkip;

  /// No description provided for @onboardingPlacementSkipNote.
  ///
  /// In en, this message translates to:
  /// **'You can take the test again in Settings.'**
  String get onboardingPlacementSkipNote;

  /// No description provided for @onboardingPlacementDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your level is ready'**
  String get onboardingPlacementDoneTitle;

  /// No description provided for @onboardingPlacementDoneSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We’ll start your journey at {level} and unlock harder words as you grow.'**
  String onboardingPlacementDoneSubtitle(String level);

  /// No description provided for @onboardingPlacementCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current level'**
  String get onboardingPlacementCurrent;

  /// No description provided for @onboardingAccountEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get onboardingAccountEyebrow;

  /// No description provided for @onboardingAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your legend in the cloud'**
  String get onboardingAccountTitle;

  /// No description provided for @onboardingAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync your progress across devices, or play offline as a guest.'**
  String get onboardingAccountSubtitle;

  /// No description provided for @onboardingAccountBenefit1Title.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get onboardingAccountBenefit1Title;

  /// No description provided for @onboardingAccountBenefit1Body.
  ///
  /// In en, this message translates to:
  /// **'Never lose your XP, stars or wardrobe.'**
  String get onboardingAccountBenefit1Body;

  /// No description provided for @onboardingAccountBenefit2Title.
  ///
  /// In en, this message translates to:
  /// **'Play anywhere'**
  String get onboardingAccountBenefit2Title;

  /// No description provided for @onboardingAccountBenefit2Body.
  ///
  /// In en, this message translates to:
  /// **'Continue on phone, tablet or web.'**
  String get onboardingAccountBenefit2Body;

  /// No description provided for @onboardingAccountBenefit3Title.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get onboardingAccountBenefit3Title;

  /// No description provided for @onboardingAccountBenefit3Body.
  ///
  /// In en, this message translates to:
  /// **'Guest progress stays on this device.'**
  String get onboardingAccountBenefit3Body;

  /// No description provided for @onboardingAccountCreate.
  ///
  /// In en, this message translates to:
  /// **'Create free account'**
  String get onboardingAccountCreate;

  /// No description provided for @onboardingAccountSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get onboardingAccountSignIn;

  /// No description provided for @onboardingAccountSkip.
  ///
  /// In en, this message translates to:
  /// **'Play as a guest'**
  String get onboardingAccountSkip;

  /// No description provided for @onboardingAccountGuestNote.
  ///
  /// In en, this message translates to:
  /// **'Guest progress stays on this device. Sign in later from your profile.'**
  String get onboardingAccountGuestNote;

  /// No description provided for @placementExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Placement exam'**
  String get placementExamTitle;

  /// No description provided for @placementQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String placementQuestionOf(int current, int total);

  /// No description provided for @placementQuestionPrompt.
  ///
  /// In en, this message translates to:
  /// **'What does this word mean?'**
  String get placementQuestionPrompt;

  /// No description provided for @placementResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Your level: {level}'**
  String placementResultTitle(String level);

  /// No description provided for @placementResultScore.
  ///
  /// In en, this message translates to:
  /// **'You answered {correct} of {total} correctly.'**
  String placementResultScore(int correct, int total);

  /// No description provided for @placementPreviousTitle.
  ///
  /// In en, this message translates to:
  /// **'Earlier levels ({levels})'**
  String placementPreviousTitle(String levels);

  /// No description provided for @placementPreviousBody.
  ///
  /// In en, this message translates to:
  /// **'There are {count} words in {levels}. If you already know them, mark them as Learned so we focus on {level}+ words.'**
  String placementPreviousBody(int count, String levels, String level);

  /// No description provided for @placementMarkKnown.
  ///
  /// In en, this message translates to:
  /// **'I know {levels} words — mark as learned'**
  String placementMarkKnown(String levels);

  /// No description provided for @placementMarkedKnown.
  ///
  /// In en, this message translates to:
  /// **'Marked as learned ✓'**
  String get placementMarkedKnown;

  /// No description provided for @placementKeepPrevious.
  ///
  /// In en, this message translates to:
  /// **'Keep {levels} words for review'**
  String placementKeepPrevious(String levels);

  /// No description provided for @placementStartA1.
  ///
  /// In en, this message translates to:
  /// **'Start learning at A1'**
  String get placementStartA1;

  /// No description provided for @parentalGateSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent sign-in required'**
  String get parentalGateSignInTitle;

  /// No description provided for @parentalGateSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A parent must sign in with their account password to switch from Kid mode to Adult mode.'**
  String get parentalGateSignInSubtitle;

  /// No description provided for @parentalGateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent confirmation'**
  String get parentalGateConfirmTitle;

  /// No description provided for @parentalGateConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account password to switch to Adult mode.'**
  String get parentalGateConfirmSubtitle;

  /// No description provided for @parentalGateConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get parentalGateConfirmAction;

  /// No description provided for @parentalGateIncorrectPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password. Try again.'**
  String get parentalGateIncorrectPassword;

  /// No description provided for @parentalGateVerifyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify your password. Check your connection and try again.'**
  String get parentalGateVerifyFailed;

  /// No description provided for @parentalGateSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again to continue.'**
  String get parentalGateSessionExpired;

  /// No description provided for @homeBackdrops.
  ///
  /// In en, this message translates to:
  /// **'Home scenery'**
  String get homeBackdrops;

  /// No description provided for @homeReachIsland.
  ///
  /// In en, this message translates to:
  /// **'Reach this island to unlock'**
  String get homeReachIsland;

  /// No description provided for @homeTerrace.
  ///
  /// In en, this message translates to:
  /// **'Lightkeeper’s Terrace'**
  String get homeTerrace;

  /// No description provided for @homeSaffron.
  ///
  /// In en, this message translates to:
  /// **'Saffron Court'**
  String get homeSaffron;

  /// No description provided for @homeSkydock.
  ///
  /// In en, this message translates to:
  /// **'Cloud Atlas'**
  String get homeSkydock;

  /// No description provided for @homeButtonberry.
  ///
  /// In en, this message translates to:
  /// **'Buttonberry Garden'**
  String get homeButtonberry;

  /// No description provided for @homeFirefly.
  ///
  /// In en, this message translates to:
  /// **'Firefly Picnic'**
  String get homeFirefly;

  /// No description provided for @homeSnowbell.
  ///
  /// In en, this message translates to:
  /// **'Snowbell Station'**
  String get homeSnowbell;

  /// No description provided for @homeTalkHero.
  ///
  /// In en, this message translates to:
  /// **'Tap your hero to talk'**
  String get homeTalkHero;

  /// No description provided for @homeTalkBuddy.
  ///
  /// In en, this message translates to:
  /// **'Tap your buddy to talk'**
  String get homeTalkBuddy;

  /// No description provided for @homeWordsDue.
  ///
  /// In en, this message translates to:
  /// **'{count} words to review'**
  String homeWordsDue(int count);

  /// No description provided for @homeUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade · {coins}'**
  String homeUpgrade(int coins);

  /// No description provided for @homeLevelUp.
  ///
  /// In en, this message translates to:
  /// **'Level up! I feel stronger already!'**
  String get homeLevelUp;

  /// No description provided for @openPlayBox.
  ///
  /// In en, this message translates to:
  /// **'Open Play Box'**
  String get openPlayBox;

  /// No description provided for @openArmory.
  ///
  /// In en, this message translates to:
  /// **'Customize Hero'**
  String get openArmory;

  /// No description provided for @lookHart.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Glen'**
  String get lookHart;

  /// No description provided for @lookWeaponHart.
  ///
  /// In en, this message translates to:
  /// **'Briar Lance'**
  String get lookWeaponHart;

  /// No description provided for @lookOutfitHart.
  ///
  /// In en, this message translates to:
  /// **'Oakleaf Mail'**
  String get lookOutfitHart;

  /// No description provided for @lookHatHart.
  ///
  /// In en, this message translates to:
  /// **'Stag Antlers'**
  String get lookHatHart;

  /// No description provided for @lookOffhandHart.
  ///
  /// In en, this message translates to:
  /// **'Heartwood Guard'**
  String get lookOffhandHart;

  /// No description provided for @lookBackHart.
  ///
  /// In en, this message translates to:
  /// **'Fern Mantle'**
  String get lookBackHart;

  /// No description provided for @lookGarnet.
  ///
  /// In en, this message translates to:
  /// **'Banquet Marshal'**
  String get lookGarnet;

  /// No description provided for @lookWeaponGarnet.
  ///
  /// In en, this message translates to:
  /// **'Garnet Rapier'**
  String get lookWeaponGarnet;

  /// No description provided for @lookOutfitGarnet.
  ///
  /// In en, this message translates to:
  /// **'Feast Doublet'**
  String get lookOutfitGarnet;

  /// No description provided for @lookHatGarnet.
  ///
  /// In en, this message translates to:
  /// **'Pomegranate Wreath'**
  String get lookHatGarnet;

  /// No description provided for @lookOffhandGarnet.
  ///
  /// In en, this message translates to:
  /// **'Gilded Platter'**
  String get lookOffhandGarnet;

  /// No description provided for @lookBackGarnet.
  ///
  /// In en, this message translates to:
  /// **'Silk Banners'**
  String get lookBackGarnet;

  /// No description provided for @lookOrchid.
  ///
  /// In en, this message translates to:
  /// **'Orchid Alchemist'**
  String get lookOrchid;

  /// No description provided for @lookWeaponOrchid.
  ///
  /// In en, this message translates to:
  /// **'Bloom Scepter'**
  String get lookWeaponOrchid;

  /// No description provided for @lookOutfitOrchid.
  ///
  /// In en, this message translates to:
  /// **'Vine Wrap'**
  String get lookOutfitOrchid;

  /// No description provided for @lookHatOrchid.
  ///
  /// In en, this message translates to:
  /// **'Orchid Turban'**
  String get lookHatOrchid;

  /// No description provided for @lookOffhandOrchid.
  ///
  /// In en, this message translates to:
  /// **'Dew Flask'**
  String get lookOffhandOrchid;

  /// No description provided for @lookBackOrchid.
  ///
  /// In en, this message translates to:
  /// **'Jewel Beetle Wings'**
  String get lookBackOrchid;

  /// No description provided for @lookTriton.
  ///
  /// In en, this message translates to:
  /// **'Reef Sovereign'**
  String get lookTriton;

  /// No description provided for @lookWeaponTriton.
  ///
  /// In en, this message translates to:
  /// **'Tidal Trident'**
  String get lookWeaponTriton;

  /// No description provided for @lookOutfitTriton.
  ///
  /// In en, this message translates to:
  /// **'Pearl Scale Coat'**
  String get lookOutfitTriton;

  /// No description provided for @lookHatTriton.
  ///
  /// In en, this message translates to:
  /// **'Coral Diadem'**
  String get lookHatTriton;

  /// No description provided for @lookOffhandTriton.
  ///
  /// In en, this message translates to:
  /// **'Opal Shell'**
  String get lookOffhandTriton;

  /// No description provided for @lookBackTriton.
  ///
  /// In en, this message translates to:
  /// **'Manta Fins'**
  String get lookBackTriton;

  /// No description provided for @lookMaple.
  ///
  /// In en, this message translates to:
  /// **'Lantern Watch'**
  String get lookMaple;

  /// No description provided for @lookWeaponMaple.
  ///
  /// In en, this message translates to:
  /// **'Beacon Glaive'**
  String get lookWeaponMaple;

  /// No description provided for @lookOutfitMaple.
  ///
  /// In en, this message translates to:
  /// **'Maple Haori'**
  String get lookOutfitMaple;

  /// No description provided for @lookHatMaple.
  ///
  /// In en, this message translates to:
  /// **'Festival Fox Mask'**
  String get lookHatMaple;

  /// No description provided for @lookOffhandMaple.
  ///
  /// In en, this message translates to:
  /// **'Autumn Fan'**
  String get lookOffhandMaple;

  /// No description provided for @lookBackMaple.
  ///
  /// In en, this message translates to:
  /// **'Crane Feathers'**
  String get lookBackMaple;

  /// No description provided for @lookDaisy.
  ///
  /// In en, this message translates to:
  /// **'Daisy Gardener'**
  String get lookDaisy;

  /// No description provided for @lookKidToyDaisy.
  ///
  /// In en, this message translates to:
  /// **'Sprout Spade'**
  String get lookKidToyDaisy;

  /// No description provided for @lookKidOutfitDaisy.
  ///
  /// In en, this message translates to:
  /// **'Garden Dungarees'**
  String get lookKidOutfitDaisy;

  /// No description provided for @lookKidHatDaisy.
  ///
  /// In en, this message translates to:
  /// **'Straw Bonnet'**
  String get lookKidHatDaisy;

  /// No description provided for @lookKidPocketDaisy.
  ///
  /// In en, this message translates to:
  /// **'Watering Can'**
  String get lookKidPocketDaisy;

  /// No description provided for @lookKidBackDaisy.
  ///
  /// In en, this message translates to:
  /// **'Clover Wings'**
  String get lookKidBackDaisy;

  /// No description provided for @lookSundae.
  ///
  /// In en, this message translates to:
  /// **'Sundae Chef'**
  String get lookSundae;

  /// No description provided for @lookKidToySundae.
  ///
  /// In en, this message translates to:
  /// **'Ribbon Whisk'**
  String get lookKidToySundae;

  /// No description provided for @lookKidOutfitSundae.
  ///
  /// In en, this message translates to:
  /// **'Icing Apron'**
  String get lookKidOutfitSundae;

  /// No description provided for @lookKidHatSundae.
  ///
  /// In en, this message translates to:
  /// **'Meringue Toque'**
  String get lookKidHatSundae;

  /// No description provided for @lookKidPocketSundae.
  ///
  /// In en, this message translates to:
  /// **'Cherry Cupcake'**
  String get lookKidPocketSundae;

  /// No description provided for @lookKidBackSundae.
  ///
  /// In en, this message translates to:
  /// **'Wafer Hearts'**
  String get lookKidBackSundae;

  /// No description provided for @lookPuddle.
  ///
  /// In en, this message translates to:
  /// **'Puddle Jumper'**
  String get lookPuddle;

  /// No description provided for @lookKidToyPuddle.
  ///
  /// In en, this message translates to:
  /// **'Breezy Pinwheel'**
  String get lookKidToyPuddle;

  /// No description provided for @lookKidOutfitPuddle.
  ///
  /// In en, this message translates to:
  /// **'Rain Slicker'**
  String get lookKidOutfitPuddle;

  /// No description provided for @lookKidHatPuddle.
  ///
  /// In en, this message translates to:
  /// **'Froggy Hat'**
  String get lookKidHatPuddle;

  /// No description provided for @lookKidPocketPuddle.
  ///
  /// In en, this message translates to:
  /// **'Bath Duck'**
  String get lookKidPocketPuddle;

  /// No description provided for @lookKidBackPuddle.
  ///
  /// In en, this message translates to:
  /// **'Rainbow Arch'**
  String get lookKidBackPuddle;

  /// No description provided for @lookDiver.
  ///
  /// In en, this message translates to:
  /// **'Bubble Diver'**
  String get lookDiver;

  /// No description provided for @lookKidToyDiver.
  ///
  /// In en, this message translates to:
  /// **'Bubble Wand'**
  String get lookKidToyDiver;

  /// No description provided for @lookKidOutfitDiver.
  ///
  /// In en, this message translates to:
  /// **'Dive Suit'**
  String get lookKidOutfitDiver;

  /// No description provided for @lookKidHatDiver.
  ///
  /// In en, this message translates to:
  /// **'Splash Goggles'**
  String get lookKidHatDiver;

  /// No description provided for @lookKidPocketDiver.
  ///
  /// In en, this message translates to:
  /// **'Goldfish Bowl'**
  String get lookKidPocketDiver;

  /// No description provided for @lookKidBackDiver.
  ///
  /// In en, this message translates to:
  /// **'Flying Fins'**
  String get lookKidBackDiver;

  /// No description provided for @lookNest.
  ///
  /// In en, this message translates to:
  /// **'Little Homesteader'**
  String get lookNest;

  /// No description provided for @lookKidToyNest.
  ///
  /// In en, this message translates to:
  /// **'Patchwork Kite'**
  String get lookKidToyNest;

  /// No description provided for @lookKidOutfitNest.
  ///
  /// In en, this message translates to:
  /// **'Gingham Pinafore'**
  String get lookKidOutfitNest;

  /// No description provided for @lookKidHatNest.
  ///
  /// In en, this message translates to:
  /// **'Chimney Cap'**
  String get lookKidHatNest;

  /// No description provided for @lookKidPocketNest.
  ///
  /// In en, this message translates to:
  /// **'Birdhouse'**
  String get lookKidPocketNest;

  /// No description provided for @lookKidBackNest.
  ///
  /// In en, this message translates to:
  /// **'Quilt Cape'**
  String get lookKidBackNest;

  /// No description provided for @lookBrocade.
  ///
  /// In en, this message translates to:
  /// **'Peacock Tailor'**
  String get lookBrocade;

  /// No description provided for @lookWeaponBrocade.
  ///
  /// In en, this message translates to:
  /// **'Golden Needle'**
  String get lookWeaponBrocade;

  /// No description provided for @lookOutfitBrocade.
  ///
  /// In en, this message translates to:
  /// **'Brocade Frock'**
  String get lookOutfitBrocade;

  /// No description provided for @lookHatBrocade.
  ///
  /// In en, this message translates to:
  /// **'Plumed Cap'**
  String get lookHatBrocade;

  /// No description provided for @lookOffhandBrocade.
  ///
  /// In en, this message translates to:
  /// **'Silk Spool'**
  String get lookOffhandBrocade;

  /// No description provided for @lookBackBrocade.
  ///
  /// In en, this message translates to:
  /// **'Peacock Train'**
  String get lookBackBrocade;

  /// No description provided for @lookCopper.
  ///
  /// In en, this message translates to:
  /// **'Coppersmith'**
  String get lookCopper;

  /// No description provided for @lookWeaponCopper.
  ///
  /// In en, this message translates to:
  /// **'Kettle Mallet'**
  String get lookWeaponCopper;

  /// No description provided for @lookOutfitCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper Apron'**
  String get lookOutfitCopper;

  /// No description provided for @lookHatCopper.
  ///
  /// In en, this message translates to:
  /// **'Furnace Goggles'**
  String get lookHatCopper;

  /// No description provided for @lookOffhandCopper.
  ///
  /// In en, this message translates to:
  /// **'Coal Scuttle'**
  String get lookOffhandCopper;

  /// No description provided for @lookBackCopper.
  ///
  /// In en, this message translates to:
  /// **'Chimney Pack'**
  String get lookBackCopper;

  /// No description provided for @lookSkipper.
  ///
  /// In en, this message translates to:
  /// **'Channel Captain'**
  String get lookSkipper;

  /// No description provided for @lookWeaponSkipper.
  ///
  /// In en, this message translates to:
  /// **'Wave Cutlass'**
  String get lookWeaponSkipper;

  /// No description provided for @lookOutfitSkipper.
  ///
  /// In en, this message translates to:
  /// **'Captain’s Coat'**
  String get lookOutfitSkipper;

  /// No description provided for @lookHatSkipper.
  ///
  /// In en, this message translates to:
  /// **'Three-corner Hat'**
  String get lookHatSkipper;

  /// No description provided for @lookOffhandSkipper.
  ///
  /// In en, this message translates to:
  /// **'Sea Compass'**
  String get lookOffhandSkipper;

  /// No description provided for @lookBackSkipper.
  ///
  /// In en, this message translates to:
  /// **'Twin Sails'**
  String get lookBackSkipper;

  /// No description provided for @lookDial.
  ///
  /// In en, this message translates to:
  /// **'Hour Keeper'**
  String get lookDial;

  /// No description provided for @lookWeaponDial.
  ///
  /// In en, this message translates to:
  /// **'Key of Hours'**
  String get lookWeaponDial;

  /// No description provided for @lookOutfitDial.
  ///
  /// In en, this message translates to:
  /// **'Clockwork Suit'**
  String get lookOutfitDial;

  /// No description provided for @lookHatDial.
  ///
  /// In en, this message translates to:
  /// **'Brass Top Hat'**
  String get lookHatDial;

  /// No description provided for @lookOffhandDial.
  ///
  /// In en, this message translates to:
  /// **'Pocket Watch'**
  String get lookOffhandDial;

  /// No description provided for @lookBackDial.
  ///
  /// In en, this message translates to:
  /// **'Pendulum Wings'**
  String get lookBackDial;

  /// No description provided for @lookSage.
  ///
  /// In en, this message translates to:
  /// **'Wild Herb Doctor'**
  String get lookSage;

  /// No description provided for @lookWeaponSage.
  ///
  /// In en, this message translates to:
  /// **'Viper Staff'**
  String get lookWeaponSage;

  /// No description provided for @lookOutfitSage.
  ///
  /// In en, this message translates to:
  /// **'Sage Smock'**
  String get lookOutfitSage;

  /// No description provided for @lookHatSage.
  ///
  /// In en, this message translates to:
  /// **'Lavender Hood'**
  String get lookHatSage;

  /// No description provided for @lookOffhandSage.
  ///
  /// In en, this message translates to:
  /// **'Herb Satchel'**
  String get lookOffhandSage;

  /// No description provided for @lookBackSage.
  ///
  /// In en, this message translates to:
  /// **'Foxglove Sprigs'**
  String get lookBackSage;

  /// No description provided for @lookRiveter.
  ///
  /// In en, this message translates to:
  /// **'Dock Engineer'**
  String get lookRiveter;

  /// No description provided for @lookWeaponRiveter.
  ///
  /// In en, this message translates to:
  /// **'Rivet Wrench'**
  String get lookWeaponRiveter;

  /// No description provided for @lookOutfitRiveter.
  ///
  /// In en, this message translates to:
  /// **'Shipyard Harness'**
  String get lookOutfitRiveter;

  /// No description provided for @lookHatRiveter.
  ///
  /// In en, this message translates to:
  /// **'Copper Hard Hat'**
  String get lookHatRiveter;

  /// No description provided for @lookOffhandRiveter.
  ///
  /// In en, this message translates to:
  /// **'Iron Tool Case'**
  String get lookOffhandRiveter;

  /// No description provided for @lookBackRiveter.
  ///
  /// In en, this message translates to:
  /// **'Twin Cranes'**
  String get lookBackRiveter;

  /// No description provided for @lookQuill.
  ///
  /// In en, this message translates to:
  /// **'Royal Scribe'**
  String get lookQuill;

  /// No description provided for @lookWeaponQuill.
  ///
  /// In en, this message translates to:
  /// **'Swan Quill'**
  String get lookWeaponQuill;

  /// No description provided for @lookOutfitQuill.
  ///
  /// In en, this message translates to:
  /// **'Academy Gown'**
  String get lookOutfitQuill;

  /// No description provided for @lookHatQuill.
  ///
  /// In en, this message translates to:
  /// **'Scholar’s Cap'**
  String get lookHatQuill;

  /// No description provided for @lookOffhandQuill.
  ///
  /// In en, this message translates to:
  /// **'Inkbound Codex'**
  String get lookOffhandQuill;

  /// No description provided for @lookBackQuill.
  ///
  /// In en, this message translates to:
  /// **'Parchment Cape'**
  String get lookBackQuill;

  /// No description provided for @lookBalance.
  ///
  /// In en, this message translates to:
  /// **'Lapis Merchant'**
  String get lookBalance;

  /// No description provided for @lookWeaponBalance.
  ///
  /// In en, this message translates to:
  /// **'Guild Scales'**
  String get lookWeaponBalance;

  /// No description provided for @lookOutfitBalance.
  ///
  /// In en, this message translates to:
  /// **'Lapis Kaftan'**
  String get lookOutfitBalance;

  /// No description provided for @lookHatBalance.
  ///
  /// In en, this message translates to:
  /// **'Bazaar Headdress'**
  String get lookHatBalance;

  /// No description provided for @lookOffhandBalance.
  ///
  /// In en, this message translates to:
  /// **'Guild Seal'**
  String get lookOffhandBalance;

  /// No description provided for @lookBackBalance.
  ///
  /// In en, this message translates to:
  /// **'Floating Ingots'**
  String get lookBackBalance;

  /// No description provided for @lookHarp.
  ///
  /// In en, this message translates to:
  /// **'Song Envoy'**
  String get lookHarp;

  /// No description provided for @lookWeaponHarp.
  ///
  /// In en, this message translates to:
  /// **'Chorus Chimes'**
  String get lookWeaponHarp;

  /// No description provided for @lookOutfitHarp.
  ///
  /// In en, this message translates to:
  /// **'Troubadour Vest'**
  String get lookOutfitHarp;

  /// No description provided for @lookHatHarp.
  ///
  /// In en, this message translates to:
  /// **'Velvet Beret'**
  String get lookHatHarp;

  /// No description provided for @lookOffhandHarp.
  ///
  /// In en, this message translates to:
  /// **'Rose Lyre'**
  String get lookOffhandHarp;

  /// No description provided for @lookBackHarp.
  ///
  /// In en, this message translates to:
  /// **'Staff Ribbons'**
  String get lookBackHarp;

  /// No description provided for @lookFalcon.
  ///
  /// In en, this message translates to:
  /// **'Summit Falcon'**
  String get lookFalcon;

  /// No description provided for @lookWeaponFalcon.
  ///
  /// In en, this message translates to:
  /// **'Climbing Axe'**
  String get lookWeaponFalcon;

  /// No description provided for @lookOutfitFalcon.
  ///
  /// In en, this message translates to:
  /// **'Guide Jacket'**
  String get lookOutfitFalcon;

  /// No description provided for @lookHatFalcon.
  ///
  /// In en, this message translates to:
  /// **'Falcon Helm'**
  String get lookHatFalcon;

  /// No description provided for @lookOffhandFalcon.
  ///
  /// In en, this message translates to:
  /// **'Rescue Rope'**
  String get lookOffhandFalcon;

  /// No description provided for @lookBackFalcon.
  ///
  /// In en, this message translates to:
  /// **'Ridge Glider'**
  String get lookBackFalcon;

  /// No description provided for @lookCotton.
  ///
  /// In en, this message translates to:
  /// **'Woolly Stitcher'**
  String get lookCotton;

  /// No description provided for @lookKidToyCotton.
  ///
  /// In en, this message translates to:
  /// **'Yarn Ball'**
  String get lookKidToyCotton;

  /// No description provided for @lookKidOutfitCotton.
  ///
  /// In en, this message translates to:
  /// **'Patch Pocket Vest'**
  String get lookKidOutfitCotton;

  /// No description provided for @lookKidHatCotton.
  ///
  /// In en, this message translates to:
  /// **'Thimble Cap'**
  String get lookKidHatCotton;

  /// No description provided for @lookKidPocketCotton.
  ///
  /// In en, this message translates to:
  /// **'Button Cushion'**
  String get lookKidPocketCotton;

  /// No description provided for @lookKidBackCotton.
  ///
  /// In en, this message translates to:
  /// **'Button Butterfly'**
  String get lookKidBackCotton;

  /// No description provided for @lookTeapot.
  ///
  /// In en, this message translates to:
  /// **'Tea Party'**
  String get lookTeapot;

  /// No description provided for @lookKidToyTeapot.
  ///
  /// In en, this message translates to:
  /// **'Sugar Spoon'**
  String get lookKidToyTeapot;

  /// No description provided for @lookKidOutfitTeapot.
  ///
  /// In en, this message translates to:
  /// **'Porcelain Dress'**
  String get lookKidOutfitTeapot;

  /// No description provided for @lookKidHatTeapot.
  ///
  /// In en, this message translates to:
  /// **'Kettle Hat'**
  String get lookKidHatTeapot;

  /// No description provided for @lookKidPocketTeapot.
  ///
  /// In en, this message translates to:
  /// **'Rose Teacup'**
  String get lookKidPocketTeapot;

  /// No description provided for @lookKidBackTeapot.
  ///
  /// In en, this message translates to:
  /// **'Biscuit Wreath'**
  String get lookKidBackTeapot;

  /// No description provided for @lookPost.
  ///
  /// In en, this message translates to:
  /// **'Sky Post'**
  String get lookPost;

  /// No description provided for @lookKidToyPost.
  ///
  /// In en, this message translates to:
  /// **'Letter Plane'**
  String get lookKidToyPost;

  /// No description provided for @lookKidOutfitPost.
  ///
  /// In en, this message translates to:
  /// **'Postie Jacket'**
  String get lookKidOutfitPost;

  /// No description provided for @lookKidHatPost.
  ///
  /// In en, this message translates to:
  /// **'Pilot Cap'**
  String get lookKidHatPost;

  /// No description provided for @lookKidPocketPost.
  ///
  /// In en, this message translates to:
  /// **'Love Letter'**
  String get lookKidPocketPost;

  /// No description provided for @lookKidBackPost.
  ///
  /// In en, this message translates to:
  /// **'Parcel Wings'**
  String get lookKidBackPost;

  /// No description provided for @lookSandcastle.
  ///
  /// In en, this message translates to:
  /// **'Beach Builder'**
  String get lookSandcastle;

  /// No description provided for @lookKidToySandcastle.
  ///
  /// In en, this message translates to:
  /// **'Crabby Friend'**
  String get lookKidToySandcastle;

  /// No description provided for @lookKidOutfitSandcastle.
  ///
  /// In en, this message translates to:
  /// **'Seashell Romper'**
  String get lookKidOutfitSandcastle;

  /// No description provided for @lookKidHatSandcastle.
  ///
  /// In en, this message translates to:
  /// **'Sand Fort Hat'**
  String get lookKidHatSandcastle;

  /// No description provided for @lookKidPocketSandcastle.
  ///
  /// In en, this message translates to:
  /// **'Star Bucket'**
  String get lookKidPocketSandcastle;

  /// No description provided for @lookKidBackSandcastle.
  ///
  /// In en, this message translates to:
  /// **'Foamy Waves'**
  String get lookKidBackSandcastle;

  /// No description provided for @lookLime.
  ///
  /// In en, this message translates to:
  /// **'Mint Lemonade'**
  String get lookLime;

  /// No description provided for @lookKidToyLime.
  ///
  /// In en, this message translates to:
  /// **'Lime Ice Pop'**
  String get lookKidToyLime;

  /// No description provided for @lookKidOutfitLime.
  ///
  /// In en, this message translates to:
  /// **'Citrus Shirt'**
  String get lookKidOutfitLime;

  /// No description provided for @lookKidHatLime.
  ///
  /// In en, this message translates to:
  /// **'Lemon Slice Hat'**
  String get lookKidHatLime;

  /// No description provided for @lookKidPocketLime.
  ///
  /// In en, this message translates to:
  /// **'Mint Cooler'**
  String get lookKidPocketLime;

  /// No description provided for @lookKidBackLime.
  ///
  /// In en, this message translates to:
  /// **'Spearmint Leaves'**
  String get lookKidBackLime;

  /// No description provided for @lookTug.
  ///
  /// In en, this message translates to:
  /// **'Toy Shipwright'**
  String get lookTug;

  /// No description provided for @lookKidToyTug.
  ///
  /// In en, this message translates to:
  /// **'Little Tugboat'**
  String get lookKidToyTug;

  /// No description provided for @lookKidOutfitTug.
  ///
  /// In en, this message translates to:
  /// **'Deck Bib'**
  String get lookKidOutfitTug;

  /// No description provided for @lookKidHatTug.
  ///
  /// In en, this message translates to:
  /// **'Boat Cap'**
  String get lookKidHatTug;

  /// No description provided for @lookKidPocketTug.
  ///
  /// In en, this message translates to:
  /// **'Repair Kit'**
  String get lookKidPocketTug;

  /// No description provided for @lookKidBackTug.
  ///
  /// In en, this message translates to:
  /// **'Anchor Flags'**
  String get lookKidBackTug;

  /// No description provided for @lookFable.
  ///
  /// In en, this message translates to:
  /// **'Fable Friend'**
  String get lookFable;

  /// No description provided for @lookKidToyFable.
  ///
  /// In en, this message translates to:
  /// **'Dragon Puppet'**
  String get lookKidToyFable;

  /// No description provided for @lookKidOutfitFable.
  ///
  /// In en, this message translates to:
  /// **'Storytime Robe'**
  String get lookKidOutfitFable;

  /// No description provided for @lookKidHatFable.
  ///
  /// In en, this message translates to:
  /// **'Paper Crown'**
  String get lookKidHatFable;

  /// No description provided for @lookKidPocketFable.
  ///
  /// In en, this message translates to:
  /// **'Tiny Tales'**
  String get lookKidPocketFable;

  /// No description provided for @lookKidBackFable.
  ///
  /// In en, this message translates to:
  /// **'Book Wings'**
  String get lookKidBackFable;

  /// No description provided for @lookPiggy.
  ///
  /// In en, this message translates to:
  /// **'Penny Saver'**
  String get lookPiggy;

  /// No description provided for @lookKidToyPiggy.
  ///
  /// In en, this message translates to:
  /// **'Lucky Coin'**
  String get lookKidToyPiggy;

  /// No description provided for @lookKidOutfitPiggy.
  ///
  /// In en, this message translates to:
  /// **'Pocket Jacket'**
  String get lookKidOutfitPiggy;

  /// No description provided for @lookKidHatPiggy.
  ///
  /// In en, this message translates to:
  /// **'Piglet Cap'**
  String get lookKidHatPiggy;

  /// No description provided for @lookKidPocketPiggy.
  ///
  /// In en, this message translates to:
  /// **'Piggy Bank'**
  String get lookKidPocketPiggy;

  /// No description provided for @lookKidBackPiggy.
  ///
  /// In en, this message translates to:
  /// **'Purse Bows'**
  String get lookKidBackPiggy;

  /// No description provided for @lookChime.
  ///
  /// In en, this message translates to:
  /// **'Parade Leader'**
  String get lookChime;

  /// No description provided for @lookKidToyChime.
  ///
  /// In en, this message translates to:
  /// **'Party Horn'**
  String get lookKidToyChime;

  /// No description provided for @lookKidOutfitChime.
  ///
  /// In en, this message translates to:
  /// **'Band Uniform'**
  String get lookKidOutfitChime;

  /// No description provided for @lookKidHatChime.
  ///
  /// In en, this message translates to:
  /// **'Marching Hat'**
  String get lookKidHatChime;

  /// No description provided for @lookKidPocketChime.
  ///
  /// In en, this message translates to:
  /// **'Tambourine'**
  String get lookKidPocketChime;

  /// No description provided for @lookKidBackChime.
  ///
  /// In en, this message translates to:
  /// **'Musical Streamers'**
  String get lookKidBackChime;

  /// No description provided for @lookPeak.
  ///
  /// In en, this message translates to:
  /// **'Little Skier'**
  String get lookPeak;

  /// No description provided for @lookKidToyPeak.
  ///
  /// In en, this message translates to:
  /// **'Snow Poles'**
  String get lookKidToyPeak;

  /// No description provided for @lookKidOutfitPeak.
  ///
  /// In en, this message translates to:
  /// **'Ski Parka'**
  String get lookKidOutfitPeak;

  /// No description provided for @lookKidHatPeak.
  ///
  /// In en, this message translates to:
  /// **'Pompom Goggles'**
  String get lookKidHatPeak;

  /// No description provided for @lookKidPocketPeak.
  ///
  /// In en, this message translates to:
  /// **'Warm Mug'**
  String get lookKidPocketPeak;

  /// No description provided for @lookKidBackPeak.
  ///
  /// In en, this message translates to:
  /// **'Crossed Skis'**
  String get lookKidBackPeak;

  /// No description provided for @armoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Hero Armory'**
  String get armoryTitle;

  /// No description provided for @armoryBox.
  ///
  /// In en, this message translates to:
  /// **'Play Box'**
  String get armoryBox;

  /// No description provided for @armoryClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get armoryClose;

  /// No description provided for @armoryHeroes.
  ///
  /// In en, this message translates to:
  /// **'Heroes'**
  String get armoryHeroes;

  /// No description provided for @armoryBuddies.
  ///
  /// In en, this message translates to:
  /// **'Buddies'**
  String get armoryBuddies;

  /// No description provided for @armorySets.
  ///
  /// In en, this message translates to:
  /// **'Looks'**
  String get armorySets;

  /// No description provided for @armoryWeapons.
  ///
  /// In en, this message translates to:
  /// **'Handhelds'**
  String get armoryWeapons;

  /// No description provided for @armoryToys.
  ///
  /// In en, this message translates to:
  /// **'Toys'**
  String get armoryToys;

  /// No description provided for @armoryOutfits.
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get armoryOutfits;

  /// No description provided for @armoryHeadgear.
  ///
  /// In en, this message translates to:
  /// **'Headgear'**
  String get armoryHeadgear;

  /// No description provided for @armoryHats.
  ///
  /// In en, this message translates to:
  /// **'Hats'**
  String get armoryHats;

  /// No description provided for @armoryShields.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get armoryShields;

  /// No description provided for @armoryTreasures.
  ///
  /// In en, this message translates to:
  /// **'Treasures'**
  String get armoryTreasures;

  /// No description provided for @armoryCloaks.
  ///
  /// In en, this message translates to:
  /// **'Cloaks'**
  String get armoryCloaks;

  /// No description provided for @armoryWings.
  ///
  /// In en, this message translates to:
  /// **'Wings'**
  String get armoryWings;

  /// No description provided for @armoryMax.
  ///
  /// In en, this message translates to:
  /// **'Max Level'**
  String get armoryMax;

  /// No description provided for @armoryLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String armoryLevel(int level);

  /// No description provided for @armoryUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade · {coins}'**
  String armoryUpgrade(int coins);

  /// No description provided for @armorySelect.
  ///
  /// In en, this message translates to:
  /// **'Select Hero'**
  String get armorySelect;

  /// No description provided for @armoryPick.
  ///
  /// In en, this message translates to:
  /// **'Pick buddy'**
  String get armoryPick;

  /// No description provided for @armoryActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get armoryActive;

  /// No description provided for @armoryChoose.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get armoryChoose;

  /// No description provided for @armoryCost.
  ///
  /// In en, this message translates to:
  /// **'{coins} coins'**
  String armoryCost(int coins);

  /// No description provided for @armoryBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy · {coins}'**
  String armoryBuy(int coins);

  /// No description provided for @armoryBonus.
  ///
  /// In en, this message translates to:
  /// **'+{xp}% XP · +{gold}% Coins'**
  String armoryBonus(int xp, int gold);

  /// No description provided for @armoryWear.
  ///
  /// In en, this message translates to:
  /// **'Equip'**
  String get armoryWear;

  /// No description provided for @armoryTakeOff.
  ///
  /// In en, this message translates to:
  /// **'Put away'**
  String get armoryTakeOff;

  /// No description provided for @armoryDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get armoryDefault;

  /// No description provided for @armoryNoHat.
  ///
  /// In en, this message translates to:
  /// **'No Headgear'**
  String get armoryNoHat;

  /// No description provided for @armoryNoCloak.
  ///
  /// In en, this message translates to:
  /// **'No Cape'**
  String get armoryNoCloak;

  /// No description provided for @armoryNoShield.
  ///
  /// In en, this message translates to:
  /// **'Empty Hand'**
  String get armoryNoShield;

  /// No description provided for @armoryTry.
  ///
  /// In en, this message translates to:
  /// **'Try on'**
  String get armoryTry;

  /// No description provided for @armoryPiece.
  ///
  /// In en, this message translates to:
  /// **'This piece'**
  String get armoryPiece;

  /// No description provided for @armoryWhole.
  ///
  /// In en, this message translates to:
  /// **'Full look'**
  String get armoryWhole;

  /// No description provided for @armoryEquipped.
  ///
  /// In en, this message translates to:
  /// **'Equipped'**
  String get armoryEquipped;

  /// No description provided for @armoryOwned.
  ///
  /// In en, this message translates to:
  /// **'{count} of 5 owned'**
  String armoryOwned(int count);

  /// No description provided for @armoryMissing.
  ///
  /// In en, this message translates to:
  /// **'Need {coins} more coins'**
  String armoryMissing(int coins);

  /// No description provided for @armoryPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get armoryPreview;

  /// No description provided for @armoryEquipSet.
  ///
  /// In en, this message translates to:
  /// **'Equip full look'**
  String get armoryEquipSet;

  /// No description provided for @armoryPurchased.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get armoryPurchased;

  /// No description provided for @armoryOwnedOnly.
  ///
  /// In en, this message translates to:
  /// **'Owned only'**
  String get armoryOwnedOnly;

  /// No description provided for @armoryShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get armoryShowAll;

  /// No description provided for @armoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pieces owned here yet'**
  String get armoryEmpty;

  /// No description provided for @armoryHeroKnightAldric.
  ///
  /// In en, this message translates to:
  /// **'Sir Aldric'**
  String get armoryHeroKnightAldric;

  /// No description provided for @armoryHeroKnightLyra.
  ///
  /// In en, this message translates to:
  /// **'Lady Lyra'**
  String get armoryHeroKnightLyra;

  /// No description provided for @armoryHeroRangerSylva.
  ///
  /// In en, this message translates to:
  /// **'Sylva'**
  String get armoryHeroRangerSylva;

  /// No description provided for @armoryHeroMageOrin.
  ///
  /// In en, this message translates to:
  /// **'Orin'**
  String get armoryHeroMageOrin;

  /// No description provided for @armoryHeroRogueKael.
  ///
  /// In en, this message translates to:
  /// **'Kael'**
  String get armoryHeroRogueKael;

  /// No description provided for @armoryHeroWardenEira.
  ///
  /// In en, this message translates to:
  /// **'Eira'**
  String get armoryHeroWardenEira;

  /// No description provided for @armoryHeroWeaverNima.
  ///
  /// In en, this message translates to:
  /// **'Nima'**
  String get armoryHeroWeaverNima;

  /// No description provided for @armoryHeroSmithAzra.
  ///
  /// In en, this message translates to:
  /// **'Azra'**
  String get armoryHeroSmithAzra;

  /// No description provided for @armoryHeroAnimalBear.
  ///
  /// In en, this message translates to:
  /// **'Pip'**
  String get armoryHeroAnimalBear;

  /// No description provided for @armoryHeroAnimalFox.
  ///
  /// In en, this message translates to:
  /// **'Maple'**
  String get armoryHeroAnimalFox;

  /// No description provided for @armoryHeroAnimalOwl.
  ///
  /// In en, this message translates to:
  /// **'Lumi'**
  String get armoryHeroAnimalOwl;

  /// No description provided for @armoryHeroAnimalBunny.
  ///
  /// In en, this message translates to:
  /// **'Clover'**
  String get armoryHeroAnimalBunny;

  /// No description provided for @armoryHeroAnimalPanda.
  ///
  /// In en, this message translates to:
  /// **'Boba'**
  String get armoryHeroAnimalPanda;

  /// No description provided for @armoryHeroAnimalLion.
  ///
  /// In en, this message translates to:
  /// **'Sunny'**
  String get armoryHeroAnimalLion;

  /// No description provided for @armoryHeroAnimalElephant.
  ///
  /// In en, this message translates to:
  /// **'Puddle'**
  String get armoryHeroAnimalElephant;

  /// No description provided for @armoryHeroAnimalKitten.
  ///
  /// In en, this message translates to:
  /// **'Peaches'**
  String get armoryHeroAnimalKitten;

  /// No description provided for @armoryTitleKnightAldric.
  ///
  /// In en, this message translates to:
  /// **'Knight of the Citadel'**
  String get armoryTitleKnightAldric;

  /// No description provided for @armoryTitleKnightLyra.
  ///
  /// In en, this message translates to:
  /// **'Paladin of the Dawn'**
  String get armoryTitleKnightLyra;

  /// No description provided for @armoryTitleRangerSylva.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Wilds'**
  String get armoryTitleRangerSylva;

  /// No description provided for @armoryTitleMageOrin.
  ///
  /// In en, this message translates to:
  /// **'Moonlit Archivist'**
  String get armoryTitleMageOrin;

  /// No description provided for @armoryTitleRogueKael.
  ///
  /// In en, this message translates to:
  /// **'Rooftop Courier'**
  String get armoryTitleRogueKael;

  /// No description provided for @armoryTitleWardenEira.
  ///
  /// In en, this message translates to:
  /// **'Warden of the Fjord'**
  String get armoryTitleWardenEira;

  /// No description provided for @armoryTitleWeaverNima.
  ///
  /// In en, this message translates to:
  /// **'Keeper of Hours'**
  String get armoryTitleWeaverNima;

  /// No description provided for @armoryTitleSmithAzra.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Flame'**
  String get armoryTitleSmithAzra;

  /// No description provided for @armoryTitleAnimalBear.
  ///
  /// In en, this message translates to:
  /// **'Picnic Planner'**
  String get armoryTitleAnimalBear;

  /// No description provided for @armoryTitleAnimalFox.
  ///
  /// In en, this message translates to:
  /// **'Leaf Collector'**
  String get armoryTitleAnimalFox;

  /// No description provided for @armoryTitleAnimalOwl.
  ///
  /// In en, this message translates to:
  /// **'Bedtime Reader'**
  String get armoryTitleAnimalOwl;

  /// No description provided for @armoryTitleAnimalBunny.
  ///
  /// In en, this message translates to:
  /// **'Garden Helper'**
  String get armoryTitleAnimalBunny;

  /// No description provided for @armoryTitleAnimalPanda.
  ///
  /// In en, this message translates to:
  /// **'Bamboo Baker'**
  String get armoryTitleAnimalPanda;

  /// No description provided for @armoryTitleAnimalLion.
  ///
  /// In en, this message translates to:
  /// **'Giggle Leader'**
  String get armoryTitleAnimalLion;

  /// No description provided for @armoryTitleAnimalElephant.
  ///
  /// In en, this message translates to:
  /// **'Bubble Artist'**
  String get armoryTitleAnimalElephant;

  /// No description provided for @armoryTitleAnimalKitten.
  ///
  /// In en, this message translates to:
  /// **'Cloud Watcher'**
  String get armoryTitleAnimalKitten;

  /// No description provided for @armoryTierSquire.
  ///
  /// In en, this message translates to:
  /// **'Squire'**
  String get armoryTierSquire;

  /// No description provided for @armoryTierPaladin.
  ///
  /// In en, this message translates to:
  /// **'Paladin'**
  String get armoryTierPaladin;

  /// No description provided for @armoryTierGrandmaster.
  ///
  /// In en, this message translates to:
  /// **'Grandmaster'**
  String get armoryTierGrandmaster;

  /// No description provided for @armoryTierMythicSovereign.
  ///
  /// In en, this message translates to:
  /// **'Mythic Sovereign'**
  String get armoryTierMythicSovereign;

  /// No description provided for @armoryTierLittleCub.
  ///
  /// In en, this message translates to:
  /// **'Little Cub'**
  String get armoryTierLittleCub;

  /// No description provided for @armoryTierTrailScout.
  ///
  /// In en, this message translates to:
  /// **'Trail Scout'**
  String get armoryTierTrailScout;

  /// No description provided for @armoryTierForestGuardian.
  ///
  /// In en, this message translates to:
  /// **'Forest Guardian'**
  String get armoryTierForestGuardian;

  /// No description provided for @armoryTierWonderLegend.
  ///
  /// In en, this message translates to:
  /// **'Wonder Legend'**
  String get armoryTierWonderLegend;

  /// No description provided for @armoryGearArmorySunfireBlade.
  ///
  /// In en, this message translates to:
  /// **'Sunfire Greatsword'**
  String get armoryGearArmorySunfireBlade;

  /// No description provided for @armoryGearArmoryAstralLance.
  ///
  /// In en, this message translates to:
  /// **'Astral Halberd'**
  String get armoryGearArmoryAstralLance;

  /// No description provided for @armoryGearWeaponElvenBow.
  ///
  /// In en, this message translates to:
  /// **'Elven Longbow'**
  String get armoryGearWeaponElvenBow;

  /// No description provided for @armoryGearWeaponAzureStaff.
  ///
  /// In en, this message translates to:
  /// **'Azure Orb Staff'**
  String get armoryGearWeaponAzureStaff;

  /// No description provided for @armoryGearWeaponSolarStaff.
  ///
  /// In en, this message translates to:
  /// **'Solar Scepter'**
  String get armoryGearWeaponSolarStaff;

  /// No description provided for @armoryGearWeaponShadowDaggers.
  ///
  /// In en, this message translates to:
  /// **'Shadowfang Daggers'**
  String get armoryGearWeaponShadowDaggers;

  /// No description provided for @armoryGearWeaponFrostAxe.
  ///
  /// In en, this message translates to:
  /// **'Frostbite Greataxe'**
  String get armoryGearWeaponFrostAxe;

  /// No description provided for @armoryGearWeaponDwarfHammer.
  ///
  /// In en, this message translates to:
  /// **'Runed Warhammer'**
  String get armoryGearWeaponDwarfHammer;

  /// No description provided for @armoryGearWeaponVoidGreatsword.
  ///
  /// In en, this message translates to:
  /// **'Voidbringer Greatsword'**
  String get armoryGearWeaponVoidGreatsword;

  /// No description provided for @armoryGearArmoryAegisShield.
  ///
  /// In en, this message translates to:
  /// **'Aegis of Dawn'**
  String get armoryGearArmoryAegisShield;

  /// No description provided for @armoryGearArmoryArcaneTome.
  ///
  /// In en, this message translates to:
  /// **'Runed Grimoire'**
  String get armoryGearArmoryArcaneTome;

  /// No description provided for @armoryGearOffhandCitadelShield.
  ///
  /// In en, this message translates to:
  /// **'Citadel Kite Shield'**
  String get armoryGearOffhandCitadelShield;

  /// No description provided for @armoryGearOffhandOakBuckler.
  ///
  /// In en, this message translates to:
  /// **'Oak & Iron Buckler'**
  String get armoryGearOffhandOakBuckler;

  /// No description provided for @armoryGearOffhandManaOrb.
  ///
  /// In en, this message translates to:
  /// **'Levitating Mana Orb'**
  String get armoryGearOffhandManaOrb;

  /// No description provided for @armoryGearOffhandLantern.
  ///
  /// In en, this message translates to:
  /// **'Firefly Lantern'**
  String get armoryGearOffhandLantern;

  /// No description provided for @armoryGearHeadSteelHelm.
  ///
  /// In en, this message translates to:
  /// **'Vanguard Greathelm'**
  String get armoryGearHeadSteelHelm;

  /// No description provided for @armoryGearHeadRangerHood.
  ///
  /// In en, this message translates to:
  /// **'Sylvan Ranger Hood'**
  String get armoryGearHeadRangerHood;

  /// No description provided for @armoryGearHeadWizardHat.
  ///
  /// In en, this message translates to:
  /// **'Archmage\'s Hat'**
  String get armoryGearHeadWizardHat;

  /// No description provided for @armoryGearHeadShadowCowl.
  ///
  /// In en, this message translates to:
  /// **'Nightstalker Cowl'**
  String get armoryGearHeadShadowCowl;

  /// No description provided for @armoryGearHeadGoldTiara.
  ///
  /// In en, this message translates to:
  /// **'Celestial Tiara'**
  String get armoryGearHeadGoldTiara;

  /// No description provided for @armoryGearHeadRoyalCrown.
  ///
  /// In en, this message translates to:
  /// **'Sovereign Crown'**
  String get armoryGearHeadRoyalCrown;

  /// No description provided for @armoryGearHeadHornedHelm.
  ///
  /// In en, this message translates to:
  /// **'Dreadhorn Helm'**
  String get armoryGearHeadHornedHelm;

  /// No description provided for @armoryGearOutfitCitadelPlate.
  ///
  /// In en, this message translates to:
  /// **'Citadel Vanguard Plate'**
  String get armoryGearOutfitCitadelPlate;

  /// No description provided for @armoryGearOutfitSylvanGarb.
  ///
  /// In en, this message translates to:
  /// **'Sylvan Ranger Leathers'**
  String get armoryGearOutfitSylvanGarb;

  /// No description provided for @armoryGearOutfitArchonRobes.
  ///
  /// In en, this message translates to:
  /// **'Archon Starweave Robes'**
  String get armoryGearOutfitArchonRobes;

  /// No description provided for @armoryGearOutfitNightGarb.
  ///
  /// In en, this message translates to:
  /// **'Nightstalker Leathers'**
  String get armoryGearOutfitNightGarb;

  /// No description provided for @armoryGearOutfitDawnRegalia.
  ///
  /// In en, this message translates to:
  /// **'Dawn Paladin Regalia'**
  String get armoryGearOutfitDawnRegalia;

  /// No description provided for @armoryGearOutfitObsidianPlate.
  ///
  /// In en, this message translates to:
  /// **'Obsidian Warplate'**
  String get armoryGearOutfitObsidianPlate;

  /// No description provided for @armoryGearArmoryRoyalCloak.
  ///
  /// In en, this message translates to:
  /// **'Crimson Sovereign Mantle'**
  String get armoryGearArmoryRoyalCloak;

  /// No description provided for @armoryGearArmoryCelestialWings.
  ///
  /// In en, this message translates to:
  /// **'Celestial Aura Wings'**
  String get armoryGearArmoryCelestialWings;

  /// No description provided for @armoryGearAuraEmeraldMantle.
  ///
  /// In en, this message translates to:
  /// **'Ranger Mantle & Quiver'**
  String get armoryGearAuraEmeraldMantle;

  /// No description provided for @armoryGearAuraArcaneHalo.
  ///
  /// In en, this message translates to:
  /// **'Arcane Rune Halo'**
  String get armoryGearAuraArcaneHalo;

  /// No description provided for @armoryGearWeaponFrost.
  ///
  /// In en, this message translates to:
  /// **'Rimeglass Blade'**
  String get armoryGearWeaponFrost;

  /// No description provided for @armoryGearOutfitFrost.
  ///
  /// In en, this message translates to:
  /// **'Aurora Mail'**
  String get armoryGearOutfitFrost;

  /// No description provided for @armoryGearHatFrost.
  ///
  /// In en, this message translates to:
  /// **'Glacier Crown'**
  String get armoryGearHatFrost;

  /// No description provided for @armoryGearOffhandFrost.
  ///
  /// In en, this message translates to:
  /// **'Polar Aegis'**
  String get armoryGearOffhandFrost;

  /// No description provided for @armoryGearBackFrost.
  ///
  /// In en, this message translates to:
  /// **'Prism Wings'**
  String get armoryGearBackFrost;

  /// No description provided for @armoryGearWeaponDunes.
  ///
  /// In en, this message translates to:
  /// **'Sandsickle'**
  String get armoryGearWeaponDunes;

  /// No description provided for @armoryGearOutfitDunes.
  ///
  /// In en, this message translates to:
  /// **'Caravan Silks'**
  String get armoryGearOutfitDunes;

  /// No description provided for @armoryGearHatDunes.
  ///
  /// In en, this message translates to:
  /// **'Sunset Turban'**
  String get armoryGearHatDunes;

  /// No description provided for @armoryGearOffhandDunes.
  ///
  /// In en, this message translates to:
  /// **'Chronometer'**
  String get armoryGearOffhandDunes;

  /// No description provided for @armoryGearBackDunes.
  ///
  /// In en, this message translates to:
  /// **'Trade Winds'**
  String get armoryGearBackDunes;

  /// No description provided for @armoryGearWeaponForge.
  ///
  /// In en, this message translates to:
  /// **'Caldera Maul'**
  String get armoryGearWeaponForge;

  /// No description provided for @armoryGearOutfitForge.
  ///
  /// In en, this message translates to:
  /// **'Cinder Plate'**
  String get armoryGearOutfitForge;

  /// No description provided for @armoryGearHatForge.
  ///
  /// In en, this message translates to:
  /// **'Basalt Horns'**
  String get armoryGearHatForge;

  /// No description provided for @armoryGearOffhandForge.
  ///
  /// In en, this message translates to:
  /// **'Furnace Guard'**
  String get armoryGearOffhandForge;

  /// No description provided for @armoryGearBackForge.
  ///
  /// In en, this message translates to:
  /// **'Drake Wings'**
  String get armoryGearBackForge;

  /// No description provided for @armoryGearWeaponArchive.
  ///
  /// In en, this message translates to:
  /// **'Quill of Orbits'**
  String get armoryGearWeaponArchive;

  /// No description provided for @armoryGearOutfitArchive.
  ///
  /// In en, this message translates to:
  /// **'Starlit Robes'**
  String get armoryGearOutfitArchive;

  /// No description provided for @armoryGearHatArchive.
  ///
  /// In en, this message translates to:
  /// **'Astral Diadem'**
  String get armoryGearHatArchive;

  /// No description provided for @armoryGearOffhandArchive.
  ///
  /// In en, this message translates to:
  /// **'Living Atlas'**
  String get armoryGearOffhandArchive;

  /// No description provided for @armoryGearBackArchive.
  ///
  /// In en, this message translates to:
  /// **'Orrery Halo'**
  String get armoryGearBackArchive;

  /// No description provided for @armoryGearKidToyPicnic.
  ///
  /// In en, this message translates to:
  /// **'Berry Plush'**
  String get armoryGearKidToyPicnic;

  /// No description provided for @armoryGearKidOutfitPicnic.
  ///
  /// In en, this message translates to:
  /// **'Picnic Apron'**
  String get armoryGearKidOutfitPicnic;

  /// No description provided for @armoryGearKidHatPicnic.
  ///
  /// In en, this message translates to:
  /// **'Daisy Sunhat'**
  String get armoryGearKidHatPicnic;

  /// No description provided for @armoryGearKidPocketPicnic.
  ///
  /// In en, this message translates to:
  /// **'Berry Basket'**
  String get armoryGearKidPocketPicnic;

  /// No description provided for @armoryGearKidBackPicnic.
  ///
  /// In en, this message translates to:
  /// **'Ribbon Bow'**
  String get armoryGearKidBackPicnic;

  /// No description provided for @armoryGearKidToyOcean.
  ///
  /// In en, this message translates to:
  /// **'Paper Boat'**
  String get armoryGearKidToyOcean;

  /// No description provided for @armoryGearKidOutfitOcean.
  ///
  /// In en, this message translates to:
  /// **'Sailor Shirt'**
  String get armoryGearKidOutfitOcean;

  /// No description provided for @armoryGearKidHatOcean.
  ///
  /// In en, this message translates to:
  /// **'Minnow Cap'**
  String get armoryGearKidHatOcean;

  /// No description provided for @armoryGearKidPocketOcean.
  ///
  /// In en, this message translates to:
  /// **'Pearl Shell'**
  String get armoryGearKidPocketOcean;

  /// No description provided for @armoryGearKidBackOcean.
  ///
  /// In en, this message translates to:
  /// **'Bubble Fins'**
  String get armoryGearKidBackOcean;

  /// No description provided for @armoryGearKidToyBerry.
  ///
  /// In en, this message translates to:
  /// **'Beach Ball'**
  String get armoryGearKidToyBerry;

  /// No description provided for @armoryGearKidOutfitBerry.
  ///
  /// In en, this message translates to:
  /// **'Pocket Hoodie'**
  String get armoryGearKidOutfitBerry;

  /// No description provided for @armoryGearKidHatBerry.
  ///
  /// In en, this message translates to:
  /// **'Berry Beret'**
  String get armoryGearKidHatBerry;

  /// No description provided for @armoryGearKidPocketBerry.
  ///
  /// In en, this message translates to:
  /// **'Rainbow Bag'**
  String get armoryGearKidPocketBerry;

  /// No description provided for @armoryGearKidBackBerry.
  ///
  /// In en, this message translates to:
  /// **'Butterfly Wings'**
  String get armoryGearKidBackBerry;

  /// No description provided for @armoryGearKidToyHoney.
  ///
  /// In en, this message translates to:
  /// **'Rubber Duck'**
  String get armoryGearKidToyHoney;

  /// No description provided for @armoryGearKidOutfitHoney.
  ///
  /// In en, this message translates to:
  /// **'Bee Sweater'**
  String get armoryGearKidOutfitHoney;

  /// No description provided for @armoryGearKidHatHoney.
  ///
  /// In en, this message translates to:
  /// **'Bumble Band'**
  String get armoryGearKidHatHoney;

  /// No description provided for @armoryGearKidPocketHoney.
  ///
  /// In en, this message translates to:
  /// **'Honey Jar'**
  String get armoryGearKidPocketHoney;

  /// No description provided for @armoryGearKidBackHoney.
  ///
  /// In en, this message translates to:
  /// **'Cloud Wings'**
  String get armoryGearKidBackHoney;

  /// No description provided for @armoryCurrentScene.
  ///
  /// In en, this message translates to:
  /// **'Current Home scene'**
  String get armoryCurrentScene;

  /// No description provided for @armoryUnlockHomeScene.
  ///
  /// In en, this message translates to:
  /// **'Unlock this scenery from Home'**
  String get armoryUnlockHomeScene;

  /// No description provided for @armoryUseScene.
  ///
  /// In en, this message translates to:
  /// **'Use as Home scenery'**
  String get armoryUseScene;

  /// No description provided for @lookLeonine.
  ///
  /// In en, this message translates to:
  /// **'Lion Regent'**
  String get lookLeonine;

  /// No description provided for @lookWeaponLeonine.
  ///
  /// In en, this message translates to:
  /// **'Sunlit Scepter'**
  String get lookWeaponLeonine;

  /// No description provided for @lookOutfitLeonine.
  ///
  /// In en, this message translates to:
  /// **'Coronation Robe'**
  String get lookOutfitLeonine;

  /// No description provided for @lookHatLeonine.
  ///
  /// In en, this message translates to:
  /// **'Regent’s Crown'**
  String get lookHatLeonine;

  /// No description provided for @lookOffhandLeonine.
  ///
  /// In en, this message translates to:
  /// **'Lion Rampart'**
  String get lookOffhandLeonine;

  /// No description provided for @lookBackLeonine.
  ///
  /// In en, this message translates to:
  /// **'Ermine Train'**
  String get lookBackLeonine;

  /// No description provided for @lookCipher.
  ///
  /// In en, this message translates to:
  /// **'Warden of Keys'**
  String get lookCipher;

  /// No description provided for @lookWeaponCipher.
  ///
  /// In en, this message translates to:
  /// **'Labyrinth Key'**
  String get lookWeaponCipher;

  /// No description provided for @lookOutfitCipher.
  ///
  /// In en, this message translates to:
  /// **'Gatekeeper’s Coat'**
  String get lookOutfitCipher;

  /// No description provided for @lookHatCipher.
  ///
  /// In en, this message translates to:
  /// **'Gatehouse Helm'**
  String get lookHatCipher;

  /// No description provided for @lookOffhandCipher.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Lock'**
  String get lookOffhandCipher;

  /// No description provided for @lookBackCipher.
  ///
  /// In en, this message translates to:
  /// **'Hidden Stair'**
  String get lookBackCipher;

  /// No description provided for @lookUmbra.
  ///
  /// In en, this message translates to:
  /// **'Eclipse Seer'**
  String get lookUmbra;

  /// No description provided for @lookWeaponUmbra.
  ///
  /// In en, this message translates to:
  /// **'Solstice Staff'**
  String get lookWeaponUmbra;

  /// No description provided for @lookOutfitUmbra.
  ///
  /// In en, this message translates to:
  /// **'Midnight Vestments'**
  String get lookOutfitUmbra;

  /// No description provided for @lookHatUmbra.
  ///
  /// In en, this message translates to:
  /// **'Moon Tiara'**
  String get lookHatUmbra;

  /// No description provided for @lookOffhandUmbra.
  ///
  /// In en, this message translates to:
  /// **'Pocket Orrery'**
  String get lookOffhandUmbra;

  /// No description provided for @lookBackUmbra.
  ///
  /// In en, this message translates to:
  /// **'Planetary Rings'**
  String get lookBackUmbra;

  /// No description provided for @lookNarwhal.
  ///
  /// In en, this message translates to:
  /// **'Aurora Voyager'**
  String get lookNarwhal;

  /// No description provided for @lookWeaponNarwhal.
  ///
  /// In en, this message translates to:
  /// **'Glacier Pick'**
  String get lookWeaponNarwhal;

  /// No description provided for @lookOutfitNarwhal.
  ///
  /// In en, this message translates to:
  /// **'Fjord Parka'**
  String get lookOutfitNarwhal;

  /// No description provided for @lookHatNarwhal.
  ///
  /// In en, this message translates to:
  /// **'Tusked Hood'**
  String get lookHatNarwhal;

  /// No description provided for @lookOffhandNarwhal.
  ///
  /// In en, this message translates to:
  /// **'Narwhal Shield'**
  String get lookOffhandNarwhal;

  /// No description provided for @lookBackNarwhal.
  ///
  /// In en, this message translates to:
  /// **'Northern Lights'**
  String get lookBackNarwhal;

  /// No description provided for @lookKhepri.
  ///
  /// In en, this message translates to:
  /// **'Dune Sentinel'**
  String get lookKhepri;

  /// No description provided for @lookWeaponKhepri.
  ///
  /// In en, this message translates to:
  /// **'Sun Crook'**
  String get lookWeaponKhepri;

  /// No description provided for @lookOutfitKhepri.
  ///
  /// In en, this message translates to:
  /// **'Turquoise Scales'**
  String get lookOutfitKhepri;

  /// No description provided for @lookHatKhepri.
  ///
  /// In en, this message translates to:
  /// **'Sun Disk'**
  String get lookHatKhepri;

  /// No description provided for @lookOffhandKhepri.
  ///
  /// In en, this message translates to:
  /// **'Scarab Guard'**
  String get lookOffhandKhepri;

  /// No description provided for @lookBackKhepri.
  ///
  /// In en, this message translates to:
  /// **'Falcon Pinions'**
  String get lookBackKhepri;

  /// No description provided for @lookRibbon.
  ///
  /// In en, this message translates to:
  /// **'Little Champion'**
  String get lookRibbon;

  /// No description provided for @lookKidToyRibbon.
  ///
  /// In en, this message translates to:
  /// **'Winner’s Cup'**
  String get lookKidToyRibbon;

  /// No description provided for @lookKidOutfitRibbon.
  ///
  /// In en, this message translates to:
  /// **'Rosette Jacket'**
  String get lookKidOutfitRibbon;

  /// No description provided for @lookKidHatRibbon.
  ///
  /// In en, this message translates to:
  /// **'Victory Wreath'**
  String get lookKidHatRibbon;

  /// No description provided for @lookKidPocketRibbon.
  ///
  /// In en, this message translates to:
  /// **'First Medal'**
  String get lookKidPocketRibbon;

  /// No description provided for @lookKidBackRibbon.
  ///
  /// In en, this message translates to:
  /// **'Prize Ribbons'**
  String get lookKidBackRibbon;

  /// No description provided for @lookTinker.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Pal'**
  String get lookTinker;

  /// No description provided for @lookKidToyTinker.
  ///
  /// In en, this message translates to:
  /// **'Magic Cube'**
  String get lookKidToyTinker;

  /// No description provided for @lookKidOutfitTinker.
  ///
  /// In en, this message translates to:
  /// **'Jigsaw Jumper'**
  String get lookKidOutfitTinker;

  /// No description provided for @lookKidHatTinker.
  ///
  /// In en, this message translates to:
  /// **'Puzzle Cap'**
  String get lookKidHatTinker;

  /// No description provided for @lookKidPocketTinker.
  ///
  /// In en, this message translates to:
  /// **'Shape Sorter'**
  String get lookKidPocketTinker;

  /// No description provided for @lookKidBackTinker.
  ///
  /// In en, this message translates to:
  /// **'Tangram Wings'**
  String get lookKidBackTinker;

  /// No description provided for @lookSlumber.
  ///
  /// In en, this message translates to:
  /// **'Moonbeam Nap'**
  String get lookSlumber;

  /// No description provided for @lookKidToySlumber.
  ///
  /// In en, this message translates to:
  /// **'Star Plush'**
  String get lookKidToySlumber;

  /// No description provided for @lookKidOutfitSlumber.
  ///
  /// In en, this message translates to:
  /// **'Striped Pajamas'**
  String get lookKidOutfitSlumber;

  /// No description provided for @lookKidHatSlumber.
  ///
  /// In en, this message translates to:
  /// **'Nightcap'**
  String get lookKidHatSlumber;

  /// No description provided for @lookKidPocketSlumber.
  ///
  /// In en, this message translates to:
  /// **'Little Moon'**
  String get lookKidPocketSlumber;

  /// No description provided for @lookKidBackSlumber.
  ///
  /// In en, this message translates to:
  /// **'Bedtime Blanket'**
  String get lookKidBackSlumber;

  /// No description provided for @lookWaddle.
  ///
  /// In en, this message translates to:
  /// **'Penguin Club'**
  String get lookWaddle;

  /// No description provided for @lookKidToyWaddle.
  ///
  /// In en, this message translates to:
  /// **'Snow Globe'**
  String get lookKidToyWaddle;

  /// No description provided for @lookKidOutfitWaddle.
  ///
  /// In en, this message translates to:
  /// **'Penguin Suit'**
  String get lookKidOutfitWaddle;

  /// No description provided for @lookKidHatWaddle.
  ///
  /// In en, this message translates to:
  /// **'Chick Hood'**
  String get lookKidHatWaddle;

  /// No description provided for @lookKidPocketWaddle.
  ///
  /// In en, this message translates to:
  /// **'Fish Pillow'**
  String get lookKidPocketWaddle;

  /// No description provided for @lookKidBackWaddle.
  ///
  /// In en, this message translates to:
  /// **'Ice Fans'**
  String get lookKidBackWaddle;

  /// No description provided for @lookTaffy.
  ///
  /// In en, this message translates to:
  /// **'Caramel Swirl'**
  String get lookTaffy;

  /// No description provided for @lookKidToyTaffy.
  ///
  /// In en, this message translates to:
  /// **'Candy Pop'**
  String get lookKidToyTaffy;

  /// No description provided for @lookKidOutfitTaffy.
  ///
  /// In en, this message translates to:
  /// **'Toffee Apron'**
  String get lookKidOutfitTaffy;

  /// No description provided for @lookKidHatTaffy.
  ///
  /// In en, this message translates to:
  /// **'Pudding Hat'**
  String get lookKidHatTaffy;

  /// No description provided for @lookKidPocketTaffy.
  ///
  /// In en, this message translates to:
  /// **'Wrapped Sweet'**
  String get lookKidPocketTaffy;

  /// No description provided for @lookKidBackTaffy.
  ///
  /// In en, this message translates to:
  /// **'Wafer Bows'**
  String get lookKidBackTaffy;

  /// No description provided for @wordBuddy.
  ///
  /// In en, this message translates to:
  /// **'Word Buddy'**
  String get wordBuddy;

  /// No description provided for @mapStormglassReach.
  ///
  /// In en, this message translates to:
  /// **'Stormglass Reach'**
  String get mapStormglassReach;

  /// No description provided for @mapStormglassReachSub.
  ///
  /// In en, this message translates to:
  /// **'Read the winds and guide the fleet home'**
  String get mapStormglassReachSub;

  /// No description provided for @bossStormglassReach.
  ///
  /// In en, this message translates to:
  /// **'Vesper Gale'**
  String get bossStormglassReach;

  /// No description provided for @bossTitleStormglassReach.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Stormglass'**
  String get bossTitleStormglassReach;

  /// No description provided for @stageStormglassReach1.
  ///
  /// In en, this message translates to:
  /// **'The Last Mooring'**
  String get stageStormglassReach1;

  /// No description provided for @stageStormglassReach2.
  ///
  /// In en, this message translates to:
  /// **'A Change in the Wind'**
  String get stageStormglassReach2;

  /// No description provided for @stageStormglassReach3.
  ///
  /// In en, this message translates to:
  /// **'Signal Flags'**
  String get stageStormglassReach3;

  /// No description provided for @stageStormglassReach4.
  ///
  /// In en, this message translates to:
  /// **'The Rising Gauge'**
  String get stageStormglassReach4;

  /// No description provided for @stageStormglassReach5.
  ///
  /// In en, this message translates to:
  /// **'Catch the Rain'**
  String get stageStormglassReach5;

  /// No description provided for @stageStormglassReach6.
  ///
  /// In en, this message translates to:
  /// **'The Broken Forecast'**
  String get stageStormglassReach6;

  /// No description provided for @stageStormglassReach7.
  ///
  /// In en, this message translates to:
  /// **'Between Two Fronts'**
  String get stageStormglassReach7;

  /// No description provided for @stageStormglassReach8.
  ///
  /// In en, this message translates to:
  /// **'A Flash to the East'**
  String get stageStormglassReach8;

  /// No description provided for @stageStormglassReach9.
  ///
  /// In en, this message translates to:
  /// **'The All-Clear'**
  String get stageStormglassReach9;

  /// No description provided for @stageStormglassReach10.
  ///
  /// In en, this message translates to:
  /// **'Eye of the Storm'**
  String get stageStormglassReach10;

  /// No description provided for @mapLanternOpera.
  ///
  /// In en, this message translates to:
  /// **'Lantern Opera'**
  String get mapLanternOpera;

  /// No description provided for @mapLanternOperaSub.
  ///
  /// In en, this message translates to:
  /// **'Find the missing verses before the curtain rises'**
  String get mapLanternOperaSub;

  /// No description provided for @bossLanternOpera.
  ///
  /// In en, this message translates to:
  /// **'Miranel'**
  String get bossLanternOpera;

  /// No description provided for @bossTitleLanternOpera.
  ///
  /// In en, this message translates to:
  /// **'Maestro of the Twin Masks'**
  String get bossTitleLanternOpera;

  /// No description provided for @stageLanternOpera1.
  ///
  /// In en, this message translates to:
  /// **'Orchestra Call'**
  String get stageLanternOpera1;

  /// No description provided for @stageLanternOpera2.
  ///
  /// In en, this message translates to:
  /// **'Tuning the Strings'**
  String get stageLanternOpera2;

  /// No description provided for @stageLanternOpera3.
  ///
  /// In en, this message translates to:
  /// **'The Missing Verses'**
  String get stageLanternOpera3;

  /// No description provided for @stageLanternOpera4.
  ///
  /// In en, this message translates to:
  /// **'A Mask for Two'**
  String get stageLanternOpera4;

  /// No description provided for @stageLanternOpera5.
  ///
  /// In en, this message translates to:
  /// **'Backstage Whispers'**
  String get stageLanternOpera5;

  /// No description provided for @stageLanternOpera6.
  ///
  /// In en, this message translates to:
  /// **'The Understudy'**
  String get stageLanternOpera6;

  /// No description provided for @stageLanternOpera7.
  ///
  /// In en, this message translates to:
  /// **'Light the Lanterns'**
  String get stageLanternOpera7;

  /// No description provided for @stageLanternOpera8.
  ///
  /// In en, this message translates to:
  /// **'A Voice in the Wings'**
  String get stageLanternOpera8;

  /// No description provided for @stageLanternOpera9.
  ///
  /// In en, this message translates to:
  /// **'The Last Rehearsal'**
  String get stageLanternOpera9;

  /// No description provided for @stageLanternOpera10.
  ///
  /// In en, this message translates to:
  /// **'Duet at Daybreak'**
  String get stageLanternOpera10;

  /// No description provided for @lookCaldera.
  ///
  /// In en, this message translates to:
  /// **'Phoenix Sentinel'**
  String get lookCaldera;

  /// No description provided for @lookWeaponCaldera.
  ///
  /// In en, this message translates to:
  /// **'Magma Glaive'**
  String get lookWeaponCaldera;

  /// No description provided for @lookOutfitCaldera.
  ///
  /// In en, this message translates to:
  /// **'Tempered Mail'**
  String get lookOutfitCaldera;

  /// No description provided for @lookHatCaldera.
  ///
  /// In en, this message translates to:
  /// **'Firebird Crest'**
  String get lookHatCaldera;

  /// No description provided for @lookOffhandCaldera.
  ///
  /// In en, this message translates to:
  /// **'Crucible Shield'**
  String get lookOffhandCaldera;

  /// No description provided for @lookBackCaldera.
  ///
  /// In en, this message translates to:
  /// **'Ember Pinions'**
  String get lookBackCaldera;

  /// No description provided for @lookFolio.
  ///
  /// In en, this message translates to:
  /// **'Keeper of Ink'**
  String get lookFolio;

  /// No description provided for @lookWeaponFolio.
  ///
  /// In en, this message translates to:
  /// **'Cloud Brush'**
  String get lookWeaponFolio;

  /// No description provided for @lookOutfitFolio.
  ///
  /// In en, this message translates to:
  /// **'Script Robe'**
  String get lookOutfitFolio;

  /// No description provided for @lookHatFolio.
  ///
  /// In en, this message translates to:
  /// **'Paper Crane Cap'**
  String get lookHatFolio;

  /// No description provided for @lookOffhandFolio.
  ///
  /// In en, this message translates to:
  /// **'Jade Inkwell'**
  String get lookOffhandFolio;

  /// No description provided for @lookBackFolio.
  ///
  /// In en, this message translates to:
  /// **'Scroll Case'**
  String get lookBackFolio;

  /// No description provided for @lookVolt.
  ///
  /// In en, this message translates to:
  /// **'Storm Surveyor'**
  String get lookVolt;

  /// No description provided for @lookWeaponVolt.
  ///
  /// In en, this message translates to:
  /// **'Arc Rod'**
  String get lookWeaponVolt;

  /// No description provided for @lookOutfitVolt.
  ///
  /// In en, this message translates to:
  /// **'Squall Plate'**
  String get lookOutfitVolt;

  /// No description provided for @lookHatVolt.
  ///
  /// In en, this message translates to:
  /// **'Vane Helm'**
  String get lookHatVolt;

  /// No description provided for @lookOffhandVolt.
  ///
  /// In en, this message translates to:
  /// **'Pressure Gauge'**
  String get lookOffhandVolt;

  /// No description provided for @lookBackVolt.
  ///
  /// In en, this message translates to:
  /// **'Storm Kites'**
  String get lookBackVolt;

  /// No description provided for @lookEncore.
  ///
  /// In en, this message translates to:
  /// **'First Conductor'**
  String get lookEncore;

  /// No description provided for @lookWeaponEncore.
  ///
  /// In en, this message translates to:
  /// **'Ivory Baton'**
  String get lookWeaponEncore;

  /// No description provided for @lookOutfitEncore.
  ///
  /// In en, this message translates to:
  /// **'Overture Coat'**
  String get lookOutfitEncore;

  /// No description provided for @lookHatEncore.
  ///
  /// In en, this message translates to:
  /// **'Gilded Comb'**
  String get lookHatEncore;

  /// No description provided for @lookOffhandEncore.
  ///
  /// In en, this message translates to:
  /// **'Festival Fan'**
  String get lookOffhandEncore;

  /// No description provided for @lookBackEncore.
  ///
  /// In en, this message translates to:
  /// **'Curtain Tails'**
  String get lookBackEncore;

  /// No description provided for @lookWisteria.
  ///
  /// In en, this message translates to:
  /// **'Wisteria Warden'**
  String get lookWisteria;

  /// No description provided for @lookWeaponWisteria.
  ///
  /// In en, this message translates to:
  /// **'Blossom Crook'**
  String get lookWeaponWisteria;

  /// No description provided for @lookOutfitWisteria.
  ///
  /// In en, this message translates to:
  /// **'Petal Robe'**
  String get lookOutfitWisteria;

  /// No description provided for @lookHatWisteria.
  ///
  /// In en, this message translates to:
  /// **'Garden Coronet'**
  String get lookHatWisteria;

  /// No description provided for @lookOffhandWisteria.
  ///
  /// In en, this message translates to:
  /// **'Wisteria Guard'**
  String get lookOffhandWisteria;

  /// No description provided for @lookBackWisteria.
  ///
  /// In en, this message translates to:
  /// **'Cascading Vines'**
  String get lookBackWisteria;

  /// No description provided for @lookAzure.
  ///
  /// In en, this message translates to:
  /// **'Mosaic Artisan'**
  String get lookAzure;

  /// No description provided for @lookWeaponAzure.
  ///
  /// In en, this message translates to:
  /// **'Rose Scepter'**
  String get lookWeaponAzure;

  /// No description provided for @lookOutfitAzure.
  ///
  /// In en, this message translates to:
  /// **'Tiled Kaftan'**
  String get lookOutfitAzure;

  /// No description provided for @lookHatAzure.
  ///
  /// In en, this message translates to:
  /// **'Turquoise Turban'**
  String get lookHatAzure;

  /// No description provided for @lookOffhandAzure.
  ///
  /// In en, this message translates to:
  /// **'Rosewater Ewer'**
  String get lookOffhandAzure;

  /// No description provided for @lookBackAzure.
  ///
  /// In en, this message translates to:
  /// **'Mosaic Pennants'**
  String get lookBackAzure;

  /// No description provided for @lookZephyr.
  ///
  /// In en, this message translates to:
  /// **'Cloud Navigator'**
  String get lookZephyr;

  /// No description provided for @lookWeaponZephyr.
  ///
  /// In en, this message translates to:
  /// **'Brass Spyglass'**
  String get lookWeaponZephyr;

  /// No description provided for @lookOutfitZephyr.
  ///
  /// In en, this message translates to:
  /// **'Flight Jacket'**
  String get lookOutfitZephyr;

  /// No description provided for @lookHatZephyr.
  ///
  /// In en, this message translates to:
  /// **'Aviator Goggles'**
  String get lookHatZephyr;

  /// No description provided for @lookOffhandZephyr.
  ///
  /// In en, this message translates to:
  /// **'Wind Chart'**
  String get lookOffhandZephyr;

  /// No description provided for @lookBackZephyr.
  ///
  /// In en, this message translates to:
  /// **'Twin Propellers'**
  String get lookBackZephyr;

  /// No description provided for @lookToast.
  ///
  /// In en, this message translates to:
  /// **'Little Hatchling'**
  String get lookToast;

  /// No description provided for @lookKidToyToast.
  ///
  /// In en, this message translates to:
  /// **'Toasty Marshmallow'**
  String get lookKidToyToast;

  /// No description provided for @lookKidOutfitToast.
  ///
  /// In en, this message translates to:
  /// **'Dragon Romper'**
  String get lookKidOutfitToast;

  /// No description provided for @lookKidHatToast.
  ///
  /// In en, this message translates to:
  /// **'Tiny Horn Hood'**
  String get lookKidHatToast;

  /// No description provided for @lookKidPocketToast.
  ///
  /// In en, this message translates to:
  /// **'Hatching Egg'**
  String get lookKidPocketToast;

  /// No description provided for @lookKidBackToast.
  ///
  /// In en, this message translates to:
  /// **'Dragonlet Wings'**
  String get lookKidBackToast;

  /// No description provided for @lookBookmark.
  ///
  /// In en, this message translates to:
  /// **'Library Helper'**
  String get lookBookmark;

  /// No description provided for @lookKidToyBookmark.
  ///
  /// In en, this message translates to:
  /// **'Happy Pencil'**
  String get lookKidToyBookmark;

  /// No description provided for @lookKidOutfitBookmark.
  ///
  /// In en, this message translates to:
  /// **'Notebook Vest'**
  String get lookKidOutfitBookmark;

  /// No description provided for @lookKidHatBookmark.
  ///
  /// In en, this message translates to:
  /// **'Pencil Cap'**
  String get lookKidHatBookmark;

  /// No description provided for @lookKidPocketBookmark.
  ///
  /// In en, this message translates to:
  /// **'Owl Diary'**
  String get lookKidPocketBookmark;

  /// No description provided for @lookKidBackBookmark.
  ///
  /// In en, this message translates to:
  /// **'School Satchel'**
  String get lookKidBackBookmark;

  /// No description provided for @lookShower.
  ///
  /// In en, this message translates to:
  /// **'Duck Parade'**
  String get lookShower;

  /// No description provided for @lookKidToyShower.
  ///
  /// In en, this message translates to:
  /// **'Heart Umbrella'**
  String get lookKidToyShower;

  /// No description provided for @lookKidOutfitShower.
  ///
  /// In en, this message translates to:
  /// **'Duck Poncho'**
  String get lookKidOutfitShower;

  /// No description provided for @lookKidHatShower.
  ///
  /// In en, this message translates to:
  /// **'Duckling Hat'**
  String get lookKidHatShower;

  /// No description provided for @lookKidPocketShower.
  ///
  /// In en, this message translates to:
  /// **'Flower Boot'**
  String get lookKidPocketShower;

  /// No description provided for @lookKidBackShower.
  ///
  /// In en, this message translates to:
  /// **'Cloud Mobile'**
  String get lookKidBackShower;

  /// No description provided for @lookMarquee.
  ///
  /// In en, this message translates to:
  /// **'Puppet Parade'**
  String get lookMarquee;

  /// No description provided for @lookKidToyMarquee.
  ///
  /// In en, this message translates to:
  /// **'Fox Hand Puppet'**
  String get lookKidToyMarquee;

  /// No description provided for @lookKidOutfitMarquee.
  ///
  /// In en, this message translates to:
  /// **'Harlequin Suit'**
  String get lookKidOutfitMarquee;

  /// No description provided for @lookKidHatMarquee.
  ///
  /// In en, this message translates to:
  /// **'Jingle Cap'**
  String get lookKidHatMarquee;

  /// No description provided for @lookKidPocketMarquee.
  ///
  /// In en, this message translates to:
  /// **'Music Box'**
  String get lookKidPocketMarquee;

  /// No description provided for @lookKidBackMarquee.
  ///
  /// In en, this message translates to:
  /// **'Pocket Theater'**
  String get lookKidBackMarquee;

  /// No description provided for @lookShortbread.
  ///
  /// In en, this message translates to:
  /// **'Berry Baker'**
  String get lookShortbread;

  /// No description provided for @lookKidToyShortbread.
  ///
  /// In en, this message translates to:
  /// **'Smiling Tart'**
  String get lookKidToyShortbread;

  /// No description provided for @lookKidOutfitShortbread.
  ///
  /// In en, this message translates to:
  /// **'Berry Apron'**
  String get lookKidOutfitShortbread;

  /// No description provided for @lookKidHatShortbread.
  ///
  /// In en, this message translates to:
  /// **'Strawberry Bonnet'**
  String get lookKidHatShortbread;

  /// No description provided for @lookKidPocketShortbread.
  ///
  /// In en, this message translates to:
  /// **'Harvest Basket'**
  String get lookKidPocketShortbread;

  /// No description provided for @lookKidBackShortbread.
  ///
  /// In en, this message translates to:
  /// **'Orchard Wings'**
  String get lookKidBackShortbread;

  /// No description provided for @lookGlowcap.
  ///
  /// In en, this message translates to:
  /// **'Twilight Scout'**
  String get lookGlowcap;

  /// No description provided for @lookKidToyGlowcap.
  ///
  /// In en, this message translates to:
  /// **'Firefly Lantern'**
  String get lookKidToyGlowcap;

  /// No description provided for @lookKidOutfitGlowcap.
  ///
  /// In en, this message translates to:
  /// **'Woodland Tunic'**
  String get lookKidOutfitGlowcap;

  /// No description provided for @lookKidHatGlowcap.
  ///
  /// In en, this message translates to:
  /// **'Mushroom Cap'**
  String get lookKidHatGlowcap;

  /// No description provided for @lookKidPocketGlowcap.
  ///
  /// In en, this message translates to:
  /// **'Little Toadstool'**
  String get lookKidPocketGlowcap;

  /// No description provided for @lookKidBackGlowcap.
  ///
  /// In en, this message translates to:
  /// **'Glow Wings'**
  String get lookKidBackGlowcap;

  /// No description provided for @lookWhistle.
  ///
  /// In en, this message translates to:
  /// **'Snowbell Express'**
  String get lookWhistle;

  /// No description provided for @lookKidToyWhistle.
  ///
  /// In en, this message translates to:
  /// **'Toy Locomotive'**
  String get lookKidToyWhistle;

  /// No description provided for @lookKidOutfitWhistle.
  ///
  /// In en, this message translates to:
  /// **'Railway Jacket'**
  String get lookKidOutfitWhistle;

  /// No description provided for @lookKidHatWhistle.
  ///
  /// In en, this message translates to:
  /// **'Conductor Cap'**
  String get lookKidHatWhistle;

  /// No description provided for @lookKidPocketWhistle.
  ///
  /// In en, this message translates to:
  /// **'Station Watch'**
  String get lookKidPocketWhistle;

  /// No description provided for @lookKidBackWhistle.
  ///
  /// In en, this message translates to:
  /// **'Rolling Luggage'**
  String get lookKidBackWhistle;

  /// No description provided for @mapAmberBasin.
  ///
  /// In en, this message translates to:
  /// **'Amber Basin'**
  String get mapAmberBasin;

  /// No description provided for @mapAmberBasinSub.
  ///
  /// In en, this message translates to:
  /// **'Trace a vanished herd from one footprint to a hall of bones'**
  String get mapAmberBasinSub;

  /// No description provided for @bossAmberBasin.
  ///
  /// In en, this message translates to:
  /// **'Talas'**
  String get bossAmberBasin;

  /// No description provided for @bossTitleAmberBasin.
  ///
  /// In en, this message translates to:
  /// **'Curator of Lost Ages'**
  String get bossTitleAmberBasin;

  /// No description provided for @stageAmberBasin1.
  ///
  /// In en, this message translates to:
  /// **'Footprints in the Sand'**
  String get stageAmberBasin1;

  /// No description provided for @stageAmberBasin2.
  ///
  /// In en, this message translates to:
  /// **'The Amber Hoist'**
  String get stageAmberBasin2;

  /// No description provided for @stageAmberBasin3.
  ///
  /// In en, this message translates to:
  /// **'A Dragonfly in Time'**
  String get stageAmberBasin3;

  /// No description provided for @stageAmberBasin4.
  ///
  /// In en, this message translates to:
  /// **'Circles in Stone'**
  String get stageAmberBasin4;

  /// No description provided for @stageAmberBasin5.
  ///
  /// In en, this message translates to:
  /// **'A Tent of Clues'**
  String get stageAmberBasin5;

  /// No description provided for @stageAmberBasin6.
  ///
  /// In en, this message translates to:
  /// **'Brush Away the Dust'**
  String get stageAmberBasin6;

  /// No description provided for @stageAmberBasin7.
  ///
  /// In en, this message translates to:
  /// **'The Field Journal'**
  String get stageAmberBasin7;

  /// No description provided for @stageAmberBasin8.
  ///
  /// In en, this message translates to:
  /// **'The Missing Horn'**
  String get stageAmberBasin8;

  /// No description provided for @stageAmberBasin9.
  ///
  /// In en, this message translates to:
  /// **'A Herd Reunited'**
  String get stageAmberBasin9;

  /// No description provided for @stageAmberBasin10.
  ///
  /// In en, this message translates to:
  /// **'Hall of Giants'**
  String get stageAmberBasin10;

  /// No description provided for @mapJadeHighlands.
  ///
  /// In en, this message translates to:
  /// **'Jade Highlands'**
  String get mapJadeHighlands;

  /// No description provided for @mapJadeHighlandsSub.
  ///
  /// In en, this message translates to:
  /// **'Carry the first tea of spring to the mountain pavilion'**
  String get mapJadeHighlandsSub;

  /// No description provided for @bossJadeHighlands.
  ///
  /// In en, this message translates to:
  /// **'Meilin'**
  String get bossJadeHighlands;

  /// No description provided for @bossTitleJadeHighlands.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Spring Harvest'**
  String get bossTitleJadeHighlands;

  /// No description provided for @stageJadeHighlands1.
  ///
  /// In en, this message translates to:
  /// **'A Cart at Sunrise'**
  String get stageJadeHighlands1;

  /// No description provided for @stageJadeHighlands2.
  ///
  /// In en, this message translates to:
  /// **'The First Picking'**
  String get stageJadeHighlands2;

  /// No description provided for @stageJadeHighlands3.
  ///
  /// In en, this message translates to:
  /// **'Leaves on the Wind'**
  String get stageJadeHighlands3;

  /// No description provided for @stageJadeHighlands4.
  ///
  /// In en, this message translates to:
  /// **'Across the Terraces'**
  String get stageJadeHighlands4;

  /// No description provided for @stageJadeHighlands5.
  ///
  /// In en, this message translates to:
  /// **'Wake the Waterwheel'**
  String get stageJadeHighlands5;

  /// No description provided for @stageJadeHighlands6.
  ///
  /// In en, this message translates to:
  /// **'A Hint of Jasmine'**
  String get stageJadeHighlands6;

  /// No description provided for @stageJadeHighlands7.
  ///
  /// In en, this message translates to:
  /// **'The Porcelain Seal'**
  String get stageJadeHighlands7;

  /// No description provided for @stageJadeHighlands8.
  ///
  /// In en, this message translates to:
  /// **'Guests in the Mist'**
  String get stageJadeHighlands8;

  /// No description provided for @stageJadeHighlands9.
  ///
  /// In en, this message translates to:
  /// **'Three Quiet Breaths'**
  String get stageJadeHighlands9;

  /// No description provided for @stageJadeHighlands10.
  ///
  /// In en, this message translates to:
  /// **'The First Cup'**
  String get stageJadeHighlands10;

  /// No description provided for @lookRelic.
  ///
  /// In en, this message translates to:
  /// **'Amber Curator'**
  String get lookRelic;

  /// No description provided for @lookWeaponRelic.
  ///
  /// In en, this message translates to:
  /// **'Fern Lens'**
  String get lookWeaponRelic;

  /// No description provided for @lookOutfitRelic.
  ///
  /// In en, this message translates to:
  /// **'Field Coat'**
  String get lookOutfitRelic;

  /// No description provided for @lookHatRelic.
  ///
  /// In en, this message translates to:
  /// **'Horned Sun Hat'**
  String get lookHatRelic;

  /// No description provided for @lookOffhandRelic.
  ///
  /// In en, this message translates to:
  /// **'Ammonite Guard'**
  String get lookOffhandRelic;

  /// No description provided for @lookBackRelic.
  ///
  /// In en, this message translates to:
  /// **'Survey Pack'**
  String get lookBackRelic;

  /// No description provided for @lookSencha.
  ///
  /// In en, this message translates to:
  /// **'Tea Envoy'**
  String get lookSencha;

  /// No description provided for @lookWeaponSencha.
  ///
  /// In en, this message translates to:
  /// **'Spring Blossom Staff'**
  String get lookWeaponSencha;

  /// No description provided for @lookOutfitSencha.
  ///
  /// In en, this message translates to:
  /// **'Jade Robe'**
  String get lookOutfitSencha;

  /// No description provided for @lookHatSencha.
  ///
  /// In en, this message translates to:
  /// **'Bamboo Hat'**
  String get lookHatSencha;

  /// No description provided for @lookOffhandSencha.
  ///
  /// In en, this message translates to:
  /// **'Jasmine Teapot'**
  String get lookOffhandSencha;

  /// No description provided for @lookBackSencha.
  ///
  /// In en, this message translates to:
  /// **'Camellia Parasol'**
  String get lookBackSencha;

  /// No description provided for @lookHatch.
  ///
  /// In en, this message translates to:
  /// **'Dino Daycare'**
  String get lookHatch;

  /// No description provided for @lookKidToyHatch.
  ///
  /// In en, this message translates to:
  /// **'Dinosaur Puppet'**
  String get lookKidToyHatch;

  /// No description provided for @lookKidOutfitHatch.
  ///
  /// In en, this message translates to:
  /// **'Striped Romper'**
  String get lookKidOutfitHatch;

  /// No description provided for @lookKidHatHatch.
  ///
  /// In en, this message translates to:
  /// **'Baby Bronto Hat'**
  String get lookKidHatHatch;

  /// No description provided for @lookKidPocketHatch.
  ///
  /// In en, this message translates to:
  /// **'Speckled Egg'**
  String get lookKidPocketHatch;

  /// No description provided for @lookKidBackHatch.
  ///
  /// In en, this message translates to:
  /// **'Plush Spines'**
  String get lookKidBackHatch;

  /// No description provided for @lookMacaron.
  ///
  /// In en, this message translates to:
  /// **'Picnic Host'**
  String get lookMacaron;

  /// No description provided for @lookKidToyMacaron.
  ///
  /// In en, this message translates to:
  /// **'Macaron Stack'**
  String get lookKidToyMacaron;

  /// No description provided for @lookKidOutfitMacaron.
  ///
  /// In en, this message translates to:
  /// **'Icing Apron'**
  String get lookKidOutfitMacaron;

  /// No description provided for @lookKidHatMacaron.
  ///
  /// In en, this message translates to:
  /// **'Sugar Bonnet'**
  String get lookKidHatMacaron;

  /// No description provided for @lookKidPocketMacaron.
  ///
  /// In en, this message translates to:
  /// **'Smiling Teacup'**
  String get lookKidPocketMacaron;

  /// No description provided for @lookKidBackMacaron.
  ///
  /// In en, this message translates to:
  /// **'Picnic Treats'**
  String get lookKidBackMacaron;

  /// No description provided for @mapMoonfenCrossing.
  ///
  /// In en, this message translates to:
  /// **'Moonfen Crossing'**
  String get mapMoonfenCrossing;

  /// No description provided for @mapMoonfenCrossingSub.
  ///
  /// In en, this message translates to:
  /// **'Carry a lost lullaby across the water to the moon tree'**
  String get mapMoonfenCrossingSub;

  /// No description provided for @bossMoonfenCrossing.
  ///
  /// In en, this message translates to:
  /// **'Neyra'**
  String get bossMoonfenCrossing;

  /// No description provided for @bossTitleMoonfenCrossing.
  ///
  /// In en, this message translates to:
  /// **'Ferrywoman of Songs'**
  String get bossTitleMoonfenCrossing;

  /// No description provided for @stageMoonfenCrossing1.
  ///
  /// In en, this message translates to:
  /// **'The Silent Boat'**
  String get stageMoonfenCrossing1;

  /// No description provided for @stageMoonfenCrossing2.
  ///
  /// In en, this message translates to:
  /// **'A Song Beneath the Reeds'**
  String get stageMoonfenCrossing2;

  /// No description provided for @stageMoonfenCrossing3.
  ///
  /// In en, this message translates to:
  /// **'The Lantern Code'**
  String get stageMoonfenCrossing3;

  /// No description provided for @stageMoonfenCrossing4.
  ///
  /// In en, this message translates to:
  /// **'Under the Wisteria'**
  String get stageMoonfenCrossing4;

  /// No description provided for @stageMoonfenCrossing5.
  ///
  /// In en, this message translates to:
  /// **'An Echo in the Arch'**
  String get stageMoonfenCrossing5;

  /// No description provided for @stageMoonfenCrossing6.
  ///
  /// In en, this message translates to:
  /// **'The Heron’s Reply'**
  String get stageMoonfenCrossing6;

  /// No description provided for @stageMoonfenCrossing7.
  ///
  /// In en, this message translates to:
  /// **'A Trail of Fireflies'**
  String get stageMoonfenCrossing7;

  /// No description provided for @stageMoonfenCrossing8.
  ///
  /// In en, this message translates to:
  /// **'Through the Tangled Roots'**
  String get stageMoonfenCrossing8;

  /// No description provided for @stageMoonfenCrossing9.
  ///
  /// In en, this message translates to:
  /// **'The Missing Note'**
  String get stageMoonfenCrossing9;

  /// No description provided for @stageMoonfenCrossing10.
  ///
  /// In en, this message translates to:
  /// **'Lullaby for the Moon'**
  String get stageMoonfenCrossing10;

  /// No description provided for @mapKitewindBluffs.
  ///
  /// In en, this message translates to:
  /// **'Kitewind Bluffs'**
  String get mapKitewindBluffs;

  /// No description provided for @mapKitewindBluffsSub.
  ///
  /// In en, this message translates to:
  /// **'Follow a runaway kite to the harvest fair above the cliffs'**
  String get mapKitewindBluffsSub;

  /// No description provided for @bossKitewindBluffs.
  ///
  /// In en, this message translates to:
  /// **'Avel'**
  String get bossKitewindBluffs;

  /// No description provided for @bossTitleKitewindBluffs.
  ///
  /// In en, this message translates to:
  /// **'Master of Tailwinds'**
  String get bossTitleKitewindBluffs;

  /// No description provided for @stageKitewindBluffs1.
  ///
  /// In en, this message translates to:
  /// **'The Broken Spool'**
  String get stageKitewindBluffs1;

  /// No description provided for @stageKitewindBluffs2.
  ///
  /// In en, this message translates to:
  /// **'A Red Wing Rises'**
  String get stageKitewindBluffs2;

  /// No description provided for @stageKitewindBluffs3.
  ///
  /// In en, this message translates to:
  /// **'Ribbons in the Wheat'**
  String get stageKitewindBluffs3;

  /// No description provided for @stageKitewindBluffs4.
  ///
  /// In en, this message translates to:
  /// **'Beyond the Stone Wall'**
  String get stageKitewindBluffs4;

  /// No description provided for @stageKitewindBluffs5.
  ///
  /// In en, this message translates to:
  /// **'Four Turning Sails'**
  String get stageKitewindBluffs5;

  /// No description provided for @stageKitewindBluffs6.
  ///
  /// In en, this message translates to:
  /// **'Wind Through the Mill'**
  String get stageKitewindBluffs6;

  /// No description provided for @stageKitewindBluffs7.
  ///
  /// In en, this message translates to:
  /// **'A Basket of Apples'**
  String get stageKitewindBluffs7;

  /// No description provided for @stageKitewindBluffs8.
  ///
  /// In en, this message translates to:
  /// **'The Cart at Rest'**
  String get stageKitewindBluffs8;

  /// No description provided for @stageKitewindBluffs9.
  ///
  /// In en, this message translates to:
  /// **'Caught in the Oak'**
  String get stageKitewindBluffs9;

  /// No description provided for @stageKitewindBluffs10.
  ///
  /// In en, this message translates to:
  /// **'The Harvest Fair'**
  String get stageKitewindBluffs10;

  /// No description provided for @bossBuddyOtter.
  ///
  /// In en, this message translates to:
  /// **'Ripple'**
  String get bossBuddyOtter;

  /// No description provided for @bossBuddyLamb.
  ///
  /// In en, this message translates to:
  /// **'Tufty'**
  String get bossBuddyLamb;

  /// No description provided for @lookLullaby.
  ///
  /// In en, this message translates to:
  /// **'Moon Ferrykeeper'**
  String get lookLullaby;

  /// No description provided for @lookWeaponLullaby.
  ///
  /// In en, this message translates to:
  /// **'Crescent Oar'**
  String get lookWeaponLullaby;

  /// No description provided for @lookOutfitLullaby.
  ///
  /// In en, this message translates to:
  /// **'Ripple Robes'**
  String get lookOutfitLullaby;

  /// No description provided for @lookHatLullaby.
  ///
  /// In en, this message translates to:
  /// **'Heron Diadem'**
  String get lookHatLullaby;

  /// No description provided for @lookOffhandLullaby.
  ///
  /// In en, this message translates to:
  /// **'River Lyre'**
  String get lookOffhandLullaby;

  /// No description provided for @lookBackLullaby.
  ///
  /// In en, this message translates to:
  /// **'Mist Veil'**
  String get lookBackLullaby;

  /// No description provided for @lookKestrel.
  ///
  /// In en, this message translates to:
  /// **'Kite Marshal'**
  String get lookKestrel;

  /// No description provided for @lookWeaponKestrel.
  ///
  /// In en, this message translates to:
  /// **'Falcon Standard'**
  String get lookWeaponKestrel;

  /// No description provided for @lookOutfitKestrel.
  ///
  /// In en, this message translates to:
  /// **'Harvest Jacket'**
  String get lookOutfitKestrel;

  /// No description provided for @lookHatKestrel.
  ///
  /// In en, this message translates to:
  /// **'Wind Rider Cap'**
  String get lookHatKestrel;

  /// No description provided for @lookOffhandKestrel.
  ///
  /// In en, this message translates to:
  /// **'Brass Reel'**
  String get lookOffhandKestrel;

  /// No description provided for @lookBackKestrel.
  ///
  /// In en, this message translates to:
  /// **'Scarlet Pinions'**
  String get lookBackKestrel;

  /// No description provided for @lookLotus.
  ///
  /// In en, this message translates to:
  /// **'Pond Player'**
  String get lookLotus;

  /// No description provided for @lookKidToyLotus.
  ///
  /// In en, this message translates to:
  /// **'Lily Banjo'**
  String get lookKidToyLotus;

  /// No description provided for @lookKidOutfitLotus.
  ///
  /// In en, this message translates to:
  /// **'Lotus Smock'**
  String get lookKidOutfitLotus;

  /// No description provided for @lookKidHatLotus.
  ///
  /// In en, this message translates to:
  /// **'Frog Cap'**
  String get lookKidHatLotus;

  /// No description provided for @lookKidPocketLotus.
  ///
  /// In en, this message translates to:
  /// **'Rubber Duckling'**
  String get lookKidPocketLotus;

  /// No description provided for @lookKidBackLotus.
  ///
  /// In en, this message translates to:
  /// **'Cattail Pack'**
  String get lookKidBackLotus;

  /// No description provided for @lookWhirl.
  ///
  /// In en, this message translates to:
  /// **'Cloud Scout'**
  String get lookWhirl;

  /// No description provided for @lookKidToyWhirl.
  ///
  /// In en, this message translates to:
  /// **'Whirligig'**
  String get lookKidToyWhirl;

  /// No description provided for @lookKidOutfitWhirl.
  ///
  /// In en, this message translates to:
  /// **'Aviator Suit'**
  String get lookKidOutfitWhirl;

  /// No description provided for @lookKidHatWhirl.
  ///
  /// In en, this message translates to:
  /// **'Goggle Beanie'**
  String get lookKidHatWhirl;

  /// No description provided for @lookKidPocketWhirl.
  ///
  /// In en, this message translates to:
  /// **'Toy Biplane'**
  String get lookKidPocketWhirl;

  /// No description provided for @lookKidBackWhirl.
  ///
  /// In en, this message translates to:
  /// **'Cloud Wings'**
  String get lookKidBackWhirl;

  /// No description provided for @lookRosalie.
  ///
  /// In en, this message translates to:
  /// **'Rose Garden'**
  String get lookRosalie;

  /// No description provided for @lookWeaponRosalie.
  ///
  /// In en, this message translates to:
  /// **'Wrapped Roses'**
  String get lookWeaponRosalie;

  /// No description provided for @lookOutfitRosalie.
  ///
  /// In en, this message translates to:
  /// **'Rosebud Ball Gown'**
  String get lookOutfitRosalie;

  /// No description provided for @lookHatRosalie.
  ///
  /// In en, this message translates to:
  /// **'Garden Rose Crown'**
  String get lookHatRosalie;

  /// No description provided for @lookOffhandRosalie.
  ///
  /// In en, this message translates to:
  /// **'Quilted Handbag'**
  String get lookOffhandRosalie;

  /// No description provided for @lookBackRosalie.
  ///
  /// In en, this message translates to:
  /// **'Blush Satin Bow'**
  String get lookBackRosalie;

  /// No description provided for @lookCinnamon.
  ///
  /// In en, this message translates to:
  /// **'Cinnamon Café'**
  String get lookCinnamon;

  /// No description provided for @lookWeaponCinnamon.
  ///
  /// In en, this message translates to:
  /// **'Hot Chocolate'**
  String get lookWeaponCinnamon;

  /// No description provided for @lookOutfitCinnamon.
  ///
  /// In en, this message translates to:
  /// **'Cable Knit & Plaid'**
  String get lookOutfitCinnamon;

  /// No description provided for @lookHatCinnamon.
  ///
  /// In en, this message translates to:
  /// **'Pom-pom Beret'**
  String get lookHatCinnamon;

  /// No description provided for @lookOffhandCinnamon.
  ///
  /// In en, this message translates to:
  /// **'Croissant Bag'**
  String get lookOffhandCinnamon;

  /// No description provided for @lookBackCinnamon.
  ///
  /// In en, this message translates to:
  /// **'Fireside Scarf'**
  String get lookBackCinnamon;

  /// No description provided for @lookLagoon.
  ///
  /// In en, this message translates to:
  /// **'Sea Glass Waltz'**
  String get lookLagoon;

  /// No description provided for @lookWeaponLagoon.
  ///
  /// In en, this message translates to:
  /// **'Tidepool Mirror'**
  String get lookWeaponLagoon;

  /// No description provided for @lookOutfitLagoon.
  ///
  /// In en, this message translates to:
  /// **'Mermaid Gown'**
  String get lookOutfitLagoon;

  /// No description provided for @lookHatLagoon.
  ///
  /// In en, this message translates to:
  /// **'Pearl Hair Chain'**
  String get lookHatLagoon;

  /// No description provided for @lookOffhandLagoon.
  ///
  /// In en, this message translates to:
  /// **'Scallop Clutch'**
  String get lookOffhandLagoon;

  /// No description provided for @lookBackLagoon.
  ///
  /// In en, this message translates to:
  /// **'Seafoam Stole'**
  String get lookBackLagoon;

  /// No description provided for @lookMarigold.
  ///
  /// In en, this message translates to:
  /// **'Summer Stroll'**
  String get lookMarigold;

  /// No description provided for @lookWeaponMarigold.
  ///
  /// In en, this message translates to:
  /// **'Lace Parasol'**
  String get lookWeaponMarigold;

  /// No description provided for @lookOutfitMarigold.
  ///
  /// In en, this message translates to:
  /// **'Poppy Sundress'**
  String get lookOutfitMarigold;

  /// No description provided for @lookHatMarigold.
  ///
  /// In en, this message translates to:
  /// **'Ribbon Sun Hat'**
  String get lookHatMarigold;

  /// No description provided for @lookOffhandMarigold.
  ///
  /// In en, this message translates to:
  /// **'Lemon Satchel'**
  String get lookOffhandMarigold;

  /// No description provided for @lookBackMarigold.
  ///
  /// In en, this message translates to:
  /// **'Meadow Sash'**
  String get lookBackMarigold;

  /// No description provided for @lookNocturne.
  ///
  /// In en, this message translates to:
  /// **'Midnight Ballet'**
  String get lookNocturne;

  /// No description provided for @lookWeaponNocturne.
  ///
  /// In en, this message translates to:
  /// **'Feather Fan'**
  String get lookWeaponNocturne;

  /// No description provided for @lookOutfitNocturne.
  ///
  /// In en, this message translates to:
  /// **'Twilight Tutu'**
  String get lookOutfitNocturne;

  /// No description provided for @lookHatNocturne.
  ///
  /// In en, this message translates to:
  /// **'Prima Tiara'**
  String get lookHatNocturne;

  /// No description provided for @lookOffhandNocturne.
  ///
  /// In en, this message translates to:
  /// **'Velvet Music Box'**
  String get lookOffhandNocturne;

  /// No description provided for @lookBackNocturne.
  ///
  /// In en, this message translates to:
  /// **'Black Swan Wings'**
  String get lookBackNocturne;

  /// No description provided for @lookLunaria.
  ///
  /// In en, this message translates to:
  /// **'Bellflower Fairy'**
  String get lookLunaria;

  /// No description provided for @lookWeaponLunaria.
  ///
  /// In en, this message translates to:
  /// **'Lily Lantern'**
  String get lookWeaponLunaria;

  /// No description provided for @lookOutfitLunaria.
  ///
  /// In en, this message translates to:
  /// **'Woodland Petals'**
  String get lookOutfitLunaria;

  /// No description provided for @lookHatLunaria.
  ///
  /// In en, this message translates to:
  /// **'Bellflower Garland'**
  String get lookHatLunaria;

  /// No description provided for @lookOffhandLunaria.
  ///
  /// In en, this message translates to:
  /// **'Acorn Purse'**
  String get lookOffhandLunaria;

  /// No description provided for @lookBackLunaria.
  ///
  /// In en, this message translates to:
  /// **'Luna Moth Wings'**
  String get lookBackLunaria;

  /// No description provided for @lookJubilee.
  ///
  /// In en, this message translates to:
  /// **'Cherry Twirl'**
  String get lookJubilee;

  /// No description provided for @lookKidToyJubilee.
  ///
  /// In en, this message translates to:
  /// **'Cherry Twins'**
  String get lookKidToyJubilee;

  /// No description provided for @lookKidOutfitJubilee.
  ///
  /// In en, this message translates to:
  /// **'Polka Dot Dress'**
  String get lookKidOutfitJubilee;

  /// No description provided for @lookKidHatJubilee.
  ///
  /// In en, this message translates to:
  /// **'Gingham Bow'**
  String get lookKidHatJubilee;

  /// No description provided for @lookKidPocketJubilee.
  ///
  /// In en, this message translates to:
  /// **'Cake Slice Bag'**
  String get lookKidPocketJubilee;

  /// No description provided for @lookKidBackJubilee.
  ///
  /// In en, this message translates to:
  /// **'Party Ribbon'**
  String get lookKidBackJubilee;

  /// No description provided for @lookBiscuit.
  ///
  /// In en, this message translates to:
  /// **'Bunny Cuddles'**
  String get lookBiscuit;

  /// No description provided for @lookKidToyBiscuit.
  ///
  /// In en, this message translates to:
  /// **'Bunny Plush'**
  String get lookKidToyBiscuit;

  /// No description provided for @lookKidOutfitBiscuit.
  ///
  /// In en, this message translates to:
  /// **'Lavender Cardigan'**
  String get lookKidOutfitBiscuit;

  /// No description provided for @lookKidHatBiscuit.
  ///
  /// In en, this message translates to:
  /// **'Floppy Ear Hat'**
  String get lookKidHatBiscuit;

  /// No description provided for @lookKidPocketBiscuit.
  ///
  /// In en, this message translates to:
  /// **'Cookie Pocket'**
  String get lookKidPocketBiscuit;

  /// No description provided for @lookKidBackBiscuit.
  ///
  /// In en, this message translates to:
  /// **'Snuggle Wrap'**
  String get lookKidBackBiscuit;

  /// No description provided for @lookMinnow.
  ///
  /// In en, this message translates to:
  /// **'Coral Carousel'**
  String get lookMinnow;

  /// No description provided for @lookKidToyMinnow.
  ///
  /// In en, this message translates to:
  /// **'Seahorse Plush'**
  String get lookKidToyMinnow;

  /// No description provided for @lookKidOutfitMinnow.
  ///
  /// In en, this message translates to:
  /// **'Lagoon Scales'**
  String get lookKidOutfitMinnow;

  /// No description provided for @lookKidHatMinnow.
  ///
  /// In en, this message translates to:
  /// **'Starfish Band'**
  String get lookKidHatMinnow;

  /// No description provided for @lookKidPocketMinnow.
  ///
  /// In en, this message translates to:
  /// **'Little Conch'**
  String get lookKidPocketMinnow;

  /// No description provided for @lookKidBackMinnow.
  ///
  /// In en, this message translates to:
  /// **'Ribbon Fins'**
  String get lookKidBackMinnow;

  /// No description provided for @lookViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet Pixie'**
  String get lookViolet;

  /// No description provided for @lookKidToyViolet.
  ///
  /// In en, this message translates to:
  /// **'Bumble Buddy'**
  String get lookKidToyViolet;

  /// No description provided for @lookKidOutfitViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet Skirt'**
  String get lookKidOutfitViolet;

  /// No description provided for @lookKidHatViolet.
  ///
  /// In en, this message translates to:
  /// **'Daisy Boppers'**
  String get lookKidHatViolet;

  /// No description provided for @lookKidPocketViolet.
  ///
  /// In en, this message translates to:
  /// **'Ladybug Bag'**
  String get lookKidPocketViolet;

  /// No description provided for @lookKidBackViolet.
  ///
  /// In en, this message translates to:
  /// **'Dragonfly Wings'**
  String get lookKidBackViolet;

  /// No description provided for @lookJellybean.
  ///
  /// In en, this message translates to:
  /// **'Rainbow Roller'**
  String get lookJellybean;

  /// No description provided for @lookKidToyJellybean.
  ///
  /// In en, this message translates to:
  /// **'Dance Ribbon'**
  String get lookKidToyJellybean;

  /// No description provided for @lookKidOutfitJellybean.
  ///
  /// In en, this message translates to:
  /// **'Skating Dress'**
  String get lookKidOutfitJellybean;

  /// No description provided for @lookKidHatJellybean.
  ///
  /// In en, this message translates to:
  /// **'Heart Visor'**
  String get lookKidHatJellybean;

  /// No description provided for @lookKidPocketJellybean.
  ///
  /// In en, this message translates to:
  /// **'Roller Skate Bag'**
  String get lookKidPocketJellybean;

  /// No description provided for @lookKidBackJellybean.
  ///
  /// In en, this message translates to:
  /// **'Rainbow Streamers'**
  String get lookKidBackJellybean;

  /// No description provided for @lookCygnet.
  ///
  /// In en, this message translates to:
  /// **'Little Swan'**
  String get lookCygnet;

  /// No description provided for @lookKidToyCygnet.
  ///
  /// In en, this message translates to:
  /// **'Swan Plush'**
  String get lookKidToyCygnet;

  /// No description provided for @lookKidOutfitCygnet.
  ///
  /// In en, this message translates to:
  /// **'Snowdrop Tutu'**
  String get lookKidOutfitCygnet;

  /// No description provided for @lookKidHatCygnet.
  ///
  /// In en, this message translates to:
  /// **'Swan Bow'**
  String get lookKidHatCygnet;

  /// No description provided for @lookKidPocketCygnet.
  ///
  /// In en, this message translates to:
  /// **'Satin Slippers'**
  String get lookKidPocketCygnet;

  /// No description provided for @lookKidBackCygnet.
  ///
  /// In en, this message translates to:
  /// **'Downy Wings'**
  String get lookKidBackCygnet;

  /// No description provided for @guideCenter.
  ///
  /// In en, this message translates to:
  /// **'Guides & practice'**
  String get guideCenter;

  /// No description provided for @guideOpen.
  ///
  /// In en, this message translates to:
  /// **'Show me'**
  String get guideOpen;

  /// No description provided for @guideDismissTip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss this tip'**
  String get guideDismissTip;

  /// No description provided for @guideSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip guide'**
  String get guideSkip;

  /// No description provided for @guideNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get guideNext;

  /// No description provided for @guideBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get guideBack;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get guideDone;

  /// No description provided for @guideReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get guideReplay;

  /// No description provided for @guideResume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get guideResume;

  /// No description provided for @guideReset.
  ///
  /// In en, this message translates to:
  /// **'Reset guides'**
  String get guideReset;

  /// No description provided for @guideConfirm.
  ///
  /// In en, this message translates to:
  /// **'Start the guides again in this world? Your coins, progress, settings and downloads will stay as they are.'**
  String get guideConfirm;

  /// No description provided for @guideCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get guideCancel;

  /// No description provided for @guideNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get guideNew;

  /// No description provided for @guideStarted.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get guideStarted;

  /// No description provided for @guideSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get guideSkipped;

  /// No description provided for @guideCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get guideCompleted;

  /// No description provided for @guidePlay.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get guidePlay;

  /// No description provided for @guideTry.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get guideTry;

  /// No description provided for @guideAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get guideAgain;

  /// No description provided for @guideSafe.
  ///
  /// In en, this message translates to:
  /// **'Untimed practice · No points or costs'**
  String get guideSafe;

  /// No description provided for @guideSuccess.
  ///
  /// In en, this message translates to:
  /// **'You did it!'**
  String get guideSuccess;

  /// No description provided for @guideRetry.
  ///
  /// In en, this message translates to:
  /// **'Almost! Check the clue and try again.'**
  String get guideRetry;

  /// No description provided for @guideLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get guideLocked;

  /// No description provided for @guideUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get guideUnlocked;

  /// No description provided for @guideLockReason.
  ///
  /// In en, this message translates to:
  /// **'Earn a star just before this place first.'**
  String get guideLockReason;

  /// No description provided for @guideSampleHat.
  ///
  /// In en, this message translates to:
  /// **'Try the hat'**
  String get guideSampleHat;

  /// No description provided for @guideSampleOff.
  ///
  /// In en, this message translates to:
  /// **'Take it off'**
  String get guideSampleOff;

  /// No description provided for @guideReveal.
  ///
  /// In en, this message translates to:
  /// **'Show meaning'**
  String get guideReveal;

  /// No description provided for @guideForget.
  ///
  /// In en, this message translates to:
  /// **'Still learning'**
  String get guideForget;

  /// No description provided for @guideRecall.
  ///
  /// In en, this message translates to:
  /// **'I knew it'**
  String get guideRecall;

  /// No description provided for @guideSoon.
  ///
  /// In en, this message translates to:
  /// **'Review sooner while the word is fresh.'**
  String get guideSoon;

  /// No description provided for @guideLater.
  ///
  /// In en, this message translates to:
  /// **'A longer gap helps test your memory.'**
  String get guideLater;

  /// No description provided for @guidePair.
  ///
  /// In en, this message translates to:
  /// **'English, then Persian'**
  String get guidePair;

  /// No description provided for @guideReverse.
  ///
  /// In en, this message translates to:
  /// **'Persian, then English'**
  String get guideReverse;

  /// No description provided for @guidePairCorrect.
  ///
  /// In en, this message translates to:
  /// **'First “sun”, then “خورشید”.'**
  String get guidePairCorrect;

  /// No description provided for @guideListen.
  ///
  /// In en, this message translates to:
  /// **'Hear “sun”'**
  String get guideListen;

  /// No description provided for @guideMuted.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation is off. You can enable it in Settings.'**
  String get guideMuted;

  /// No description provided for @guideSun.
  ///
  /// In en, this message translates to:
  /// **'sun · خورشید'**
  String get guideSun;

  /// No description provided for @guideError.
  ///
  /// In en, this message translates to:
  /// **'Guide progress could not be saved on this device.'**
  String get guideError;

  /// No description provided for @guideKidWelcome.
  ///
  /// In en, this message translates to:
  /// **'Tap your buddy for a tip! Watch your level grow as you play.'**
  String get guideKidWelcome;

  /// No description provided for @guideAdultStore.
  ///
  /// In en, this message translates to:
  /// **'Learning is free. Store extras are optional. Check the price and terms before choosing anything.'**
  String get guideAdultStore;

  /// No description provided for @guideKidArmory.
  ///
  /// In en, this message translates to:
  /// **'Pick a buddy you own. A new friend or a level up can cost coins. Check the number first!'**
  String get guideKidArmory;

  /// No description provided for @guideKidBoss.
  ///
  /// In en, this message translates to:
  /// **'Help your word buddy finish the sentence. In a live round, tap the star inside its ring for a boost.'**
  String get guideKidBoss;

  /// No description provided for @guideHint.
  ///
  /// In en, this message translates to:
  /// **'Your level grows as you earn XP. Tap the compass to learn how to play and upgrade your hero.'**
  String get guideHint;

  /// No description provided for @guideControls.
  ///
  /// In en, this message translates to:
  /// **'Answer buttons'**
  String get guideControls;

  /// No description provided for @guideKidTry.
  ///
  /// In en, this message translates to:
  /// **'Let’s try!'**
  String get guideKidTry;

  /// No description provided for @guideIntro.
  ///
  /// In en, this message translates to:
  /// **'Tap the compass on a screen for a guided visit. Practise here without using coins or changing progress.'**
  String get guideIntro;

  /// No description provided for @guidePlaces.
  ///
  /// In en, this message translates to:
  /// **'Explore the app'**
  String get guidePlaces;

  /// No description provided for @guideGames.
  ///
  /// In en, this message translates to:
  /// **'Practise the games'**
  String get guideGames;

  /// No description provided for @guideExample.
  ///
  /// In en, this message translates to:
  /// **'Practice only'**
  String get guideExample;

  /// No description provided for @guideDoneOrSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip to game'**
  String get guideDoneOrSkip;

  /// No description provided for @guideJourneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get guideJourneyTitle;

  /// No description provided for @guideJourney1.
  ///
  /// In en, this message translates to:
  /// **'Tap your hero for a tip. The level beside your coins grows as you earn XP.'**
  String get guideJourney1;

  /// No description provided for @guideJourney2.
  ///
  /// In en, this message translates to:
  /// **'Check the coin cost by the upgrade arrows. Open the outfit button to compare gear first.'**
  String get guideJourney2;

  /// No description provided for @guideJourney3.
  ///
  /// In en, this message translates to:
  /// **'Continue Adventure takes you to the next open stage. To replay an earlier one, open the map.'**
  String get guideJourney3;

  /// No description provided for @guideProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get guideProfileTitle;

  /// No description provided for @guideProfile1.
  ///
  /// In en, this message translates to:
  /// **'Edit your name here and confirm it. Your name is separate from your sign-in details.'**
  String get guideProfile1;

  /// No description provided for @guideProfile2.
  ///
  /// In en, this message translates to:
  /// **'Pick an unlocked character to bring them Home. Your equipment stays with this world.'**
  String get guideProfile2;

  /// No description provided for @guideSceneryTitle.
  ///
  /// In en, this message translates to:
  /// **'A view for Home'**
  String get guideSceneryTitle;

  /// No description provided for @guideScenery1.
  ///
  /// In en, this message translates to:
  /// **'Choose an available view for Home. Reaching an island adds its scenery to your choices.'**
  String get guideScenery1;

  /// No description provided for @guideScenery2.
  ///
  /// In en, this message translates to:
  /// **'Check the lock or coin price first. A matching outfit does not unlock its background.'**
  String get guideScenery2;

  /// No description provided for @guideMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Follow the trail'**
  String get guideMapTitle;

  /// No description provided for @guideMap1.
  ///
  /// In en, this message translates to:
  /// **'Scroll along the path and tap an open place to see its challenge. Which marker can you visit?'**
  String get guideMap1;

  /// No description provided for @guideMap2.
  ///
  /// In en, this message translates to:
  /// **'Earn a star on the previous stage to open the next one. Use Atlas to revisit an island.'**
  String get guideMap2;

  /// No description provided for @guideAtlasTitle.
  ///
  /// In en, this message translates to:
  /// **'Island atlas'**
  String get guideAtlasTitle;

  /// No description provided for @guideAtlas1.
  ///
  /// In en, this message translates to:
  /// **'Choose any open island. Earn at least one star at every place on it to reach the next island.'**
  String get guideAtlas1;

  /// No description provided for @guideStageTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you play'**
  String get guideStageTitle;

  /// No description provided for @guideStage1.
  ///
  /// In en, this message translates to:
  /// **'Check the goal and your hearts. If there are study words, tap a speaker to hear one before you start.'**
  String get guideStage1;

  /// No description provided for @guideStage2.
  ///
  /// In en, this message translates to:
  /// **'Play starts the activity shown here. Each game offers a safe first try. Open Pause to practise it again.'**
  String get guideStage2;

  /// No description provided for @guideArmoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your team and gear'**
  String get guideArmoryTitle;

  /// No description provided for @guideArmory1.
  ///
  /// In en, this message translates to:
  /// **'Pick a character you own. A price means recruiting costs coins. Upgrades raise your companion’s level.'**
  String get guideArmory1;

  /// No description provided for @guideArmory2.
  ///
  /// In en, this message translates to:
  /// **'Open Looks to try a full set. Pick a gear tab to mix individual pieces.'**
  String get guideArmory2;

  /// No description provided for @guideFittingTitle.
  ///
  /// In en, this message translates to:
  /// **'The fitting room'**
  String get guideFittingTitle;

  /// No description provided for @guideFitting1.
  ///
  /// In en, this message translates to:
  /// **'Switch between one piece and the full look. Try the sample hat here. Your real outfit stays put.'**
  String get guideFitting1;

  /// No description provided for @guideFitting2.
  ///
  /// In en, this message translates to:
  /// **'Select a piece to check its bonus and price. Buying spends coins. Once you own all five, you can equip the set.'**
  String get guideFitting2;

  /// No description provided for @guideLexiconTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a word'**
  String get guideLexiconTitle;

  /// No description provided for @guideLexicon1.
  ///
  /// In en, this message translates to:
  /// **'Search a word or pick a category. Narrow your list by English level or learning status.'**
  String get guideLexicon1;

  /// No description provided for @guideLexicon2.
  ///
  /// In en, this message translates to:
  /// **'Use the speaker on a word card to hear it. Try hearing “sun” here if speech is on.'**
  String get guideLexicon2;

  /// No description provided for @guideLexicon3.
  ///
  /// In en, this message translates to:
  /// **'Review appears when cards are due. Correct recalls space your next reviews farther apart.'**
  String get guideLexicon3;

  /// No description provided for @guideReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Smart review'**
  String get guideReviewTitle;

  /// No description provided for @guideReview1.
  ///
  /// In en, this message translates to:
  /// **'Recall “sun” before revealing it. Mark how you did here without changing your review schedule.'**
  String get guideReview1;

  /// No description provided for @guideReview2.
  ///
  /// In en, this message translates to:
  /// **'Pick a game to practise due words first. Spelling trains recall without answer choices.'**
  String get guideReview2;

  /// No description provided for @guideTrophiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Track your progress'**
  String get guideTrophiesTitle;

  /// No description provided for @guideTrophies1.
  ///
  /// In en, this message translates to:
  /// **'Compare your stars and accuracy. Replay a stage on the map to improve your best result.'**
  String get guideTrophies1;

  /// No description provided for @guideTrophies2.
  ///
  /// In en, this message translates to:
  /// **'Scroll to the achievements. Read a locked goal and choose one to work toward today.'**
  String get guideTrophies2;

  /// No description provided for @guideResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn from a round'**
  String get guideResultTitle;

  /// No description provided for @guideResult1.
  ///
  /// In en, this message translates to:
  /// **'Check your accuracy and rewards. Replay a stage to improve your best score.'**
  String get guideResult1;

  /// No description provided for @guideResult2.
  ///
  /// In en, this message translates to:
  /// **'Review any mistakes and listen to the answers. Play again to improve or move on when the next stage opens.'**
  String get guideResult2;

  /// No description provided for @guideLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your next read'**
  String get guideLibraryTitle;

  /// No description provided for @guideLibrary1.
  ///
  /// In en, this message translates to:
  /// **'Use search for a title or author. Browse the collections or genres to discover something new.'**
  String get guideLibrary1;

  /// No description provided for @guideLibrary2.
  ///
  /// In en, this message translates to:
  /// **'Open a cover for details. Continue brings you back to a recent read or listen. Downloads lists saved files.'**
  String get guideLibrary2;

  /// No description provided for @guideDownloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pack for offline use'**
  String get guideDownloadsTitle;

  /// No description provided for @guideDownloads1.
  ///
  /// In en, this message translates to:
  /// **'Open a title to save available text, translations or audio. Wait for the download to finish before going offline.'**
  String get guideDownloads1;

  /// No description provided for @guideDownloads2.
  ///
  /// In en, this message translates to:
  /// **'Check what is saved here. Removing downloads frees space, but you will need to fetch those files again.'**
  String get guideDownloads2;

  /// No description provided for @guideDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Inside a title'**
  String get guideDetailsTitle;

  /// No description provided for @guideDetails1.
  ///
  /// In en, this message translates to:
  /// **'Read opens the text. Listen uses a recording or a supported voice. Choose a part below to start there.'**
  String get guideDetails1;

  /// No description provided for @guideDetails2.
  ///
  /// In en, this message translates to:
  /// **'Check the downloads for this edition. Only available tracks and translations can be saved.'**
  String get guideDetails2;

  /// No description provided for @guideReaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Read with a word guide'**
  String get guideReaderTitle;

  /// No description provided for @guideReader1.
  ///
  /// In en, this message translates to:
  /// **'Tap an English word to explore its meaning without leaving the page. Try the word below.'**
  String get guideReader1;

  /// No description provided for @guideReader2.
  ///
  /// In en, this message translates to:
  /// **'Add a bookmark at a favourite line. Open the bookmark list to jump back. Continue also remembers your place.'**
  String get guideReader2;

  /// No description provided for @guideReader3.
  ///
  /// In en, this message translates to:
  /// **'Use headphones to listen or open reading settings to change text size and language where available.'**
  String get guideReader3;

  /// No description provided for @guideWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember a word'**
  String get guideWordTitle;

  /// No description provided for @guideWord1.
  ///
  /// In en, this message translates to:
  /// **'Listen to the word. Save it when available, or choose Known if you already understand it.'**
  String get guideWord1;

  /// No description provided for @guideWord2.
  ///
  /// In en, this message translates to:
  /// **'In Learn or Review, recall first. Reveal the meaning and rate yourself honestly. Try a sample.'**
  String get guideWord2;

  /// No description provided for @guidePlayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Listen your way'**
  String get guidePlayerTitle;

  /// No description provided for @guidePlayer1.
  ///
  /// In en, this message translates to:
  /// **'Use play or pause and jump between available parts. The bookmark action saves a spot for later.'**
  String get guidePlayer1;

  /// No description provided for @guidePlayer2.
  ///
  /// In en, this message translates to:
  /// **'Use the narration menu to switch tracks. With both languages available, try English first, then Persian.'**
  String get guidePlayer2;

  /// No description provided for @guidePlayer3.
  ///
  /// In en, this message translates to:
  /// **'Minimise to keep listening while you browse. Stop closes the player. Read along opens the text.'**
  String get guidePlayer3;

  /// No description provided for @guideMiniTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep listening'**
  String get guideMiniTitle;

  /// No description provided for @guideMini1.
  ///
  /// In en, this message translates to:
  /// **'Tap the title to expand the player. Pause here to keep your place or close the bar to stop.'**
  String get guideMini1;

  /// No description provided for @guideVoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading and voices'**
  String get guideVoicesTitle;

  /// No description provided for @guideVoices1.
  ///
  /// In en, this message translates to:
  /// **'Choose English or Persian to check the available voices. Preview one with speech enabled.'**
  String get guideVoices1;

  /// No description provided for @guideVoices2.
  ///
  /// In en, this message translates to:
  /// **'A language may need a device voice. Check voice settings before installing anything. Text is still readable without sound.'**
  String get guideVoices2;

  /// No description provided for @guideVoices3.
  ///
  /// In en, this message translates to:
  /// **'Adjust text size, pauses and speed to suit you. Paired listening needs a translation and both voices.'**
  String get guideVoices3;

  /// No description provided for @guideSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make it comfortable'**
  String get guideSettingsTitle;

  /// No description provided for @guideSettings1.
  ///
  /// In en, this message translates to:
  /// **'Choose a world and light or dark colours. Lower scenery quality for a lighter workload. Device reduced motion also works.'**
  String get guideSettings1;

  /// No description provided for @guideSettings2.
  ///
  /// In en, this message translates to:
  /// **'Change the app language here. Persian hints and spoken pronunciation each have their own switch.'**
  String get guideSettings2;

  /// No description provided for @guideSettings3.
  ///
  /// In en, this message translates to:
  /// **'Use Guides to replay a lesson. Reset clears guides only for this learner in this world.'**
  String get guideSettings3;

  /// No description provided for @guidePlacementTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your level'**
  String get guidePlacementTitle;

  /// No description provided for @guidePlacement1.
  ///
  /// In en, this message translates to:
  /// **'Choose the answer that seems right. Your result helps match word difficulty. You can retake placement in Settings.'**
  String get guidePlacement1;

  /// No description provided for @guideAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep a cloud copy'**
  String get guideAccountTitle;

  /// No description provided for @guideAccount1.
  ///
  /// In en, this message translates to:
  /// **'You can learn offline as a guest. To sync progress, use your own account on each device.'**
  String get guideAccount1;

  /// No description provided for @guideAccount2.
  ///
  /// In en, this message translates to:
  /// **'When signed in, check the last sync before changing devices. Sync again online if needed.'**
  String get guideAccount2;

  /// No description provided for @guideStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Free and optional'**
  String get guideStoreTitle;

  /// No description provided for @guideStore1.
  ///
  /// In en, this message translates to:
  /// **'Learning is free. Store extras are optional. If a price appears, check it with a grown-up before buying.'**
  String get guideStore1;

  /// No description provided for @guideStore2.
  ///
  /// In en, this message translates to:
  /// **'A pending purchase needs verification. Check its status before trying again. This guide never starts a purchase.'**
  String get guideStore2;

  /// No description provided for @guideOrchard1.
  ///
  /// In en, this message translates to:
  /// **'Read the clue and tap or swipe through the matching fruit. A slow option helps you aim.'**
  String get guideOrchard1;

  /// No description provided for @guideOrchard2.
  ///
  /// In en, this message translates to:
  /// **'Which fruit says “apple”? Tap or swipe it.'**
  String get guideOrchard2;

  /// No description provided for @guideForge1.
  ///
  /// In en, this message translates to:
  /// **'Build a word from left to right. Tap crystals or trace through them in order. Undo a letter before the last slot fills.'**
  String get guideForge1;

  /// No description provided for @guideForge2.
  ///
  /// In en, this message translates to:
  /// **'Spell “cat” with C, A, T.'**
  String get guideForge2;

  /// No description provided for @guideBridge1.
  ///
  /// In en, this message translates to:
  /// **'Each stone is a word. Put the subject before the verb to build a bridge. Tap a placed word to take it back.'**
  String get guideBridge1;

  /// No description provided for @guideBridge2.
  ///
  /// In en, this message translates to:
  /// **'Build “I like cats” in order.'**
  String get guideBridge2;

  /// No description provided for @guideBoss1.
  ///
  /// In en, this message translates to:
  /// **'Choose the missing word to land a hit. In a live round, catch the star in its ring for an extra boost.'**
  String get guideBoss1;

  /// No description provided for @guideBoss2.
  ///
  /// In en, this message translates to:
  /// **'I ___ happy. Choose the verb that goes with “I”.'**
  String get guideBoss2;

  /// No description provided for @guidePrism1.
  ///
  /// In en, this message translates to:
  /// **'Tap an answer to line up a shot. Check the path, then roll. You can also drag to aim and release.'**
  String get guidePrism1;

  /// No description provided for @guidePrism2.
  ///
  /// In en, this message translates to:
  /// **'Aim for “blue”, the colour of the sky. Roll the ball.'**
  String get guidePrism2;

  /// No description provided for @guideTreasure1.
  ///
  /// In en, this message translates to:
  /// **'Trace a path through nearby squares for gems, avoiding rocks. The path is optional. The chest you open is your answer.'**
  String get guideTreasure1;

  /// No description provided for @guideJourneyBonus.
  ///
  /// In en, this message translates to:
  /// **'Your companion levels up separately. These two percentages show the extra XP and coins you can earn.'**
  String get guideJourneyBonus;

  /// No description provided for @guideGearTitle.
  ///
  /// In en, this message translates to:
  /// **'Mix and match'**
  String get guideGearTitle;

  /// No description provided for @guideGear1.
  ///
  /// In en, this message translates to:
  /// **'Filter to owned pieces. Equip one, or take it off to restore the default for that slot.'**
  String get guideGear1;

  /// No description provided for @guideGearKid.
  ///
  /// In en, this message translates to:
  /// **'Find the things you own. Put one on, then take it off to change your buddy’s look.'**
  String get guideGearKid;

  /// No description provided for @guideGear2.
  ///
  /// In en, this message translates to:
  /// **'Tap a picture to preview. Which sample button lets you try a piece without spending coins?'**
  String get guideGear2;

  /// No description provided for @guideGearCost.
  ///
  /// In en, this message translates to:
  /// **'A price means buying costs coins. Try the preview instead. No coins were spent here.'**
  String get guideGearCost;

  /// No description provided for @guideGoals.
  ///
  /// In en, this message translates to:
  /// **'Daily quests award coins automatically. Choose a goal to check today’s progress.'**
  String get guideGoals;

  /// No description provided for @guideBookmarks1.
  ///
  /// In en, this message translates to:
  /// **'Tap a saved place to return. Which symbol takes you back to the audio?'**
  String get guideBookmarks1;

  /// No description provided for @guideBookmarks2.
  ///
  /// In en, this message translates to:
  /// **'Delete removes just that bookmark. Your latest reading and listening positions are saved separately.'**
  String get guideBookmarks2;

  /// No description provided for @guidePlayerOptions.
  ///
  /// In en, this message translates to:
  /// **'Set a sleep timer to stop at the end of a part. Change speed if available, or use repeat to hear a part again.'**
  String get guidePlayerOptions;

  /// No description provided for @guideSettingsOffline.
  ///
  /// In en, this message translates to:
  /// **'Your dictionary works offline. In Vocabulary Data, check for an update when you’re online.'**
  String get guideSettingsOffline;

  /// No description provided for @guideListeningNow.
  ///
  /// In en, this message translates to:
  /// **'Pause your audiobook before trying pronunciation. You can keep reading the sample here.'**
  String get guideListeningNow;

  /// No description provided for @guideCoinAction.
  ///
  /// In en, this message translates to:
  /// **'Buy with coins'**
  String get guideCoinAction;

  /// No description provided for @guideTreasure2.
  ///
  /// In en, this message translates to:
  /// **'Open the chest with the opposite of “hot”.'**
  String get guideTreasure2;

  /// No description provided for @lookConsul.
  ///
  /// In en, this message translates to:
  /// **'The Diplomat'**
  String get lookConsul;

  /// No description provided for @lookWeaponConsul.
  ///
  /// In en, this message translates to:
  /// **'Fountain Pen'**
  String get lookWeaponConsul;

  /// No description provided for @lookOutfitConsul.
  ///
  /// In en, this message translates to:
  /// **'Pinstripe Three-Piece'**
  String get lookOutfitConsul;

  /// No description provided for @lookHatConsul.
  ///
  /// In en, this message translates to:
  /// **'Silk-Band Fedora'**
  String get lookHatConsul;

  /// No description provided for @lookOffhandConsul.
  ///
  /// In en, this message translates to:
  /// **'Leather Briefcase'**
  String get lookOffhandConsul;

  /// No description provided for @lookBackConsul.
  ///
  /// In en, this message translates to:
  /// **'Burgundy Scarf'**
  String get lookBackConsul;

  /// No description provided for @lookOverture.
  ///
  /// In en, this message translates to:
  /// **'Opening Night'**
  String get lookOverture;

  /// No description provided for @lookWeaponOverture.
  ///
  /// In en, this message translates to:
  /// **'Vintage Microphone'**
  String get lookWeaponOverture;

  /// No description provided for @lookOutfitOverture.
  ///
  /// In en, this message translates to:
  /// **'Ivory Tuxedo'**
  String get lookOutfitOverture;

  /// No description provided for @lookHatOverture.
  ///
  /// In en, this message translates to:
  /// **'Satin Top Hat'**
  String get lookHatOverture;

  /// No description provided for @lookOffhandOverture.
  ///
  /// In en, this message translates to:
  /// **'Opera Glasses'**
  String get lookOffhandOverture;

  /// No description provided for @lookBackOverture.
  ///
  /// In en, this message translates to:
  /// **'Concert Tails'**
  String get lookBackOverture;

  /// No description provided for @lookAtelier.
  ///
  /// In en, this message translates to:
  /// **'The Architect'**
  String get lookAtelier;

  /// No description provided for @lookWeaponAtelier.
  ///
  /// In en, this message translates to:
  /// **'Rolled Plans'**
  String get lookWeaponAtelier;

  /// No description provided for @lookOutfitAtelier.
  ///
  /// In en, this message translates to:
  /// **'Jade Pantsuit'**
  String get lookOutfitAtelier;

  /// No description provided for @lookHatAtelier.
  ///
  /// In en, this message translates to:
  /// **'Deco Hair Comb'**
  String get lookHatAtelier;

  /// No description provided for @lookOffhandAtelier.
  ///
  /// In en, this message translates to:
  /// **'Frame Bag'**
  String get lookOffhandAtelier;

  /// No description provided for @lookBackAtelier.
  ///
  /// In en, this message translates to:
  /// **'Pleated Chiffon'**
  String get lookBackAtelier;

  /// No description provided for @lookDean.
  ///
  /// In en, this message translates to:
  /// **'The Chancellor'**
  String get lookDean;

  /// No description provided for @lookWeaponDean.
  ///
  /// In en, this message translates to:
  /// **'Scroll of Honour'**
  String get lookWeaponDean;

  /// No description provided for @lookOutfitDean.
  ///
  /// In en, this message translates to:
  /// **'Doctoral Robe'**
  String get lookOutfitDean;

  /// No description provided for @lookHatDean.
  ///
  /// In en, this message translates to:
  /// **'Velvet Bonnet'**
  String get lookHatDean;

  /// No description provided for @lookOffhandDean.
  ///
  /// In en, this message translates to:
  /// **'Leatherbound Thesis'**
  String get lookOffhandDean;

  /// No description provided for @lookBackDean.
  ///
  /// In en, this message translates to:
  /// **'Faculty Hood'**
  String get lookBackDean;

  /// No description provided for @lookGazette.
  ///
  /// In en, this message translates to:
  /// **'The Editor'**
  String get lookGazette;

  /// No description provided for @lookWeaponGazette.
  ///
  /// In en, this message translates to:
  /// **'Reading Lens'**
  String get lookWeaponGazette;

  /// No description provided for @lookOutfitGazette.
  ///
  /// In en, this message translates to:
  /// **'Tweed Skirt Suit'**
  String get lookOutfitGazette;

  /// No description provided for @lookHatGazette.
  ///
  /// In en, this message translates to:
  /// **'Pillbox Hat'**
  String get lookHatGazette;

  /// No description provided for @lookOffhandGazette.
  ///
  /// In en, this message translates to:
  /// **'Press Camera'**
  String get lookOffhandGazette;

  /// No description provided for @lookBackGazette.
  ///
  /// In en, this message translates to:
  /// **'Checked Wrap'**
  String get lookBackGazette;

  /// No description provided for @lookPrefect.
  ///
  /// In en, this message translates to:
  /// **'Class Captain'**
  String get lookPrefect;

  /// No description provided for @lookKidToyPrefect.
  ///
  /// In en, this message translates to:
  /// **'Big Pencil'**
  String get lookKidToyPrefect;

  /// No description provided for @lookKidOutfitPrefect.
  ///
  /// In en, this message translates to:
  /// **'School Blazer'**
  String get lookKidOutfitPrefect;

  /// No description provided for @lookKidHatPrefect.
  ///
  /// In en, this message translates to:
  /// **'School Cap'**
  String get lookKidHatPrefect;

  /// No description provided for @lookKidPocketPrefect.
  ///
  /// In en, this message translates to:
  /// **'Apple Satchel'**
  String get lookKidPocketPrefect;

  /// No description provided for @lookKidBackPrefect.
  ///
  /// In en, this message translates to:
  /// **'Book Pack'**
  String get lookKidBackPrefect;

  /// No description provided for @lookGrad.
  ///
  /// In en, this message translates to:
  /// **'Star Graduate'**
  String get lookGrad;

  /// No description provided for @lookKidToyGrad.
  ///
  /// In en, this message translates to:
  /// **'First Diploma'**
  String get lookKidToyGrad;

  /// No description provided for @lookKidOutfitGrad.
  ///
  /// In en, this message translates to:
  /// **'Little Graduation Gown'**
  String get lookKidOutfitGrad;

  /// No description provided for @lookKidHatGrad.
  ///
  /// In en, this message translates to:
  /// **'Tassel Cap'**
  String get lookKidHatGrad;

  /// No description provided for @lookKidPocketGrad.
  ///
  /// In en, this message translates to:
  /// **'Owl Plush'**
  String get lookKidPocketGrad;

  /// No description provided for @lookKidBackGrad.
  ///
  /// In en, this message translates to:
  /// **'Star Stole'**
  String get lookKidBackGrad;

  /// No description provided for @lookChoir.
  ///
  /// In en, this message translates to:
  /// **'Concert Club'**
  String get lookChoir;

  /// No description provided for @lookKidToyChoir.
  ///
  /// In en, this message translates to:
  /// **'Choir Bell'**
  String get lookKidToyChoir;

  /// No description provided for @lookKidOutfitChoir.
  ///
  /// In en, this message translates to:
  /// **'Pleated Choir Dress'**
  String get lookKidOutfitChoir;

  /// No description provided for @lookKidHatChoir.
  ///
  /// In en, this message translates to:
  /// **'Treble Headband'**
  String get lookKidHatChoir;

  /// No description provided for @lookKidPocketChoir.
  ///
  /// In en, this message translates to:
  /// **'Songbook'**
  String get lookKidPocketChoir;

  /// No description provided for @lookKidBackChoir.
  ///
  /// In en, this message translates to:
  /// **'Recital Ribbons'**
  String get lookKidBackChoir;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
