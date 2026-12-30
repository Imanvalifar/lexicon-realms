import 'dart:convert';
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';
import 'package:lexicon_realms/features/onboarding/domain/entities/onboarding_stage.dart';
import 'package:lexicon_realms/features/onboarding/domain/services/onboarding_language_catalog.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/environment/environment_quality.dart';
import '../../../../core/services/audio_service.dart';
import '../../../../core/services/speech_service.dart';
import '../../../../core/services/storage_service.dart';

class AppSettings extends Equatable {
  const AppSettings({
    required this.sfxEnabled,
    required this.musicEnabled,
    required this.ttsEnabled,
    required this.persianHintsEnabled,
    this.localeCode = 'en',
    this.worldMode = WorldMode.adult,
    this.adultBackdrop,
    this.childBackdrop,
    this.environmentQuality = EnvironmentQuality.automatic,
    this.darkMode = true,
    this.hasSelectedWorld = false,
    this.hasCompletedPlacement = false,
    this.userCefrLevel = 'A1',
    this.hasCompletedOnboarding = false,
    this.onboardingStep = 0,
    this.nativeLanguageCode,
    this.learningLanguageCode,
  });

  factory AppSettings.defaults() => const AppSettings(
    sfxEnabled: true,
    musicEnabled: true,
    ttsEnabled: true,
    persianHintsEnabled: true,
    // Persian → English is the only available path today, so the start flow
    // opens with both choices already selected and ready to continue.
    localeCode: 'fa',
    worldMode: WorldMode.adult,
    darkMode: true,
    hasSelectedWorld: false,
    hasCompletedPlacement: false,
    userCefrLevel: 'A1',
    hasCompletedOnboarding: false,
    onboardingStep: 0,
    nativeLanguageCode: 'fa',
    learningLanguageCode: 'en',
  );

  final bool sfxEnabled;
  final bool musicEnabled;
  final bool ttsEnabled;
  final bool persianHintsEnabled;

  /// BCP-47 language code for the interface, e.g. 'en' or 'fa'.
  final String localeCode;
  final WorldMode worldMode;
  final EnvironmentQuality environmentQuality;

  /// A saved location can be a sanctuary, a campaign island ID or the
  /// adaptive journey option. Unknown IDs survive upgrades and sync.
  final String? adultBackdrop, childBackdrop;
  String backdropFor(WorldMode world) =>
      (world.isChildren ? childBackdrop : adultBackdrop) ??
      SanctuaryBackdrop.initial(world).id;

  /// Independent of [worldMode]: both worlds support dark and light themes.
  final bool darkMode;
  final bool hasSelectedWorld;
  final bool hasCompletedPlacement;
  final String userCefrLevel;

  /// True once the player has finished (or skipped the optional parts of)
  /// the step-by-step start flow. Legacy saves that already picked a world
  /// are treated as onboarded by [AppSettings.fromJson].
  final bool hasCompletedOnboarding;

  /// Zero-based step of the start flow: language, world, hero, placement,
  /// account. Persisted so an interrupted first launch resumes in place.
  final int onboardingStep;

  /// Mother tongue picked on the first screen. Null until chosen.
  final String? nativeLanguageCode;

  /// Language the player wants to learn. Null until chosen.
  final String? learningLanguageCode;

  Locale get locale => Locale(localeCode);

  AppSettings copyWith({
    bool? sfxEnabled,
    bool? musicEnabled,
    bool? ttsEnabled,
    bool? persianHintsEnabled,
    String? localeCode,
    WorldMode? worldMode,
    EnvironmentQuality? environmentQuality,
    String? adultBackdrop,
    String? childBackdrop,
    bool? darkMode,
    bool? hasSelectedWorld,
    bool? hasCompletedPlacement,
    String? userCefrLevel,
    bool? hasCompletedOnboarding,
    int? onboardingStep,
    String? nativeLanguageCode,
    String? learningLanguageCode,
  }) {
    return AppSettings(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      persianHintsEnabled: persianHintsEnabled ?? this.persianHintsEnabled,
      localeCode: localeCode ?? this.localeCode,
      worldMode: worldMode ?? this.worldMode,
      adultBackdrop: adultBackdrop ?? this.adultBackdrop,
      childBackdrop: childBackdrop ?? this.childBackdrop,
      environmentQuality: environmentQuality ?? this.environmentQuality,
      darkMode: darkMode ?? this.darkMode,
      hasSelectedWorld: hasSelectedWorld ?? this.hasSelectedWorld,
      hasCompletedPlacement:
          hasCompletedPlacement ?? this.hasCompletedPlacement,
      userCefrLevel: userCefrLevel ?? this.userCefrLevel,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      onboardingStep: onboardingStep ?? this.onboardingStep,
      nativeLanguageCode: nativeLanguageCode ?? this.nativeLanguageCode,
      learningLanguageCode: learningLanguageCode ?? this.learningLanguageCode,
    );
  }

