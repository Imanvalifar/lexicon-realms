import 'dart:convert';

import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';

import '../../domain/entities/player_profile.dart';
import '../../domain/repositories/progression_repository.dart';
import '../models/player_profile_model.dart';

final class ProgressionRepositoryImpl implements ProgressionRepository {
  ProgressionRepositoryImpl(this._storage);

  final StorageService _storage;

  @override
  Future<Result<PlayerProfile>> loadProfile() async {
    try {
      final raw = _storage.readString(AppConstants.kPlayerProfileKey);
      if (raw == null || raw.isEmpty) return Success(PlayerProfile.initial());
      final jsonMap = json.decode(raw) as Map<String, dynamic>;
      return Success(PlayerProfileModel.fromJson(jsonMap));
    } catch (e) {
      return ErrorResult(StorageFailure('Failed to load profile: $e'));
    }
  }

  @override
  Future<Result<void>> saveProfile(PlayerProfile profile) async {
    try {
      final jsonStr = json.encode(PlayerProfileModel.fromEntity(profile).toJson());
      await _storage.writeString(AppConstants.kPlayerProfileKey, jsonStr);
      return const Success(null);
    } catch (e) {
      return ErrorResult(StorageFailure('Failed to save profile: $e'));
    }
  }
}
