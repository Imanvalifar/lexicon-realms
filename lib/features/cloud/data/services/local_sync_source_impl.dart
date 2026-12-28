import 'dart:convert';

import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/domain/services/local_sync_source.dart';
import 'package:lexicon_realms/features/onboarding/domain/entities/onboarding_stage.dart';
import 'package:lexicon_realms/features/progression/data/models/player_profile_model.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/srs/data/models/review_card_model.dart';
import 'package:lexicon_realms/features/story_reader/data/datasources/local_story_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

final class LocalSyncSourceImpl implements LocalSyncSource {
  LocalSyncSourceImpl({
    required StorageService storage,
    required AppDatabase db,
    required LocalStoryDataSource storyLocal,
  })  : _storage = storage,
        _db = db,
        _storyLocal = storyLocal;

  final StorageService _storage;
  final AppDatabase _db;
  final LocalStoryDataSource _storyLocal;

  @override
  Future<Map<String, dynamic>> read(CloudDoc doc) {
    return switch (doc) {
      CloudDoc.profile => _readProfile(),
      CloudDoc.srs => _readSrs(),
      CloudDoc.settings => _readSettings(),
      CloudDoc.vocabulary => _readVocabulary(),
      CloudDoc.reader => _readReader(),
    };
  }

  @override
  Future<void> write(CloudDoc doc, Map<String, dynamic> payload) {
    return switch (doc) {
      CloudDoc.profile => _writeProfile(payload),
      CloudDoc.srs => _writeSrs(payload),
      CloudDoc.settings => _writeSettings(payload),
      CloudDoc.vocabulary => _writeVocabulary(payload),
      CloudDoc.reader => _writeReader(payload),
    };
  }

