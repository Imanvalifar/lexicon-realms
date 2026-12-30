import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/storage_service.dart';
import '../../../../core/services/tts/voice_provider.dart';
import '../../domain/reader_preferences.dart';

class ReaderPreferencesCubit extends Cubit<ReaderPreferences> {
  ReaderPreferencesCubit(this._storage) : super(_load(_storage));
  final StorageService _storage;
  static const key = 'library.preferences.v1';
  Future<void> _writes = Future.value();

  static ReaderPreferences _load(StorageService storage) {
    try {
      final raw = storage.readString(key);
      if (raw != null) {
        return ReaderPreferences.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      }
    } catch (_) {}
    return const ReaderPreferences();
  }

  Future<void> setVoice(VoiceLanguage lang, VoiceStyle style) => update(
    lang == VoiceLanguage.english
        ? state.copyWith(english: style)
        : state.copyWith(persian: style),
  );

  Future<void> update(ReaderPreferences prefs) {
    emit(prefs);
    final pending = _writes.then(
      (_) => _storage.writeString(key, jsonEncode(prefs.toJson())),
    );
    _writes = pending.catchError((Object _) {});
    return pending;
  }
}
