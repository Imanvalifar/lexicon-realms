import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/onboarding/domain/entities/onboarding_stage.dart';
import 'package:lexicon_realms/features/progression/data/models/player_profile_model.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/srs/data/models/review_card_model.dart';
import 'package:lexicon_realms/features/srs/domain/entities/review_card.dart';

final class SyncMerger {
  const SyncMerger();

  Map<String, dynamic> merge(
    CloudDoc doc,
    Map<String, dynamic> local,
    Map<String, dynamic> remote,
  ) {
    return switch (doc) {
      CloudDoc.profile => mergeProfile(local, remote),
      CloudDoc.srs => mergeSrs(local, remote),
      CloudDoc.vocabulary => mergeVocabulary(local, remote),
      CloudDoc.reader => mergeReader(local, remote),
      CloudDoc.settings => mergeSettings(local, remote),
    };
  }

  Map<String, dynamic> mergeProfile(
    Map<String, dynamic> local,
    Map<String, dynamic> remote,
  ) {
    final a = PlayerProfileModel.fromJson(local);
    final b = PlayerProfileModel.fromJson(remote);
    final localBase = _profileScore(a) >= _profileScore(b);
    final base = localBase ? a : b;
    final other = localBase ? b : a;

    final stageRecords = <String, StageRecordModel>{};
    for (final source in [a.stageRecords, b.stageRecords]) {
      for (final entry in source.entries) {
        final existing = stageRecords[entry.key];
        final next = entry.value;
        stageRecords[entry.key] = StageRecordModel(
          stageId: entry.key,
          stars: existing == null ? next.stars : _max(existing.stars, next.stars),
          bestScore: existing == null
              ? next.bestScore
              : _max(existing.bestScore, next.bestScore),
          attempts: existing == null
              ? next.attempts
              : _max(existing.attempts, next.attempts),
          completions: existing == null
              ? next.completions
              : _max(existing.completions, next.completions),
        );
      }
    }

    final companionLevels = <String, int>{};
    for (final source in [a.companionLevels, b.companionLevels]) {
      for (final entry in source.entries) {
        companionLevels[entry.key] =
            _max(companionLevels[entry.key] ?? 0, entry.value);
      }
    }

    final merged = base.copyWith(
      name: base.name == PlayerProfile.defaultName ? other.name : base.name,
      totalCorrectAnswers: _max(a.totalCorrectAnswers, b.totalCorrectAnswers),
      totalWrongAnswers: _max(a.totalWrongAnswers, b.totalWrongAnswers),
      totalStagesCompleted: _max(a.totalStagesCompleted, b.totalStagesCompleted),
      bossesDefeated: _max(a.bossesDefeated, b.bossesDefeated),
      bestCombo: _max(a.bestCombo, b.bestCombo),
      perfectStages: _max(a.perfectStages, b.perfectStages),
      encounteredWordIds: {...a.encounteredWordIds, ...b.encounteredWordIds},
      stageRecords: stageRecords,
      unlockedAchievementIds: {
        ...a.unlockedAchievementIds,
        ...b.unlockedAchievementIds,
      },
      unlockedCompanionIds: {
        ...a.unlockedCompanionIds,
        ...b.unlockedCompanionIds,
      },
      companionLevels: companionLevels,
      ownedShopItemIds: {...a.ownedShopItemIds, ...b.ownedShopItemIds},
    );
    return PlayerProfileModel.fromEntity(merged).toJson();
  }

  int _profileScore(PlayerProfileModel profile) =>
      profile.totalXp * 1000 + profile.level;

  Map<String, dynamic> mergeSrs(
    Map<String, dynamic> local,
    Map<String, dynamic> remote,
  ) {
    final result = <String, dynamic>{};
    final keys = {...local.keys, ...remote.keys};
    for (final key in keys) {
      final a = _card(local[key]);
      final b = _card(remote[key]);
      final chosen = _pickCard(a, b);
      if (chosen != null) {
        result[key] = ReviewCardModel.fromEntity(chosen).toJson();
      }
    }
    return result;
  }