  Map<String, dynamic> _words(Map<String, dynamic> payload) {
    final words = payload['words'];
    return words is Map ? Map<String, dynamic>.from(words) : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> _readProfile() async {
    final raw = _storage.readString(AppConstants.kPlayerProfileKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        return PlayerProfileModel.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        ).toJson();
      } catch (_) {
        // Fall through to the initial profile.
      }
    }
    return PlayerProfileModel.fromEntity(PlayerProfile.initial()).toJson();
  }

  Future<void> _writeProfile(Map<String, dynamic> payload) async {
    final normalized = PlayerProfileModel.fromJson(payload).toJson();
    await _storage.writeString(
      AppConstants.kPlayerProfileKey,
      jsonEncode(normalized),
    );
  }

  Future<Map<String, dynamic>> _readSrs() async {
    final raw = _storage.readString(AppConstants.kSrsCardsKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, dynamic>{};
      final normalized = <String, dynamic>{};
      decoded.forEach((key, value) {
        if (value is Map) {
          normalized['$key'] = ReviewCardModel.fromJson(
            Map<String, dynamic>.from(value),
          ).toJson();
        }
      });
      return normalized;
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<void> _writeSrs(Map<String, dynamic> payload) async {
    final normalized = <String, dynamic>{};
    payload.forEach((key, value) {
      if (value is Map) {
        normalized[key] = ReviewCardModel.fromJson(
          Map<String, dynamic>.from(value),
        ).toJson();
      }
    });
    await _storage.writeString(AppConstants.kSrsCardsKey, jsonEncode(normalized));
  }

  Future<Map<String, dynamic>> _readSettings() async {
    final raw = _storage.readString(AppConstants.kSettingsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          return _normalizeSettings(Map<String, dynamic>.from(decoded));
        }
      } catch (_) {
        // Fall through to defaults.
      }
    }
    return _normalizeSettings(const <String, dynamic>{});
  }

  Future<void> _writeSettings(Map<String, dynamic> payload) async {
    await _storage.writeString(
      AppConstants.kSettingsKey,
      jsonEncode(_normalizeSettings(payload)),
    );
  }

  Map<String, dynamic> _normalizeSettings(Map<String, dynamic> raw) {
    bool flag(String key, bool fallback) =>
        raw[key] is bool ? raw[key] as bool : fallback;
    String text(String key, String fallback) =>
        raw[key] is String ? raw[key] as String : fallback;
    return {
      'sfxEnabled': flag('sfxEnabled', true),
      'musicEnabled': flag('musicEnabled', true),
      'ttsEnabled': flag('ttsEnabled', true),
      'persianHintsEnabled': flag('persianHintsEnabled', true),
      'localeCode': text('localeCode', 'en'),
      'worldMode': text('worldMode', 'adult'),
      'darkMode': flag('darkMode', true),
      'hasSelectedWorld': flag('hasSelectedWorld', false),
      'hasCompletedPlacement': flag('hasCompletedPlacement', false),
      'userCefrLevel': text('userCefrLevel', 'A1'),
      'hasCompletedOnboarding': flag(
        'hasCompletedOnboarding',
        flag('hasSelectedWorld', false) || flag('hasCompletedPlacement', false),
      ),
      'onboardingStep': raw['onboardingStep'] is num
          ? OnboardingStage.normalizeSavedStep(raw['onboardingStep'] as num)
          : 0,
      'nativeLanguageCode': raw['nativeLanguageCode'] is String
          ? raw['nativeLanguageCode'] as String
          : null,
      'learningLanguageCode': raw['learningLanguageCode'] is String
          ? raw['learningLanguageCode'] as String
          : null,
    };
  }

  Future<Map<String, dynamic>> _readVocabulary() async {
    final vocabRows = await _db.customSelect('SELECT * FROM player_vocabulary').get();
    final progressRows =
        await _db.customSelect('SELECT * FROM learning_progress').get();
    final words = <String, Map<String, dynamic>>{};

    Map<String, dynamic> ensure(String id) => words.putIfAbsent(
          id,
          () => {
            'saved': false,
            'favorite': false,
            'note': null,
            'createdAt': 0,
            'updatedAt': 0,
            'encounters': 0,
            'attempts': 0,
            'correct': 0,
            'incorrect': 0,
            'mastery': 0.0,
            'repetitions': 0,
            'intervalDays': 0,
            'easeFactor': 2.5,
            'lastPlayedAt': null,
            'lastCorrectAt': null,
            'reviewDueAt': null,
          },
        );

    for (final row in vocabRows) {
      final word = ensure(row.read<String>('word_id'));
      word['saved'] = row.read<int>('saved') != 0;
      word['favorite'] = row.read<int>('favorite') != 0;
      word['note'] = row.readNullable<String>('note');
      word['createdAt'] = row.read<int>('created_at');
      word['updatedAt'] = row.read<int>('updated_at');
    }
    for (final row in progressRows) {
      final word = ensure(row.read<String>('word_id'));
      word['encounters'] = row.read<int>('encounters');
      word['attempts'] = row.read<int>('attempts');
      word['correct'] = row.read<int>('correct_count');
      word['incorrect'] = row.read<int>('incorrect_count');
      word['mastery'] = row.read<double>('mastery');
      word['repetitions'] = row.read<int>('repetitions');
      word['intervalDays'] = row.read<int>('interval_days');
      word['easeFactor'] = row.read<double>('ease_factor');
      word['lastPlayedAt'] = row.readNullable<int>('last_played_at');
      word['lastCorrectAt'] = row.readNullable<int>('last_correct_at');
      word['reviewDueAt'] = row.readNullable<int>('review_due_at');
    }
    return {'words': words};
  }

  Future<void> _writeVocabulary(Map<String, dynamic> payload) async {
    final words = _words(payload);
    await _db.transaction(() async {
      for (final entry in words.entries) {
        final raw = entry.value;
        if (raw is! Map) continue;
        final word = Map<String, dynamic>.from(raw);
        int i(String key) => (word[key] as num?)?.toInt() ?? 0;
        int? ni(String key) => (word[key] as num?)?.toInt();
        double d(String key) => (word[key] as num?)?.toDouble() ?? 0;

        final hasVocabulary = word['saved'] == true ||
            word['favorite'] == true ||
            word['note'] != null ||
            i('createdAt') > 0 ||
            i('updatedAt') > 0;
        if (hasVocabulary) {
          await _db.customStatement(
            'INSERT INTO player_vocabulary (word_id, saved, favorite, note, created_at, updated_at) '
            'VALUES (?,?,?,?,?,?) '
            'ON CONFLICT(word_id) DO UPDATE SET saved=excluded.saved, favorite=excluded.favorite, '
            'note=excluded.note, created_at=excluded.created_at, updated_at=excluded.updated_at',
            [
              entry.key,
              word['saved'] == true ? 1 : 0,
              word['favorite'] == true ? 1 : 0,
              word['note'] as String?,
              i('createdAt'),
              i('updatedAt'),
            ],
          );
        }

        final hasProgress = i('encounters') > 0 ||
            i('attempts') > 0 ||
            i('correct') > 0 ||
            i('incorrect') > 0 ||
            d('mastery') > 0 ||
            i('repetitions') > 0 ||
            i('intervalDays') > 0 ||
            ni('lastPlayedAt') != null ||
            ni('lastCorrectAt') != null ||
            ni('reviewDueAt') != null;
        if (hasProgress) {
          await _db.customStatement(
            'INSERT INTO learning_progress (word_id, encounters, attempts, correct_count, incorrect_count, '
            'mastery, repetitions, interval_days, ease_factor, last_played_at, last_correct_at, review_due_at) '
            'VALUES (?,?,?,?,?,?,?,?,?,?,?,?) '
            'ON CONFLICT(word_id) DO UPDATE SET encounters=excluded.encounters, attempts=excluded.attempts, '
            'correct_count=excluded.correct_count, incorrect_count=excluded.incorrect_count, mastery=excluded.mastery, '
            'repetitions=excluded.repetitions, interval_days=excluded.interval_days, ease_factor=excluded.ease_factor, '
            'last_played_at=excluded.last_played_at, last_correct_at=excluded.last_correct_at, '
            'review_due_at=excluded.review_due_at',
            [
              entry.key,
              i('encounters'),
              i('attempts'),
              i('correct'),
              i('incorrect'),
              d('mastery'),
              i('repetitions'),
              i('intervalDays'),
              d('easeFactor') == 0 ? 2.5 : d('easeFactor'),
              ni('lastPlayedAt'),
              ni('lastCorrectAt'),
              ni('reviewDueAt'),
            ],
          );
        }
      }
    });
  }

  Future<Map<String, dynamic>> _readReader() async {
    await _storyLocal.ensureTables();
    final rows =
        await _db.customSelect('SELECT * FROM reader_word_knowledge').get();
    final words = <String, dynamic>{};
    for (final row in rows) {
      words[row.read<String>('lemma_id')] = {
        'lemma': row.read<String>('lemma_english'),
        'overrideStatus': row.readNullable<String>('override_status'),
        'firstEncounteredAt': row.read<int>('first_encountered_at'),
        'lastReviewedAt': row.readNullable<int>('last_reviewed_at'),
        'encounters': row.read<int>('encounters'),
        'correct': row.read<int>('correct_count'),
        'incorrect': row.read<int>('incorrect_count'),
        'updatedAt': row.read<int>('updated_at'),
      };
    }
    return {'words': words};
  }

  Future<void> _writeReader(Map<String, dynamic> payload) async {
    await _storyLocal.ensureTables();
    final words = _words(payload);
    await _db.transaction(() async {
      for (final entry in words.entries) {
        final raw = entry.value;
        if (raw is! Map) continue;
        final word = Map<String, dynamic>.from(raw);
        await _db.customStatement(
          'INSERT INTO reader_word_knowledge (lemma_id, lemma_english, override_status, first_encountered_at, '
          'last_reviewed_at, encounters, correct_count, incorrect_count, updated_at) VALUES (?,?,?,?,?,?,?,?,?) '
          'ON CONFLICT(lemma_id) DO UPDATE SET lemma_english=excluded.lemma_english, '
          'override_status=excluded.override_status, first_encountered_at=excluded.first_encountered_at, '
          'last_reviewed_at=excluded.last_reviewed_at, encounters=excluded.encounters, '
          'correct_count=excluded.correct_count, incorrect_count=excluded.incorrect_count, '
          'updated_at=excluded.updated_at',
          [
            entry.key,
            '${word['lemma'] ?? ''}',
            word['overrideStatus'] as String?,
            (word['firstEncounteredAt'] as num?)?.toInt() ?? 0,
            (word['lastReviewedAt'] as num?)?.toInt(),
            (word['encounters'] as num?)?.toInt() ?? 0,
            (word['correct'] as num?)?.toInt() ?? 0,
            (word['incorrect'] as num?)?.toInt() ?? 0,
            (word['updatedAt'] as num?)?.toInt() ?? 0,
          ],
        );
      }
    });
  }
}
