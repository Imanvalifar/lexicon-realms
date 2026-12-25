// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'سرزمین‌های واژه';

  @override
  String get appTagline => 'انگلیسی را با ماجراجویی بیاموزید';

  @override
  String get navJourney => 'سفر';

  @override
  String get navRealms => 'سرزمین‌ها';

  @override
  String get navLexicon => 'واژه‌نامه';

  @override
  String get navTrophies => 'افتخارات';

  @override
  String get settings => 'تنظیمات';

  @override
  String get retry => 'تلاش دوباره';

  @override
  String get done => 'تأیید';

  @override
  String helloHero(String name, int level) {
    return 'سلام، $name • سطح $level';
  }

  @override
  String heroLevelProgress(int level) {
    return 'پیشرفت سطح $level';
  }

  @override
  String xpOf(int xp, int req) {
    return '$xp / $req تجربه';
  }

  @override
  String get stars => 'ستاره';

  @override
  String get stages => 'مرحله';

  @override
  String get bestCombo => 'بهترین ترکیب';

  @override
  String get accuracy => 'دقت';

  @override
  String get continueAdventure => 'ادامهٔ ماجراجویی';

  @override
  String get loadingAdventure => 'در حال بارگذاری ماجراجویی...';

  @override
  String stageSummary(String mode, int index, String levels) {
    return '$mode • مرحلهٔ $index • $levels';
  }

  @override
  String get bossChallengeSuffix => '• چالش رئیس';

  @override
  String get smartReviewDojo => 'کارگاه مرور هوشمند';

  @override
  String get allCaughtUp => 'همه مرور شده‌اند!';

  @override
  String dueCount(int count) {
    return '$count آماده';
  }

  @override
  String masteredCount(int count) {
    return '$count مسلط';
  }

  @override
  String trackedCount(int count) {
    return '$count ثبت‌شده';
  }

  @override
  String reviewPromptDue(int count) {
    return 'تکرار فاصله‌دار $count واژه را برای مرور آماده کرده است. مرور آن‌ها اکنون آن‌ها را در حافظهٔ بلندمدت تثبیت می‌کند.';
  }

  @override
  String get reviewPromptNone =>
      'کارتی سررسید نشده است. یا یک گرم‌کردن مرور هوشمند شروع کنید تا واژه‌های جدید را در سطح خود بیاموزید و تقویت کنید.';

  @override
  String get startSmartReview => 'شروع مرور هوشمند';

  @override
  String get openReviewDojo => 'باز کردن کارگاه مرور';

  @override
  String dueWordsToday(int count) {
    return '$count واژه امروز برای مرور آماده است';
  }

  @override
  String get noDueCardsWarmup =>
      'کارت سررسیدی ندارید — جلسهٔ گرم‌کردن عالی است!';

  @override
  String get dailyQuests => 'مأموریت‌های روزانه';

  @override
  String get todaysQuests => 'مأموریت‌های امروز';

  @override
  String get quickPractice => 'تمرین سریع';

  @override
  String get quickPracticeSubtitle =>
      'مستقیماً وارد هر یک از بازی‌های متناسب با سطح خود شوید.';

  @override
  String practiceMode(String mode) {
    return 'تمرین $mode';
  }

  @override
  String searchWords(int count) {
    return 'جستجو در $count واژه (انگلیسی یا فارسی)...';
  }

  @override
  String get all => 'همه';

  @override
  String get allCategories => 'همهٔ دسته‌ها';

  @override
  String wordsCount(int count) {
    return '$count واژه';
  }

  @override
  String srsSummary(int mastered, int due) {
    return '$mastered مسلط • $due آماده امروز';
  }

  @override
  String wordMeta(String phonetic, String pos, String level, String category) {
    return '$phonetic  •  $pos  •  $level  •  $category';
  }

  @override
  String get masteryNew => 'جدید';

  @override
  String get learning => 'در حال یادگیری';

  @override
  String get familiar => 'آشنا';

  @override
  String get strong => 'قوی';

  @override
  String get mastered => 'مسلط';

  @override
  String get synonyms => 'مترادف‌ها';

  @override
  String get antonyms => 'متضادها';

  @override
  String get collocations => 'هم‌نشینی‌ها';

  @override
  String get memoryMastery => 'تسلط حافظه (SM-2)';

  @override
  String get noMatchingWords => 'واژه‌ای یافت نشد.';

  @override
  String get notYetReviewed =>
      'هنوز مرور نشده — با بازی‌ها این واژه را تمرین کنید!';

  @override
  String get achievements => 'دستاوردها';

  @override
  String get stagesWon => 'مراحل پیروزی';

  @override
  String get perfectRuns => 'اجرای بی‌نقص';

  @override
  String get bossesSlain => 'رئیسان شکست‌خورده';

  @override
  String get totalStars => 'کل ستاره‌ها';

  @override
  String get wordsSeen => 'واژه‌های دیده‌شده';

  @override
  String get longestStreak => 'طولانی‌ترین زنجیره';

  @override
  String realmStars(int earned, int total) {
    return '$earned/$total ستاره';
  }

  @override
  String unlockRealmWithStars(String realm, int stars) {
    return 'پس از جمع‌آوری $stars ستاره، $realm باز می‌شود.';
  }

  @override
  String completeStageFirst(int index) {
    return 'ابتدا مرحلهٔ $index این سرزمین را کامل کنید.';
  }

  @override
  String stageGoals(
    String mode,
    int index,
    String levels,
    int goals,
    int hearts,
  ) {
    return '$mode • مرحلهٔ $index • $levels • $goals هدف • $hearts جان';
  }

  @override
  String xpReward(int xp) {
    return '+$xp تجربه';
  }

  @override
  String get heroName => 'نام قهرمان';

  @override
  String get soundEffects => 'جلوه‌های صوتی';

  @override
  String get soundEffectsSub => 'صداهای کلیک، پاپ، جادو و برخورد';

  @override
  String get backgroundMusic => 'موسیقی پس‌زمینه';

  @override
  String get backgroundMusicSub => 'حلقهٔ موسیقی فانتزی آرام';

  @override
  String get pronunciationTts => 'تلفظ (TTS)';

  @override
  String get pronunciationTtsSub => 'خواندن واژه‌ها و جملات با صدا';

  @override
  String get persianHints => 'راهنمای فارسی';

  @override
  String get persianHintsSub => 'ترجمهٔ دوزبانه و نکات دستوری';

  @override
  String get language => 'زبان رابط';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get modeWordCatcher => 'شکار واژه';

  @override
  String get modeWordCatcherTagline =>
      'گیرندهٔ روح خود را هدایت کنید و واژهٔ درست را بگیرید';

  @override
  String get modeWordCatcherInstruction =>
      'هر جا بکشید یا از کلیدهای ← → / A D استفاده کنید تا حباب واژهٔ درست را بگیرید';

  @override
  String get modeSpellForge => 'آهنگری املا';

  @override
  String get modeSpellForgeTagline =>
      'بلورهای حرف را لمس کنید تا واژهٔ پنهان را بسازید';

  @override
  String get modeSpellForgeInstruction =>
      'بلورهای حرف را لمس کنید (یا روی صفحه‌کلید تایپ کنید) تا واژه را بنویسید. برای حذف، جایگاه را لمس کنید.';

  @override
  String get modeRuneBridge => 'پل رون‌ها';

  @override
  String get modeRuneBridgeTagline =>
      'رون‌های واژه را مرتب کنید تا پل دستور زبان بسازید';

  @override
  String get modeRuneBridgeInstruction =>
      'رون‌ها را به ترتیب لمس کنید تا جمله شکل بگیرد. برای بازگرداندن، رون جای‌گرفته را لمس کنید.';

  @override
  String get modeBossBattle => 'نبرد با رئیس';

  @override
  String get modeBossBattleTagline => 'با جادوهای انگلیسی رئیس را شکست دهید';

  @override
  String get modeBossBattleInstruction =>
      'پیش از پایان زمان، پاسخ درست را انتخاب کنید. راهنما گزینه‌های نادرست را حذف می‌کند.';

  @override
  String modeTaglineLine(String mode, String tagline) {
    return '$mode — $tagline';
  }

  @override
  String get rankGrandLinguist => 'استاد بزرگ زبان';

  @override
  String get rankLexiconLegend => 'افسانهٔ واژه‌ها';

  @override
  String get rankGrammarSage => 'خردمند دستور زبان';

  @override
  String get rankWordKnight => 'شوالیهٔ واژه';

  @override
  String get rankSpellWeaver => 'جادوگر واژه';

  @override
  String get rankWordApprentice => 'شاگرد واژه';

  @override
  String get rankNoviceExplorer => 'ماجراجوی تازه‌کار';

  @override
  String get achFirstWordsTitle => 'گام‌های نخست';

  @override
  String get achFirstWordsDesc => 'به ۱۰ چالش به‌درستی پاسخ دهید';

  @override
  String get achCombo5Title => 'آتش گرفته';

  @override
  String get achCombo5Desc => 'به ترکیب ۵ برسی دست یابید';

  @override
  String get achStageClearTitle => 'راه‌یاب';

  @override
  String get achStageClearDesc => 'نخستین مرحلهٔ خود را کامل کنید';

  @override
  String get achPerfectStageTitle => 'پیروزی بی‌نقص';

  @override
  String get achPerfectStageDesc =>
      'مرحله‌ای را با جان کامل و بدون اشتباه به پایان برسانید';

  @override
  String get achBossSlayerTitle => 'شکارچی رئیس';

  @override
  String get achBossSlayerDesc => 'نخستین رئیس سرزمین را شکست دهید';

  @override
  String get achWordHunter50Title => 'شکارچی واژه';

  @override
  String get achWordHunter50Desc => 'با ۵۰ واژهٔ متفاوت آشنا شوید';

  @override
  String get achWordHunter150Title => 'مجموعه‌دار واژه';

  @override
  String get achWordHunter150Desc => 'با ۱۵۰ واژهٔ متفاوت آشنا شوید';

  @override
  String get achLevel5Title => 'دانشجوی در حال رشد';

  @override
  String get achLevel5Desc => 'به سطح ۵ برسید';

  @override
  String get achLevel10Title => 'شوالیهٔ واژه';

  @override
  String get achLevel10Desc => 'به سطح ۱۰ برسید';

  @override
  String get achStarCollectorTitle => 'جمع‌آورندهٔ ستاره';

  @override
  String get achStarCollectorDesc => 'در سرزمین‌ها ۲۰ ستاره کسب کنید';

  @override
  String get achCombo10Title => 'متوقف‌ناپذیر';

  @override
  String get achCombo10Desc => 'به ترکیب ۱۰ برسی دست یابید';

  @override
  String get achStreak3Title => 'پایداری روزانه';

  @override
  String get achStreak3Desc => 'زنجیرهٔ یادگیری ۳ روزه را حفظ کنید';

  @override
  String get questCorrect20 => 'به ۲۰ چالش به‌درستی پاسخ دهید';

  @override
  String get questComplete2 => '۲ جلسه بازی (مرحله یا مرور) را ببرید';

  @override
  String get questReview5 => '۵ واژهٔ متفاوت را تمرین کنید';

  @override
  String get adventurePaused => 'ماجراجویی متوقف شد';

  @override
  String get resume => 'ادامه';

  @override
  String get restart => 'شروع دوباره';

  @override
  String get exitToMap => 'بازگشت به نقشه';

  @override
  String get heroMage => 'جادوگر قهرمان';

  @override
  String get enraged => 'خشمگین!';

  @override
  String get babelTitan => 'غول بابل';

  @override
  String get getReady => 'آماده شوید!';

  @override
  String get listen => 'شنیدن';

  @override
  String get hint => 'راهنما';

  @override
  String get backspace => 'پاک‌کردن';

  @override
  String get clearBridge => 'پاک‌کردن پل';

  @override
  String get kindCatchTheWord => 'واژه را بگیرید';

  @override
  String get kindFindTheWord => 'واژه را بیابید';

  @override
  String kindSpellTheWord(int count) {
    return 'املای واژه • $count حرف';
  }

  @override
  String kindGrammarTopic(String topic) {
    return 'موضوع دستوری • $topic';
  }

  @override
  String get kindSynonymSpell => 'املای مترادف';

  @override
  String get kindOppositeHex => 'طلسم متضاد';

  @override
  String get kindWordTranslation => 'ترجمهٔ واژه';

  @override
  String get kindGrammarScroll => 'طومار دستور زبان • جای خالی را پر کنید';

  @override
  String get arrangeRunesPrompt =>
      'رون‌ها را مرتب کنید تا یک جملهٔ انگلیسی بسازید';

  @override
  String get feedbackCorrect => 'درست است!';

  @override
  String feedbackAmazingStreak(int combo) {
    return 'عالی! ترکیب $combo برسی!';
  }

  @override
  String get feedbackNotQuite => 'کاملاً درست نیست — پاسخ صحیح این است';

  @override
  String get praisePerfect => 'عالی!';

  @override
  String get praiseExcellent => 'فوق‌العاده!';

  @override
  String get praiseSpotOn => 'دقیقاً درست!';

  @override
  String get praiseWellDone => 'آفرین!';

  @override
  String get praiseNiceCatch => 'گیراندازی خوب!';

  @override
  String praiseBrilliant(int combo) {
    return 'درخشان! ترکیب $combo برسی!';
  }

  @override
  String praiseLegendary(int combo) {
    return 'افسانه‌ای! ترکیب $combo برسی!';
  }

  @override
  String praiseUnstoppable(int combo) {
    return 'متوقف‌ناپذیر! ترکیب $combo برسی!';
  }

  @override
  String correctAnswerPrefix(String answer) {
    return 'پاسخ درست: $answer';
  }

  @override
  String get errorFailedCurriculum => 'بارگذاری محتوای درسی ناموفق بود.';

  @override
  String get errorNoChallenges => 'چالشی در دسترس نیست.';

  @override
  String get stageComplete => 'مرحله کامل شد!';

  @override
  String get reviewComplete => 'مرور کامل شد!';

  @override
  String get tryAgainHero => 'دوباره تلاش کن، قهرمان!';

  @override
  String get score => 'امتیاز';

  @override
  String get xpEarned => 'تجربهٔ کسب‌شده';

  @override
  String get coins => 'سکه';

  @override
  String levelUpBanner(int level, String rank) {
    return 'ارتقای سطح! اکنون سطح $level • $rank';
  }

  @override
  String achievementBanner(String title, int coins) {
    return 'دستاورد: $title (+$coins سکه)';
  }

  @override
  String questDoneBanner(String title) {
    return 'مأموریت انجام شد: $title';
  }

  @override
  String learnFromMistakes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اشتباه',
      one: '۱ اشتباه',
    );
    return 'از $_temp0 خود بیاموزید';
  }

  @override
  String get home => 'خانه';

  @override
  String get playAgain => 'بازی دوباره';

  @override
  String get nextStage => 'مرحلهٔ بعد';

  @override
  String get reviewEncouragement =>
      'می‌توانید از کارگاه مرور هوشمند برای تمرین بیشتر استفاده کنید.';

  @override
  String get floatMissed => 'از دست رفت!';

  @override
  String get floatCatchThis => 'این را بگیرید!';

  @override
  String floatForged(int points) {
    return 'ساخته شد! +$points';
  }

  @override
  String floatPerfectBridge(int points) {
    return 'پل عالی! +$points';
  }

  @override
  String get floatBridgeCollapsed => 'پل فرو ریخت!';

  @override
  String floatCrit(int damage) {
    return 'ضربهٔ بحرانی! -$damage';
  }

  @override
  String get floatTimeUp => 'زمان تمام شد! -1';

  @override
  String get floatHeartLost => '-1 جان';

  @override
  String get realmVerdantWoods => 'جنگل‌های سرسبز';

  @override
  String get realmCrystalCaverns => 'غارهای بلورین';

  @override
  String get realmSkyCitadel => 'دژ آسمانی';

  @override
  String get realmBabelCitadel => 'دژ بابل';

  @override
  String get realmVerdantWoodsSub => 'واژه‌های طبیعت را در حال سقوط بگیر';

  @override
  String get realmCrystalCavernsSub => 'حروف را به واژه‌های نیرومند بدل کن';

  @override
  String get realmSkyCitadelSub => 'پل‌هایی از دستور زبان بی‌نقص بساز';

  @override
  String get realmBabelCitadelSub => 'در نبرد، غول‌های واژه را شکست بده';

  @override
  String get stageVerdantWoods1 => 'نخستین روشنایی';

  @override
  String get stageVerdantWoods2 => 'چمن‌زار پیک‌نیک';

  @override
  String get stageVerdantWoods3 => 'خانوادهٔ جنگل';

  @override
  String get stageVerdantWoods4 => 'راه‌های روستا';

  @override
  String get stageVerdantWoods5 => 'بادهای دره';

  @override
  String get stageVerdantWoods6 => 'نگهبان بیشه';

  @override
  String get stageCrystalCaverns1 => 'سنگ‌های درخشان';

  @override
  String get stageCrystalCaverns2 => 'رون‌های یاقوتی';

  @override
  String get stageCrystalCaverns3 => 'تالار یاقوت ارغوانی';

  @override
  String get stageCrystalCaverns4 => 'ژرفای ابسیدین';

  @override
  String get stageCrystalCaverns5 => 'هزارتوی منشور';

  @override
  String get stageCrystalCaverns6 => 'غول بلورین';

  @override
  String get stageSkyCitadel1 => 'پله‌های چمن‌زار';

  @override
  String get stageSkyCitadel2 => 'گذرگاه رود';

  @override
  String get stageSkyCitadel3 => 'گام در ابرها';

  @override
  String get stageSkyCitadel4 => 'درهٔ پژواک';

  @override
  String get stageSkyCitadel5 => 'طاق ستاره‌بار';

  @override
  String get stageSkyCitadel6 => 'فرمانروای نظم';

  @override
  String get stageBabelCitadel1 => 'پیشاهنگ واژگان';

  @override
  String get stageBabelCitadel2 => 'قلعهٔ همنشینی';

  @override
  String get stageBabelCitadel3 => 'برج زمان‌ها';

  @override
  String get stageBabelCitadel4 => 'حریم اصطلاحات';

  @override
  String get stageBabelCitadel5 => 'منارهٔ التزامی';

  @override
  String get stageBabelCitadel6 => 'امپراتور بابل';

  @override
  String get bossBrambleBeast => 'جانور خاردار';

  @override
  String get bossPrismGolem => 'گولم منشوری';

  @override
  String get bossLordSyntax => 'سردار نحو';

  @override
  String get bossCaptainVocab => 'سروان واژگان';

  @override
  String get bossColonelCollocate => 'سرهنگ همنشین';

  @override
  String get bossChronoWraith => 'روح زمان';

  @override
  String get bossMadameMetaphor => 'بانو استعاره';

  @override
  String get bossDukeDoubt => 'دوک تردید';

  @override
  String get bossEmperorBabel => 'امپراتور بابل';

  @override
  String get bossTitleBrambleBeast => 'نگهبان جنگل‌های نجواگر';

  @override
  String get bossTitlePrismGolem => 'نگهبان سندان گداخته';

  @override
  String get bossTitleLordSyntax => 'معمار پل‌های آسمانی';

  @override
  String get bossTitleCaptainVocab => 'پیشاهنگ گارد واژگان';

  @override
  String get bossTitleColonelCollocate => 'استاد عبارات ثابت';

  @override
  String get bossTitleChronoWraith => 'چرخانندهٔ زمان‌های فعل';

  @override
  String get bossTitleMadameMetaphor => 'بافندهٔ جادوی عبارات';

  @override
  String get bossTitleDukeDoubt => 'فرمانروای جملات شرطی';

  @override
  String get bossTitleEmperorBabel => 'آخرین فرمانروای زبان انگلیسی';

  @override
  String get categoryAdvancedConcepts => 'مفاهیم پیشرفته';

  @override
  String get categoryAnimals => 'جانوران';

  @override
  String get categoryBodyClothes => 'بدن و پوشاک';

  @override
  String get categoryCharacter => 'شخصیت';

  @override
  String get categoryColorsAdjectives => 'رنگ‌ها و صفت‌ها';

  @override
  String get categoryCommunication => 'ارتباطات';

  @override
  String get categoryDailyActions => 'کارهای روزمره';

  @override
  String get categoryEducation => 'آموزش';

  @override
  String get categoryEmotionsMind => 'احساسات و ذهن';

  @override
  String get categoryEnvironment => 'محیط زیست';

  @override
  String get categoryFoodDrink => 'خوراک و نوشیدنی';

  @override
  String get categoryGrowthSkills => 'رشد و مهارت‌ها';

  @override
  String get categoryHealthFeelings => 'سلامت و احساسات';

  @override
  String get categoryHistoryCulture => 'تاریخ و فرهنگ';

  @override
  String get categoryHomeCity => 'خانه و شهر';

  @override
  String get categoryHomeObjects => 'خانه و اشیا';

  @override
  String get categoryNature => 'طبیعت';

  @override
  String get categoryPeopleFamily => 'مردم و خانواده';

  @override
  String get categoryPlacesTravel => 'مکان‌ها و سفر';

  @override
  String get categoryShopping => 'خرید';

  @override
  String get categoryShoppingMoney => 'خرید و پول';

  @override
  String get categorySociety => 'جامعه';

  @override
  String get categorySportsHobbies => 'ورزش و سرگرمی';

  @override
  String get categoryTechnology => 'فناوری';

  @override
  String get categoryThinking => 'اندیشیدن';

  @override
  String get categoryTimePlans => 'زمان و برنامه‌ها';

  @override
  String get categoryTravel => 'سفر';

  @override
  String get categoryWorkBusiness => 'کار و کسب‌وکار';

  @override
  String get categoryWorkJobs => 'کار و مشاغل';

  @override
  String get posNoun => 'اسم';

  @override
  String get posAdjective => 'صفت';

  @override
  String get posVerb => 'فعل';

  @override
  String get posAdverb => 'قید';

  @override
  String get srsReviewTitle => 'مرور هوشمند SRS';

  @override
  String srsIntervalDetails(int days, int reviews, String ease) {
    return 'فاصله: $days روز • مرورها: $reviews • ضریب آسانی: $ease';
  }

  @override
  String get vocabularyData => 'داده‌های واژگان';

  @override
  String datasetVersionLabel(String version) {
    return 'مجموعه‌داده نسخهٔ $version';
  }

  @override
  String wordsAvailable(int count) {
    return '$count واژه';
  }

  @override
  String lastSyncLabel(String status) {
    return 'آخرین همگام‌سازی: $status';
  }

  @override
  String get checkForUpdates => 'بررسی به‌روزرسانی';

  @override
  String updateAvailableMsg(String version) {
    return 'به‌روزرسانی موجود است: نسخهٔ $version';
  }

  @override
  String get datasetUpToDate => 'واژگان به‌روز است';

  @override
  String get datasetOffline => 'آفلاین — استفاده از واژگان محلی';

  @override
  String get datasetUpdating => 'در حال به‌روزرسانی واژگان…';

  @override
  String datasetUpdated(String version) {
    return 'واژگان به نسخهٔ $version به‌روزرسانی شد';
  }

  @override
  String get datasetUpdateFailed =>
      'به‌روزرسانی ناموفق بود — واژگان محلی حفظ شد';

  @override
  String get neverSynced => 'هرگز';

  @override
  String get meanings => 'معانی';

  @override
  String get exampleLabel => 'مثال';

  @override
  String get addFavorite => 'افزودن به علاقه‌مندی‌ها';

  @override
  String get removeFavorite => 'حذف از علاقه‌مندی‌ها';

  @override
  String get reportTranslation => 'گزارش ترجمه';

  @override
  String get reportSubmitted => 'سپاس — گزارش شما ذخیره شد.';

  @override
  String get posPronoun => 'ضمیر';

  @override
  String get posPreposition => 'حرف اضافه';

  @override
  String get posConjunction => 'حرف ربط';

  @override
  String get posDeterminer => 'محدد اسم';

  @override
  String get posNumeral => 'عدد';

  @override
  String get posInterjection => 'بینام / ندا';

  @override
  String get storiesTitle => 'داستان‌ها';

  @override
  String get storiesSubtitle => 'با رنگ‌بندی هوشمند واژگان بخوانید';

  @override
  String get storyOfflineTab => 'دانلودشده‌ها';

  @override
  String get storyCatalogTab => 'داستان‌های آنلاین';

  @override
  String get storyDownload => 'دانلود';

  @override
  String get storyDownloadAudio => 'دانلود صدا برای آفلاین';

  @override
  String get storyDownloadedBadge => 'آمادهٔ آفلاین';

  @override
  String get storyAudioOfflineBadge => 'صدا آفلاین';

  @override
  String get storyBuiltInBadge => 'داخلی';

  @override
  String get storyLicenseLabel => 'مجوز';

  @override
  String storySectionsCount(int count) {
    return '$count بخش';
  }

  @override
  String get storyPlayNarration => 'پخش صدای داستان';

  @override
  String get storyStop => 'توقف';

  @override
  String get storyReadSpeed => 'سرعت';

  @override
  String get storyDownloadAudioDone => 'صدای داستان برای پخش آفلاین ذخیره شد.';

  @override
  String get storyDownloadAudioPartial =>
      'برخی فایل‌های صوتی ذخیره نشدند؛ متن داستان همچنان آفلاین در دسترس است.';

  @override
  String get storyDownloadTextDone => 'داستان ذخیره شد و آفلاین آماده است.';

  @override
  String get storyNoAudioNotice =>
      'صدای ضبط‌شده برای این بخش موجود نیست. خواندن بدون اینترنت همچنان ممکن است.';

  @override
  String get storyAudioFailedNotice =>
      'پخش صدا ناموفق بود. می‌توانید خواندن را ادامه دهید یا از صدای دستگاه استفاده کنید.';

  @override
  String get storyUseTts => 'خوانش با صدای دستگاه';

  @override
  String get storyLegendUnknown => 'جدید / برای یادگیری';

  @override
  String get storyLegendLearning => 'در حال یادگیری';

  @override
  String get storyLegendKnown => 'بلد';

  @override
  String get storyMarkKnown => 'بلد بودن';

  @override
  String get storyLearnOrReview => 'مرور و یادگیری';

  @override
  String get storyIgnore => 'نادیده گرفتن';

  @override
  String get storyResetStatus => 'خودکار از پیشرفت';

  @override
  String get storyShowMeaning => 'نمایش معنی';

  @override
  String get storyIKnewIt => 'می‌دانستم';

  @override
  String get storyStillLearning => 'هنوز یاد نگرفته‌ام';

  @override
  String get storyMeaningInContext => 'محتمل‌ترین معنی در این متن';

  @override
  String get storyAllSenses => 'معانی';

  @override
  String get storyOriginalForm => 'شکل در داستان';

  @override
  String get storyExpressionLabel => 'عبارت';

  @override
  String get storyAlternativeLemmas => 'واژه‌های پایه جایگزین';

  @override
  String get storyNotInDict =>
      'به لِم دیکشنری متصل نیست (مثل اسم خاص). با رنگ عادی نمایش داده می‌شود.';

  @override
  String get storyStatusUpdatedAll =>
      'وضعیت برای همه جاهای این واژه به‌روز شد.';

  @override
  String get storyStatusLabel => 'وضعیت';

  @override
  String get storyStatusUnknown => 'جدید / ناشناخته';

  @override
  String get storyStatusLearning => 'در حال یادگیری';

  @override
  String get storyStatusKnown => 'بلد';

  @override
  String get storyStatusIgnored => 'نادیده گرفته‌شده';

  @override
  String get storyEmptyOffline =>
      'هنوز داستان دانلودشده‌ای نداری. به «داستان‌های آنلاین» برو و داستان دلخواه را دانلود کن تا آفلاین ذخیره بماند.';

  @override
  String get storyTextSize => 'اندازه قلم';

  @override
  String get storyDeleteOffline => 'حذف نسخه آفلاین';

  @override
  String get storyDownloadFailed =>
      'دانلود ناموفق بود. اتصال اینترنت را بررسی و دوباره تلاش کنید.';

  @override
  String get storyOpenReader => 'بخوانید';

  @override
  String get storyNoAudioBadge =>
      'صدای ضبط‌شده برای این داستان هنوز ندارد — صدای دستگاه در دسترس است';

  @override
  String get storyPlaySection => 'پخش این بخش';

  @override
  String get storyRetry => 'تلاش دوباره';

  @override
  String get storyDownloadedOnly =>
      'داستان‌هایی که دانلود می‌کنی روی همین دستگاه ذخیره می‌شوند و آفلاین کار می‌کنند.';

  @override
  String get storyRefreshCatalog => 'به‌روزرسانی فهرست';

  @override
  String get storyEmptyCatalog =>
      'فهرستی بارگذاری نشده است. برای دریافت داستان‌ها از منابع LIDA و Global Storybooks به اینترنت متصل شو.';

  @override
  String get storyDeleteAllDownloads => 'حذف همه داستان‌های دانلودشده';

  @override
  String get storyDeleteAllConfirm =>
      'همه داستان‌های دانلودشده و فایل‌های صوتی آن‌ها از دستگاه حذف شوند؟ پیشرفت واژگان حفظ می‌شود.';

  @override
  String get booksTitle => 'کتاب‌ها و کتاب‌های صوتی';

  @override
  String get booksSubtitle =>
      'کتاب‌های واقعی را با روایت‌های صوتی متناظر بیابید';

  @override
  String get booksSearchHint =>
      'جستجوی عنوان یا نویسنده (مثلاً Alice in Wonderland)';

  @override
  String get booksSearch => 'جستجو';

  @override
  String get booksTabSearch => 'کشف';

  @override
  String get booksTabDownloaded => 'کتاب‌های من';

  @override
  String get booksDownloadText => 'دانلود متن کتاب';

  @override
  String get booksDownloadChapter => 'دانلود صدای این فصل';

  @override
  String get booksReadChapter => 'خواندن فصل';

  @override
  String get booksChapters => 'فصل‌ها';

  @override
  String get booksLegalInfo => 'مجوز و منبع';

  @override
  String get booksMatchedBySource => 'تطابق از طریق متن منبع';

  @override
  String get booksEditionWarning => 'بررسی ویرایش لازم است';

  @override
  String get booksNoAudio => 'صدای فصل موجود نیست';

  @override
  String get booksAudioDownloadFailed =>
      'دانلود صدا ناموفق بود — دوباره بزنید تا از محل ذخیره‌شده ادامه یابد.';

  @override
  String get booksPlaybackFailed =>
      'پخش صدا ناموفق بود. خواندن و رنگ‌بندی واژگان همچنان کار می‌کند؛ از صدای دستگاه استفاده کنید.';

  @override
  String get booksNoAudioSource =>
      'روایت صوتی برای این فصل موجود نیست. آفلاین بخوانید یا از صدای دستگاه استفاده کنید.';

  @override
  String get booksOfflineOnly => 'روی دستگاه ذخیره شده — آفلاین در دسترس است';

  @override
  String get booksEmptyDownloaded =>
      'هنوز کتاب دانلودشده‌ای نداری. کتابی را جستجو و متن آن را برای خواندن آفلاین دانلود کن.';

  @override
  String get booksEmptySearch =>
      'برای یافتن متن‌های Gutenberg و ضبط‌های LibriVox، عنوان یا نویسنده‌ای را جستجو کن.';

  @override
  String get booksSourceGutenberg => 'گوتنبرگ';

  @override
  String get booksSourceLibrivox => 'لایبری‌وکس';

  @override
  String get booksReader => 'راوی';

  @override
  String get booksDuration => 'مدت';

  @override
  String get booksCopyrightStatus => 'وضعیت کپی‌رایت';

  @override
  String get booksLicenseStatus => 'تأیید مجوز';

  @override
  String get booksAttribution => 'منبع و نسبت';

  @override
  String get booksRecordingUrl => 'نشانی ضبط';

  @override
  String get booksSourceTextUrl => 'نشانی متن منبع';

  @override
  String get booksDeleteBook => 'حذف کتاب دانلودشده';

  @override
  String get booksDeleteConfirm =>
      'متن این کتاب و همه فصل‌های صوتی دانلودشده آن از دستگاه حذف شوند؟ پیشرفت واژگان حفظ می‌شود.';

  @override
  String get booksTtsSpeak => 'خوانش با صدای دستگاه';

  @override
  String booksChapterLabel(int number) {
    return 'فصل $number';
  }

  @override
  String booksMatchScore(int score) {
    return 'تطابق $score%';
  }

  @override
  String get booksNetworkHint =>
      'Gutendex یک فهرست شخص ثالث است؛ در صورت عدم دسترسی از کاتالوگ رسمی OPDS گوتنبرگ استفاده می‌شود.';

  @override
  String get booksRefresh => 'به‌روزرسانی جستجو';

  @override
  String get booksTextDownloadFailed =>
      'دانلود متن کتاب از گوتنبرگ ناموفق بود (محدودیت شبکه یا گواهی TLS). اتصال اینترنت را بررسی و دوباره تلاش کنید.';
}