  ReviewCardModel? _card(Object? raw) {
    if (raw is! Map) return null;
    try {
      return ReviewCardModel.fromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  ReviewCard? _pickCard(ReviewCardModel? a, ReviewCardModel? b) {
    if (a == null) return b;
    if (b == null) return a;
    final aTime = a.lastReviewed?.millisecondsSinceEpoch ?? -1;
    final bTime = b.lastReviewed?.millisecondsSinceEpoch ?? -1;
    if (aTime != bTime) return aTime > bTime ? a : b;
    if (a.totalReviews != b.totalReviews) {
      return a.totalReviews > b.totalReviews ? a : b;
    }
    return a;
  }

  Map<String, dynamic> mergeVocabulary(
    Map<String, dynamic> local,
    Map<String, dynamic> remote,
  ) {
    final localWords = _map(local['words']) ?? const <String, dynamic>{};
    final remoteWords = _map(remote['words']) ?? const <String, dynamic>{};
    final merged = <String, dynamic>{};
    for (final id in {...localWords.keys, ...remoteWords.keys}) {
      final a = _map(localWords[id]);
      final b = _map(remoteWords[id]);
      if (a == null) {
        merged[id] = b;
        continue;
      }
      if (b == null) {
        merged[id] = a;
        continue;
      }
      final aUpdated = _int(a['updatedAt']);
      final bUpdated = _int(b['updatedAt']);
      final noteSide = aUpdated >= bUpdated ? a : b;
      final aPlayed = _nullableInt(a['lastPlayedAt']) ?? -1;
      final bPlayed = _nullableInt(b['lastPlayedAt']) ?? -1;
      final srsSide = aPlayed > bPlayed
          ? a
          : (bPlayed > aPlayed
              ? b
              : (_int(a['attempts']) >= _int(b['attempts']) ? a : b));
      final aCreated = _nullableInt(a['createdAt']);
      final bCreated = _nullableInt(b['createdAt']);
      final createdAt = aCreated == null
          ? bCreated
          : (bCreated == null ? aCreated : _min(aCreated, bCreated));
      merged[id] = {
        'saved': a['saved'] == true || b['saved'] == true,
        'favorite': a['favorite'] == true || b['favorite'] == true,
        'note': noteSide['note'],
        'createdAt': createdAt ?? 0,
        'updatedAt': _max(aUpdated, bUpdated),
        'encounters': _max(_int(a['encounters']), _int(b['encounters'])),
        'attempts': _max(_int(a['attempts']), _int(b['attempts'])),
        'correct': _max(_int(a['correct']), _int(b['correct'])),
        'incorrect': _max(_int(a['incorrect']), _int(b['incorrect'])),
        'mastery': _maxDouble(_double(a['mastery']), _double(b['mastery'])),
        'repetitions': _int(srsSide['repetitions']),
        'intervalDays': _int(srsSide['intervalDays']),
        'easeFactor': _double(srsSide['easeFactor']),
        'lastPlayedAt': srsSide['lastPlayedAt'],
        'lastCorrectAt': srsSide['lastCorrectAt'],
        'reviewDueAt': srsSide['reviewDueAt'],
      };
    }
    return {'words': merged};
  }

  Map<String, dynamic> mergeReader(
    Map<String, dynamic> local,
    Map<String, dynamic> remote,
  ) {
    final localWords = _map(local['words']) ?? const <String, dynamic>{};
    final remoteWords = _map(remote['words']) ?? const <String, dynamic>{};
    final merged = <String, dynamic>{};
    for (final id in {...localWords.keys, ...remoteWords.keys}) {
      final a = _map(localWords[id]);
      final b = _map(remoteWords[id]);
      if (a == null) {
        merged[id] = b;
        continue;
      }
      if (b == null) {
        merged[id] = a;
        continue;
      }
      final aUpdated = _int(a['updatedAt']);
      final bUpdated = _int(b['updatedAt']);
      final base = aUpdated >= bUpdated ? a : b;
      final other = identical(base, a) ? b : a;
      final baseLemma = '${base['lemma'] ?? ''}';
      final otherLemma = '${other['lemma'] ?? ''}';
      final aFirst = _nullableInt(a['firstEncounteredAt']);
      final bFirst = _nullableInt(b['firstEncounteredAt']);
      final firstEncounteredAt = aFirst == null
          ? bFirst
          : (bFirst == null ? aFirst : _min(aFirst, bFirst));
      merged[id] = {
        'lemma': baseLemma.isNotEmpty ? baseLemma : otherLemma,
        'overrideStatus': base['overrideStatus'],
        'firstEncounteredAt': firstEncounteredAt ?? 0,
        'lastReviewedAt': _maxNullable(
          _nullableInt(a['lastReviewedAt']),
          _nullableInt(b['lastReviewedAt']),
        ),
        'encounters': _max(_int(a['encounters']), _int(b['encounters'])),
        'correct': _max(_int(a['correct']), _int(b['correct'])),
        'incorrect': _max(_int(a['incorrect']), _int(b['incorrect'])),
        'updatedAt': _max(aUpdated, bUpdated),
      };
    }
    return {'words': merged};
  }

  Map<String, dynamic> mergeSettings(
    Map<String, dynamic> local,
    Map<String, dynamic> remote,
  ) {
    bool flag(Map<String, dynamic> map, String key, bool fallback) =>
        map[key] is bool ? map[key] as bool : fallback;

    final localSelected = flag(local, 'hasSelectedWorld', false);
    final remoteSelected = flag(remote, 'hasSelectedWorld', false);
    final localPlaced = flag(local, 'hasCompletedPlacement', false);
    final remotePlaced = flag(remote, 'hasCompletedPlacement', false);
    final preferences = localSelected ? local : remote;
    final localLevel = '${local['userCefrLevel'] ?? 'A1'}';
    final remoteLevel = '${remote['userCefrLevel'] ?? 'A1'}';
    final level = localLevel != 'A1'
        ? localLevel
        : (remoteLevel != 'A1' ? remoteLevel : localLevel);
    final localOnboarded = flag(
      local,
      'hasCompletedOnboarding',
      localSelected || localPlaced,
    );
    final remoteOnboarded = flag(
      remote,
      'hasCompletedOnboarding',
      remoteSelected || remotePlaced,
    );
    final onboarded = localOnboarded || remoteOnboarded;
    int step(Map<String, dynamic> map) {
      final value = map['onboardingStep'];
      return OnboardingStage.normalizeSavedStep(value is num ? value : null);
    }
    String? optionalText(Map<String, dynamic> map, String key) =>
        map[key] is String ? map[key] as String : null;
    final localStep = step(local);
    final remoteStep = step(remote);

    return {
      'sfxEnabled': flag(preferences, 'sfxEnabled', true),
      'musicEnabled': flag(preferences, 'musicEnabled', true),
      'ttsEnabled': flag(preferences, 'ttsEnabled', true),
      'persianHintsEnabled': flag(preferences, 'persianHintsEnabled', true),
      'localeCode': '${preferences['localeCode'] ?? 'en'}',
      'worldMode': '${preferences['worldMode'] ?? 'adult'}',
      'darkMode': flag(preferences, 'darkMode', true),
      'hasSelectedWorld': localSelected || remoteSelected,
      'hasCompletedPlacement': localPlaced || remotePlaced,
      'userCefrLevel': level,
      'hasCompletedOnboarding': onboarded,
      'onboardingStep': onboarded
          ? OnboardingStage.completedStep
          : (localStep > remoteStep ? localStep : remoteStep),
      'nativeLanguageCode': optionalText(preferences, 'nativeLanguageCode'),
      'learningLanguageCode': optionalText(preferences, 'learningLanguageCode'),
    };
  }

  Map<String, dynamic>? _map(Object? raw) {
    if (raw is! Map) return null;
    return Map<String, dynamic>.from(raw);
  }

  int _int(Object? value) => value is num ? value.toInt() : 0;

  int? _nullableInt(Object? value) => value is num ? value.toInt() : null;

  double _double(Object? value) => value is num ? value.toDouble() : 0;

  int _max(int a, int b) => a > b ? a : b;

  int _min(int a, int b) => a < b ? a : b;

  double _maxDouble(double a, double b) => a > b ? a : b;

  int? _maxNullable(int? a, int? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a > b ? a : b;
  }
}
