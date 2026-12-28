import 'dart:convert';
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lexicon_realms/app/theme/world_mode.dart';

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
    this.environmentQuality = EnvironmentQuality.automatic,
    this.darkMode = true,
    this.hasSelectedWorld = false,
    this.hasCompletedPlacement = false,
    this.userCefrLevel = 'A1',
  });

  factory AppSettings.defaults() => const AppSettings(
    sfxEnabled: true,
    musicEnabled: true,
    ttsEnabled: true,
    persianHintsEnabled: true,
    localeCode: 'en',
    worldMode: WorldMode.adult,
    darkMode: true,
    hasSelectedWorld: false,
    hasCompletedPlacement: false,
    userCefrLevel: 'A1',
  );

  final bool sfxEnabled;
  final bool musicEnabled;
  final bool ttsEnabled;
  final bool persianHintsEnabled;

  /// BCP-47 language code for the interface, e.g. 'en' or 'fa'.
  final String localeCode;
  final WorldMode worldMode;
  final EnvironmentQuality environmentQuality;

  /// Independent of [worldMode]: both worlds support dark and light themes.
  final bool darkMode;
  final bool hasSelectedWorld;
  final bool hasCompletedPlacement;
  final String userCefrLevel;

  Locale get locale => Locale(localeCode);

  AppSettings copyWith({
    bool? sfxEnabled,
    bool? musicEnabled,
    bool? ttsEnabled,
    bool? persianHintsEnabled,
    String? localeCode,
    WorldMode? worldMode,
    EnvironmentQuality? environmentQuality,
    bool? darkMode,
    bool? hasSelectedWorld,
    bool? hasCompletedPlacement,
    String? userCefrLevel,
  }) {
    return AppSettings(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      persianHintsEnabled: persianHintsEnabled ?? this.persianHintsEnabled,
      localeCode: localeCode ?? this.localeCode,
      worldMode: worldMode ?? this.worldMode,
      environmentQuality: environmentQuality ?? this.environmentQuality,
      darkMode: darkMode ?? this.darkMode,
      hasSelectedWorld: hasSelectedWorld ?? this.hasSelectedWorld,
      hasCompletedPlacement:
          hasCompletedPlacement ?? this.hasCompletedPlacement,
      userCefrLevel: userCefrLevel ?? this.userCefrLevel,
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
    'darkMode': darkMode,
    'hasSelectedWorld': hasSelectedWorld,
    'hasCompletedPlacement': hasCompletedPlacement,
    'userCefrLevel': userCefrLevel,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final worldMode = WorldMode.fromStorage(json['worldMode'] as String?);
    return AppSettings(
      sfxEnabled: json['sfxEnabled'] as bool? ?? true,
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      ttsEnabled: json['ttsEnabled'] as bool? ?? true,
      persianHintsEnabled: json['persianHintsEnabled'] as bool? ?? true,
      localeCode: json['localeCode'] as String? ?? 'en',
      worldMode: worldMode,
      environmentQuality: EnvironmentQuality.values.firstWhere(
        (quality) => quality.name == json['environmentQuality'],
        orElse: () => EnvironmentQuality.automatic,
      ),
      // Legacy saves had brightness tied to the world: dark adult, light
      // children. New saves persist the explicit choice.
      darkMode: json['darkMode'] as bool? ?? worldMode.isAdult,
      hasSelectedWorld: json['hasSelectedWorld'] as bool? ?? false,
      hasCompletedPlacement: json['hasCompletedPlacement'] as bool? ?? false,
      userCefrLevel: json['userCefrLevel'] as String? ?? 'A1',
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
    darkMode,
    hasSelectedWorld,
    hasCompletedPlacement,
    userCefrLevel,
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
    // English-first UI on app launch (manual language switch still works in-session).
    final englishSettings = settings.copyWith(localeCode: 'en');
    emit(englishSettings);
    _apply(englishSettings);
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

  Future<void> setEnvironmentQuality(EnvironmentQuality quality) async {
    if (state.environmentQuality == quality) return;
    emit(state.copyWith(environmentQuality: quality));
    await _persist();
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
