import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over persistent local key-value storage.
/// Inverting this dependency keeps domain & data layers testable without plugins.
abstract interface class StorageService {
  String? readString(String key);
  Future<void> writeString(String key, String value);
  bool containsKey(String key);
  Future<void> remove(String key);
}

final class SharedPreferencesStorageService implements StorageService {
  SharedPreferencesStorageService(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? readString(String key) => _prefs.getString(key);

  @override
  Future<void> writeString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  bool containsKey(String key) => _prefs.containsKey(key);

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}
