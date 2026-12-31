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
  String get navRealms => 'نقشه';

  @override
  String get navLibrary => 'کتابخانه';

  @override
  String get navLexicon => 'واژه‌نامه';

  @override
  String get navTrophies => 'افتخارات';

  @override
  String get settings => 'تنظیمات';

  @override
  String get environmentQuality => 'کیفیت محیط';

  @override
  String get qualityAutomatic => 'خودکار';

  @override
  String get qualityLow => 'پایین';

  @override
  String get qualityMedium => 'متوسط';

  @override
  String get qualityHigh => 'بالا';

  @override
  String get qualityUltra => 'فوق‌العاده';

  @override
  String get profile => 'پروفایل';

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
  String get totalStars => 'کل ستاره‌ها';

  @override
  String get wordsSeen => 'واژه‌های دیده‌شده';

  @override
  String get longestStreak => 'طولانی‌ترین زنجیره';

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
  String get modeOrchardRush => 'باغ واژه‌ها';

  @override
  String get modeOrchardRushTagline => 'در باغ ستاره‌های درخشان جمع کن';

  @override
  String get modeOrchardRushInstruction =>
      'روی میوهٔ درست بکش یا بزن. برای امتیاز بیشتر اول ستاره را بگیر.';

  @override
  String get modeSpellForge => 'آهنگری املا';

  @override
  String get modeSpellForgeTagline =>
      'بلورهای حرف را لمس کنید تا واژهٔ پنهان را بسازید';

  @override
  String get modeSpellForgeInstruction =>
      'حروف را لمس کنید یا روی آن‌ها بکشید. واژهٔ بدون اشتباه ۳۵ امتیاز بیشتر دارد.';

  @override
  String get modeRuneBridge => 'پل رون‌ها';

  @override
  String get modeRuneBridgeTagline =>
      'رون‌های واژه را مرتب کنید تا پل دستور زبان بسازید';

  @override
  String get modeRuneBridgeInstruction =>
      'واژه‌ها را به ترتیب لمس کنید یا روی آن‌ها بکشید. پل بدون اشتباه ۳۵ امتیاز بیشتر دارد.';

  @override
  String get modeBossBattle => 'نبرد با رئیس';

  @override
  String get modeBossBattleTagline => 'با جادوهای انگلیسی رئیس را شکست دهید';

  @override
  String get modeBossBattleInstruction =>
      'وقتی حلقه طلایی شد ستاره را لمس کنید و با پاسخ درست ۵۰ امتیاز بیشتر بگیرید.';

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
  String get kindPickTheFruit => 'میوهٔ درست را پیدا کن';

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

  @override
  String get treasureAtlas => 'اطلس گنج';

  @override
  String get atlasShort => 'اطلس';

  @override
  String get treasureAtlasSub =>
      'هر دسته یک جزیره است. با تسخیر هر نقشه، نقشهٔ بعدی آشکار می‌شود.';

  @override
  String mapCounter(int index, int total) {
    return 'نقشهٔ $index از $total';
  }

  @override
  String mapPlacesProgress(int found, int total) {
    return '$found/$total مکان';
  }

  @override
  String get mapStatusMastered => 'تسخیرشده';

  @override
  String get mapStatusExploring => 'در حال کاوش';

  @override
  String get mapStatusLocked => 'قفل';

  @override
  String get mapCurrent => 'فعلی';

  @override
  String get returnToCurrentMap => 'بازگشت به نقشهٔ فعلی';

  @override
  String get newMapUnlocked => 'نقشهٔ جدید باز شد!';

  @override
  String get categoryMastered => 'دسته تسخیر شد!';

  @override
  String get startHere => 'از اینجا شروع کن';

  @override
  String get stageGameHeading => 'بازی این مرحله';

  @override
  String get studyKeyWords => 'واژه‌های کلیدی این نقشه';

  @override
  String playGame(String mode) {
    return 'بازی $mode';
  }

  @override
  String get stageGoalsShort => 'هدف';

  @override
  String get heartsShort => 'جان';

  @override
  String get mapWildpawIsle => 'جزیرهٔ پنجهٔ وحش';

  @override
  String get mapWildpawIsleSub => 'جانوران جنگل پیچ‌درپیچ را دنبال کن';

  @override
  String get stageWildpawIsle1 => 'ساحل ردپا';

  @override
  String get stageWildpawIsle2 => 'سقف جیغ‌جیغو';

  @override
  String get stageWildpawIsle3 => 'سوراخ خزه‌ای';

  @override
  String get bossGrumbleclaw => 'غرغروچنگال';

  @override
  String get bossTitleGrumbleclaw => 'نگهبان بیشهٔ پنجهٔ وحش';

  @override
  String get mapFeastHarbor => 'بندر ضیافت';

  @override
  String get mapFeastHarborSub => 'به جزیرهٔ طعم‌های آتشین سفر کن';

  @override
  String get stageFeastHarbor1 => 'اسکلهٔ جوشان';

  @override
  String get stageFeastHarbor2 => 'گذر بازار ادویه';

  @override
  String get stageFeastHarbor3 => 'باغ سیب';

  @override
  String get bossChefMarrowbone => 'سرآشپز استخوان‌مغز';

  @override
  String get bossTitleChefMarrowbone => 'فرمانروای دیگ ادویه';

  @override
  String get mapEmeraldWilds => 'دشت‌های زمردین';

  @override
  String get mapEmeraldWildsSub =>
      'از میان جنگل‌های کهن رودخانه‌ها را دنبال کن';

  @override
  String get stageEmeraldWilds1 => 'ساحل خزه‌پوش';

  @override
  String get stageEmeraldWilds2 => 'آبشار نجوا';

  @override
  String get stageEmeraldWilds3 => 'مسیر سرخس';

  @override
  String get bossThornback => 'خارپشت‌کوه';

  @override
  String get bossTitleThornback => 'نگهبان قلب زمردین';

  @override
  String get mapPrismReef => 'صخره‌های منشوری';

  @override
  String get mapPrismReefSub => 'رنگ‌ها را در تالاب نقاشی‌شده دنبال کن';

  @override
  String get stagePrismReef1 => 'آب‌های نقاشی‌شده';

  @override
  String get stagePrismReef2 => 'تالاب رنگین‌کمان';

  @override
  String get stagePrismReef3 => 'باغ مرجان';

  @override
  String get bossLadyChroma => 'بانوی رنگین';

  @override
  String get bossTitleLadyChroma => 'بانوی طوفان منشوری';

  @override
  String get mapHearthstoneVillage => 'دهکدهٔ سنگ اجاق';

  @override
  String get mapHearthstoneVillageSub => 'دل‌های گرم دهکدهٔ قدیمی را پیدا کن';

  @override
  String get stageHearthstoneVillage1 => 'دروازهٔ خوش‌آمد';

  @override
  String get stageHearthstoneVillage2 => 'میدان خویشان';

  @override
  String get stageHearthstoneVillage3 => 'چرخ سیب';

  @override
  String get bossMatriarchMira => 'مادرسالار میرا';

  @override
  String get bossTitleMatriarchMira => 'نگهبان دهکدهٔ سنگ اجاق';

  @override
  String get mapTailorsCove => 'خلیج خیاط';

  @override
  String get mapTailorsCoveSub => 'رازهای گنجینهٔ مخمل را بگشا';

  @override
  String get stageTailorsCove1 => 'ساحل سوزن‌ونخ';

  @override
  String get stageTailorsCove2 => 'بازار وصله‌ها';

  @override
  String get stageTailorsCove3 => 'مغازهٔ ساتن';

  @override
  String get bossBaronButtonhook => 'بارون دکمه‌قلاب';

  @override
  String get bossTitleBaronButtonhook => 'استاد کارگاه بافندگی';

  @override
  String get mapCobbleCottageIsle => 'جزیرهٔ کلبهٔ سنگفرش';

  @override
  String get mapCobbleCottageIsleSub => 'هر گوشهٔ دنج کلبه را بگرد';

  @override
  String get stageCobbleCottageIsle1 => 'اسکلهٔ کتری مسی';

  @override
  String get stageCobbleCottageIsle2 => 'کوچهٔ فانوس';

  @override
  String get stageCobbleCottageIsle3 => 'دروازهٔ باغ';

  @override
  String get bossMadameMantelpiece => 'مادام بخاری‌دیوار';

  @override
  String get bossTitleMadameMantelpiece => 'روح کلبهٔ قدیمی';

  @override
  String get mapWayfarersArchipelago => 'مجمع‌الجزایر رهرو';

  @override
  String get mapWayfarersArchipelagoSub => 'مسیری میان جزیره‌های ناشناخته بگشا';

  @override
  String get stageWayfarersArchipelago1 => 'اسکلهٔ حرکت';

  @override
  String get stageWayfarersArchipelago2 => 'گذرگاه قطب‌نما';

  @override
  String get stageWayfarersArchipelago3 => 'خلیج لنگر';

  @override
  String get bossCaptainWayfarer => 'ناخدا رهرو';

  @override
  String get bossTitleCaptainWayfarer => 'دریاسالار قطب‌نمای بی‌پایان';

  @override
  String get mapClockworkQuay => 'اسکلهٔ ساعت‌ساز';

  @override
  String get mapClockworkQuaySub => 'هم‌گام با بندر پرجنب‌وجوش پیش برو';

  @override
  String get stageClockworkQuay1 => 'بندرگاه صبح';

  @override
  String get stageClockworkQuay2 => 'گذر شلوغی';

  @override
  String get stageClockworkQuay3 => 'کوچهٔ پیک‌ها';

  @override
  String get bossClockworkQuill => 'قلم ساعت‌ساز';

  @override
  String get bossTitleClockworkQuill => 'ناظر اسکلهٔ شلوغ';

  @override
  String get mapApothecaryAtoll => 'آب‌سنگ داروساز';

  @override
  String get mapApothecaryAtollSub => 'داروهایی برای تن و دل گردآور';

  @override
  String get stageApothecaryAtoll1 => 'خلیج آب آرام';

  @override
  String get stageApothecaryAtoll2 => 'باغچه‌های گیاهان دارویی';

  @override
  String get stageApothecaryAtoll3 => 'نهر نعناع';

  @override
  String get bossDoctorDoldrum => 'دکتر دل‌درد';

  @override
  String get bossTitleDoctorDoldrum => 'داروساز دل‌های دردمند';

  @override
  String get mapArtisansDockyard => 'کشتی‌سازی صنعتگران';

  @override
  String get mapArtisansDockyardSub => 'پیشه‌های استادکاران را بیاموز';

  @override
  String get stageArtisansDockyard1 => 'اسکلهٔ پتک';

  @override
  String get stageArtisansDockyard2 => 'گذر ابزارسازان';

  @override
  String get stageArtisansDockyard3 => 'حیاط مس';

  @override
  String get bossForemanIronhand => 'سرکارگر دست‌آهنین';

  @override
  String get bossTitleForemanIronhand => 'رئیس کشتی‌سازی صنعتگران';

  @override
  String get mapScholarsSpire => 'منارهٔ دانش‌پژوه';

  @override
  String get mapScholarsSpireSub => 'از برج کتاب‌ها و درس‌ها بالا برو';

  @override
  String get stageScholarsSpire1 => 'سکوی کتابخانه';

  @override
  String get stageScholarsSpire2 => 'پله‌های تالار درس';

  @override
  String get stageScholarsSpire3 => 'میدان خودنویس';

  @override
  String get bossProfessorPonder => 'پروفسور اندیشمند';

  @override
  String get bossTitleProfessorPonder => 'مدیر منارهٔ دانش‌پژوه';

  @override
  String get mapMerchantGuildIsle => 'جزیرهٔ صنف بازرگانان';

  @override
  String get mapMerchantGuildIsleSub => 'در گنجینهٔ صنف چانه بزن';

  @override
  String get stageMerchantGuildIsle1 => 'اسکلهٔ کیسهٔ سکه';

  @override
  String get stageMerchantGuildIsle2 => 'بازار چانه‌زنی';

  @override
  String get stageMerchantGuildIsle3 => 'اسکلهٔ وزن‌سنجی';

  @override
  String get bossGuildmasterGoldscale => 'رئیس صنف ترازوی‌زرین';

  @override
  String get bossTitleGuildmasterGoldscale => 'خزانه‌دار جزیرهٔ بازرگانان';

  @override
  String get mapParleyPoint => 'دماغهٔ گفت‌وگو';

  @override
  String get mapParleyPointSub => 'صدایت را به آن سوی خلیج پژواک بفرست';

  @override
  String get stageParleyPoint1 => 'ساحل آتش علامت';

  @override
  String get stageParleyPoint2 => 'صخره‌های پژواک';

  @override
  String get stageParleyPoint3 => 'ساحل طبل';

  @override
  String get bossSignalmasterEcho => 'علامت‌دهندهٔ پژواک';

  @override
  String get bossTitleSignalmasterEcho => 'صدای دماغهٔ گفت‌وگو';

  @override
  String get mapSummitOfTrials => 'قلهٔ آزمون‌ها';

  @override
  String get mapSummitOfTrialsSub => 'بالاتر برو و هر مهارت را تیزتر کن';

  @override
  String get stageSummitOfTrials1 => 'سکوی اردوگاه';

  @override
  String get stageSummitOfTrials2 => 'پله‌های صعود';

  @override
  String get stageSummitOfTrials3 => 'پله‌های سنگی';

  @override
  String get bossSummitSage => 'خردمند قله';

  @override
  String get bossTitleSummitSage => 'آزمون‌ساز قلهٔ برافراشته';

  @override
  String get mapCrownOfHonor => 'تاج افتخار';

  @override
  String get mapCrownOfHonorSub => 'شایستگی‌ات را در تالار افتخار ثابت کن';

  @override
  String get stageCrownOfHonor1 => 'دروازهٔ پاسدار سوگند';

  @override
  String get stageCrownOfHonor2 => 'تالار درفش‌ها';

  @override
  String get stageCrownOfHonor3 => 'حیاط درفش';

  @override
  String get bossTheHollowCrown => 'تاج توخالی';

  @override
  String get bossTitleTheHollowCrown => 'نگهبان قلعهٔ افتخار';

  @override
  String get mapIsleOfRiddles => 'جزیرهٔ معماها';

  @override
  String get mapIsleOfRiddlesSub => 'از هزارتو و ابوالهول سیاه‌مرکب جلو بزن';

  @override
  String get stageIsleOfRiddles1 => 'خلیج علامت سؤال';

  @override
  String get stageIsleOfRiddles2 => 'هزارتوی پیچ‌درپیچ';

  @override
  String get stageIsleOfRiddles3 => 'دروازهٔ پازل';

  @override
  String get bossTheSphinxOfInk => 'ابوالهول مرکب';

  @override
  String get bossTitleTheSphinxOfInk => 'بافندهٔ معماهای جزیره';

  @override
  String get mapAstralObservatory => 'رصدخانهٔ ستارگان';

  @override
  String get mapAstralObservatorySub => 'ستارگان بالای رصدخانه را رمزگشایی کن';

  @override
  String get stageAstralObservatory1 => 'اسکلهٔ نور ستاره';

  @override
  String get stageAstralObservatory2 => 'باغ‌های مدار';

  @override
  String get stageAstralObservatory3 => 'ساحل شهاب';

  @override
  String get bossAstralArchon => 'فرمانروای اختران';

  @override
  String get bossTitleAstralArchon => 'نگهبان رصدخانهٔ کیهان';

  @override
  String get bossChallengeSuffix => '• چالش رئیس';

  @override
  String get bossesSlain => 'رئیسان شکست‌خورده';

  @override
  String realmStars(int earned, int total) {
    return '$earned/$total ستاره';
  }

  @override
  String get stageWildpawIsle5 => 'درهٔ عسل';

  @override
  String get stageWildpawIsle4 => 'آبشار پرها';

  @override
  String get stageFeastHarbor5 => 'آسیاب ادویه';

  @override
  String get stageFeastHarbor4 => 'انبار پنیر';

  @override
  String get stageEmeraldWilds5 => 'چمنزار آفتابی';

  @override
  String get stageEmeraldWilds4 => 'نهر بید';

  @override
  String get stagePrismReef5 => 'خلیج نیلی';

  @override
  String get stagePrismReef4 => 'خلیج کهربا';

  @override
  String get stageHearthstoneVillage5 => 'کوچهٔ چاه';

  @override
  String get stageHearthstoneVillage4 => 'گوشهٔ نانوایی';

  @override
  String get stageTailorsCove5 => 'خانهٔ بافندگی';

  @override
  String get stageTailorsCove4 => 'پل دکمه‌ها';

  @override
  String get stageCobbleCottageIsle5 => 'حیاط جاروها';

  @override
  String get stageCobbleCottageIsle4 => 'انبار خشکبار';

  @override
  String get stageWayfarersArchipelago5 => 'صخرهٔ لاک‌پشت';

  @override
  String get stageWayfarersArchipelago4 => 'اسکلهٔ چترباف';

  @override
  String get stageClockworkQuay5 => 'میدان چای';

  @override
  String get stageClockworkQuay4 => 'کارگاه ناقوس';

  @override
  String get stageApothecaryAtoll5 => 'مسیر گل سرخ';

  @override
  String get stageApothecaryAtoll4 => 'سایهٔ بید';

  @override
  String get stageArtisansDockyard5 => 'اسکلهٔ کشتی‌ساز';

  @override
  String get stageArtisansDockyard4 => 'کوچهٔ اره‌شکن';

  @override
  String get stageScholarsSpire5 => 'کوچهٔ صحافی';

  @override
  String get stageScholarsSpire4 => 'اتاق نقشه‌ها';

  @override
  String get stageMerchantGuildIsle5 => 'خانهٔ حساب';

  @override
  String get stageMerchantGuildIsle4 => 'اسکلهٔ جاده ابریشم';

  @override
  String get stageParleyPoint5 => 'صخرهٔ بلندگو';

  @override
  String get stageParleyPoint4 => 'کبوترخانه';

  @override
  String get stageSummitOfTrials5 => 'لبهٔ عقاب';

  @override
  String get stageSummitOfTrials4 => 'اردوگاه کاج';

  @override
  String get stageCrownOfHonor5 => 'تالار سپرها';

  @override
  String get stageCrownOfHonor4 => 'حیاط شاگردان';

  @override
  String get stageIsleOfRiddles5 => 'سنگ‌نوشته‌های عدد';

  @override
  String get stageIsleOfRiddles4 => 'هزارتو آینه‌ها';

  @override
  String get stageAstralObservatory5 => 'تالار نقشه ستارگان';

  @override
  String get stageAstralObservatory4 => 'پله‌های ماه';

  @override
  String get stageWildpawIsle6 => 'مسیر رد گوزن';

  @override
  String get stageWildpawIsle7 => 'لانهٔ جغد';

  @override
  String get stageWildpawIsle8 => 'دشت علف بلند';

  @override
  String get stageWildpawIsle9 => 'چمنزار مهتاب';

  @override
  String get stageWildpawIsle10 => 'لانهٔ جانور بزرگ';

  @override
  String get stageFeastHarbor6 => 'کوچهٔ تنور نان';

  @override
  String get stageFeastHarbor7 => 'اسکلهٔ ماهیگیری';

  @override
  String get stageFeastHarbor8 => 'میخانهٔ عسل';

  @override
  String get stageFeastHarbor9 => 'باغ مرکبات';

  @override
  String get stageFeastHarbor10 => 'آشپزخانهٔ زراندود';

  @override
  String get stageEmeraldWilds6 => 'خط الرأس کاج';

  @override
  String get stageEmeraldWilds7 => 'حوض نیلوفر';

  @override
  String get stageEmeraldWilds8 => 'گذرگاه سرو';

  @override
  String get stageEmeraldWilds9 => 'تپهٔ ستاره‌نگر';

  @override
  String get stageEmeraldWilds10 => 'قلب بیشه';

  @override
  String get stagePrismReef6 => 'صخرهٔ پنبه‌قندی';

  @override
  String get stagePrismReef7 => 'حوض یاقوت';

  @override
  String get stagePrismReef8 => 'رمل‌های غروب';

  @override
  String get stagePrismReef9 => 'پله‌های اوپال';

  @override
  String get stagePrismReef10 => 'غار منشور';

  @override
  String get stageHearthstoneVillage6 => 'ایوان مادربزرگ';

  @override
  String get stageHearthstoneVillage7 => 'پل فانوس‌ها';

  @override
  String get stageHearthstoneVillage8 => 'انبار برداشت';

  @override
  String get stageHearthstoneVillage9 => 'چمنزار جشن';

  @override
  String get stageHearthstoneVillage10 => 'ضیافت خانهٔ بزرگ';

  @override
  String get stageTailorsCove6 => 'بازار ابریشم';

  @override
  String get stageTailorsCove7 => 'حوض رنگرزی';

  @override
  String get stageTailorsCove8 => 'پله‌های مخمل';

  @override
  String get stageTailorsCove9 => 'اسکلهٔ روبان';

  @override
  String get stageTailorsCove10 => 'گنجینهٔ مخمل';

  @override
  String get stageCobbleCottageIsle6 => 'گوشهٔ ساعت';

  @override
  String get stageCobbleCottageIsle7 => 'کوچهٔ قفسه کتاب';

  @override
  String get stageCobbleCottageIsle8 => 'مسیر گلدان‌ها';

  @override
  String get stageCobbleCottageIsle9 => 'مسیر گل سرخ';

  @override
  String get stageCobbleCottageIsle10 => 'گنجینهٔ زیرشیروانی';

  @override
  String get stageWayfarersArchipelago6 => 'دماغهٔ باد';

  @override
  String get stageWayfarersArchipelago7 => 'ساحل صدف';

  @override
  String get stageWayfarersArchipelago8 => 'صخرهٔ قطب‌نما';

  @override
  String get stageWayfarersArchipelago9 => 'دماغهٔ افق';

  @override
  String get stageWayfarersArchipelago10 => 'لبهٔ نقشه';

  @override
  String get stageClockworkQuay6 => 'اسکلهٔ دوچرخه';

  @override
  String get stageClockworkQuay7 => 'کیوسک روزنامه';

  @override
  String get stageClockworkQuay8 => 'پیچ تراموا';

  @override
  String get stageClockworkQuay9 => 'بازار عصر';

  @override
  String get stageClockworkQuay10 => 'برج ساعت بزرگ';

  @override
  String get stageApothecaryAtoll6 => 'چشمهٔ بلورین';

  @override
  String get stageApothecaryAtoll7 => 'دشت اسطوخودوس';

  @override
  String get stageApothecaryAtoll8 => 'خلیج بابونه';

  @override
  String get stageApothecaryAtoll9 => 'اسکلهٔ شب‌پر';

  @override
  String get stageApothecaryAtoll10 => 'غار درمان';

  @override
  String get stageArtisansDockyard6 => 'اسکلهٔ طناب‌بافی';

  @override
  String get stageArtisansDockyard7 => 'حیاط چرخ‌دنده';

  @override
  String get stageArtisansDockyard8 => 'کارگاه فانوس';

  @override
  String get stageArtisansDockyard9 => 'دماغهٔ پرچم';

  @override
  String get stageArtisansDockyard10 => 'حوضچهٔ استاد';

  @override
  String get stageScholarsSpire6 => 'پله‌های رصدخانه';

  @override
  String get stageScholarsSpire7 => 'فوارهٔ مرکب';

  @override
  String get stageScholarsSpire8 => 'حیاط لاتین';

  @override
  String get stageScholarsSpire9 => 'چمنزار ساعت آفتابی';

  @override
  String get stageScholarsSpire10 => 'برج ستاره‌شناس';

  @override
  String get stageMerchantGuildIsle6 => 'بورس ادویه';

  @override
  String get stageMerchantGuildIsle7 => 'گنجینهٔ لنگر';

  @override
  String get stageMerchantGuildIsle8 => 'حیاط کاروان';

  @override
  String get stageMerchantGuildIsle9 => 'حراج تاج';

  @override
  String get stageMerchantGuildIsle10 => 'گنجینهٔ ترازو';

  @override
  String get stageParleyPoint6 => 'فانوس آینه‌ای';

  @override
  String get stageParleyPoint7 => 'حلقهٔ داستان';

  @override
  String get stageParleyPoint8 => 'صخرهٔ بوق';

  @override
  String get stageParleyPoint9 => 'رواق صداها';

  @override
  String get stageParleyPoint10 => 'فانوس دریایی صداها';

  @override
  String get stageSummitOfTrials6 => 'پل شجاعت';

  @override
  String get stageSummitOfTrials7 => 'گذرگاه یخ';

  @override
  String get stageSummitOfTrials8 => 'خط الرأس مه';

  @override
  String get stageSummitOfTrials9 => 'اردوگاه ستارگان';

  @override
  String get stageSummitOfTrials10 => 'قلهٔ تسلط';

  @override
  String get stageCrownOfHonor6 => 'تالار شمشیرساز';

  @override
  String get stageCrownOfHonor7 => 'شاهین‌خانه';

  @override
  String get stageCrownOfHonor8 => 'پل تاج';

  @override
  String get stageCrownOfHonor9 => 'طاق برگ بو';

  @override
  String get stageCrownOfHonor10 => 'تخت افتخار';

  @override
  String get stageIsleOfRiddles6 => 'فوارهٔ معما';

  @override
  String get stageIsleOfRiddles7 => 'کتابخانهٔ رمز';

  @override
  String get stageIsleOfRiddles8 => 'راه ابوالهول';

  @override
  String get stageIsleOfRiddles9 => 'منارهٔ منطق';

  @override
  String get stageIsleOfRiddles10 => 'کتابخانهٔ ابوالهول';

  @override
  String get stageAstralObservatory6 => 'پل دنباله‌دار';

  @override
  String get stageAstralObservatory7 => 'حلقه سیارات';

  @override
  String get stageAstralObservatory8 => 'میدان خسوف';

  @override
  String get stageAstralObservatory9 => 'درگاه کهکشان';

  @override
  String get stageAstralObservatory10 => 'گنبد کیهان';

  @override
  String get mapFrostboundFjord => 'آبدرهٔ یخ‌بسته';

  @override
  String get mapFrostboundFjordSub =>
      'رد شفق را روی یخ دنبال کن و مهارت‌های بقا را بیازما';

  @override
  String get bossFrostboundFjord => 'ویرا';

  @override
  String get bossTitleFrostboundFjord => 'نگهبان شفق قطبی';

  @override
  String get stageFrostboundFjord1 => 'اسکلهٔ آبی';

  @override
  String get stageFrostboundFjord2 => 'رد پای برفی';

  @override
  String get stageFrostboundFjord3 => 'دیدبان کاج‌ها';

  @override
  String get stageFrostboundFjord4 => 'دریاچهٔ آینه';

  @override
  String get stageFrostboundFjord5 => 'صخرهٔ فک‌ها';

  @override
  String get stageFrostboundFjord6 => 'گذرگاه شفق';

  @override
  String get stageFrostboundFjord7 => 'پلکان یخچال';

  @override
  String get stageFrostboundFjord8 => 'فانوس گم‌شده';

  @override
  String get stageFrostboundFjord9 => 'دروازهٔ زمستان';

  @override
  String get stageFrostboundFjord10 => 'کاخ یخ';

  @override
  String get mapHourglassSands => 'شنزار ساعت شنی';

  @override
  String get mapHourglassSandsSub =>
      'در شهرهای کاروانی قصه بگو و با گفت‌وگو راهت را باز کن';

  @override
  String get bossHourglassSands => 'سمیر شیشه‌گر';

  @override
  String get bossTitleHourglassSands => 'نگهبان زمان عاریتی';

  @override
  String get stageHourglassSands1 => 'جادهٔ نمک';

  @override
  String get stageHourglassSands2 => 'چاه‌های کاروان';

  @override
  String get stageHourglassSands3 => 'بازار ابریشم';

  @override
  String get stageHourglassSands4 => 'حیاط نجواها';

  @override
  String get stageHourglassSands5 => 'میدان مدفون';

  @override
  String get stageHourglassSands6 => 'پیمان گمشده';

  @override
  String get stageHourglassSands7 => 'پلکان سراب';

  @override
  String get stageHourglassSands8 => 'کتابخانهٔ شن';

  @override
  String get stageHourglassSands9 => 'آخرین دانه';

  @override
  String get stageHourglassSands10 => 'بارگاه زمان';

  @override
  String get mapWyrmfireForge => 'آهنگری اژدها';

  @override
  String get mapWyrmfireForgeSub =>
      'پیش از فوران کوه، کارگاه را دوباره راه بینداز';

  @override
  String get bossWyrmfireForge => 'کور سرخ';

  @override
  String get bossTitleWyrmfireForge => 'آهنگر نخستین شعله';

  @override
  String get stageWyrmfireForge1 => 'اسکلهٔ زغال';

  @override
  String get stageWyrmfireForge2 => 'کوچهٔ چکش';

  @override
  String get stageWyrmfireForge3 => 'کارگاه مس';

  @override
  String get stageWyrmfireForge4 => 'بالابر شکسته';

  @override
  String get stageWyrmfireForge5 => 'جوی گدازه';

  @override
  String get stageWyrmfireForge6 => 'بازار اخگر';

  @override
  String get stageWyrmfireForge7 => 'دم آهنگری';

  @override
  String get stageWyrmfireForge8 => 'پل بازالتی';

  @override
  String get stageWyrmfireForge9 => 'برج سندان';

  @override
  String get stageWyrmfireForge10 => 'قلب کوره';

  @override
  String get mapCelestialArchive => 'گنجینهٔ آسمانی';

  @override
  String get mapCelestialArchiveSub =>
      'با کامل کردن آخرین استدلال، اطلس را بازسازی کن';

  @override
  String get bossCelestialArchive => 'ایدولون';

  @override
  String get bossTitleCelestialArchive => 'بایگان واژه‌های نانوشته';

  @override
  String get stageCelestialArchive1 => 'قفسه‌های مهتابی';

  @override
  String get stageCelestialArchive2 => 'آبشار جوهر';

  @override
  String get stageCelestialArchive3 => 'نگارخانهٔ خاموش';

  @override
  String get stageCelestialArchive4 => 'خزانهٔ پرسش‌ها';

  @override
  String get stageCelestialArchive5 => 'پل پرها';

  @override
  String get stageCelestialArchive6 => 'مدار اندیشه';

  @override
  String get stageCelestialArchive7 => 'فهرست پنهان';

  @override
  String get stageCelestialArchive8 => 'تالار برهان';

  @override
  String get stageCelestialArchive9 => 'آخرین صفحه';

  @override
  String get stageCelestialArchive10 => 'آسمان نانوشته';

  @override
  String get prismAim => 'نشانه بگیر';

  @override
  String get prismRoll => 'رها کن';

  @override
  String get prismRetry => 'دوباره تلاش کن';

  @override
  String get prismAssist => 'برای هدف‌گیری خودکار واژه را لمس کن';

  @override
  String get prismGuided => 'خودکار';

  @override
  String get modePrismPutt => 'گلف منشوری';

  @override
  String get modePrismPuttTagline => 'توپ را به خانهٔ واژهٔ درست برسان';

  @override
  String get modePrismPuttInstruction =>
      'به سوی واژهٔ درست بکش و رها کن. برخورد با دیواره ۳۰ و گرفتن ستاره ۲۰ امتیاز دارد.';

  @override
  String get modeTreasureQuest => 'در جست‌وجوی گنج';

  @override
  String get modeTreasureQuestTagline => 'راهت را در باغ گوهرها پیدا کن';

  @override
  String get modeTreasureQuestInstruction =>
      'مسیر صندوق درست را بکش و در راه گوهر جمع کن.';

  @override
  String get storeFree => 'یادگیری رایگان است. خریدها اختیاری‌اند.';

  @override
  String get storeDisabled =>
      'در این نسخه امکان خرید نیست. همچنان می‌توانید از کد هدیه استفاده کنید.';

  @override
  String get storeSibDisabled =>
      'خرید از سیب‌اپ هنوز در دسترس نیست. می‌توانید از کد هدیه استفاده کنید.';

  @override
  String get storeSibMissing =>
      'برای خرید، سیب‌اپ را نصب یا باز کنید. بازیابی خریدها همچنان ممکن است.';

  @override
  String get storeSibNote =>
      'پرداخت، مدیریت تمدید و لغو اشتراک در سیب‌اپ انجام می‌شود. زمان اشتراک‌های هم‌زمان با هم جمع نمی‌شود.';

  @override
  String get storeEmpty => 'در حال حاضر محصولی برای خرید موجود نیست.';

  @override
  String get storePending =>
      'تأیید پرداخت در انتظار است. پیش از خرید بعدی دوباره بررسی کنید.';

  @override
  String get storeCheck => 'بررسی دوباره';

  @override
  String get storeDismiss => 'پایان انتظار';

  @override
  String get storeDismissNote =>
      'بستن این پیام پرداخت را لغو نمی‌کند. بعداً می‌توانید خریدها را بازیابی کنید.';

  @override
  String get storeChecked => 'سوابق خرید بررسی شد.';

  @override
  String get storeCanceled => 'پنجرهٔ خرید بسته شد.';

  @override
  String get storeConsent => 'تأیید خرید سیب‌اپ';

  @override
  String get storeConsentBody =>
      'برای خرید یا بازیابی، سرویس پرداخت باید شمارهٔ تلفن شما را تأیید و سوابق خرید همین برنامه را در سیب‌اپ بررسی کند. بدون ارائهٔ شماره هم می‌توانید به یادگیری ادامه دهید.';

  @override
  String get storeConsentContinue => 'ادامه';

  @override
  String get storeCancel => 'انصراف';

  @override
  String get storeLifetime => 'پریمیوم دائمی';

  @override
  String storeTerm(Object months) {
    return 'پریمیوم برای $months ماه';
  }

  @override
  String get storeMonth => 'پریمیوم برای یک ماه';

  @override
  String storeCoins(Object count) {
    return '$count سکه';
  }

  @override
  String storeGems(Object count) {
    return '$count الماس';
  }

  @override
  String storeUntil(Object date) {
    return 'دسترسی تا $date';
  }

  @override
  String get storeNonRenewing => 'تمدید غیرفعال است';

  @override
  String get storeCache =>
      'در حالت آفلاین آخرین دسترسی تأییدشده نمایش داده می‌شود. برای به‌روزرسانی تا ۲۴ ساعت آینده به اینترنت وصل شوید.';

  @override
  String get storeVerifyFailed =>
      'بررسی خریدها ممکن نشد. اتصال اینترنت را بررسی و دوباره تلاش کنید.';

  @override
  String get storeTitle => 'فروشگاه قلمرو';

  @override
  String get storeSubtitle => 'از ماجراجویی حمایت کنید و امکانات ویژه بگیرید';

  @override
  String get storePremiumActive => 'پریمیوم فعال';

  @override
  String get storePremiumBadge => 'پریمیوم';

  @override
  String get storeBuy => 'خرید';

  @override
  String get storeOwned => 'خریداری‌شده';

  @override
  String get storeRestore => 'بازیابی خریدها';

  @override
  String get storeRedeemCode => 'کد هدیه';

  @override
  String get storeRedeemHint => 'کد هدیه دارید؟ اینجا فعال کنید';

  @override
  String get storeRedeemSubmit => 'فعال‌سازی';

  @override
  String get storeCodeLabel => 'کد هدیه را وارد کنید';

  @override
  String get storeUnavailable =>
      'پرداخت کافه‌بازار در این دستگاه در دسترس نیست';

  @override
  String get storeFailure => 'بارگذاری فروشگاه ممکن نشد';

  @override
  String get storePurchaseSuccess => 'خرید انجام شد، از پاداشت لذت ببر!';

  @override
  String get storeRestoreComplete => 'خریدها بازیابی شد';

  @override
  String get storeRedeemSuccess => 'کد هدیه فعال شد';

  @override
  String get storeRedeemInvalid => 'کد هدیه نامعتبر است';

  @override
  String get storeRedeemExpired => 'زمان این کد هدیه گذشته است';

  @override
  String get storeRedeemUsed => 'این کد هدیه قبلاً استفاده شده است';

  @override
  String get storePriceUnavailable => 'قیمت در دسترس نیست';

  @override
  String get storeOpen => 'فروشگاه و پریمیوم';

  @override
  String get storeOpenSub => 'امکانات ویژه یا کد هدیه';

  @override
  String get storeBazaarNote =>
      'پرداخت‌ها توسط کافه‌بازار به‌صورت امن انجام می‌شود';

  @override
  String get cloudTitle => 'همگام‌سازی ابری';

  @override
  String get cloudGuestStatus => 'مهمان — آفلاین بازی می‌کنید';

  @override
  String get cloudGuestSubtitle =>
      'هر زمان آفلاین بازی کنید. برای پشتیبان‌گیری از پیشرفت و ادامه در دستگاه دیگر وارد شوید.';

  @override
  String get cloudSignIn => 'ورود';

  @override
  String get cloudCreateAccount => 'ساخت حساب';

  @override
  String get cloudSignOut => 'خروج از حساب';

  @override
  String get cloudSyncNow => 'همگام‌سازی';

  @override
  String get cloudSyncing => 'در حال همگام‌سازی…';

  @override
  String get cloudSynced => 'همه تغییرات ذخیره شد';

  @override
  String get cloudSyncFailed =>
      'همگام‌سازی ناموفق بود — برای تلاش دوباره بزنید';

  @override
  String get cloudNeverSynced => 'هنوز همگام‌سازی نشده';

  @override
  String cloudLastSynced(String time) {
    return 'آخرین همگام‌سازی: $time';
  }

  @override
  String cloudSignedInAs(String email) {
    return 'وارد شده با $email';
  }

  @override
  String get cloudChangePassword => 'تغییر رمز عبور';

  @override
  String get cloudChangePasswordTitle => 'تغییر رمز عبور';

  @override
  String get cloudNewPasswordHint =>
      'رمز عبور جدید را وارد کنید (حداقل ۶ کاراکتر)';

  @override
  String get cloudSave => 'ذخیره';

  @override
  String get authSignInTitle => 'ورود به همگام‌سازی ابری';

  @override
  String get authSignUpTitle => 'ساخت حساب کاربری';

  @override
  String get authResetTitle => 'بازیابی رمز عبور';

  @override
  String get authIdentifierLabel => 'ایمیل یا شماره موبایل';

  @override
  String get authEmailLabel => 'ایمیل';

  @override
  String get authPasswordLabel => 'رمز عبور';

  @override
  String get authPasswordHint => 'حداقل ۶ کاراکتر استفاده کنید.';

  @override
  String get authShowPassword => 'نمایش رمز عبور';

  @override
  String get authHidePassword => 'پنهان کردن رمز عبور';

  @override
  String get authUseCodeInstead => 'استفاده از کد یک‌بارمصرف';

  @override
  String get authUsePasswordInstead => 'استفاده از رمز عبور';

  @override
  String get authPasswordMethod => 'رمز عبور';

  @override
  String get authOtpMethod => 'کد یک‌بارمصرف';

  @override
  String get authOtpSignInHint =>
      'کد ۶ رقمی به ایمیل یا موبایل شما ارسال می‌شود تا بدون رمز وارد شوید.';

  @override
  String get authOtpSignUpHint =>
      'کد ۶ رقمی به ایمیل یا موبایل شما ارسال می‌شود تا حساب خود را بسازید.';

  @override
  String get authSubmitSendCode => 'ارسال کد';

  @override
  String get authNewPasswordLabel => 'رمز عبور جدید';

  @override
  String get authResetHint =>
      'ایمیل خود را وارد کنید تا لینک بازیابی برایتان ارسال شود.';

  @override
  String get authForgotPassword => 'رمز عبور را فراموش کرده‌اید؟';

  @override
  String get authNoAccount => 'حساب ندارید؟ حساب بسازید';

  @override
  String get authHaveAccount => 'حساب دارید؟ وارد شوید';

  @override
  String get authSubmitSignIn => 'ورود';

  @override
  String get authSubmitSignUp => 'ساخت حساب';

  @override
  String get authSubmitReset => 'ارسال لینک بازیابی';

  @override
  String get authErrorEmailRequired => 'ایمیل یا شماره موبایل خود را وارد کنید';

  @override
  String get authErrorEmailInvalid => 'ایمیل معتبر وارد کنید';

  @override
  String get authErrorInvalidIdentifier =>
      'ایمیل یا شماره موبایل ایران معتبر وارد کنید (۰۹xxxxxxxxx)';

  @override
  String get authErrorAccountNotFound =>
      'حسابی با این ایمیل یا شماره یافت نشد. ابتدا حساب بسازید.';

  @override
  String get authErrorOtpNotSent =>
      'ارسال پیامک ممکن نشد. کمی صبر کنید و دوباره تلاش کنید.';

  @override
  String get authCreateAccountSendCode => 'ساخت حساب و ارسال کد';

  @override
  String get authErrorPasswordRequired => 'رمز عبور را وارد کنید';

  @override
  String get authErrorPasswordShort => 'رمز عبور باید حداقل ۶ کاراکتر باشد';

  @override
  String get authErrorInvalidCredentials =>
      'ایمیل/موبایل یا رمز عبور نادرست است';

  @override
  String get authErrorEmailNotConfirmed => 'ایمیل شما هنوز تأیید نشده است';

  @override
  String get authErrorPhoneNotConfirmed =>
      'شماره موبایل شما هنوز تأیید نشده است';

  @override
  String get authErrorEmailInUse =>
      'حسابی با این ایمیل یا موبایل از قبل وجود دارد';

  @override
  String get authErrorWeakPassword => 'رمز عبور خیلی ساده است';

  @override
  String get authErrorCodeInvalid =>
      'کد نامعتبر یا منقضی شده است. کد جدید بگیرید و دوباره تلاش کنید.';

  @override
  String get authErrorEmailLimit =>
      'سقف ارسال ایمیل ماهانه پر شده است. بعداً دوباره تلاش کنید.';

  @override
  String get authErrorNetwork =>
      'اتصال اینترنت برقرار نیست. اتصال خود را بررسی کنید و دوباره تلاش کنید.';

  @override
  String get authErrorRateLimit =>
      'تلاش‌های زیاد. کمی صبر کنید و دوباره امتحان کنید.';

  @override
  String get authErrorGeneric => 'مشکلی پیش آمد. دوباره تلاش کنید.';

  @override
  String get authVerifyTitle => 'تأیید کد';

  @override
  String authVerifyHint(String identifier) {
    return 'کد ۶ رقمی به $identifier ارسال شد. آن را برای ادامه وارد کنید.';
  }

  @override
  String get authCodeLabel => 'کد ۶ رقمی';

  @override
  String get authSubmitVerify => 'تأیید کد';

  @override
  String get authResendEmail => 'ارسال دوباره کد';

  @override
  String authResendIn(int seconds) {
    return 'ارسال دوباره تا $seconds ثانیه';
  }

  @override
  String get authEnterCode => 'وارد کردن کد تأیید';

  @override
  String get authBackToSignIn => 'بازگشت به ورود';

  @override
  String get cloudSignedInNotice =>
      'وارد شدید. پیشرفت شما پشتیبان‌گیری می‌شود.';

  @override
  String get cloudSignedOutNotice =>
      'از حساب خارج شدید. پیشرفت محلی شما امن است.';

  @override
  String get cloudSyncSuccessNotice => 'پیشرفت همگام‌سازی شد';

  @override
  String get cloudSyncMergedNotice => 'پیشرفت دستگاه و فضای ابری ادغام شد';

  @override
  String get cloudSignUpConfirmNotice =>
      'کد تأیید به ایمیل یا موبایل شما ارسال شد. آن را برای فعالسازی حساب وارد کنید.';

  @override
  String get cloudConfirmationResentNotice =>
      'کد تأیید ارسال شد. صندوق ورودی یا پیامک خود را بررسی کنید.';

  @override
  String get cloudOtpSentNotice => 'کد ارسال شد. آن را برای ادامه وارد کنید.';

  @override
  String get cloudPasswordResetNotice =>
      'اگر این ایمیل وجود داشته باشد، لینک بازیابی ارسال شد.';

  @override
  String get cloudPasswordChangedNotice => 'رمز عبور به‌روزرسانی شد';

  @override
  String get cloudAddPhone => 'افزودن شماره برای پیامک';

  @override
  String get cloudPhoneAlertsOn => 'پیامک ورود فعال است';

  @override
  String get authPhoneTitle => 'افزودن شماره موبایل';

  @override
  String get authPhoneHint =>
      'شماره موبایل ایران خود را وارد کنید تا پیامک ورود همراه ایمیل برایتان ارسال شود.';

  @override
  String get authPhoneLabel => 'شماره موبایل';

  @override
  String get authPhoneSubmit => 'ارسال کد پیامکی';

  @override
  String authPhoneCodeHint(String phone) {
    return 'کد ۶ رقمی ارسال‌شده به $phone را وارد کنید.';
  }

  @override
  String get authPhoneVerify => 'تأیید شماره';

  @override
  String get authErrorInvalidPhone =>
      'شماره موبایل ایران معتبر وارد کنید (۰۹xxxxxxxxx).';

  @override
  String get cloudPhoneCodeSentNotice =>
      'کد پیامکی ارسال شد. برای فعال‌سازی پیامک، آن را وارد کنید.';

  @override
  String get cloudPhoneVerifiedNotice => 'شماره تأیید شد. پیامک ورود فعال است.';

  @override
  String get libraryTitle => 'کتاب‌ها و داستان‌ها';

  @override
  String get librarySearch => 'جست‌وجوی عنوان یا نویسنده';

  @override
  String get libraryOtherEditions => 'نسخه‌های دیگر';

  @override
  String get libraryCatalogOnly =>
      'فقط اطلاعات کتاب موجود است. متن و صدای هماهنگ این نسخه در دسترس نیست.';

  @override
  String get librarySearchOnline => 'جست‌وجوی آنلاین';

  @override
  String get libraryNoResults => 'عنوانی پیدا نشد';

  @override
  String get librarySearchHint => 'عنوان یا نویسندهٔ دیگری را جست‌وجو کنید.';

  @override
  String get libraryRefresh => 'به‌روزرسانی فهرست';

  @override
  String get libraryBooks => 'کتاب‌ها';

  @override
  String get libraryContinue => 'ادامه';

  @override
  String get libraryLastRead => 'آخرین فعالیت · مطالعه';

  @override
  String get libraryLastListen => 'آخرین فعالیت · شنیدن';

  @override
  String get librarySetupUnavailable =>
      'تنظیمات گفتار باز نشد. در تنظیمات دستگاه «تبدیل متن به گفتار» را جست‌وجو کنید.';

  @override
  String get librarySpeechSettings => 'تنظیمات گفتار';

  @override
  String get libraryInstallVoices => 'نصب صدا';

  @override
  String get libraryVoiceOptions => 'تنظیم صدا';

  @override
  String get libraryPacing => 'مکث‌های روایت';

  @override
  String get libraryFeatured => 'کتاب‌های برگزیده';

  @override
  String get librarySpotlight => 'داستان برگزیده';

  @override
  String get libraryRecommended => 'پیشنهادهایی برای شما';

  @override
  String get libraryCollections => 'مجموعه‌ها';

  @override
  String get libraryCategories => 'دسته‌بندی‌ها';

  @override
  String get libraryDownloads => 'دانلودها';

  @override
  String get libraryRecordings => 'کتاب‌های صوتی';

  @override
  String get libraryAll => 'همهٔ عنوان‌ها';

  @override
  String get libraryExplore => 'کشف';

  @override
  String get libraryViewAll => 'مشاهدهٔ همه';

  @override
  String get libraryIncluded => 'در دسترس آفلاین';

  @override
  String get librarySaved => 'روی این دستگاه';

  @override
  String get libraryOnline => 'آنلاین';

  @override
  String get libraryText => 'متن';

  @override
  String get libraryRecording => 'روایت ضبط‌شده';

  @override
  String get libraryPrevious => 'قبلی';

  @override
  String get libraryNext => 'بعدی';

  @override
  String get libraryOpen => 'مشاهدهٔ جزئیات';

  @override
  String get libraryEmpty => 'کتابخانهٔ شما آماده است';

  @override
  String get libraryEmptyHint =>
      'برای دریافت فهرست به اینترنت وصل شوید. نسخه‌های ذخیره‌شده آفلاین هم خوانده می‌شوند.';

  @override
  String get libraryNoDownloads => 'هنوز دانلودی ندارید';

  @override
  String get libraryNoDownloadsHint =>
      'عنوانی را باز کنید و متن یا صدای آن را برای استفادهٔ آفلاین دانلود کنید.';

  @override
  String get libraryUnavailable =>
      'برخی از عنوان‌ها به‌روز نشدند. کتاب‌های ذخیره‌شده در دسترس‌اند.';

  @override
  String get libraryLoading => 'در حال دریافت عنوان‌ها…';

  @override
  String get libraryStorageError =>
      'دسترسی به حافظه ممکن نشد. فضای خالی را بررسی و دوباره تلاش کنید.';

  @override
  String get libraryAbout => 'دربارهٔ این نسخه';

  @override
  String get libraryCredits => 'حقوق و مجوزها';

  @override
  String get libraryDownloadPersian => 'دانلود نسخهٔ فارسی';

  @override
  String get libraryTranslationFailed =>
      'دریافت نسخهٔ فارسی مطابق با متن ممکن نشد. نسخهٔ انگلیسی در دسترس است.';

  @override
  String get libraryNoTranslation =>
      'این نسخه ترجمهٔ موازی ندارد. برای دیدن معنی فارسی، واژه‌های انگلیسی را لمس کنید.';

  @override
  String libraryTranslatedBy(String name) {
    return 'ترجمهٔ $name';
  }

  @override
  String libraryIllustratedBy(String name) {
    return 'تصویرگری از $name';
  }

  @override
  String libraryNarratedBy(String name) {
    return 'با صدای $name';
  }

  @override
  String get librarySections => 'بخش‌ها';

  @override
  String librarySection(int number) {
    return 'بخش $number';
  }

  @override
  String libraryChapterCount(int count) {
    return '$count فصل';
  }

  @override
  String get libraryReading => 'مطالعه';

  @override
  String get libraryListening => 'شنیدن';

  @override
  String get libraryDownloadNote =>
      'با شروع مطالعه یا شنیدن، متن روی دستگاه ذخیره می‌شود.';

  @override
  String get libraryRemoveTitle => 'این دانلود حذف شود؟';

  @override
  String get libraryRemoveAll => 'حذف همهٔ دانلودها';

  @override
  String get libraryRemoveHint =>
      'متن و صدا از دستگاه حذف می‌شوند. واژه‌ها، نشانک‌ها و پیشرفت شما حفظ می‌شوند.';

  @override
  String get libraryRemove => 'حذف';

  @override
  String get libraryCancel => 'لغو';

  @override
  String get libraryCancelled => 'دانلود لغو شد';

  @override
  String get libraryCancelling => 'در حال لغو…';

  @override
  String get librarySavedWord => 'در واژه‌نامه ذخیره شد';

  @override
  String get librarySaveWord => 'ذخیره در واژه‌نامه';

  @override
  String get librarySettings => 'صدا و مطالعه';

  @override
  String get librarySettingsHint => 'سبک مطالعه، اندازهٔ متن و روایت';

  @override
  String get libraryStyle => 'سبک مطالعه';

  @override
  String get libraryMatchWorld => 'هماهنگ با دنیای من';

  @override
  String get libraryKids => 'کودک';

  @override
  String get libraryTeen => 'نوجوان';

  @override
  String get libraryClassic => 'کلاسیک';

  @override
  String get libraryLineHeight => 'فاصلهٔ خطوط';

  @override
  String get libraryHighlight => 'برجسته‌سازی واژه‌های جدید';

  @override
  String get libraryReadingMode => 'زبان مطالعه';

  @override
  String get libraryEnglish => 'انگلیسی';

  @override
  String get libraryPersian => 'فارسی';

  @override
  String get libraryBilingual => 'دوزبانه';

  @override
  String get libraryNarration => 'روایت';

  @override
  String get libraryVoices => 'صداهای دستگاه';

  @override
  String get librarySystemVoice => 'پیش‌فرض دستگاه';

  @override
  String get libraryPreview => 'پیش‌نمایش';

  @override
  String get libraryRefreshVoices => 'به‌روزرسانی صداها';

  @override
  String get libraryVoiceHint =>
      'برای هر زبان یک صدا و لهجه از میان گزینه‌های نصب‌شده انتخاب کنید.';

  @override
  String get libraryVoiceMissing =>
      'صدای سازگار پیدا نشد. صداهای نصب‌شده را در تنظیمات بررسی کنید.';

  @override
  String get libraryVoiceRemoved =>
      'صدای انتخابی دیگر در دسترس نیست. صدای دیگری انتخاب کنید.';

  @override
  String get libraryVoiceFailed =>
      'پخش صدا شروع نشد. اتصال اینترنت و تنظیمات صدا را بررسی کنید.';

  @override
  String get libraryDisabled =>
      'برای استفاده از صدای دستگاه، تلفظ را در تنظیمات روشن کنید.';

  @override
  String get voicePacks => 'بسته‌های صدای آفلاین';

  @override
  String get voicePackHint =>
      'صداهای اختیاری انگلیسی و فارسی را یک بار دانلود کنید و آفلاین گوش دهید. ممکن است هزینهٔ اینترنت داشته باشد.';

  @override
  String get voicePauseDownload => 'مکث دانلود';

  @override
  String get voiceDiscard => 'حذف دانلود ناتمام';

  @override
  String get voiceOnDisk => 'روی دستگاه';

  @override
  String get voicePackFailed =>
      'بستهٔ صدا تأیید نشد. فایل‌ها را بررسی و دوباره امتحان کنید.';

  @override
  String get voiceResume => 'ادامهٔ نصب';

  @override
  String get voiceInstall => 'نصب بستهٔ صدا';

  @override
  String get voiceCache => 'حافظهٔ موقت روایت';

  @override
  String get voiceClear => 'پاک کردن صدای تولیدشده';

  @override
  String get voiceCacheOff => 'خاموش';

  @override
  String get voiceAuto => 'خودکار';

  @override
  String get voiceNarrators => 'راوی‌ها';

  @override
  String get librarySampleEn => 'Open the small blue box.';

  @override
  String get librarySampleFa => 'جعبهٔ آبیِ کوچک را باز کن.';

  @override
  String get libraryPitch => 'زیر و بمی';

  @override
  String get libraryGap => 'مکث بین دو زبان';

  @override
  String get libraryDualVoice => 'انگلیسی، سپس فارسی';

  @override
  String get libraryPersianFirst => 'فارسی، سپس انگلیسی';

  @override
  String get libraryVoiceOrder => 'خوانش دوزبانه';

  @override
  String get librarySentenceGap => 'مکث بین جمله‌ها';

  @override
  String get libraryEnglishUnavailable =>
      'در حال حاضر امکان پخش انگلیسی وجود ندارد';

  @override
  String get libraryPersianUnavailable =>
      'در حال حاضر امکان پخش فارسی وجود ندارد';

  @override
  String get libraryPairUnavailable =>
      'جمله‌های این بخش تطابق یک‌به‌یک ندارند. فقط انگلیسی پخش می‌شود.';

  @override
  String get libraryRepeatPart => 'تکرار این بخش';

  @override
  String get libraryRepeatSentence => 'تکرار این جمله';

  @override
  String get libraryOfflineVoices =>
      'فقط صداهای آفلاین نصب‌شده نمایش داده می‌شوند. زبان‌های موجود به موتور گفتار دستگاه بستگی دارند.';

  @override
  String get libraryGapHint =>
      'در حالت دوزبانه، هر جمله و ترجمهٔ آن به ترتیب انتخابی پخش می‌شوند.';

  @override
  String get libraryPlayer => 'در حال پخش';

  @override
  String get libraryPlay => 'پخش';

  @override
  String get libraryPause => 'مکث';

  @override
  String get libraryExpand => 'نمایش پخش‌کننده';

  @override
  String get libraryCollapse => 'کوچک کردن پخش‌کننده';

  @override
  String get libraryClose => 'بستن';

  @override
  String get libraryRewind => '۱۵ ثانیه عقب';

  @override
  String get libraryForward => '۱۵ ثانیه جلو';

  @override
  String get libraryNextSentence => 'جملهٔ بعدی';

  @override
  String get libraryPreviousSentence => 'جملهٔ قبلی';

  @override
  String get librarySeek => 'موقعیت پخش';

  @override
  String librarySentence(int number) {
    return 'جملهٔ $number';
  }

  @override
  String get libraryBuffering => 'در حال بارگیری…';

  @override
  String get libraryPreparing => 'در حال آماده‌سازی صدا…';

  @override
  String get libraryFinished => 'پایان';

  @override
  String get libraryWellDone => 'آفرین، عالی خواندی!';

  @override
  String get libraryTimer => 'زمان‌سنج خواب';

  @override
  String get libraryEndPart => 'پایان این بخش یا فصل';

  @override
  String libraryMinutes(int count) {
    return '$count دقیقه';
  }

  @override
  String get libraryStopTimer => 'خاموش کردن زمان‌سنج';

  @override
  String get libraryBookmarks => 'نشانک‌ها';

  @override
  String get libraryNewBookmark => 'افزودن نشانک';

  @override
  String get libraryBookmarkAdded => 'نشانک ذخیره شد';

  @override
  String get libraryNoBookmarks => 'این عنوان هنوز نشانکی ندارد.';

  @override
  String get libraryDeleteBookmark => 'حذف نشانک';

  @override
  String get libraryWordHint =>
      'برای دیدن معنی و شنیدن تلفظ، واژه را لمس کنید.';

  @override
  String get libraryFollow => 'دنبال کردن روایت';

  @override
  String get libraryUnavailableItem =>
      'این نسخه باز نشد. کتابخانه را به‌روز یا دوباره دانلود کنید.';

  @override
  String get libraryDownloadText => 'دانلود متن';

  @override
  String get libraryReadAlong => 'همراه صدا بخوانید';

  @override
  String get libraryAudioError =>
      'صدای ضبط‌شده موجود نیست یا با این متن هم‌خوانی ندارد. صدای دستگاه را امتحان کنید.';

  @override
  String get libraryOpening => 'آغاز داستان';

  @override
  String get libraryToStart => 'بازگشت به آغاز';

  @override
  String get libraryRemoveFailed => 'حذف فایل‌ها انجام نشد. دوباره تلاش کنید.';

  @override
  String get libraryPaused => 'متوقف شد';

  @override
  String get libraryNature => 'طبیعت';

  @override
  String get libraryEveryday => 'انگلیسی روزمره';

  @override
  String get libraryLives => 'داستان‌های زندگی';

  @override
  String get libraryFolktales => 'قصه‌های عامیانه';

  @override
  String get libraryIllustrated => 'کتاب‌های مصور';

  @override
  String libraryLevel(int number) {
    return 'سطح $number';
  }

  @override
  String get libraryEdited =>
      'برای هماهنگی صدا با متن، سکوت‌های حاشیه‌ای فایل‌های اصلی کوتاه شده است. متن و تصویرها در صفحه‌آرایی تازه نمایش داده می‌شوند.';

  @override
  String get libraryLayoutNote =>
      'متن و تصویرها در صفحه‌آرایی تازه نمایش داده می‌شوند.';

  @override
  String get libraryVoiceOnly => 'روایت با صدای دستگاه';

  @override
  String get libraryFinish => 'پایان مطالعه';

  @override
  String get libraryOfflineAudio => 'صدا ذخیره شد';

  @override
  String get libraryMore => 'نمایش بیشتر';

  @override
  String get libraryLess => 'نمایش کمتر';

  @override
  String onboardingStepOf(int current, int total) {
    return 'گام $current از $total';
  }

  @override
  String get onboardingStepLanguage => 'زبان';

  @override
  String get onboardingStepWorld => 'دنیا';

  @override
  String get onboardingStepHero => 'قهرمان';

  @override
  String get onboardingStepLevel => 'سطح';

  @override
  String get onboardingStepAccount => 'حساب';

  @override
  String get onboardingSaveError => 'انتخاب‌هایت ذخیره نشد. دوباره تلاش کن.';

  @override
  String get onboardingBack => 'بازگشت';

  @override
  String get onboardingContinue => 'ادامه';

  @override
  String get onboardingComingSoon => 'به‌زودی';

  @override
  String get onboardingFree => 'رایگان';

  @override
  String get onboardingReady => 'فعال';

  @override
  String get onboardingLanguageEyebrow => 'به سفر خوش آمدی';

  @override
  String get onboardingLanguageTitle => 'با بازی انگلیسی یاد بگیر';

  @override
  String get onboardingLanguageSubtitle =>
      'دوره‌ات را انتخاب کن. در هر مأموریت واژه‌های تازه یاد می‌گیری.';

  @override
  String get onboardingNativeLabel => 'زبان مادری من';

  @override
  String get onboardingNativeHint => 'زبانی که بیشتر با آن راحت هستی';

  @override
  String get onboardingLearningLabel => 'می‌خواهم یاد بگیرم';

  @override
  String get onboardingLearningHint => 'زبانی که می‌خواهی به آن تسلط پیدا کنی';

  @override
  String get onboardingLanguageReady =>
      'انتخاب عالی! مسیر «فارسی به انگلیسی» اولین مسیر کامل و آماده ماست.';

  @override
  String get onboardingLanguageMoreSoon =>
      'دورهٔ آموزش انگلیسی به فارسی آفلاین هم کار می‌کند. دوره‌های دیگر به‌زودی می‌رسند.';

  @override
  String get onboardingSelectBothHint => 'برای ادامه هر دو زبان را انتخاب کن';

  @override
  String get onboardingWorldEyebrow => 'دنیای خودت را بساز';

  @override
  String get onboardingWorldTitle => 'دنیای خودت را انتخاب کن';

  @override
  String get onboardingWorldSubtitle =>
      'درس‌های انگلیسی در هر دو دنیا یکی است. هر وقت خواستی در تنظیمات دنیا را عوض کن.';

  @override
  String get onboardingWorldAdultTag => 'نوجوانان و بزرگسالان';

  @override
  String get onboardingWorldAdultTitle => 'دژ شوالیه‌ها';

  @override
  String get onboardingWorldAdultDescription =>
      'در نبرد واژه‌ها پیروز شو و برای قهرمانت تجهیزات بگیر.';

  @override
  String get onboardingWorldAdultFeature1 => 'پیشرفت نقش‌آفرینی تاکتیکی';

  @override
  String get onboardingWorldAdultFeature2 => 'زرادخانه کامل قهرمان';

  @override
  String get onboardingWorldAdultFeature3 => 'داستان‌های مصور حماسی';

  @override
  String get onboardingWorldChildTag => 'کودکان';

  @override
  String get onboardingWorldChildTitle => 'پادشاهی حیوانات';

  @override
  String get onboardingWorldChildDescription =>
      'با دوست کوچولویت کلمه‌بازی کن و برایش لباس بگیر.';

  @override
  String get onboardingWorldChildFeature1 => 'بازی‌های آموزشی شاد';

  @override
  String get onboardingWorldChildFeature2 => 'همراهان بامزه';

  @override
  String get onboardingWorldChildFeature3 => 'قصه‌های مصور آرام';

  @override
  String get onboardingWorldSelected => 'انتخاب شد';

  @override
  String get onboardingWorldChoose => 'انتخاب این دنیا';

  @override
  String get onboardingWorldSwitchLater =>
      'هر زمان بخواهی می‌توانی از تنظیمات دنیا را عوض کنی.';

  @override
  String get onboardingSelectWorldHint => 'برای ادامه یک دنیا را انتخاب کن';

  @override
  String get onboardingHeroEyebrow => 'افسانه تو از اینجا شروع می‌شود';

  @override
  String get onboardingHeroTitle => 'همراهت را انتخاب کن';

  @override
  String get onboardingHeroSubtitle =>
      'از بین هشت همراه، یکی را رایگان انتخاب کن و برایش اسم بگذار.';

  @override
  String get onboardingNameLabel => 'نام';

  @override
  String get onboardingNameHint => '۲ تا ۲۰ نویسه';

  @override
  String get onboardingNameIdea => 'یه ایده بده';

  @override
  String get onboardingNameError => 'نام باید بین ۲ تا ۲۰ نویسه باشد.';

  @override
  String get onboardingChooseCharacter => 'شخصیتت را انتخاب کن';

  @override
  String get onboardingCharacterFreeNote =>
      'هر ۸ شخصیت رایگان‌اند. فقط لباس‌ها و تجهیزات در زرادخانه قابل خریدند.';

  @override
  String get onboardingSelectedCharacter => 'همراه تو';

  @override
  String onboardingContinueAs(String name) {
    return 'ادامه با $name';
  }

  @override
  String get onboardingNameRequiredHint => 'یک نام بنویس و یک شخصیت انتخاب کن';

  @override
  String get onboardingPlacementEyebrow => 'متناسب با سطح تو';

  @override
  String get onboardingPlacementTitle => 'سطح شروع را پیدا کن';

  @override
  String get onboardingPlacementSubtitle =>
      'با پاسخ به حداکثر ۱۰ سؤال، سطح انگلیسی‌ات را از A1 تا C1 پیدا کن. حدود ۳ دقیقه وقت می‌برد.';

  @override
  String get onboardingPlacementBullet1 => '۱۰ سؤال تطبیقی از A1 تا C1';

  @override
  String get onboardingPlacementBullet2 => 'حدود ۳ دقیقه زمان می‌برد';

  @override
  String get onboardingPlacementBullet3 => 'سطح شروع تو را شخصی‌سازی می‌کند';

  @override
  String get onboardingPlacementStart => 'شروع آزمون تعیین سطح';

  @override
  String get onboardingPlacementSkip => 'رد کردن و شروع از A1';

  @override
  String get onboardingPlacementSkipNote =>
      'در تنظیمات می‌توانی دوباره آزمون بدهی.';

  @override
  String get onboardingPlacementDoneTitle => 'سطح تو آماده است';

  @override
  String onboardingPlacementDoneSubtitle(String level) {
    return 'سفر تو را از سطح $level شروع می‌کنیم و با پیشرفتت واژه‌های سخت‌تر را باز می‌کنیم.';
  }

  @override
  String get onboardingPlacementCurrent => 'سطح فعلی';

  @override
  String get onboardingAccountEyebrow => 'تقریباً تمام شد';

  @override
  String get onboardingAccountTitle => 'افسانه‌ات را در ابر نگه دار';

  @override
  String get onboardingAccountSubtitle =>
      'برای هماهنگی پیشرفتت بین دستگاه‌ها وارد شو یا آفلاین به‌عنوان مهمان بازی کن.';

  @override
  String get onboardingAccountBenefit1Title => 'پشتیبان ابری';

  @override
  String get onboardingAccountBenefit1Body =>
      'XP، ستاره‌ها و لباس‌هایت را از دست نمی‌دهی.';

  @override
  String get onboardingAccountBenefit2Title => 'بازی در هر دستگاه';

  @override
  String get onboardingAccountBenefit2Body =>
      'روی موبایل، تبلت یا وب ادامه بده.';

  @override
  String get onboardingAccountBenefit3Title => 'حریم خصوصی از پایه';

  @override
  String get onboardingAccountBenefit3Body =>
      'پیشرفت مهمان روی همین دستگاه می‌ماند.';

  @override
  String get onboardingAccountCreate => 'ساخت حساب رایگان';

  @override
  String get onboardingAccountSignIn => 'ورود به حساب';

  @override
  String get onboardingAccountSkip => 'بازی به‌عنوان مهمان';

  @override
  String get onboardingAccountGuestNote =>
      'پیشرفت مهمان روی همین دستگاه ذخیره می‌شود. بعداً می‌توانی از نمایه‌ات وارد شوی.';

  @override
  String get placementExamTitle => 'آزمون تعیین سطح';

  @override
  String placementQuestionOf(int current, int total) {
    return 'سؤال $current از $total';
  }

  @override
  String get placementQuestionPrompt => 'این واژه چه معنایی دارد؟';

  @override
  String placementResultTitle(String level) {
    return 'سطح تو: $level';
  }

  @override
  String placementResultScore(int correct, int total) {
    return 'به $correct سؤال از $total سؤال درست پاسخ دادی.';
  }

  @override
  String placementPreviousTitle(String levels) {
    return 'سطح‌های قبلی ($levels)';
  }

  @override
  String placementPreviousBody(int count, String levels, String level) {
    return '$count واژه در سطح $levels وجود دارد. اگر آن‌ها را می‌دانی، به‌عنوان یادگرفته‌شده علامت بزن تا روی واژه‌های $level به بالا تمرکز کنیم.';
  }

  @override
  String placementMarkKnown(String levels) {
    return 'واژه‌های $levels را می‌دانم — علامت بزن';
  }

  @override
  String get placementMarkedKnown => 'به‌عنوان یادگرفته‌شده علامت خورد ✓';

  @override
  String placementKeepPrevious(String levels) {
    return 'واژه‌های $levels را برای مرور نگه دار';
  }

  @override
  String get placementStartA1 => 'شروع یادگیری از A1';

  @override
  String get parentalGateSignInTitle => 'ورود والدین لازم است';

  @override
  String get parentalGateSignInSubtitle =>
      'برای رفتن از حالت کودک به حالت بزرگسال، والدین باید با ایمیل یا شماره و رمز عبور حساب خود وارد شوند.';

  @override
  String get parentalGateConfirmTitle => 'تأیید والدین';

  @override
  String get parentalGateConfirmSubtitle =>
      'برای رفتن به حالت بزرگسال، رمز عبور حساب خود را وارد کن.';

  @override
  String get parentalGateConfirmAction => 'تأیید';

  @override
  String get parentalGateIncorrectPassword =>
      'رمز عبور نادرست است. دوباره تلاش کن.';

  @override
  String get parentalGateVerifyFailed =>
      'بررسی رمز عبور ممکن نشد. اتصال اینترنت را بررسی کن و دوباره تلاش کن.';

  @override
  String get parentalGateSessionExpired =>
      'نشست تو منقضی شد. برای ادامه دوباره وارد شو.';

  @override
  String get homeBackdrops => 'منظرهٔ خانه';

  @override
  String get homeReachIsland => 'برای باز کردن به این جزیره برسید';

  @override
  String get homeTerrace => 'ایوان روشنایی';

  @override
  String get homeSaffron => 'باغ زعفران';

  @override
  String get homeSkydock => 'بندر ابرها';

  @override
  String get homeButtonberry => 'باغ توت‌دکمه‌ای';

  @override
  String get homeFirefly => 'پیک‌نیک کرم‌های شب‌تاب';

  @override
  String get homeSnowbell => 'ایستگاه زنگولهٔ برفی';

  @override
  String get homeTalkHero => 'برای گفت‌وگو روی قهرمانت بزن';

  @override
  String get homeTalkBuddy => 'برای گفت‌وگو روی دوستت بزن';

  @override
  String homeWordsDue(int count) {
    return '$count واژه برای مرور';
  }

  @override
  String homeUpgrade(int coins) {
    return 'ارتقا · $coins';
  }

  @override
  String get homeLevelUp => 'یک سطح بالاتر رفتم! حالا قوی‌ترم!';

  @override
  String get openPlayBox => 'باز کردن جعبهٔ بازی';

  @override
  String get openArmory => 'شخصی‌سازی قهرمان';

  @override
  String get lookHart => 'نگهبان بیشه';

  @override
  String get lookWeaponHart => 'نیزهٔ خار';

  @override
  String get lookOutfitHart => 'زره برگ بلوط';

  @override
  String get lookHatHart => 'شاخ گوزن';

  @override
  String get lookOffhandHart => 'سپر چوبی';

  @override
  String get lookBackHart => 'شنل سرخس';

  @override
  String get lookGarnet => 'سالار ضیافت';

  @override
  String get lookWeaponGarnet => 'شمشیر یاقوت';

  @override
  String get lookOutfitGarnet => 'نیم‌تنهٔ ضیافت';

  @override
  String get lookHatGarnet => 'تاج انار';

  @override
  String get lookOffhandGarnet => 'سینی زرین';

  @override
  String get lookBackGarnet => 'درفش‌های ابریشمی';

  @override
  String get lookOrchid => 'کیمیاگر ارکیده';

  @override
  String get lookWeaponOrchid => 'عصای شکوفه';

  @override
  String get lookOutfitOrchid => 'ردای پیچک';

  @override
  String get lookHatOrchid => 'دستار ارکیده';

  @override
  String get lookOffhandOrchid => 'شیشهٔ شبنم';

  @override
  String get lookBackOrchid => 'بال‌های سوسک جواهری';

  @override
  String get lookTriton => 'فرمانروای آبسنگ';

  @override
  String get lookWeaponTriton => 'نیزهٔ سه‌شاخ';

  @override
  String get lookOutfitTriton => 'زره مروارید';

  @override
  String get lookHatTriton => 'تاج مرجانی';

  @override
  String get lookOffhandTriton => 'صدف اوپال';

  @override
  String get lookBackTriton => 'باله‌های سفره‌ماهی';

  @override
  String get lookMaple => 'پاسبان فانوس';

  @override
  String get lookWeaponMaple => 'تیغهٔ فانوس';

  @override
  String get lookOutfitMaple => 'ردای افرا';

  @override
  String get lookHatMaple => 'نقاب روباه';

  @override
  String get lookOffhandMaple => 'بادبزن پاییزی';

  @override
  String get lookBackMaple => 'پرهای درنا';

  @override
  String get lookDaisy => 'باغبان مینا';

  @override
  String get lookKidToyDaisy => 'بیلچهٔ جوانه';

  @override
  String get lookKidOutfitDaisy => 'سرهمی باغبانی';

  @override
  String get lookKidHatDaisy => 'کلاه حصیری';

  @override
  String get lookKidPocketDaisy => 'آبپاش';

  @override
  String get lookKidBackDaisy => 'بال‌های شبدر';

  @override
  String get lookSundae => 'آشپز بستنی';

  @override
  String get lookKidToySundae => 'همزن روبانی';

  @override
  String get lookKidOutfitSundae => 'پیش‌بند خامه‌ای';

  @override
  String get lookKidHatSundae => 'کلاه مرنگ';

  @override
  String get lookKidPocketSundae => 'کیک گیلاسی';

  @override
  String get lookKidBackSundae => 'قلب‌های ویفری';

  @override
  String get lookPuddle => 'بازی زیر باران';

  @override
  String get lookKidToyPuddle => 'فرفرهٔ بادی';

  @override
  String get lookKidOutfitPuddle => 'بارانی';

  @override
  String get lookKidHatPuddle => 'کلاه قورباغه‌ای';

  @override
  String get lookKidPocketPuddle => 'اردک حمام';

  @override
  String get lookKidBackPuddle => 'کمان رنگین';

  @override
  String get lookDiver => 'غواص حباب‌ها';

  @override
  String get lookKidToyDiver => 'حباب‌ساز';

  @override
  String get lookKidOutfitDiver => 'لباس غواصی';

  @override
  String get lookKidHatDiver => 'عینک شنا';

  @override
  String get lookKidPocketDiver => 'تنگ ماهی';

  @override
  String get lookKidBackDiver => 'باله‌های پرنده';

  @override
  String get lookNest => 'خانه‌دار کوچک';

  @override
  String get lookKidToyNest => 'بادبادک چهل‌تکه';

  @override
  String get lookKidOutfitNest => 'پیراهن چهارخانه';

  @override
  String get lookKidHatNest => 'کلاه دودکشی';

  @override
  String get lookKidPocketNest => 'لانهٔ پرنده';

  @override
  String get lookKidBackNest => 'شنل لحافی';

  @override
  String get lookBrocade => 'خیاط طاووس';

  @override
  String get lookWeaponBrocade => 'سوزن طلایی';

  @override
  String get lookOutfitBrocade => 'قبای زربفت';

  @override
  String get lookHatBrocade => 'کلاه پردار';

  @override
  String get lookOffhandBrocade => 'قرقرهٔ ابریشم';

  @override
  String get lookBackBrocade => 'دنبالهٔ طاووس';

  @override
  String get lookCopper => 'مسگر';

  @override
  String get lookWeaponCopper => 'چکش کتری';

  @override
  String get lookOutfitCopper => 'پیش‌بند مسگری';

  @override
  String get lookHatCopper => 'عینک کوره';

  @override
  String get lookOffhandCopper => 'سطل زغال';

  @override
  String get lookBackCopper => 'کولهٔ دودکش';

  @override
  String get lookSkipper => 'ناخدای تنگه';

  @override
  String get lookWeaponSkipper => 'شمشیر موج';

  @override
  String get lookOutfitSkipper => 'کت ناخدا';

  @override
  String get lookHatSkipper => 'کلاه سه‌گوش';

  @override
  String get lookOffhandSkipper => 'قطب‌نمای دریایی';

  @override
  String get lookBackSkipper => 'بادبان دوقلو';

  @override
  String get lookDial => 'نگهبان زمان';

  @override
  String get lookWeaponDial => 'کلید ساعت';

  @override
  String get lookOutfitDial => 'لباس چرخ‌دنده‌ای';

  @override
  String get lookHatDial => 'کلاه سیلندری';

  @override
  String get lookOffhandDial => 'ساعت جیبی';

  @override
  String get lookBackDial => 'بال‌های آونگی';

  @override
  String get lookSage => 'پزشک گیاهان';

  @override
  String get lookWeaponSage => 'عصای افعی';

  @override
  String get lookOutfitSage => 'ردای مریم‌گلی';

  @override
  String get lookHatSage => 'سرپوش اسطوخودوس';

  @override
  String get lookOffhandSage => 'کیف گیاهان';

  @override
  String get lookBackSage => 'شاخه‌های گل انگشتانه';

  @override
  String get lookRiveter => 'مهندس اسکله';

  @override
  String get lookWeaponRiveter => 'آچار پرچ';

  @override
  String get lookOutfitRiveter => 'کمربند کشتی‌سازی';

  @override
  String get lookHatRiveter => 'کلاه ایمنی مسی';

  @override
  String get lookOffhandRiveter => 'جعبه‌ابزار آهنی';

  @override
  String get lookBackRiveter => 'جرثقیل‌های دوقلو';

  @override
  String get lookQuill => 'کاتب دربار';

  @override
  String get lookWeaponQuill => 'پر قو';

  @override
  String get lookOutfitQuill => 'ردای دانشکده';

  @override
  String get lookHatQuill => 'کلاه دانشور';

  @override
  String get lookOffhandQuill => 'نسخهٔ خطی';

  @override
  String get lookBackQuill => 'شنل کاغذی';

  @override
  String get lookBalance => 'بازرگان لاجورد';

  @override
  String get lookWeaponBalance => 'ترازوی صنف';

  @override
  String get lookOutfitBalance => 'قبای لاجوردی';

  @override
  String get lookHatBalance => 'سربند بازار';

  @override
  String get lookOffhandBalance => 'مهر صنف';

  @override
  String get lookBackBalance => 'شمش‌های شناور';

  @override
  String get lookHarp => 'سفیر ترانه';

  @override
  String get lookWeaponHarp => 'زنگ‌های هم‌آوا';

  @override
  String get lookOutfitHarp => 'جلیقهٔ نوازنده';

  @override
  String get lookHatHarp => 'کلاه مخملی';

  @override
  String get lookOffhandHarp => 'چنگ گل سرخ';

  @override
  String get lookBackHarp => 'روبان‌های نغمه';

  @override
  String get lookFalcon => 'شاهین قله';

  @override
  String get lookWeaponFalcon => 'کلنگ کوهستان';

  @override
  String get lookOutfitFalcon => 'کاپشن راهنما';

  @override
  String get lookHatFalcon => 'خود شاهین';

  @override
  String get lookOffhandFalcon => 'طناب نجات';

  @override
  String get lookBackFalcon => 'بال کوهستان';

  @override
  String get lookCotton => 'بافندهٔ کوچولو';

  @override
  String get lookKidToyCotton => 'کلاف کاموا';

  @override
  String get lookKidOutfitCotton => 'جلیقهٔ وصله‌دوزی';

  @override
  String get lookKidHatCotton => 'کلاه انگشتانه';

  @override
  String get lookKidPocketCotton => 'بالش دکمه‌ای';

  @override
  String get lookKidBackCotton => 'پروانهٔ دکمه‌ای';

  @override
  String get lookTeapot => 'مهمانی چای';

  @override
  String get lookKidToyTeapot => 'قاشق شکر';

  @override
  String get lookKidOutfitTeapot => 'پیراهن چینی';

  @override
  String get lookKidHatTeapot => 'کلاه قوری';

  @override
  String get lookKidPocketTeapot => 'فنجان گل سرخ';

  @override
  String get lookKidBackTeapot => 'حلقهٔ بیسکویت';

  @override
  String get lookPost => 'پست هوایی';

  @override
  String get lookKidToyPost => 'هواپیمای نامه';

  @override
  String get lookKidOutfitPost => 'کت پستچی';

  @override
  String get lookKidHatPost => 'کلاه خلبانی';

  @override
  String get lookKidPocketPost => 'نامهٔ محبت';

  @override
  String get lookKidBackPost => 'بال‌های بستهٔ پستی';

  @override
  String get lookSandcastle => 'قلعه‌ساز ساحل';

  @override
  String get lookKidToySandcastle => 'خرچنگ دوست‌داشتنی';

  @override
  String get lookKidOutfitSandcastle => 'سرهمی صدفی';

  @override
  String get lookKidHatSandcastle => 'کلاه قلعهٔ شنی';

  @override
  String get lookKidPocketSandcastle => 'سطل ستاره‌ای';

  @override
  String get lookKidBackSandcastle => 'موج‌های کف‌آلود';

  @override
  String get lookLime => 'شربت نعناع';

  @override
  String get lookKidToyLime => 'بستنی یخی لیمو';

  @override
  String get lookKidOutfitLime => 'پیراهن مرکبات';

  @override
  String get lookKidHatLime => 'کلاه لیمویی';

  @override
  String get lookKidPocketLime => 'نوشیدنی نعناع';

  @override
  String get lookKidBackLime => 'برگ‌های نعناع';

  @override
  String get lookTug => 'قایق‌ساز کوچولو';

  @override
  String get lookKidToyTug => 'یدک‌کش کوچک';

  @override
  String get lookKidOutfitTug => 'پیش‌بند عرشه';

  @override
  String get lookKidHatTug => 'کلاه قایقی';

  @override
  String get lookKidPocketTug => 'کیف تعمیر';

  @override
  String get lookKidBackTug => 'پرچم‌های لنگر';

  @override
  String get lookFable => 'یار قصه';

  @override
  String get lookKidToyFable => 'عروسک اژدها';

  @override
  String get lookKidOutfitFable => 'ردای قصه‌خوانی';

  @override
  String get lookKidHatFable => 'تاج کاغذی';

  @override
  String get lookKidPocketFable => 'قصه‌های کوچک';

  @override
  String get lookKidBackFable => 'بال‌های کتابی';

  @override
  String get lookPiggy => 'پس‌انداز کوچولو';

  @override
  String get lookKidToyPiggy => 'سکهٔ شانس';

  @override
  String get lookKidOutfitPiggy => 'کت جیب‌دار';

  @override
  String get lookKidHatPiggy => 'کلاه خوکچه';

  @override
  String get lookKidPocketPiggy => 'قلک خوکی';

  @override
  String get lookKidBackPiggy => 'پاپیون‌های کیف پول';

  @override
  String get lookChime => 'رهبر رژه';

  @override
  String get lookKidToyChime => 'شیپور جشن';

  @override
  String get lookKidOutfitChime => 'لباس گروه موسیقی';

  @override
  String get lookKidHatChime => 'کلاه رژه';

  @override
  String get lookKidPocketChime => 'دایره‌زنگی';

  @override
  String get lookKidBackChime => 'روبان‌های موسیقی';

  @override
  String get lookPeak => 'اسکی‌باز کوچک';

  @override
  String get lookKidToyPeak => 'باتوم اسکی';

  @override
  String get lookKidOutfitPeak => 'کاپشن اسکی';

  @override
  String get lookKidHatPeak => 'عینک منگوله‌دار';

  @override
  String get lookKidPocketPeak => 'لیوان گرم';

  @override
  String get lookKidBackPeak => 'چوب‌های اسکی';

  @override
  String get armoryTitle => 'تجهیزات قهرمان';

  @override
  String get armoryBox => 'جعبهٔ بازی';

  @override
  String get armoryClose => 'بستن';

  @override
  String get armoryHeroes => 'قهرمان‌ها';

  @override
  String get armoryBuddies => 'دوستان';

  @override
  String get armorySets => 'ست‌ها';

  @override
  String get armoryWeapons => 'وسایل دستی';

  @override
  String get armoryToys => 'اسباب‌بازی';

  @override
  String get armoryOutfits => 'لباس‌ها';

  @override
  String get armoryHeadgear => 'سرپوش';

  @override
  String get armoryHats => 'کلاه‌ها';

  @override
  String get armoryShields => 'لوازم جانبی';

  @override
  String get armoryTreasures => 'گنج‌ها';

  @override
  String get armoryCloaks => 'شنل‌ها';

  @override
  String get armoryWings => 'بال‌ها';

  @override
  String get armoryMax => 'آخرین سطح';

  @override
  String armoryLevel(int level) {
    return 'سطح $level';
  }

  @override
  String armoryUpgrade(int coins) {
    return 'ارتقا · $coins';
  }

  @override
  String get armorySelect => 'انتخاب قهرمان';

  @override
  String get armoryPick => 'انتخاب دوست';

  @override
  String get armoryActive => 'فعال';

  @override
  String get armoryChoose => 'انتخاب';

  @override
  String armoryCost(int coins) {
    return '$coins سکه';
  }

  @override
  String armoryBuy(int coins) {
    return 'خرید · $coins';
  }

  @override
  String armoryBonus(int xp, int gold) {
    return '‎+$xp٪ تجربه · ‎+$gold٪ سکه';
  }

  @override
  String get armoryWear => 'بپوش';

  @override
  String get armoryTakeOff => 'کنار بگذار';

  @override
  String get armoryDefault => 'پیش‌فرض';

  @override
  String get armoryNoHat => 'بدون سرپوش';

  @override
  String get armoryNoCloak => 'بدون شنل';

  @override
  String get armoryNoShield => 'دست خالی';

  @override
  String get armoryTry => 'امتحان کن';

  @override
  String get armoryPiece => 'یک وسیله';

  @override
  String get armoryWhole => 'ست کامل';

  @override
  String get armoryEquipped => 'پوشیده شده';

  @override
  String armoryOwned(int count) {
    return '$count از ۵ وسیله داری';
  }

  @override
  String armoryMissing(int coins) {
    return '$coins سکهٔ دیگر لازم است';
  }

  @override
  String get armoryPreview => 'پیش‌نمایش';

  @override
  String get armoryEquipSet => 'پوشیدن ست کامل';

  @override
  String get armoryPurchased => 'خریداری شده';

  @override
  String get armoryOwnedOnly => 'دارایی‌ها';

  @override
  String get armoryShowAll => 'نمایش همه';

  @override
  String get armoryEmpty => 'هنوز وسیله‌ای در این بخش نداری';

  @override
  String get armoryHeroKnightAldric => 'سِر آلدریک';

  @override
  String get armoryHeroKnightLyra => 'بانو لیرا';

  @override
  String get armoryHeroRangerSylva => 'سیلوا';

  @override
  String get armoryHeroMageOrin => 'اورین';

  @override
  String get armoryHeroRogueKael => 'کائل';

  @override
  String get armoryHeroWardenEira => 'ایرا';

  @override
  String get armoryHeroWeaverNima => 'نیما';

  @override
  String get armoryHeroSmithAzra => 'آزرا';

  @override
  String get armoryHeroAnimalBear => 'پیپ';

  @override
  String get armoryHeroAnimalFox => 'میپل';

  @override
  String get armoryHeroAnimalOwl => 'لومی';

  @override
  String get armoryHeroAnimalBunny => 'کلوور';

  @override
  String get armoryHeroAnimalPanda => 'بوبا';

  @override
  String get armoryHeroAnimalLion => 'سانی';

  @override
  String get armoryHeroAnimalElephant => 'پادل';

  @override
  String get armoryHeroAnimalKitten => 'پیچز';

  @override
  String get armoryTitleKnightAldric => 'شوالیهٔ دژ';

  @override
  String get armoryTitleKnightLyra => 'شوالیهٔ سپیده';

  @override
  String get armoryTitleRangerSylva => 'نگهبان طبیعت';

  @override
  String get armoryTitleMageOrin => 'کتابدار مهتاب';

  @override
  String get armoryTitleRogueKael => 'پیک بام‌ها';

  @override
  String get armoryTitleWardenEira => 'نگهبان آبدره';

  @override
  String get armoryTitleWeaverNima => 'نگهبان ساعت‌ها';

  @override
  String get armoryTitleSmithAzra => 'پاسدار شعله';

  @override
  String get armoryTitleAnimalBear => 'برنامه‌ریز پیک‌نیک';

  @override
  String get armoryTitleAnimalFox => 'گردآورندهٔ برگ‌ها';

  @override
  String get armoryTitleAnimalOwl => 'قصه‌خوان شب';

  @override
  String get armoryTitleAnimalBunny => 'یار باغبان';

  @override
  String get armoryTitleAnimalPanda => 'نانوای بامبو';

  @override
  String get armoryTitleAnimalLion => 'سرگروه خنده';

  @override
  String get armoryTitleAnimalElephant => 'هنرمند حباب‌ها';

  @override
  String get armoryTitleAnimalKitten => 'تماشاچی ابرها';

  @override
  String get armoryTierSquire => 'نوچهٔ شوالیه';

  @override
  String get armoryTierPaladin => 'شوالیه';

  @override
  String get armoryTierGrandmaster => 'استاد بزرگ';

  @override
  String get armoryTierMythicSovereign => 'فرمانروای افسانه‌ای';

  @override
  String get armoryTierLittleCub => 'تولهٔ کوچک';

  @override
  String get armoryTierTrailScout => 'پیشاهنگ';

  @override
  String get armoryTierForestGuardian => 'نگهبان جنگل';

  @override
  String get armoryTierWonderLegend => 'افسانهٔ شگفتی';

  @override
  String get armoryGearArmorySunfireBlade => 'شمشیر آفتاب';

  @override
  String get armoryGearArmoryAstralLance => 'تبرزین اختری';

  @override
  String get armoryGearWeaponElvenBow => 'کمان الف‌ها';

  @override
  String get armoryGearWeaponAzureStaff => 'عصای گوی آبی';

  @override
  String get armoryGearWeaponSolarStaff => 'عصای خورشید';

  @override
  String get armoryGearWeaponShadowDaggers => 'خنجرهای سایه';

  @override
  String get armoryGearWeaponFrostAxe => 'تبر یخی';

  @override
  String get armoryGearWeaponDwarfHammer => 'چکش جنگی';

  @override
  String get armoryGearWeaponVoidGreatsword => 'شمشیر خلأ';

  @override
  String get armoryGearArmoryAegisShield => 'سپر سپیده';

  @override
  String get armoryGearArmoryArcaneTome => 'کتاب جادو';

  @override
  String get armoryGearOffhandCitadelShield => 'سپر دژ';

  @override
  String get armoryGearOffhandOakBuckler => 'سپر بلوط و آهن';

  @override
  String get armoryGearOffhandManaOrb => 'گوی جادوی معلق';

  @override
  String get armoryGearOffhandLantern => 'فانوس کرم شب‌تاب';

  @override
  String get armoryGearHeadSteelHelm => 'خود پیشتاز';

  @override
  String get armoryGearHeadRangerHood => 'کلاه جنگلبان';

  @override
  String get armoryGearHeadWizardHat => 'کلاه جادوگر بزرگ';

  @override
  String get armoryGearHeadShadowCowl => 'سرپوش شبگرد';

  @override
  String get armoryGearHeadGoldTiara => 'نیم‌تاج آسمانی';

  @override
  String get armoryGearHeadRoyalCrown => 'تاج فرمانروا';

  @override
  String get armoryGearHeadHornedHelm => 'خود شاخ‌دار';

  @override
  String get armoryGearOutfitCitadelPlate => 'زره پیشتاز دژ';

  @override
  String get armoryGearOutfitSylvanGarb => 'لباس چرمی جنگلبان';

  @override
  String get armoryGearOutfitArchonRobes => 'ردای ستاره‌بافت';

  @override
  String get armoryGearOutfitNightGarb => 'لباس چرمی شبگرد';

  @override
  String get armoryGearOutfitDawnRegalia => 'جامهٔ شوالیهٔ سپیده';

  @override
  String get armoryGearOutfitObsidianPlate => 'زره ابسیدین';

  @override
  String get armoryGearArmoryRoyalCloak => 'شنل سرخ شاهی';

  @override
  String get armoryGearArmoryCelestialWings => 'بال‌های آسمانی';

  @override
  String get armoryGearAuraEmeraldMantle => 'شنل و ترکش جنگلبان';

  @override
  String get armoryGearAuraArcaneHalo => 'هالهٔ جادویی';

  @override
  String get armoryGearWeaponFrost => 'تیغهٔ یخی';

  @override
  String get armoryGearOutfitFrost => 'زره شفق';

  @override
  String get armoryGearHatFrost => 'تاج یخچال';

  @override
  String get armoryGearOffhandFrost => 'سپر قطبی';

  @override
  String get armoryGearBackFrost => 'بال‌های منشور';

  @override
  String get armoryGearWeaponDunes => 'داس شن';

  @override
  String get armoryGearOutfitDunes => 'ابریشم کاروان';

  @override
  String get armoryGearHatDunes => 'دستار غروب';

  @override
  String get armoryGearOffhandDunes => 'زمان‌سنج';

  @override
  String get armoryGearBackDunes => 'بادهای بازرگانی';

  @override
  String get armoryGearWeaponForge => 'پتک آتشفشان';

  @override
  String get armoryGearOutfitForge => 'زره اخگر';

  @override
  String get armoryGearHatForge => 'شاخ‌های بازالتی';

  @override
  String get armoryGearOffhandForge => 'سپر کوره';

  @override
  String get armoryGearBackForge => 'بال‌های اژدها';

  @override
  String get armoryGearWeaponArchive => 'قلم مدارها';

  @override
  String get armoryGearOutfitArchive => 'ردای ستاره‌باران';

  @override
  String get armoryGearHatArchive => 'تاج اختری';

  @override
  String get armoryGearOffhandArchive => 'اطلس زنده';

  @override
  String get armoryGearBackArchive => 'هالهٔ افلاک';

  @override
  String get armoryGearKidToyPicnic => 'عروسک توت';

  @override
  String get armoryGearKidOutfitPicnic => 'پیش‌بند پیک‌نیک';

  @override
  String get armoryGearKidHatPicnic => 'کلاه گل مینا';

  @override
  String get armoryGearKidPocketPicnic => 'سبد توت';

  @override
  String get armoryGearKidBackPicnic => 'پاپیون روبانی';

  @override
  String get armoryGearKidToyOcean => 'قایق کاغذی';

  @override
  String get armoryGearKidOutfitOcean => 'پیراهن ملوانی';

  @override
  String get armoryGearKidHatOcean => 'کلاه ماهی';

  @override
  String get armoryGearKidPocketOcean => 'صدف مروارید';

  @override
  String get armoryGearKidBackOcean => 'باله‌های حبابی';

  @override
  String get armoryGearKidToyBerry => 'توپ ساحلی';

  @override
  String get armoryGearKidOutfitBerry => 'هودی جیب‌دار';

  @override
  String get armoryGearKidHatBerry => 'کلاه توتی';

  @override
  String get armoryGearKidPocketBerry => 'کیف رنگین‌کمان';

  @override
  String get armoryGearKidBackBerry => 'بال‌های پروانه';

  @override
  String get armoryGearKidToyHoney => 'اردک پلاستیکی';

  @override
  String get armoryGearKidOutfitHoney => 'پلیور زنبوری';

  @override
  String get armoryGearKidHatHoney => 'تل زنبور';

  @override
  String get armoryGearKidPocketHoney => 'ظرف عسل';

  @override
  String get armoryGearKidBackHoney => 'بال‌های ابری';

  @override
  String get armoryCurrentScene => 'منظرهٔ فعلی خانه';

  @override
  String get armoryUnlockHomeScene => 'این منظره را از صفحهٔ اصلی باز کنید';

  @override
  String get armoryUseScene => 'انتخاب برای منظرهٔ خانه';

  @override
  String get lookLeonine => 'فرمانروای شیران';

  @override
  String get lookWeaponLeonine => 'عصای آفتاب';

  @override
  String get lookOutfitLeonine => 'ردای تاج‌گذاری';

  @override
  String get lookHatLeonine => 'تاج فرمانروا';

  @override
  String get lookOffhandLeonine => 'سپر شیر';

  @override
  String get lookBackLeonine => 'شنل قاقم';

  @override
  String get lookCipher => 'کلیددار هزارتو';

  @override
  String get lookWeaponCipher => 'کلید هزارتو';

  @override
  String get lookOutfitCipher => 'قبای دروازه‌بان';

  @override
  String get lookHatCipher => 'خود قلعه';

  @override
  String get lookOffhandCipher => 'قفل معمایی';

  @override
  String get lookBackCipher => 'پلکان پنهان';

  @override
  String get lookUmbra => 'پیشگوی کسوف';

  @override
  String get lookWeaponUmbra => 'عصای انقلاب تابستانی';

  @override
  String get lookOutfitUmbra => 'ردای نیمه‌شب';

  @override
  String get lookHatUmbra => 'نیم‌تاج ماه';

  @override
  String get lookOffhandUmbra => 'افلاک‌نمای جیبی';

  @override
  String get lookBackUmbra => 'حلقه‌های سیاره‌ای';

  @override
  String get lookNarwhal => 'مسافر شفق';

  @override
  String get lookWeaponNarwhal => 'کلنگ یخچال';

  @override
  String get lookOutfitNarwhal => 'پالتوی آبدره';

  @override
  String get lookHatNarwhal => 'کلاه عاج‌دار';

  @override
  String get lookOffhandNarwhal => 'سپر تک‌شاخ دریایی';

  @override
  String get lookBackNarwhal => 'شفق قطبی';

  @override
  String get lookKhepri => 'نگهبان تپه‌های شنی';

  @override
  String get lookWeaponKhepri => 'عصای خورشید';

  @override
  String get lookOutfitKhepri => 'زره فیروزه‌ای';

  @override
  String get lookHatKhepri => 'قرص خورشید';

  @override
  String get lookOffhandKhepri => 'سپر سوسک زرین';

  @override
  String get lookBackKhepri => 'شاهپرهای شاهین';

  @override
  String get lookRibbon => 'قهرمان کوچک';

  @override
  String get lookKidToyRibbon => 'جام پیروزی';

  @override
  String get lookKidOutfitRibbon => 'کت گل‌نشان';

  @override
  String get lookKidHatRibbon => 'تاج پیروزی';

  @override
  String get lookKidPocketRibbon => 'مدال اول';

  @override
  String get lookKidBackRibbon => 'روبان‌های جایزه';

  @override
  String get lookTinker => 'دوست معماها';

  @override
  String get lookKidToyTinker => 'مکعب جادویی';

  @override
  String get lookKidOutfitTinker => 'بلوز پازلی';

  @override
  String get lookKidHatTinker => 'کلاه پازلی';

  @override
  String get lookKidPocketTinker => 'جعبهٔ شکل‌ها';

  @override
  String get lookKidBackTinker => 'بال‌های تنگرام';

  @override
  String get lookSlumber => 'چرت مهتابی';

  @override
  String get lookKidToySlumber => 'عروسک ستاره';

  @override
  String get lookKidOutfitSlumber => 'لباس خواب راه‌راه';

  @override
  String get lookKidHatSlumber => 'کلاه خواب';

  @override
  String get lookKidPocketSlumber => 'ماه کوچولو';

  @override
  String get lookKidBackSlumber => 'پتوی شب';

  @override
  String get lookWaddle => 'باشگاه پنگوئن‌ها';

  @override
  String get lookKidToyWaddle => 'گوی برفی';

  @override
  String get lookKidOutfitWaddle => 'لباس پنگوئن';

  @override
  String get lookKidHatWaddle => 'کلاه جوجه پنگوئن';

  @override
  String get lookKidPocketWaddle => 'بالش ماهی';

  @override
  String get lookKidBackWaddle => 'بادبزن‌های یخی';

  @override
  String get lookTaffy => 'پیچک کاراملی';

  @override
  String get lookKidToyTaffy => 'آبنبات چوبی';

  @override
  String get lookKidOutfitTaffy => 'پیش‌بند تافی';

  @override
  String get lookKidHatTaffy => 'کلاه پودینگ';

  @override
  String get lookKidPocketTaffy => 'شکلات کاغذی';

  @override
  String get lookKidBackTaffy => 'پاپیون‌های ویفری';

  @override
  String get wordBuddy => 'دوست واژه‌ها';

  @override
  String get mapStormglassReach => 'کرانهٔ توفان‌نما';

  @override
  String get mapStormglassReachSub =>
      'مسیر باد را پیدا کن و ناوگان را به خانه برسان';

  @override
  String get bossStormglassReach => 'وسپر گیل';

  @override
  String get bossTitleStormglassReach => 'نگهبان توفان‌نما';

  @override
  String get stageStormglassReach1 => 'آخرین لنگرگاه';

  @override
  String get stageStormglassReach2 => 'تغییر جهت باد';

  @override
  String get stageStormglassReach3 => 'پرچم‌های پیام';

  @override
  String get stageStormglassReach4 => 'بالا رفتن آب‌سنج';

  @override
  String get stageStormglassReach5 => 'باران را بگیر';

  @override
  String get stageStormglassReach6 => 'پیش‌بینی نادرست';

  @override
  String get stageStormglassReach7 => 'میان دو جبههٔ هوا';

  @override
  String get stageStormglassReach8 => 'آذرخشی در شرق';

  @override
  String get stageStormglassReach9 => 'پیام رفع خطر';

  @override
  String get stageStormglassReach10 => 'چشم توفان';

  @override
  String get mapLanternOpera => 'اپرای فانوس‌ها';

  @override
  String get mapLanternOperaSub =>
      'پیش از بالا رفتن پرده، بیت‌های گمشده را پیدا کن';

  @override
  String get bossLanternOpera => 'میرانل';

  @override
  String get bossTitleLanternOpera => 'رهبر ارکستر دو نقاب';

  @override
  String get stageLanternOpera1 => 'فراخوان نوازندگان';

  @override
  String get stageLanternOpera2 => 'کوک سازها';

  @override
  String get stageLanternOpera3 => 'بیت‌های گمشده';

  @override
  String get stageLanternOpera4 => 'یک نقاب برای دو نفر';

  @override
  String get stageLanternOpera5 => 'پچ‌پچ پشت صحنه';

  @override
  String get stageLanternOpera6 => 'بازیگر جایگزین';

  @override
  String get stageLanternOpera7 => 'فانوس‌ها را روشن کن';

  @override
  String get stageLanternOpera8 => 'صدایی از کنار صحنه';

  @override
  String get stageLanternOpera9 => 'آخرین تمرین';

  @override
  String get stageLanternOpera10 => 'دوخوانی در سپیده‌دم';

  @override
  String get lookCaldera => 'نگهبان ققنوس';

  @override
  String get lookWeaponCaldera => 'نیزهٔ گدازه';

  @override
  String get lookOutfitCaldera => 'زره آبدیده';

  @override
  String get lookHatCaldera => 'تاج پرندهٔ آتشین';

  @override
  String get lookOffhandCaldera => 'سپر بوتهٔ ذوب';

  @override
  String get lookBackCaldera => 'شاه‌پرهای اخگر';

  @override
  String get lookFolio => 'نگهبان مرکب';

  @override
  String get lookWeaponFolio => 'قلم‌موی ابر';

  @override
  String get lookOutfitFolio => 'ردای خوشنویس';

  @override
  String get lookHatFolio => 'کلاه درنای کاغذی';

  @override
  String get lookOffhandFolio => 'دوات یشمی';

  @override
  String get lookBackFolio => 'جای طومار';

  @override
  String get lookVolt => 'دیده‌بان توفان';

  @override
  String get lookWeaponVolt => 'عصای آذرخش';

  @override
  String get lookOutfitVolt => 'زره تندباد';

  @override
  String get lookHatVolt => 'کلاه‌خود بادنما';

  @override
  String get lookOffhandVolt => 'فشارسنج';

  @override
  String get lookBackVolt => 'بادبادک‌های توفان';

  @override
  String get lookEncore => 'رهبر ارکستر';

  @override
  String get lookWeaponEncore => 'چوب رهبری عاجی';

  @override
  String get lookOutfitEncore => 'کت پیش‌درآمد';

  @override
  String get lookHatEncore => 'شانهٔ زرین';

  @override
  String get lookOffhandEncore => 'بادبزن جشن';

  @override
  String get lookBackEncore => 'دنباله‌های مخملی';

  @override
  String get lookWisteria => 'نگهبان پیچ گلیسین';

  @override
  String get lookWeaponWisteria => 'عصای شکوفه';

  @override
  String get lookOutfitWisteria => 'ردای گلبرگ';

  @override
  String get lookHatWisteria => 'نیم‌تاج باغ';

  @override
  String get lookOffhandWisteria => 'سپر گلیسین';

  @override
  String get lookBackWisteria => 'شاخه‌های آویزان';

  @override
  String get lookAzure => 'استاد کاشی‌کار';

  @override
  String get lookWeaponAzure => 'عصای گل سرخ';

  @override
  String get lookOutfitAzure => 'قبای کاشی‌نقش';

  @override
  String get lookHatAzure => 'دستار فیروزه‌ای';

  @override
  String get lookOffhandAzure => 'گلاب‌پاش';

  @override
  String get lookBackAzure => 'درفش‌های کاشی‌نقش';

  @override
  String get lookZephyr => 'ناوبر ابرها';

  @override
  String get lookWeaponZephyr => 'دوربین برنجی';

  @override
  String get lookOutfitZephyr => 'کت پرواز';

  @override
  String get lookHatZephyr => 'عینک خلبانی';

  @override
  String get lookOffhandZephyr => 'نقشهٔ بادها';

  @override
  String get lookBackZephyr => 'ملخ‌های دوقلو';

  @override
  String get lookToast => 'اژدهای کوچولو';

  @override
  String get lookKidToyToast => 'مارشمالوی برشته';

  @override
  String get lookKidOutfitToast => 'سرهمی اژدها';

  @override
  String get lookKidHatToast => 'کلاه شاخ‌کوچولو';

  @override
  String get lookKidPocketToast => 'تخم اژدها';

  @override
  String get lookKidBackToast => 'بال‌های بچه‌اژدها';

  @override
  String get lookBookmark => 'کتابدار کوچک';

  @override
  String get lookKidToyBookmark => 'مداد خندان';

  @override
  String get lookKidOutfitBookmark => 'جلیقهٔ دفترچه‌ای';

  @override
  String get lookKidHatBookmark => 'کلاه مدادی';

  @override
  String get lookKidPocketBookmark => 'دفتر جغد';

  @override
  String get lookKidBackBookmark => 'کیف مدرسه';

  @override
  String get lookShower => 'رژهٔ اردک‌ها';

  @override
  String get lookKidToyShower => 'چتر قلبی';

  @override
  String get lookKidOutfitShower => 'شنل باران اردکی';

  @override
  String get lookKidHatShower => 'کلاه جوجه‌اردک';

  @override
  String get lookKidPocketShower => 'چکمهٔ گل‌دار';

  @override
  String get lookKidBackShower => 'آویز ابر';

  @override
  String get lookMarquee => 'جشن عروسک‌ها';

  @override
  String get lookKidToyMarquee => 'عروسک دستی روباه';

  @override
  String get lookKidOutfitMarquee => 'لباس لوزی‌دوزی';

  @override
  String get lookKidHatMarquee => 'کلاه زنگوله‌دار';

  @override
  String get lookKidPocketMarquee => 'جعبهٔ موسیقی';

  @override
  String get lookKidBackMarquee => 'نمایشخانهٔ جیبی';

  @override
  String get lookShortbread => 'شیرینی‌پز توتی';

  @override
  String get lookKidToyShortbread => 'تارت خندان';

  @override
  String get lookKidOutfitShortbread => 'پیش‌بند توتی';

  @override
  String get lookKidHatShortbread => 'کلاه توت‌فرنگی';

  @override
  String get lookKidPocketShortbread => 'سبد میوه';

  @override
  String get lookKidBackShortbread => 'بال‌های باغ';

  @override
  String get lookGlowcap => 'پیشاهنگ غروب';

  @override
  String get lookKidToyGlowcap => 'فانوس کرم شب‌تاب';

  @override
  String get lookKidOutfitGlowcap => 'پیراهن جنگلی';

  @override
  String get lookKidHatGlowcap => 'کلاه قارچی';

  @override
  String get lookKidPocketGlowcap => 'قارچ کوچولو';

  @override
  String get lookKidBackGlowcap => 'بال‌های درخشان';

  @override
  String get lookWhistle => 'قطار برفی';

  @override
  String get lookKidToyWhistle => 'لوکوموتیو اسباب‌بازی';

  @override
  String get lookKidOutfitWhistle => 'کت راه‌آهن';

  @override
  String get lookKidHatWhistle => 'کلاه رئیس قطار';

  @override
  String get lookKidPocketWhistle => 'ساعت ایستگاه';

  @override
  String get lookKidBackWhistle => 'چمدان چرخ‌دار';

  @override
  String get mapAmberBasin => 'حوضهٔ کهربا';

  @override
  String get mapAmberBasinSub =>
      'رد گلهٔ گمشده را از یک جای پا تا تالار استخوان‌ها دنبال کن';

  @override
  String get bossAmberBasin => 'تالاس';

  @override
  String get bossTitleAmberBasin => 'نگهبان دوران گمشده';

  @override
  String get stageAmberBasin1 => 'رد پا در شن';

  @override
  String get stageAmberBasin2 => 'بالابر کهربا';

  @override
  String get stageAmberBasin3 => 'سنجاقکی در دل زمان';

  @override
  String get stageAmberBasin4 => 'دایره‌هایی در سنگ';

  @override
  String get stageAmberBasin5 => 'چادر سرنخ‌ها';

  @override
  String get stageAmberBasin6 => 'گرد و خاک را بزدای';

  @override
  String get stageAmberBasin7 => 'دفتر کاوش';

  @override
  String get stageAmberBasin8 => 'شاخ گمشده';

  @override
  String get stageAmberBasin9 => 'بازگشت گله';

  @override
  String get stageAmberBasin10 => 'تالار غول‌ها';

  @override
  String get mapJadeHighlands => 'بلندی‌های یشم';

  @override
  String get mapJadeHighlandsSub => 'نخستین چای بهاری را به کوشک کوهستان برسان';

  @override
  String get bossJadeHighlands => 'می‌لین';

  @override
  String get bossTitleJadeHighlands => 'نگهبان برداشت بهاری';

  @override
  String get stageJadeHighlands1 => 'گاری در سپیده‌دم';

  @override
  String get stageJadeHighlands2 => 'نخستین برداشت';

  @override
  String get stageJadeHighlands3 => 'برگ‌ها در باد';

  @override
  String get stageJadeHighlands4 => 'از میان کشتزارهای پلکانی';

  @override
  String get stageJadeHighlands5 => 'چرخ آسیاب را به راه بینداز';

  @override
  String get stageJadeHighlands6 => 'اندکی عطر یاس';

  @override
  String get stageJadeHighlands7 => 'مهر چینی';

  @override
  String get stageJadeHighlands8 => 'مهمانان در مه';

  @override
  String get stageJadeHighlands9 => 'سه نفس آرام';

  @override
  String get stageJadeHighlands10 => 'نخستین فنجان';

  @override
  String get lookRelic => 'موزه‌دار کهربا';

  @override
  String get lookWeaponRelic => 'ذره‌بین سرخس';

  @override
  String get lookOutfitRelic => 'کت کاوش';

  @override
  String get lookHatRelic => 'کلاه آفتابی شاخ‌دار';

  @override
  String get lookOffhandRelic => 'سپر آمونیت';

  @override
  String get lookBackRelic => 'کولهٔ کاوش';

  @override
  String get lookSencha => 'سفیر چای';

  @override
  String get lookWeaponSencha => 'عصای شکوفهٔ بهار';

  @override
  String get lookOutfitSencha => 'ردای یشمی';

  @override
  String get lookHatSencha => 'کلاه بامبو';

  @override
  String get lookOffhandSencha => 'قوری یاس';

  @override
  String get lookBackSencha => 'چتر کاملیا';

  @override
  String get lookHatch => 'پرستار دایناسورها';

  @override
  String get lookKidToyHatch => 'عروسک دایناسور';

  @override
  String get lookKidOutfitHatch => 'سرهمی راه‌راه';

  @override
  String get lookKidHatHatch => 'کلاه بچه‌دایناسور';

  @override
  String get lookKidPocketHatch => 'تخم خال‌دار';

  @override
  String get lookKidBackHatch => 'تیغه‌های مخملی';

  @override
  String get lookMacaron => 'میزبان پیک‌نیک';

  @override
  String get lookKidToyMacaron => 'برج ماکارون';

  @override
  String get lookKidOutfitMacaron => 'پیش‌بند خامه‌ای';

  @override
  String get lookKidHatMacaron => 'کلاه شکری';

  @override
  String get lookKidPocketMacaron => 'فنجان خندان';

  @override
  String get lookKidBackMacaron => 'خوراکی‌های پیک‌نیک';

  @override
  String get mapMoonfenCrossing => 'گذرگاه مرداب مهتاب';

  @override
  String get mapMoonfenCrossingSub =>
      'لالایی گمشده را از میان مرداب به درخت ماه برسان';

  @override
  String get bossMoonfenCrossing => 'نیرا';

  @override
  String get bossTitleMoonfenCrossing => 'قایقران آوازها';

  @override
  String get stageMoonfenCrossing1 => 'قایق خاموش';

  @override
  String get stageMoonfenCrossing2 => 'آوازی میان نی‌ها';

  @override
  String get stageMoonfenCrossing3 => 'رمز فانوس';

  @override
  String get stageMoonfenCrossing4 => 'زیر پیچ گلیسین';

  @override
  String get stageMoonfenCrossing5 => 'پژواکی در طاق';

  @override
  String get stageMoonfenCrossing6 => 'پاسخ حواصیل';

  @override
  String get stageMoonfenCrossing7 => 'رد کرم‌های شب‌تاب';

  @override
  String get stageMoonfenCrossing8 => 'از میان ریشه‌های درهم';

  @override
  String get stageMoonfenCrossing9 => 'نت گمشده';

  @override
  String get stageMoonfenCrossing10 => 'لالایی برای ماه';

  @override
  String get mapKitewindBluffs => 'پرتگاه بادبادک‌ها';

  @override
  String get mapKitewindBluffsSub =>
      'بادبادک رهاشده را تا جشن برداشت بالای صخره‌ها دنبال کن';

  @override
  String get bossKitewindBluffs => 'آوِل';

  @override
  String get bossTitleKitewindBluffs => 'استاد بادهای موافق';

  @override
  String get stageKitewindBluffs1 => 'قرقرهٔ شکسته';

  @override
  String get stageKitewindBluffs2 => 'اوج گرفتن بال سرخ';

  @override
  String get stageKitewindBluffs3 => 'روبان‌ها در گندمزار';

  @override
  String get stageKitewindBluffs4 => 'آن سوی دیوار سنگی';

  @override
  String get stageKitewindBluffs5 => 'چهار پرهٔ چرخان';

  @override
  String get stageKitewindBluffs6 => 'باد در آسیاب';

  @override
  String get stageKitewindBluffs7 => 'سبدی پر از سیب';

  @override
  String get stageKitewindBluffs8 => 'گاری کنار راه';

  @override
  String get stageKitewindBluffs9 => 'گرفتار در بلوط';

  @override
  String get stageKitewindBluffs10 => 'جشن برداشت';

  @override
  String get bossBuddyOtter => 'ریپل';

  @override
  String get bossBuddyLamb => 'تافتی';

  @override
  String get lookLullaby => 'قایقران ماه';

  @override
  String get lookWeaponLullaby => 'پاروی هلالی';

  @override
  String get lookOutfitLullaby => 'ردای موج';

  @override
  String get lookHatLullaby => 'تاج حواصیل';

  @override
  String get lookOffhandLullaby => 'چنگ رودخانه';

  @override
  String get lookBackLullaby => 'تور مه';

  @override
  String get lookKestrel => 'سالار بادبادک‌ها';

  @override
  String get lookWeaponKestrel => 'درفش شاهین';

  @override
  String get lookOutfitKestrel => 'کت برداشت';

  @override
  String get lookHatKestrel => 'کلاه بادسوار';

  @override
  String get lookOffhandKestrel => 'قرقرهٔ برنجی';

  @override
  String get lookBackKestrel => 'بال‌های سرخ';

  @override
  String get lookLotus => 'نوازندهٔ برکه';

  @override
  String get lookKidToyLotus => 'بانجوی نیلوفر';

  @override
  String get lookKidOutfitLotus => 'پیراهن نیلوفر';

  @override
  String get lookKidHatLotus => 'کلاه قورباغه';

  @override
  String get lookKidPocketLotus => 'جوجه‌اردک پلاستیکی';

  @override
  String get lookKidBackLotus => 'کولهٔ نی‌زار';

  @override
  String get lookWhirl => 'پیشاهنگ ابرها';

  @override
  String get lookKidToyWhirl => 'فرفره';

  @override
  String get lookKidOutfitWhirl => 'لباس خلبانی';

  @override
  String get lookKidHatWhirl => 'کلاه عینک‌دار';

  @override
  String get lookKidPocketWhirl => 'هواپیمای اسباب‌بازی';

  @override
  String get lookKidBackWhirl => 'بال‌های ابری';

  @override
  String get lookRosalie => 'باغ گل سرخ';

  @override
  String get lookWeaponRosalie => 'دسته‌گل رز';

  @override
  String get lookOutfitRosalie => 'پیراهن مجلسی غنچه';

  @override
  String get lookHatRosalie => 'تاج گل سرخ';

  @override
  String get lookOffhandRosalie => 'کیف دستی لوزی‌دوزی';

  @override
  String get lookBackRosalie => 'پاپیون ساتن گلبهی';

  @override
  String get lookCinnamon => 'کافه دارچین';

  @override
  String get lookWeaponCinnamon => 'شکلات داغ';

  @override
  String get lookOutfitCinnamon => 'بافت گیس‌باف و دامن چهارخانه';

  @override
  String get lookHatCinnamon => 'کلاه برهٔ منگوله‌دار';

  @override
  String get lookOffhandCinnamon => 'کیف کروسان';

  @override
  String get lookBackCinnamon => 'شال‌گردن زمستانی';

  @override
  String get lookLagoon => 'والس دریا';

  @override
  String get lookWeaponLagoon => 'آینهٔ آبگیر';

  @override
  String get lookOutfitLagoon => 'پیراهن پری دریایی';

  @override
  String get lookHatLagoon => 'ریسهٔ مروارید مو';

  @override
  String get lookOffhandLagoon => 'کیف صدفی';

  @override
  String get lookBackLagoon => 'شال موج دریا';

  @override
  String get lookMarigold => 'گردش تابستانی';

  @override
  String get lookWeaponMarigold => 'آفتاب‌گیر توری';

  @override
  String get lookOutfitMarigold => 'سارافون شقایق';

  @override
  String get lookHatMarigold => 'کلاه آفتابی روبان‌دار';

  @override
  String get lookOffhandMarigold => 'کیف لیمویی';

  @override
  String get lookBackMarigold => 'شال دشت';

  @override
  String get lookNocturne => 'بالهٔ نیمه‌شب';

  @override
  String get lookWeaponNocturne => 'بادبزن پر';

  @override
  String get lookOutfitNocturne => 'دامن بالهٔ شفق';

  @override
  String get lookHatNocturne => 'نیم‌تاج بالرین';

  @override
  String get lookOffhandNocturne => 'جعبه‌موسیقی مخملی';

  @override
  String get lookBackNocturne => 'بال‌های قوی سیاه';

  @override
  String get lookLunaria => 'پری گل استکانی';

  @override
  String get lookWeaponLunaria => 'فانوس سوسن';

  @override
  String get lookOutfitLunaria => 'پیراهن گلبرگ جنگلی';

  @override
  String get lookHatLunaria => 'تاج گل استکانی';

  @override
  String get lookOffhandLunaria => 'کیف بلوطی';

  @override
  String get lookBackLunaria => 'بال‌های پروانهٔ ماه';

  @override
  String get lookJubilee => 'چرخش گیلاسی';

  @override
  String get lookKidToyJubilee => 'گیلاس‌های دوقلو';

  @override
  String get lookKidOutfitJubilee => 'پیراهن خال‌خالی';

  @override
  String get lookKidHatJubilee => 'پاپیون چهارخانه';

  @override
  String get lookKidPocketJubilee => 'کیف برش کیک';

  @override
  String get lookKidBackJubilee => 'روبان جشن';

  @override
  String get lookBiscuit => 'بغل خرگوشی';

  @override
  String get lookKidToyBiscuit => 'عروسک خرگوش';

  @override
  String get lookKidOutfitBiscuit => 'ژاکت یاسی';

  @override
  String get lookKidHatBiscuit => 'کلاه گوش‌دراز';

  @override
  String get lookKidPocketBiscuit => 'جیب بیسکویتی';

  @override
  String get lookKidBackBiscuit => 'شال نرم';

  @override
  String get lookMinnow => 'چرخ‌وفلک مرجانی';

  @override
  String get lookKidToyMinnow => 'عروسک اسب دریایی';

  @override
  String get lookKidOutfitMinnow => 'پیراهن پولکی';

  @override
  String get lookKidHatMinnow => 'تل ستارهٔ دریایی';

  @override
  String get lookKidPocketMinnow => 'صدف کوچولو';

  @override
  String get lookKidBackMinnow => 'باله‌های روبانی';

  @override
  String get lookViolet => 'پری بنفشه';

  @override
  String get lookKidToyViolet => 'زنبور پشمالو';

  @override
  String get lookKidOutfitViolet => 'دامن بنفشه';

  @override
  String get lookKidHatViolet => 'تل فنری گل مینا';

  @override
  String get lookKidPocketViolet => 'کیف کفشدوزکی';

  @override
  String get lookKidBackViolet => 'بال‌های سنجاقک';

  @override
  String get lookJellybean => 'اسکیت رنگین‌کمانی';

  @override
  String get lookKidToyJellybean => 'روبان رقص';

  @override
  String get lookKidOutfitJellybean => 'پیراهن اسکیت';

  @override
  String get lookKidHatJellybean => 'نقاب آفتابی قلبی';

  @override
  String get lookKidPocketJellybean => 'کیف اسکیتی';

  @override
  String get lookKidBackJellybean => 'روبان‌های رنگین‌کمانی';

  @override
  String get lookCygnet => 'قوی کوچولو';

  @override
  String get lookKidToyCygnet => 'عروسک قو';

  @override
  String get lookKidOutfitCygnet => 'دامن بالهٔ گل برفی';

  @override
  String get lookKidHatCygnet => 'پاپیون قو';

  @override
  String get lookKidPocketCygnet => 'کفش بالهٔ ساتن';

  @override
  String get lookKidBackCygnet => 'بال‌های کرکی';

  @override
  String get guideCenter => 'راهنما و تمرین';

  @override
  String get guideOpen => 'نشانم بده';

  @override
  String get guideDismissTip => 'بستن این نکته';

  @override
  String get guideSkip => 'رد کردن راهنما';

  @override
  String get guideNext => 'بعدی';

  @override
  String get guideBack => 'قبلی';

  @override
  String get guideDone => 'تمام';

  @override
  String get guideReplay => 'دوباره';

  @override
  String get guideResume => 'ادامه';

  @override
  String get guideReset => 'بازنشانی راهنماها';

  @override
  String get guideConfirm =>
      'راهنماهای این دنیا از نو شروع شوند؟ سکه‌ها، پیشرفت، تنظیمات و دانلودهایت تغییر نمی‌کنند.';

  @override
  String get guideCancel => 'انصراف';

  @override
  String get guideNew => 'تازه';

  @override
  String get guideStarted => 'در حال انجام';

  @override
  String get guideSkipped => 'رد شده';

  @override
  String get guideCompleted => 'تمام شده';

  @override
  String get guidePlay => 'شروع بازی';

  @override
  String get guideTry => 'امتحان کن';

  @override
  String get guideAgain => 'دوباره امتحان کن';

  @override
  String get guideSafe => 'تمرین بدون زمان، امتیاز یا هزینه';

  @override
  String get guideSuccess => 'آفرین، انجامش دادی!';

  @override
  String get guideRetry => 'نزدیک بود! سرنخ را ببین و دوباره امتحان کن.';

  @override
  String get guideLocked => 'قفل';

  @override
  String get guideUnlocked => 'باز';

  @override
  String get guideLockReason => 'اول در مرحلهٔ قبلی یک ستاره بگیر.';

  @override
  String get guideSampleHat => 'کلاه را امتحان کن';

  @override
  String get guideSampleOff => 'بردار';

  @override
  String get guideReveal => 'نمایش معنی';

  @override
  String get guideForget => 'هنوز تمرین می‌کنم';

  @override
  String get guideRecall => 'بلد بودم';

  @override
  String get guideSoon => 'زودتر مرور کن تا واژه در ذهنت بماند.';

  @override
  String get guideLater => 'با فاصلهٔ بیشتر حافظه‌ات را امتحان کن.';

  @override
  String get guidePair => 'انگلیسی، بعد فارسی';

  @override
  String get guideReverse => 'فارسی، بعد انگلیسی';

  @override
  String get guidePairCorrect => 'اول «sun» و بعد «خورشید»';

  @override
  String get guideListen => 'تلفظ «sun»';

  @override
  String get guideMuted =>
      'تلفظ خاموش است. می‌توانی آن را در تنظیمات روشن کنی.';

  @override
  String get guideSun => 'sun · خورشید';

  @override
  String get guideError => 'پیشرفت راهنما روی این دستگاه ذخیره نشد.';

  @override
  String get guideKidWelcome =>
      'روی دوستت بزن تا به تو نکته‌ای بگوید! با بازی کردن سطح تو بالا می‌رود.';

  @override
  String get guideAdultStore =>
      'یادگیری رایگان است. خریدهای فروشگاه اختیاری‌اند. پیش از انتخاب، قیمت و شرایط را بخوان.';

  @override
  String get guideKidArmory =>
      'یکی از دوستانت را انتخاب کن. دوست تازه یا بالا بردن سطح سکه می‌خواهد. اول عدد را ببین!';

  @override
  String get guideKidBoss =>
      'به دوستت کمک کن جمله را کامل کند. در بازی اصلی، روی ستارهٔ داخل حلقه بزن تا قدرت بگیری.';

  @override
  String get guideHint =>
      'با گرفتن امتیاز تجربه، سطح تو بالاتر می‌رود. روی قطب‌نما بزن تا روش بازی و ارتقای قهرمانت را یاد بگیری.';

  @override
  String get guideControls => 'دکمه‌های پاسخ';

  @override
  String get guideKidTry => 'بیا امتحان کنیم!';

  @override
  String get guideIntro =>
      'برای راهنمای هر صفحه روی قطب‌نما بزن. اینجا بدون خرج کردن سکه یا تغییر پیشرفت تمرین کن.';

  @override
  String get guidePlaces => 'آشنایی با برنامه';

  @override
  String get guideGames => 'تمرین بازی‌ها';

  @override
  String get guideExample => 'فقط تمرین';

  @override
  String get guideDoneOrSkip => 'رفتن به بازی';

  @override
  String get guideJourneyTitle => 'مسیر ماجراجویی';

  @override
  String get guideJourney1 =>
      'برای شنیدن یک نکته روی قهرمانت بزن. با گرفتن امتیاز تجربه، سطح کنار سکه‌ها بالاتر می‌رود.';

  @override
  String get guideJourney2 =>
      'کنار پیکان‌های ارتقا، هزینه را به سکه ببین. با دکمهٔ لباس اول وسایل را مقایسه کن.';

  @override
  String get guideJourney3 =>
      '«ادامهٔ ماجراجویی» تو را به مرحلهٔ باز بعدی می‌برد. برای تکرار مرحله‌های قبلی، نقشه را باز کن.';

  @override
  String get guideProfileTitle => 'نمایهٔ من';

  @override
  String get guideProfile1 =>
      'اینجا نامت را تغییر بده و تأیید کن. این نام با اطلاعات ورودت فرق دارد.';

  @override
  String get guideProfile2 =>
      'یکی از شخصیت‌های آزادشده را انتخاب کن تا به خانه بیاید. وسایلت در همین دنیا می‌ماند.';

  @override
  String get guideSceneryTitle => 'منظرهٔ خانه';

  @override
  String get guideScenery1 =>
      'یک منظرهٔ در دسترس برای خانه انتخاب کن. به هر جزیره که برسی، منظره‌اش هم اضافه می‌شود.';

  @override
  String get guideScenery2 =>
      'اول قفل یا قیمت را نگاه کن. گرفتن لباس یک منظره، قفل آن منظره را باز نمی‌کند.';

  @override
  String get guideMapTitle => 'رد مسیر را بگیر';

  @override
  String get guideMap1 =>
      'مسیر را دنبال کن و روی یک مرحلهٔ باز بزن تا چالش آن را ببینی. کدام مرحله باز است؟';

  @override
  String get guideMap2 =>
      'با گرفتن یک ستاره در مرحلهٔ قبلی، مرحلهٔ بعد باز می‌شود. از اطلس به جزیره‌های قبلی برگرد.';

  @override
  String get guideAtlasTitle => 'اطلس جزیره‌ها';

  @override
  String get guideAtlas1 =>
      'هر جزیرهٔ بازی را می‌توانی انتخاب کنی. در همهٔ مرحله‌های آن دست‌کم یک ستاره بگیر تا به جزیرهٔ بعدی برسی.';

  @override
  String get guideStageTitle => 'پیش از بازی';

  @override
  String get guideStage1 =>
      'هدف و تعداد قلب‌ها را ببین. اگر واژه‌ای برای تمرین هست، پیش از شروع روی بلندگو بزن.';

  @override
  String get guideStage2 =>
      'دکمهٔ بازی همین فعالیت را شروع می‌کند. بار اول می‌توانی بی‌خطر تمرین کنی. از منوی مکث دوباره تمرین کن.';

  @override
  String get guideArmoryTitle => 'هم‌تیمی‌ها و وسایل';

  @override
  String get guideArmory1 =>
      'شخصیتی را که داری انتخاب کن. اگر قیمت دیدی، گرفتنش سکه می‌خواهد. ارتقا سطح همراهت را بالا می‌برد.';

  @override
  String get guideArmory2 =>
      'در بخش ست‌ها یک دست لباس را امتحان کن. برای ترکیب تکه‌های مختلف، یکی از بخش‌های وسایل را باز کن.';

  @override
  String get guideFittingTitle => 'اتاق پرو';

  @override
  String get guideFitting1 =>
      'بین یک تکه و ست کامل جابه‌جا شو. کلاه نمونه را اینجا امتحان کن. لباس اصلی‌ات تغییر نمی‌کند.';

  @override
  String get guideFitting2 =>
      'برای دیدن پاداش و قیمت، یک تکه را انتخاب کن. خرید سکه مصرف می‌کند. هر پنج تکه را که داشتی، کل ست را بپوش.';

  @override
  String get guideLexiconTitle => 'واژه پیدا کن';

  @override
  String get guideLexicon1 =>
      'واژه‌ای را جست‌وجو کن یا یک دسته را انتخاب کن. با سطح زبان یا وضعیت یادگیری، فهرست را کوتاه کن.';

  @override
  String get guideLexicon2 =>
      'بلندگوی روی کارت، واژه را می‌خواند. اگر تلفظ روشن است، همین‌جا «sun» را گوش کن.';

  @override
  String get guideLexicon3 =>
      'وقتی نوبت کارت‌ها برسد دکمهٔ مرور ظاهر می‌شود. هر بار که درست یادت بیاید، فاصله تا مرور بعدی بیشتر می‌شود.';

  @override
  String get guideReviewTitle => 'مرور هوشمند';

  @override
  String get guideReview1 =>
      'معنی «sun» را به یاد بیاور، بعد جواب را ببین. این تمرین زمان مرور را تغییر نمی‌دهد.';

  @override
  String get guideReview2 =>
      'یک بازی انتخاب کن تا اول واژه‌های موعدرسیده را مرور کنی. در املا خودت واژه را می‌سازی.';

  @override
  String get guideTrophiesTitle => 'پیشرفت من';

  @override
  String get guideTrophies1 =>
      'ستاره‌ها و دقتت را ببین. برای بهتر کردن رکورد، یک مرحله را روی نقشه تکرار کن.';

  @override
  String get guideTrophies2 =>
      'به بخش دستاوردها برو. شرط یکی از قفل‌ها را بخوان و امروز برایش تلاش کن.';

  @override
  String get guideResultTitle => 'از بازی یاد بگیر';

  @override
  String get guideResult1 =>
      'دقت و پاداش‌هایت را ببین. برای بهتر کردن رکوردت می‌توانی مرحله را دوباره بازی کنی.';

  @override
  String get guideResult2 =>
      'اشتباه‌ها را مرور کن و جواب‌ها را گوش بده. برای بهتر شدن دوباره بازی کن یا به مرحلهٔ باز بعدی برو.';

  @override
  String get guideLibraryTitle => 'کتاب بعدی تو';

  @override
  String get guideLibrary1 =>
      'عنوان یا نام نویسنده را جست‌وجو کن. برای پیدا کردن کتاب تازه، مجموعه‌ها یا موضوع‌ها را ببین.';

  @override
  String get guideLibrary2 =>
      'برای دیدن جزئیات روی جلد بزن. از «ادامه» به متن یا صدای قبلی برگرد. فایل‌های ذخیره‌شده در بخش دانلودهاست.';

  @override
  String get guideDownloadsTitle => 'آماده برای آفلاین';

  @override
  String get guideDownloads1 =>
      'عنوان را باز کن و متن، ترجمه یا صدای موجود را بگیر. پیش از قطع اینترنت صبر کن تا دانلود تمام شود.';

  @override
  String get guideDownloads2 =>
      'اینجا فایل‌های ذخیره‌شده را ببین. پاک کردنشان جا باز می‌کند، ولی برای استفاده باید دوباره آن‌ها را بگیری.';

  @override
  String get guideDetailsTitle => 'داخل کتاب';

  @override
  String get guideDetails1 =>
      'با «خواندن» متن را باز کن. «شنیدن» از صدای ضبط‌شده یا صدای دستگاه استفاده می‌کند. می‌توانی از یک بخش مشخص شروع کنی.';

  @override
  String get guideDetails2 =>
      'دانلودهای این نسخه را بررسی کن. فقط صداها و ترجمه‌های موجود را می‌توان ذخیره کرد.';

  @override
  String get guideReaderTitle => 'خواندن با راهنمای واژه‌ها';

  @override
  String get guideReader1 =>
      'برای دیدن معنی، روی یک واژهٔ انگلیسی بزن. لازم نیست از صفحه بیرون بروی. واژهٔ زیر را امتحان کن.';

  @override
  String get guideReader2 =>
      'کنار جمله‌ای که دوست داری نشانک بگذار. از فهرست نشانک‌ها به آن برگرد. «ادامه» هم جای تو را به یاد می‌سپارد.';

  @override
  String get guideReader3 =>
      'با دکمهٔ هدفون گوش بده یا در تنظیمات خواندن اندازهٔ متن و زبان‌های موجود را انتخاب کن.';

  @override
  String get guideWordTitle => 'به خاطر سپردن واژه';

  @override
  String get guideWord1 =>
      'واژه را گوش کن. اگر امکانش هست ذخیره‌اش کن، یا اگر معنی‌اش را می‌دانی «بلدم» را بزن.';

  @override
  String get guideWord2 =>
      'در یادگیری یا مرور، اول سعی کن معنی را به یاد بیاوری. بعد معنی را ببین و به خودت امتیاز بده. امتحان کن.';

  @override
  String get guidePlayerTitle => 'گوش دادن به روش خودت';

  @override
  String get guidePlayer1 =>
      'پخش و مکث را امتحان کن و بین بخش‌های موجود جابه‌جا شو. با نشانک، جای دلخواهت را نگه دار.';

  @override
  String get guidePlayer2 =>
      'از منوی روایت، صدا را عوض کن. وقتی هر دو زبان آماده‌اند، اول انگلیسی و بعد فارسی را امتحان کن.';

  @override
  String get guidePlayer3 =>
      'برای شنیدن هنگام جست‌وجو، پخش‌کننده را کوچک کن. توقف آن را می‌بندد و همراه‌خوانی متن را باز می‌کند.';

  @override
  String get guideMiniTitle => 'شنیدن در پس‌زمینه';

  @override
  String get guideMini1 =>
      'روی عنوان بزن تا پخش‌کننده باز شود. برای توقف موقت مکث کن یا با بستن نوار، پخش را تمام کن.';

  @override
  String get guideVoicesTitle => 'خواندن و صداها';

  @override
  String get guideVoices1 =>
      'انگلیسی یا فارسی را انتخاب کن و صداهای موجود را ببین. برای شنیدن نمونه، تلفظ را روشن کن.';

  @override
  String get guideVoices2 =>
      'شاید دستگاه به صدای آن زبان نیاز داشته باشد. پیش از نصب، تنظیمات صدا را بررسی کن. بدون صدا هم می‌توانی بخوانی.';

  @override
  String get guideVoices3 =>
      'اندازهٔ متن، مکث و سرعت را تنظیم کن. شنیدن دوزبانه به ترجمه و صدای هر دو زبان نیاز دارد.';

  @override
  String get guideSettingsTitle => 'تنظیمات دلخواه';

  @override
  String get guideSettings1 =>
      'دنیا و رنگ روشن یا تیره را انتخاب کن. برای اجرای سبک‌تر، کیفیت منظره را کم کن. گزینهٔ کاهش حرکت دستگاه هم اثر دارد.';

  @override
  String get guideSettings2 =>
      'زبان برنامه را اینجا عوض کن. راهنمای فارسی و تلفظ هرکدام کلید جداگانه دارند.';

  @override
  String get guideSettings3 =>
      'از راهنماها هر آموزش را دوباره ببین. بازنشانی فقط راهنمای همین کاربر در همین دنیا را پاک می‌کند.';

  @override
  String get guidePlacementTitle => 'سطحت را پیدا کن';

  @override
  String get guidePlacement1 =>
      'گزینه‌ای را بزن که درست به نظر می‌رسد. نتیجه به انتخاب سختی واژه‌ها کمک می‌کند. از تنظیمات دوباره تعیین سطح کن.';

  @override
  String get guideAccountTitle => 'نسخهٔ ابری';

  @override
  String get guideAccount1 =>
      'به‌صورت مهمان و آفلاین هم می‌توانی یاد بگیری. برای همگام‌سازی پیشرفت، روی هر دستگاه با حساب خودت وارد شو.';

  @override
  String get guideAccount2 =>
      'وقتی وارد شدی، پیش از عوض کردن دستگاه آخرین همگام‌سازی را ببین. اگر لازم بود آنلاین دوباره همگام کن.';

  @override
  String get guideStoreTitle => 'رایگان و اختیاری';

  @override
  String get guideStore1 =>
      'یادگیری رایگان است. خریدهای فروشگاه اختیاری‌اند. اگر قیمتی دیدی، پیش از خرید آن را با یک بزرگ‌تر بررسی کن.';

  @override
  String get guideStore2 =>
      'خرید در انتظار باید تأیید شود. پیش از تلاش دوباره وضعیتش را بررسی کن. راهنما هیچ خریدی انجام نمی‌دهد.';

  @override
  String get guideOrchard1 =>
      'سرنخ را بخوان و روی میوهٔ درست بزن یا انگشتت را از روی آن بکش. برای نشانه‌گیری از حرکت آهسته کمک بگیر.';

  @override
  String get guideOrchard2 => 'روی میوه‌ای که «apple» نوشته بزن یا دست بکش.';

  @override
  String get guideForge1 =>
      'واژه را از چپ به راست بساز. به‌ترتیب روی بلورها بزن یا انگشتت را رویشان بکش. پیش از پر شدن خانهٔ آخر می‌توانی حرفی را برداری.';

  @override
  String get guideForge2 => 'واژهٔ «cat» را با حروف C، A و T بساز.';

  @override
  String get guideBridge1 =>
      'هر سنگ یک واژه است. فاعل را پیش از فعل بگذار تا پل ساخته شود. برای برداشتن واژهٔ چیده‌شده روی آن بزن.';

  @override
  String get guideBridge2 => 'به‌ترتیب جملهٔ «I like cats» را بساز.';

  @override
  String get guideBoss1 =>
      'واژهٔ جاافتاده را انتخاب کن تا ضربه بزنی. در بازی اصلی، ستاره را داخل حلقه بگیر تا قدرت بیشتری بگیری.';

  @override
  String get guideBoss2 => 'برای «I ___ happy» فعل مناسب «I» را انتخاب کن.';

  @override
  String get guidePrism1 =>
      'روی پاسخ بزن تا مسیر توپ تنظیم شود. مسیر را ببین و توپ را بفرست. می‌توانی برای هدف‌گیری بکشی و رها کنی.';

  @override
  String get guidePrism2 => '«blue»، رنگ آسمان را هدف بگیر و توپ را بفرست.';

  @override
  String get guideTreasure1 =>
      'برای گرفتن گوهر از خانه‌های کناری بگذر و از سنگ‌ها دوری کن. مسیر اختیاری است. صندوقی که باز می‌کنی پاسخ توست.';

  @override
  String get guideJourneyBonus =>
      'همراهت جداگانه سطح می‌گیرد. این دو درصد، امتیاز تجربه و سکهٔ اضافه‌ای را که می‌گیری نشان می‌دهند.';

  @override
  String get guideGearTitle => 'ترکیب لباس‌ها';

  @override
  String get guideGear1 =>
      'فقط وسایل خودت را نشان بده. یکی را بپوش یا آن را بردار تا آن بخش به حالت اولیه برگردد.';

  @override
  String get guideGearKid =>
      'وسایل خودت را پیدا کن. یکی را تن دوستت کن و بعد آن را بردار تا ظاهرش عوض شود.';

  @override
  String get guideGear2 =>
      'برای امتحان کردن، روی تصویر بزن. کدام دکمهٔ نمونه اجازه می‌دهد بدون خرج کردن سکه چیزی را امتحان کنی؟';

  @override
  String get guideGearCost =>
      'قیمت یعنی خرید سکه خرج می‌کند. دکمهٔ امتحان را بزن. در این تمرین سکه‌ای خرج نشد.';

  @override
  String get guideGoals =>
      'با انجام مأموریت روزانه خودکار سکه می‌گیری. یک هدف را انتخاب کن تا پیشرفت امروزت را ببینی.';

  @override
  String get guideBookmarks1 =>
      'روی نشانه بزن تا به همان جا برگردی. کدام نماد تو را به صدای کتاب برمی‌گرداند؟';

  @override
  String get guideBookmarks2 =>
      'با حذف، فقط همان نشانه پاک می‌شود. آخرین جای خواندن و شنیدن جداگانه ذخیره می‌شود.';

  @override
  String get guidePlayerOptions =>
      'با زمان‌سنج خواب، پخش را در پایان بخش متوقف کن. اگر تنظیم سرعت داری آن را تغییر بده یا با تکرار، بخش را دوباره بشنو.';

  @override
  String get guideSettingsOffline =>
      'واژه‌نامه بدون اینترنت هم کار می‌کند. وقتی آنلاین شدی، در بخش داده‌های واژگان به‌روزرسانی را بررسی کن.';

  @override
  String get guideListeningNow =>
      'برای شنیدن تلفظ، اول پخش کتاب صوتی را مکث کن. اینجا می‌توانی نمونه را بخوانی.';

  @override
  String get guideCoinAction => 'خرید با سکه';

  @override
  String get guideTreasure2 => 'صندوقی را باز کن که مخالف «hot» روی آن است.';

  @override
  String get lookConsul => 'دیپلمات';

  @override
  String get lookWeaponConsul => 'خودنویس';

  @override
  String get lookOutfitConsul => 'کت‌وشلوار و جلیقهٔ راه‌راه';

  @override
  String get lookHatConsul => 'کلاه فدورا با نوار ابریشمی';

  @override
  String get lookOffhandConsul => 'کیف اداری چرمی';

  @override
  String get lookBackConsul => 'شال زرشکی';

  @override
  String get lookOverture => 'شب افتتاحیه';

  @override
  String get lookWeaponOverture => 'میکروفون کلاسیک';

  @override
  String get lookOutfitOverture => 'تاکسیدوی عاجی';

  @override
  String get lookHatOverture => 'کلاه سیلندر ساتن';

  @override
  String get lookOffhandOverture => 'دوربین تئاتر';

  @override
  String get lookBackOverture => 'دنبالهٔ کت کنسرت';

  @override
  String get lookAtelier => 'معمار';

  @override
  String get lookWeaponAtelier => 'نقشه‌های لوله‌شده';

  @override
  String get lookOutfitAtelier => 'کت‌وشلوار یشمی';

  @override
  String get lookHatAtelier => 'شانهٔ موی هندسی';

  @override
  String get lookOffhandAtelier => 'کیف قاب‌دار';

  @override
  String get lookBackAtelier => 'شال حریر پلیسه';

  @override
  String get lookDean => 'رئیس دانشگاه';

  @override
  String get lookWeaponDean => 'طومار افتخار';

  @override
  String get lookOutfitDean => 'ردای دکتری';

  @override
  String get lookHatDean => 'کلاه مخملی';

  @override
  String get lookOffhandDean => 'رساله با جلد چرمی';

  @override
  String get lookBackDean => 'شنل دانشگاهی';

  @override
  String get lookGazette => 'سردبیر';

  @override
  String get lookWeaponGazette => 'ذره‌بین مطالعه';

  @override
  String get lookOutfitGazette => 'کت‌ودامن فاستونی';

  @override
  String get lookHatGazette => 'کلاه بی‌لبه';

  @override
  String get lookOffhandGazette => 'دوربین خبری';

  @override
  String get lookBackGazette => 'شال چهارخانه';

  @override
  String get lookPrefect => 'نمایندهٔ کلاس';

  @override
  String get lookKidToyPrefect => 'مداد بزرگ';

  @override
  String get lookKidOutfitPrefect => 'کت مدرسه';

  @override
  String get lookKidHatPrefect => 'کلاه مدرسه';

  @override
  String get lookKidPocketPrefect => 'کیف سیبی';

  @override
  String get lookKidBackPrefect => 'کولهٔ کتاب';

  @override
  String get lookGrad => 'ستارهٔ جشن پایان سال';

  @override
  String get lookKidToyGrad => 'اولین مدرک';

  @override
  String get lookKidOutfitGrad => 'ردای جشن پایان سال';

  @override
  String get lookKidHatGrad => 'کلاه منگوله‌دار';

  @override
  String get lookKidPocketGrad => 'عروسک جغد';

  @override
  String get lookKidBackGrad => 'شال ستاره‌دار';

  @override
  String get lookChoir => 'گروه کنسرت';

  @override
  String get lookKidToyChoir => 'زنگ گروه کُر';

  @override
  String get lookKidOutfitChoir => 'پیراهن پلیسهٔ گروه کُر';

  @override
  String get lookKidHatChoir => 'تل کلید سُل';

  @override
  String get lookKidPocketChoir => 'دفتر ترانه';

  @override
  String get lookKidBackChoir => 'روبان‌های اجرا';
}
