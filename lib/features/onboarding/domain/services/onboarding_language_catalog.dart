/// A language choice shown on the first onboarding step.
///
/// [flag] is a small hand-drawn flag key understood by the onboarding
/// `FlagBadge` widget, so flags look identical on Android, Windows and web
/// instead of relying on platform emoji fonts.
class OnboardingLanguage {
  const OnboardingLanguage({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.flag,
    this.isAvailable = false,
  });

  final String code;
  final String nativeName;
  final String englishName;
  final String flag;
  final bool isAvailable;
}

/// Languages offered by the start flow.
///
/// Only Persian as a mother tongue and English as a learning language are
/// fully available today. Everything else is shown with an honest "coming
/// soon" badge instead of a dead end.
abstract final class OnboardingLanguageCatalog {
  static const defaultNativeCode = 'fa';
  static const defaultLearningCode = 'en';

  static bool supports(String? native, String? learning) =>
      native == defaultNativeCode && learning == defaultLearningCode;

  static const List<OnboardingLanguage> nativeLanguages = [
    OnboardingLanguage(
      code: defaultNativeCode,
      nativeName: 'فارسی',
      englishName: 'Persian',
      flag: 'ir',
      isAvailable: true,
    ),
    OnboardingLanguage(
      code: 'ar',
      nativeName: 'العربية',
      englishName: 'Arabic',
      flag: 'sa',
    ),
    OnboardingLanguage(
      code: 'tr',
      nativeName: 'Türkçe',
      englishName: 'Turkish',
      flag: 'tr',
    ),
    OnboardingLanguage(
      code: 'es',
      nativeName: 'Español',
      englishName: 'Spanish',
      flag: 'es',
    ),
    OnboardingLanguage(
      code: 'fr',
      nativeName: 'Français',
      englishName: 'French',
      flag: 'fr',
    ),
    OnboardingLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
      flag: 'de',
    ),
  ];

  static const List<OnboardingLanguage> learningLanguages = [
    OnboardingLanguage(
      code: defaultLearningCode,
      nativeName: 'English',
      englishName: 'English',
      flag: 'gb',
      isAvailable: true,
    ),
    OnboardingLanguage(
      code: 'es',
      nativeName: 'Español',
      englishName: 'Spanish',
      flag: 'es',
    ),
    OnboardingLanguage(
      code: 'fr',
      nativeName: 'Français',
      englishName: 'French',
      flag: 'fr',
    ),
    OnboardingLanguage(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
      flag: 'de',
    ),
    OnboardingLanguage(
      code: 'tr',
      nativeName: 'Türkçe',
      englishName: 'Turkish',
      flag: 'tr',
    ),
    OnboardingLanguage(
      code: 'ar',
      nativeName: 'العربية',
      englishName: 'Arabic',
      flag: 'sa',
    ),
    OnboardingLanguage(
      code: 'zh',
      nativeName: '中文',
      englishName: 'Chinese',
      flag: 'cn',
    ),
    OnboardingLanguage(
      code: 'ja',
      nativeName: '日本語',
      englishName: 'Japanese',
      flag: 'jp',
    ),
  ];

  static OnboardingLanguage? byCode(
    List<OnboardingLanguage> list,
    String? code,
  ) {
    if (code == null) return null;
    for (final language in list) {
      if (language.code == code) return language;
    }
    return null;
  }
}