  Map<String, dynamic> toJson() => {
    'sfxEnabled': sfxEnabled,
    'musicEnabled': musicEnabled,
    'ttsEnabled': ttsEnabled,
    'persianHintsEnabled': persianHintsEnabled,
    'localeCode': localeCode,
    'worldMode': worldMode.name,
    'environmentQuality': environmentQuality.name,
    'adultBackdrop': ?adultBackdrop,
    'childBackdrop': ?childBackdrop,
    'darkMode': darkMode,
    'hasSelectedWorld': hasSelectedWorld,
    'hasCompletedPlacement': hasCompletedPlacement,
    'userCefrLevel': userCefrLevel,
    'hasCompletedOnboarding': hasCompletedOnboarding,
    'onboardingStep': onboardingStep,
    'nativeLanguageCode': nativeLanguageCode,
    'learningLanguageCode': learningLanguageCode,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final worldMode = WorldMode.fromStorage(json['worldMode'] as String?);
    final hasSelectedWorld = json['hasSelectedWorld'] as bool? ?? false;
    final hasCompletedPlacement =
        json['hasCompletedPlacement'] as bool? ?? false;
    final storedLocale = json['localeCode'] as String? ?? 'en';
    return AppSettings(
      sfxEnabled: json['sfxEnabled'] as bool? ?? true,
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      ttsEnabled: json['ttsEnabled'] as bool? ?? true,
      persianHintsEnabled: json['persianHintsEnabled'] as bool? ?? true,
      localeCode: storedLocale == 'fa' ? 'fa' : 'en',
      worldMode: worldMode,
      adultBackdrop: json['adultBackdrop'] is String
          ? json['adultBackdrop'] as String
          : null,
      childBackdrop: json['childBackdrop'] is String
          ? json['childBackdrop'] as String
          : null,
      environmentQuality: EnvironmentQuality.values.firstWhere(
        (quality) => quality.name == json['environmentQuality'],
        orElse: () => EnvironmentQuality.automatic,
      ),
      // Legacy saves had brightness tied to the world: dark adult, light
      // children. New saves persist the explicit choice.
      darkMode: json['darkMode'] as bool? ?? worldMode.isAdult,
      hasSelectedWorld: hasSelectedWorld,
      hasCompletedPlacement: hasCompletedPlacement,
      userCefrLevel: json['userCefrLevel'] as String? ?? 'A1',
      // Players who already picked a world in the old flow skip onboarding;
      // if they never finished placement, the app gate still shows it next.
      hasCompletedOnboarding:
          json['hasCompletedOnboarding'] as bool? ??
          (hasSelectedWorld || hasCompletedPlacement),
      onboardingStep: OnboardingStage.normalizeSavedStep(
        json['onboardingStep'] as num?,
      ),
      nativeLanguageCode: json['nativeLanguageCode'] as String?,
      learningLanguageCode: json['learningLanguageCode'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    sfxEnabled,
    musicEnabled,
    ttsEnabled,
    persianHintsEnabled,
    localeCode,
    worldMode,
    environmentQuality,
    adultBackdrop,
    childBackdrop,
    darkMode,
    hasSelectedWorld,
    hasCompletedPlacement,
    userCefrLevel,
    hasCompletedOnboarding,
    onboardingStep,
    nativeLanguageCode,
    learningLanguageCode,
  ];
}

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit({
    required StorageService storage,
    required AudioService audioService,
    required SpeechService speechService,
  }) : _storage = storage,
       _audioService = audioService,
       _speechService = speechService,
       super(AppSettings.defaults()) {
    _load();
  }

  final StorageService _storage;
  final AudioService _audioService;
  final SpeechService _speechService;

  void _load() {
    final raw = _storage.readString(AppConstants.kSettingsKey);
    AppSettings settings = AppSettings.defaults();
    if (raw != null && raw.isNotEmpty) {
      try {
        settings = AppSettings.fromJson(
          json.decode(raw) as Map<String, dynamic>,
        );
      } catch (_) {
        settings = AppSettings.defaults();
      }
    }
    // Honour the saved native language so a Persian-speaking player returns
    // to a Persian interface instead of being reset to English every launch.
    emit(settings);
    _apply(settings);
  }

  Future<void> _persist() async {
    await _storage.writeString(
      AppConstants.kSettingsKey,
      json.encode(state.toJson()),
    );
  }

  void _apply(AppSettings settings) {
    _audioService.setSfxEnabled(enabled: settings.sfxEnabled);
    _audioService.setMusicEnabled(enabled: settings.musicEnabled);
    _speechService.setEnabled(enabled: settings.ttsEnabled);
  }

  Future<void> toggleSfx() async {
    final next = state.copyWith(sfxEnabled: !state.sfxEnabled);
    emit(next);
    _apply(next);
    await _persist();
  }

  Future<void> toggleMusic() async {
    final next = state.copyWith(musicEnabled: !state.musicEnabled);
    emit(next);
    _apply(next);
    await _persist();
  }

  Future<void> toggleTts() async {
    final next = state.copyWith(ttsEnabled: !state.ttsEnabled);
    emit(next);
    _apply(next);
    await _persist();
  }

  Future<void> togglePersianHints() async {
    final next = state.copyWith(
      persianHintsEnabled: !state.persianHintsEnabled,
    );
    emit(next);
    _apply(next);
    await _persist();
  }

  Future<void> setLocale(String code) async {
    if (code != 'en' && code != 'fa') return;
    final next = state.copyWith(localeCode: code);
    emit(next);
    await _persist();
  }

  Future<void> selectWorld(WorldMode mode) async {
    final next = state.copyWith(worldMode: mode, hasSelectedWorld: true);
    emit(next);
    await _persist();
  }

  Future<void> setBackdrop(WorldMode world, String id) async {
    if (state.backdropFor(world) == id) return;
    emit(
      world.isChildren
          ? state.copyWith(childBackdrop: id)
          : state.copyWith(adultBackdrop: id),
    );
    await _persist();
  }

  Future<void> setEnvironmentQuality(EnvironmentQuality quality) async {
    if (state.environmentQuality == quality) return;
    emit(state.copyWith(environmentQuality: quality));
    await _persist();
  }

  /// Selects a world inside the start flow. Unlike [selectWorld] this does
  /// not mark onboarding as finished; it also applies the signature brightness
  /// of each world (obsidian night for adults, sunlit day for children).
  Future<void> chooseWorldForOnboarding(WorldMode mode) async {
    final next = state.copyWith(worldMode: mode, darkMode: mode.isAdult);
    emit(next);
    await _persist();
  }

  /// Picks the mother tongue on step 1. Persian is the only fully available
  /// native language today. The interface locale is selected separately.
  Future<void> selectNativeLanguage(String code) async {
    if (code != OnboardingLanguageCatalog.defaultNativeCode) return;
    final next = state.copyWith(nativeLanguageCode: code);
    emit(next);
    await _persist();
  }

  /// Picks the language to learn on step 1. English is the only available
  /// course today.
  Future<void> selectLearningLanguage(String code) async {
    if (code != OnboardingLanguageCatalog.defaultLearningCode) return;
    final next = state.copyWith(learningLanguageCode: code);
    emit(next);
    await _persist();
  }

  Future<void> setOnboardingStep(int step) async {
    final clamped = OnboardingStage.fromSavedStep(step).savedStep;
    if (clamped == state.onboardingStep) return;
    final next = state.copyWith(onboardingStep: clamped);
    emit(next);
    await _persist();
  }

  // Keep unconfirmed edits out of the synced settings and player profile.
  static const _draftKey = 'onboarding_draft_v1';

  ({String? name, String? adult, String? child})? get onboardingDraft {
    final raw = _storage.readString(_draftKey);
    if (raw == null || state.hasCompletedOnboarding) return null;
    try {
      final draft = jsonDecode(raw);
      if (draft is! Map<String, dynamic>) return null;
      String? read(String key) =>
          draft[key] is String ? draft[key] as String : null;
      return (
        name: read('name'),
        adult: read('adult'),
        child: read('children'),
      );
    } on FormatException {
      return null;
    }
  }

  bool canChooseFirstHero(String id) {
    if (state.hasCompletedOnboarding ||
        state.onboardingStep != OnboardingStage.account.savedStep) {
      return false;
    }
    final draft = onboardingDraft;
    return (state.worldMode.isAdult ? draft?.adult : draft?.child) == id;
  }

  Future<void> saveOnboardingDraft({
    String? name,
    String? adult,
    String? child,
  }) => _storage.writeString(
    _draftKey,
    jsonEncode({'name': name, 'adult': adult, 'children': child}),
  );

  Future<void> completeOnboarding() async {
    final next = state.copyWith(
      hasCompletedOnboarding: true,
      hasSelectedWorld: true,
      hasCompletedPlacement: true,
      onboardingStep: OnboardingStage.completedStep,
    );
    await _storage.writeString(
      AppConstants.kSettingsKey,
      jsonEncode(next.toJson()),
    );
    if (!isClosed) emit(next);
    await _storage.remove(_draftKey);
  }

  Future<void> setDarkMode(bool dark) async {
    if (state.darkMode == dark) return;
    final next = state.copyWith(darkMode: dark);
    emit(next);
    await _persist();
  }

  Future<void> completePlacement(String cefrLevel) async {
    final next = state.copyWith(
      hasCompletedPlacement: true,
      userCefrLevel: cefrLevel,
    );
    emit(next);
    await _persist();
  }

  Future<void> reopenPlacement() async {
    final next = state.copyWith(hasCompletedPlacement: false);
    emit(next);
    await _persist();
  }

  void reloadFromStorage() => _load();
}
