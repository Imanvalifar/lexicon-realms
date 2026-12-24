import 'dart:convert';
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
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
  });

  factory AppSettings.defaults() => const AppSettings(
        sfxEnabled: true,
        musicEnabled: true,
        ttsEnabled: true,
        persianHintsEnabled: true,
        localeCode: 'en',
      );

  final bool sfxEnabled;
  final bool musicEnabled;
  final bool ttsEnabled;
  final bool persianHintsEnabled;
  /// BCP-47 language code for the interface, e.g. 'en' or 'fa'.
  final String localeCode;

  Locale get locale => Locale(localeCode);

  AppSettings copyWith({
    bool? sfxEnabled,
    bool? musicEnabled,
    bool? ttsEnabled,
    bool? persianHintsEnabled,
    String? localeCode,
  }) {
    return AppSettings(
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      persianHintsEnabled: persianHintsEnabled ?? this.persianHintsEnabled,
      localeCode: localeCode ?? this.localeCode,
    );
  }

  Map<String, dynamic> toJson() => {
        'sfxEnabled': sfxEnabled,
        'musicEnabled': musicEnabled,
        'ttsEnabled': ttsEnabled,
        'persianHintsEnabled': persianHintsEnabled,
        'localeCode': localeCode,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        sfxEnabled: json['sfxEnabled'] as bool? ?? true,
        musicEnabled: json['musicEnabled'] as bool? ?? true,
        ttsEnabled: json['ttsEnabled'] as bool? ?? true,
        persianHintsEnabled: json['persianHintsEnabled'] as bool? ?? true,
        localeCode: json['localeCode'] as String? ?? 'en',
      );

  @override
  List<Object?> get props => [sfxEnabled, musicEnabled, ttsEnabled, persianHintsEnabled, localeCode];
}

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit({
    required StorageService storage,
    required AudioService audioService,
    required SpeechService speechService,
  })  : _storage = storage,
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
        settings = AppSettings.fromJson(json.decode(raw) as Map<String, dynamic>);
      } catch (_) {
        settings = AppSettings.defaults();
      }
    }
    emit(settings);
    _apply(settings);
  }

  Future<void> _persist() async {
    await _storage.writeString(AppConstants.kSettingsKey, json.encode(state.toJson()));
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
    final next = state.copyWith(persianHintsEnabled: !state.persianHintsEnabled);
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
}
