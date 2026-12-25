import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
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
  /// **'Realms'**
  String get navRealms;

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

  /// No description provided for @bossChallengeSuffix.
  ///
  /// In en, this message translates to:
  /// **'• Boss Challenge'**
  String get bossChallengeSuffix;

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

  /// No description provided for @bossesSlain.
  ///
  /// In en, this message translates to:
  /// **'Bosses Slain'**
  String get bossesSlain;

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

  /// No description provided for @realmStars.
  ///
  /// In en, this message translates to:
  /// **'{earned}/{total} Stars'**
  String realmStars(int earned, int total);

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

  /// No description provided for @modeWordCatcher.
  ///
  /// In en, this message translates to:
  /// **'Word Catcher'**
  String get modeWordCatcher;

  /// No description provided for @modeWordCatcherTagline.
  ///
  /// In en, this message translates to:
  /// **'Steer your spirit catcher and catch the right word'**
  String get modeWordCatcherTagline;

  /// No description provided for @modeWordCatcherInstruction.
  ///
  /// In en, this message translates to:
  /// **'Drag anywhere or use ← → / A D keys to catch the matching word bubble'**
  String get modeWordCatcherInstruction;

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
  /// **'Tap letter crystals (or type on keyboard) to spell the word. Tap a socket to remove it.'**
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
  /// **'Tap runes in order to form the sentence. Tap a placed rune to return it.'**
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
  /// **'Choose the correct answer before the turn timer runs out. Hints remove wrong runes.'**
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

  /// No description provided for @kindCatchTheWord.
  ///
  /// In en, this message translates to:
  /// **'CATCH THE WORD'**
  String get kindCatchTheWord;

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

  /// No description provided for @realmVerdantWoods.
  ///
  /// In en, this message translates to:
  /// **'Verdant Woods'**
  String get realmVerdantWoods;

  /// No description provided for @realmCrystalCaverns.
  ///
  /// In en, this message translates to:
  /// **'Crystal Caverns'**
  String get realmCrystalCaverns;

  /// No description provided for @realmSkyCitadel.
  ///
  /// In en, this message translates to:
  /// **'Sky Citadel'**
  String get realmSkyCitadel;

  /// No description provided for @realmBabelCitadel.
  ///
  /// In en, this message translates to:
  /// **'Citadel of Babel'**
  String get realmBabelCitadel;

  /// No description provided for @realmVerdantWoodsSub.
  ///
  /// In en, this message translates to:
  /// **'Catch the falling words of nature'**
  String get realmVerdantWoodsSub;

  /// No description provided for @realmCrystalCavernsSub.
  ///
  /// In en, this message translates to:
  /// **'Forge letters into powerful words'**
  String get realmCrystalCavernsSub;

  /// No description provided for @realmSkyCitadelSub.
  ///
  /// In en, this message translates to:
  /// **'Build bridges of perfect grammar'**
  String get realmSkyCitadelSub;

  /// No description provided for @realmBabelCitadelSub.
  ///
  /// In en, this message translates to:
  /// **'Defeat the word bosses in battle'**
  String get realmBabelCitadelSub;

  /// No description provided for @stageVerdantWoods1.
  ///
  /// In en, this message translates to:
  /// **'First Light'**
  String get stageVerdantWoods1;

  /// No description provided for @stageVerdantWoods2.
  ///
  /// In en, this message translates to:
  /// **'Picnic Glade'**
  String get stageVerdantWoods2;

  /// No description provided for @stageVerdantWoods3.
  ///
  /// In en, this message translates to:
  /// **'Forest Family'**
  String get stageVerdantWoods3;

  /// No description provided for @stageVerdantWoods4.
  ///
  /// In en, this message translates to:
  /// **'Village Roads'**
  String get stageVerdantWoods4;

  /// No description provided for @stageVerdantWoods5.
  ///
  /// In en, this message translates to:
  /// **'Canyon Winds'**
  String get stageVerdantWoods5;

  /// No description provided for @stageVerdantWoods6.
  ///
  /// In en, this message translates to:
  /// **'Grove Guardian'**
  String get stageVerdantWoods6;

  /// No description provided for @stageCrystalCaverns1.
  ///
  /// In en, this message translates to:
  /// **'Spark Stones'**
  String get stageCrystalCaverns1;

  /// No description provided for @stageCrystalCaverns2.
  ///
  /// In en, this message translates to:
  /// **'Ruby Runes'**
  String get stageCrystalCaverns2;

  /// No description provided for @stageCrystalCaverns3.
  ///
  /// In en, this message translates to:
  /// **'Amethyst Hall'**
  String get stageCrystalCaverns3;

  /// No description provided for @stageCrystalCaverns4.
  ///
  /// In en, this message translates to:
  /// **'Obsidian Depths'**
  String get stageCrystalCaverns4;

  /// No description provided for @stageCrystalCaverns5.
  ///
  /// In en, this message translates to:
  /// **'Prism Labyrinth'**
  String get stageCrystalCaverns5;

  /// No description provided for @stageCrystalCaverns6.
  ///
  /// In en, this message translates to:
  /// **'The Crystal Titan'**
  String get stageCrystalCaverns6;

  /// No description provided for @stageSkyCitadel1.
  ///
  /// In en, this message translates to:
  /// **'Meadow Steps'**
  String get stageSkyCitadel1;

  /// No description provided for @stageSkyCitadel2.
  ///
  /// In en, this message translates to:
  /// **'River Crossing'**
  String get stageSkyCitadel2;

  /// No description provided for @stageSkyCitadel3.
  ///
  /// In en, this message translates to:
  /// **'Cloud Walk'**
  String get stageSkyCitadel3;

  /// No description provided for @stageSkyCitadel4.
  ///
  /// In en, this message translates to:
  /// **'Echo Canyon'**
  String get stageSkyCitadel4;

  /// No description provided for @stageSkyCitadel5.
  ///
  /// In en, this message translates to:
  /// **'Starlit Arch'**
  String get stageSkyCitadel5;

  /// No description provided for @stageSkyCitadel6.
  ///
  /// In en, this message translates to:
  /// **'Archon of Order'**
  String get stageSkyCitadel6;

  /// No description provided for @stageBabelCitadel1.
  ///
  /// In en, this message translates to:
  /// **'Lexical Scout'**
  String get stageBabelCitadel1;

  /// No description provided for @stageBabelCitadel2.
  ///
  /// In en, this message translates to:
  /// **'Collocation Keep'**
  String get stageBabelCitadel2;

  /// No description provided for @stageBabelCitadel3.
  ///
  /// In en, this message translates to:
  /// **'Tense Tower'**
  String get stageBabelCitadel3;

  /// No description provided for @stageBabelCitadel4.
  ///
  /// In en, this message translates to:
  /// **'Idiom Sanctum'**
  String get stageBabelCitadel4;

  /// No description provided for @stageBabelCitadel5.
  ///
  /// In en, this message translates to:
  /// **'Subjunctive Spire'**
  String get stageBabelCitadel5;

  /// No description provided for @stageBabelCitadel6.
  ///
  /// In en, this message translates to:
  /// **'Emperor of Babel'**
  String get stageBabelCitadel6;

  /// No description provided for @bossBrambleBeast.
  ///
  /// In en, this message translates to:
  /// **'Bramble Beast'**
  String get bossBrambleBeast;

  /// No description provided for @bossPrismGolem.
  ///
  /// In en, this message translates to:
  /// **'Prism Golem'**
  String get bossPrismGolem;

  /// No description provided for @bossLordSyntax.
  ///
  /// In en, this message translates to:
  /// **'Lord Syntax'**
  String get bossLordSyntax;

  /// No description provided for @bossCaptainVocab.
  ///
  /// In en, this message translates to:
  /// **'Captain Vocab'**
  String get bossCaptainVocab;

  /// No description provided for @bossColonelCollocate.
  ///
  /// In en, this message translates to:
  /// **'Colonel Collocate'**
  String get bossColonelCollocate;

  /// No description provided for @bossChronoWraith.
  ///
  /// In en, this message translates to:
  /// **'Chrono Wraith'**
  String get bossChronoWraith;

  /// No description provided for @bossMadameMetaphor.
  ///
  /// In en, this message translates to:
  /// **'Madame Metaphor'**
  String get bossMadameMetaphor;

  /// No description provided for @bossDukeDoubt.
  ///
  /// In en, this message translates to:
  /// **'Duke Doubt'**
  String get bossDukeDoubt;

  /// No description provided for @bossEmperorBabel.
  ///
  /// In en, this message translates to:
  /// **'Emperor Babel'**
  String get bossEmperorBabel;

  /// No description provided for @bossTitleBrambleBeast.
  ///
  /// In en, this message translates to:
  /// **'Keeper of the Whispering Woods'**
  String get bossTitleBrambleBeast;

  /// No description provided for @bossTitlePrismGolem.
  ///
  /// In en, this message translates to:
  /// **'Guardian of the Molten Anvil'**
  String get bossTitlePrismGolem;

  /// No description provided for @bossTitleLordSyntax.
  ///
  /// In en, this message translates to:
  /// **'Architect of the Sky Bridges'**
  String get bossTitleLordSyntax;

  /// No description provided for @bossTitleCaptainVocab.
  ///
  /// In en, this message translates to:
  /// **'Scout of the Lexicon Guard'**
  String get bossTitleCaptainVocab;

  /// No description provided for @bossTitleColonelCollocate.
  ///
  /// In en, this message translates to:
  /// **'Master of Fixed Phrases'**
  String get bossTitleColonelCollocate;

  /// No description provided for @bossTitleChronoWraith.
  ///
  /// In en, this message translates to:
  /// **'Twister of Verb Tenses'**
  String get bossTitleChronoWraith;

  /// No description provided for @bossTitleMadameMetaphor.
  ///
  /// In en, this message translates to:
  /// **'Weaver of Phrasal Magic'**
  String get bossTitleMadameMetaphor;

  /// No description provided for @bossTitleDukeDoubt.
  ///
  /// In en, this message translates to:
  /// **'Sovereign of Conditionals'**
  String get bossTitleDukeDoubt;

  /// No description provided for @bossTitleEmperorBabel.
  ///
  /// In en, this message translates to:
  /// **'Final Sovereign of the English Tongue'**
  String get bossTitleEmperorBabel;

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
