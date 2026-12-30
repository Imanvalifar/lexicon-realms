import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

import '../../domain/entities/player_profile.dart';
import '../models/player_profile_model.dart';

/// Mobile saves that require durable acknowledgement use the existing
/// app-owned SQLite tables. Old preferences remain readable until first save.
/// Receipt fingerprints never enter the profile or its cloud document.
final class WalletStorage implements StorageService {
  WalletStorage._(this._legacy, this._db, this._values);

  final StorageService _legacy;
  final AppDatabase _db;
  final Map<String, String?> _values;
  static const _profile = AppConstants.kPlayerProfileKey;

  static Future<WalletStorage> open(
    StorageService legacy,
    AppDatabase db,
    String billingKey,
  ) async {
    final values = <String, String?>{};
    for (final key in [_profile, billingKey]) {
      values[key] = await db.readAppMeta(key) ?? legacy.readString(key);
    }
    return WalletStorage._(legacy, db, values);
  }

  @override
  String? readString(String key) =>
      _values.containsKey(key) ? _values[key] : _legacy.readString(key);

  @override
  bool containsKey(String key) => _values.containsKey(key)
      ? _values[key] != null
      : _legacy.containsKey(key);

  @override
  Future<void> remove(String key) async {
    if (!_values.containsKey(key)) return _legacy.remove(key);
    // Persist an empty tombstone so a legacy preference cannot reappear.
    await writeString(key, '');
  }

  @override
  Future<void> writeString(String key, String value) async {
    if (!_values.containsKey(key)) return _legacy.writeString(key, value);
    final expected = _values[key];
    await _db.transaction(() async {
      await _checkVersion(key, expected);
      await _db.writeAppMeta(key, value);
    });
    _values[key] = value;
  }

  Future<void> _checkVersion(String key, String? expected) async {
    final current = await _db.readAppMeta(key) ?? _legacy.readString(key);
    if (expected != current) throw StateError('Concurrent save');
  }

  /// Called inside the progression event queue. A lost acknowledgement and
  /// process death are indistinguishable: either both writes exist or neither.
  Future<bool> commitCredit(String transaction, PlayerProfile updated) async {
    final marker = 'wallet.credit.${sha256.convert(utf8.encode(transaction))}';
    final expected = _values[_profile];
    final encoded = jsonEncode(PlayerProfileModel.fromEntity(updated).toJson());
    final applied = await _db.transaction(() async {
      if (await _db.readAppMeta(marker) != null) return false;
      await _checkVersion(_profile, expected);
      await _db.writeAppMeta(_profile, encoded);
      await _db.writeAppMeta(marker, '1');
      return true;
    });
    if (applied) _values[_profile] = encoded;
    return applied;
  }
}
