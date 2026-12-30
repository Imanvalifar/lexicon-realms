import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/data/repositories/cloud_auth_repository_impl.dart';
import 'package:lexicon_realms/features/cloud/data/repositories/cloud_sync_repository_impl.dart';
import 'package:lexicon_realms/features/cloud/data/services/sync_state_store.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/auth_identifier.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

import 'fakes.dart';

class TestEnv {
  TestEnv({
    required this.server,
    required this.api,
    required this.auth,
    required this.sync,
    required this.local,
    required this.stateStore,
    required this.session,
  });

  final FakeArianetServer server;
  final ArianetApiClient api;
  final CloudAuthRepositoryImpl auth;
  final CloudSyncRepositoryImpl sync;
  final FakeLocalSyncSource local;
  final SyncStateStore stateStore;
  final CloudSession session;

  String get userId => session.user.id;
}

Map<String, dynamic> profilePayload({
  String name = 'Hero',
  int totalXp = 500,
  int level = 3,
  Map<String, Map<String, int>> stages = const {},
  List<String> achievements = const [],
  List<String> words = const [],
}) {
  return {
    'name': name,
    'level': level,
    'xp': 0,
    'totalXp': totalXp,
    'coins': 150,
    'gems': 5,
    'streakDays': 0,
    'lastActiveDate': null,
    'longestStreak': 0,
    'totalCorrectAnswers': 0,
    'totalWrongAnswers': 0,
    'totalStagesCompleted': stages.length,
    'bossesDefeated': 0,
    'bestCombo': 0,
    'perfectStages': 0,
    'encounteredWordIds': words,
    'stageRecords': {
      for (final entry in stages.entries)
        entry.key: {
          'stageId': entry.key,
          'stars': entry.value['stars'] ?? 0,
          'bestScore': entry.value['bestScore'] ?? 0,
          'attempts': entry.value['attempts'] ?? 0,
          'completions': entry.value['completions'] ?? 0,
        },
    },
    'unlockedAchievementIds': achievements,
    'questDate': null,
    'dailyCorrect': 0,
    'dailyStages': 0,
    'dailyReviews': 0,
    'activeAdultCompanionId': 'knight_aldric',
    'activeChildCompanionId': 'animal_bear',
    'unlockedCompanionIds': ['knight_aldric', 'animal_bear'],
    'companionLevels': {'shared': 1},
    'ownedShopItemIds': <String>[],
    'equippedItemsByCompanion': <String, dynamic>{},
    'claimedDailyWordDate': null,
  };
}

Map<String, dynamic> srsCard({
  required String wordId,
  required String lastReviewed,
  int totalReviews = 1,
  int intervalDays = 1,
}) {
  return {
    'wordId': wordId,
    'repetitions': 1,
    'easeFactor': 2.5,
    'intervalDays': intervalDays,
    'dueDate': '2027-01-01T00:00:00.000',
    'lastReviewed': lastReviewed,
    'lapses': 0,
    'totalReviews': totalReviews,
    'totalCorrect': totalReviews,
  };
}

Future<TestEnv> buildEnv({
  FakeArianetServer? server,
  FakeLocalSyncSource? local,
  MemoryStorage? storage,
  InMemoryTokenStore? tokenStore,
}) async {
  final srv = server ?? FakeArianetServer();
  final api = clientFor(srv);
  final store = tokenStore ?? InMemoryTokenStore();
  final auth = CloudAuthRepositoryImpl(api: api, tokenStore: store);
  if (!srv.passwords.containsKey('user@test.com')) {
    await auth.signUp(identifier: AuthIdentifier.tryParse('user@test.com')!, password: 'secret1');
  }
  final signIn = await auth.signIn(identifier: AuthIdentifier.tryParse('user@test.com')!, password: 'secret1');
  final session = signIn.dataOrNull!;
  final localSource = local ?? FakeLocalSyncSource();
  final stateStore = SyncStateStore(storage ?? MemoryStorage());
  final sync = CloudSyncRepositoryImpl(
    api: api,
    local: localSource,
    stateStore: stateStore,
    auth: auth,
  );
  return TestEnv(
    server: srv,
    api: api,
    auth: auth,
    sync: sync,
    local: localSource,
    stateStore: stateStore,
    session: session,
  );
}

class _CreditDuringSync extends FakeLocalSyncSource {
  bool credited = false;

  @override
  Future<Map<String, dynamic>> read(CloudDoc doc) async {
    final snapshot = await super.read(doc);
    if (doc == CloudDoc.profile && !credited) {
      credited = true;
      seed(doc, {...snapshot, 'coins': 650});
    }
    return snapshot;
  }
}

void main() {
  test('a wallet-only change counts as progress before the first lesson', () async {
    final env = await buildEnv();
    final initial = await env.local.read(CloudDoc.profile);
    env.local.seed(CloudDoc.profile, {...initial, 'gems': 55});
    expect((await env.sync.hasLocalProgress()).dataOrNull, isTrue);
    expect((await env.sync.sync(env.session)).dataOrNull!.uploaded, [CloudDoc.profile]);
  });

  test('a cloud download cannot overwrite a credit made during sync', () async {
    final env = await buildEnv(local: _CreditDuringSync());
    env.server.seedDocument(
      env.userId,
      CloudDoc.profile,
      profilePayload(name: 'Cloud'),
      version: 1,
    );
    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isFalse);
    expect(env.local.documents[CloudDoc.profile]!['coins'], 650);
  });

  test('uploads guest progress on first sync and skips empty documents',
      () async {
    final env = await buildEnv();
    env.local.seed(
      CloudDoc.profile,
      profilePayload(
        stages: {
          's1': {'stars': 3},
        },
        words: ['w1'],
      ),
    );
    env.local.seed(CloudDoc.srs, {
      'w1': srsCard(wordId: 'w1', lastReviewed: '2026-12-20T00:00:00.000'),
    });

    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    final report = result.dataOrNull!;
    expect(report.uploaded, [CloudDoc.profile, CloudDoc.srs]);
    expect(report.downloaded, isEmpty);
    expect(report.merged, isEmpty);

    final docs = env.server.documents[env.userId]!;
    expect(docs.keys.toSet(), {'profile', 'srs'});
    expect(docs['profile']!['version'], 1);
    expect(env.local.writes, isEmpty);

    final state = env.stateStore.accountState(env.userId);
    expect(state.docs[CloudDoc.profile]!.version, 1);
    expect(state.docs[CloudDoc.srs]!.version, 1);
    expect(state.lastSyncAt, isNotNull);
  });

  test('second sync without changes performs no writes or downloads', () async {
    final env = await buildEnv();
    env.local.seed(CloudDoc.profile, profilePayload());
    await env.sync.sync(env.session);
    env.server.requests.clear();

    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.uploaded, isEmpty);
    expect(result.dataOrNull!.downloaded, isEmpty);
    expect(env.server.writeCount, 0);
    expect(env.local.writes, isEmpty);
  });

  test('fresh device downloads existing cloud progress', () async {
    final env = await buildEnv();
    final remoteProfile = profilePayload(name: 'Cloud Hero', totalXp: 800);
    env.server.seedDocument(env.userId, CloudDoc.profile, remoteProfile,
        version: 4);
    env.server.seedDocument(env.userId, CloudDoc.srs, {
      'w9': srsCard(wordId: 'w9', lastReviewed: '2026-12-22T00:00:00.000'),
    }, version: 2);

    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    final report = result.dataOrNull!;
    expect(report.downloaded, [CloudDoc.profile, CloudDoc.srs]);
    expect(report.uploaded, isEmpty);
    expect(env.server.writeCount, 0);
    expect(env.local.documents[CloudDoc.profile]!['name'], 'Cloud Hero');
    expect(
      (env.local.documents[CloudDoc.srs] as Map).containsKey('w9'),
      isTrue,
    );
    final state = env.stateStore.accountState(env.userId);
    expect(state.docs[CloudDoc.profile]!.version, 4);
  });

  test('merges conflicting local and cloud progress without losing data',
      () async {
    final env = await buildEnv();
    env.server.seedDocument(
      env.userId,
      CloudDoc.profile,
      profilePayload(
        name: 'Remote Hero',
        totalXp: 200,
        level: 2,
        stages: {
          's1': {'stars': 1, 'bestScore': 250},
          's2': {'stars': 3},
        },
        achievements: ['streak_3'],
        words: ['b', 'c'],
      ),
      version: 2,
    );
    env.local.seed(
      CloudDoc.profile,
      profilePayload(
        name: 'Local Hero',
        totalXp: 500,
        level: 3,
        stages: {
          's1': {'stars': 3, 'bestScore': 100},
        },
        achievements: ['first_words'],
        words: ['a', 'b'],
      ),
    );
    env.server.seedDocument(env.userId, CloudDoc.srs, {
      'w1': srsCard(
        wordId: 'w1',
        lastReviewed: '2026-12-25T00:00:00.000',
        totalReviews: 9,
      ),
    }, version: 1);
    env.local.seed(CloudDoc.srs, {
      'w1': srsCard(
        wordId: 'w1',
        lastReviewed: '2026-12-20T00:00:00.000',
        totalReviews: 2,
      ),
      'w2': srsCard(wordId: 'w2', lastReviewed: '2026-12-24T00:00:00.000'),
    });

    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    final report = result.dataOrNull!;
    expect(report.merged, [CloudDoc.profile, CloudDoc.srs]);
    expect(report.uploaded, isEmpty);

    final remoteProfile = env.server.documents[env.userId]!['profile']!;
    expect(remoteProfile['version'], 3);
    final merged = remoteProfile['payload'] as Map<String, dynamic>;
    expect(merged['totalXp'], 500);
    expect(merged['name'], 'Local Hero');
    expect((merged['unlockedAchievementIds'] as List).toSet(),
        {'first_words', 'streak_3'});
    expect((merged['encounteredWordIds'] as List).toSet(), {'a', 'b', 'c'});
    final stages = merged['stageRecords'] as Map<String, dynamic>;
    expect((stages['s1'] as Map)['stars'], 3);
    expect((stages['s1'] as Map)['bestScore'], 250);
    expect(stages.containsKey('s2'), isTrue);

    final localProfile = env.local.documents[CloudDoc.profile]!;
    expect(localProfile['totalXp'], 500);
    expect((localProfile['unlockedAchievementIds'] as List).toSet(),
        {'first_words', 'streak_3'});

    final mergedSrs = env.local.documents[CloudDoc.srs] as Map;
    expect(mergedSrs.keys.toSet(), {'w1', 'w2'});
    expect((mergedSrs['w1'] as Map)['totalReviews'], 9);
    expect(env.stateStore.accountState(env.userId).docs[CloudDoc.profile]!.version,
        3);
  });

  test('local change pushes only the changed document', () async {
    final env = await buildEnv();
    env.local.seed(CloudDoc.profile, profilePayload());
    env.local.seed(CloudDoc.srs, {
      'w1': srsCard(wordId: 'w1', lastReviewed: '2026-12-20T00:00:00.000'),
    });
    await env.sync.sync(env.session);
    env.server.requests.clear();

    env.local.seed(CloudDoc.profile, profilePayload(totalXp: 650));
    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.uploaded, [CloudDoc.profile]);
    expect(env.server.writeCount, 1);
    expect(env.server.documents[env.userId]!['profile']!['version'], 2);
    expect(env.server.documents[env.userId]!['srs']!['version'], 1);
    expect(
      (env.server.documents[env.userId]!['profile']!['payload']
          as Map)['totalXp'],
      650,
    );
  });

  test('remote change after sync is downloaded and applied locally', () async {
    final env = await buildEnv();
    env.local.seed(CloudDoc.profile, profilePayload());
    await env.sync.sync(env.session);

    env.server.seedDocument(
      env.userId,
      CloudDoc.profile,
      profilePayload(name: 'Other Device', totalXp: 900),
      version: 2,
    );
    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.downloaded, [CloudDoc.profile]);
    expect(env.server.writeCount, 1);
    expect(env.local.documents[CloudDoc.profile]!['name'], 'Other Device');
    expect(
      env.stateStore.accountState(env.userId).docs[CloudDoc.profile]!.version,
      2,
    );
  });

  test('both sides changed: merges and retries on optimistic concurrency conflict',
      () async {
    final env = await buildEnv();
    env.local.seed(CloudDoc.profile, profilePayload(totalXp: 100, level: 1));
    await env.sync.sync(env.session);

    env.local.seed(
      CloudDoc.profile,
      profilePayload(
        totalXp: 900,
        level: 5,
        achievements: ['local_achievement'],
      ),
    );
    env.server.seedDocument(
      env.userId,
      CloudDoc.profile,
      profilePayload(
        totalXp: 300,
        level: 2,
        achievements: ['remote_achievement'],
        words: ['remote_word'],
      ),
      version: 2,
    );
    env.server.conflictOnNextPatch = 1;

    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    final report = result.dataOrNull!;
    expect(report.merged, contains(CloudDoc.profile));

    final remoteProfile = env.server.documents[env.userId]!['profile']!;
    final merged = remoteProfile['payload'] as Map<String, dynamic>;
    expect(merged['totalXp'], 900);
    expect((merged['unlockedAchievementIds'] as List).toSet(),
        {'local_achievement', 'remote_achievement'});
    expect((merged['encounteredWordIds'] as List), contains('remote_word'));
    expect(remoteProfile['version'], 4);
    expect(env.local.documents[CloudDoc.profile]!['totalXp'], 900);
  });

  test('network failure keeps local data and a later retry completes cleanly',
      () async {
    final env = await buildEnv();
    env.local.seed(CloudDoc.profile, profilePayload());
    env.local.seed(CloudDoc.srs, {
      'w1': srsCard(wordId: 'w1', lastReviewed: '2026-12-20T00:00:00.000'),
    });
    final before = env.local.documents[CloudDoc.profile];

    env.server.offline = true;
    final failed = await env.sync.sync(env.session);
    expect(failed.isSuccess, isFalse);
    expect(failed.failureOrNull, isA<CloudNetworkFailure>());
    expect(env.local.documents[CloudDoc.profile], before);
    expect(env.stateStore.accountState(env.userId).docs, isEmpty);
    expect(env.stateStore.accountState(env.userId).lastSyncAt, isNull);

    env.server.offline = false;
    final retried = await env.sync.sync(env.session);
    expect(retried.isSuccess, isTrue);
    expect(retried.dataOrNull!.uploaded, [CloudDoc.profile, CloudDoc.srs]);
    expect(env.server.documents[env.userId]!.keys.toSet(), {'profile', 'srs'});

    env.server.requests.clear();
    final again = await env.sync.sync(env.session);
    expect(again.dataOrNull!.uploaded, isEmpty);
    expect(env.server.writeCount, 0);
  });

  test('interrupted sync resumes from the last successful document', () async {
    final env = await buildEnv();
    env.local.seed(CloudDoc.profile, profilePayload());
    env.local.seed(CloudDoc.srs, {
      'w1': srsCard(wordId: 'w1', lastReviewed: '2026-12-20T00:00:00.000'),
    });
    env.local.seed(CloudDoc.vocabulary, {
      'words': {
        'w1': {
          'saved': true,
          'favorite': false,
          'note': null,
          'createdAt': 10,
          'updatedAt': 10,
          'encounters': 1,
          'attempts': 1,
          'correct': 1,
          'incorrect': 0,
          'mastery': 0.2,
          'repetitions': 1,
          'intervalDays': 1,
          'easeFactor': 2.5,
          'lastPlayedAt': 10,
          'lastCorrectAt': 10,
          'reviewDueAt': 100,
        },
      },
    });
    env.server.failWritesAfter = 1;

    final interrupted = await env.sync.sync(env.session);
    expect(interrupted.isSuccess, isFalse);
    expect(env.stateStore.accountState(env.userId).docs.keys, [CloudDoc.profile]);
    expect(env.server.documents[env.userId]!.keys, ['profile']);

    env.server.failWritesAfter = -1;
    env.server.requests.clear();
    final resumed = await env.sync.sync(env.session);
    expect(resumed.isSuccess, isTrue);
    expect(resumed.dataOrNull!.uploaded, [CloudDoc.srs, CloudDoc.vocabulary]);
    expect(env.server.documents[env.userId]!.keys.toSet(),
        {'profile', 'srs', 'vocabulary'});
    expect(env.server.documents[env.userId]!['profile']!['version'], 1);
  });

  test('identical local and remote documents are adopted without writing',
      () async {
    final env = await buildEnv();
    final payload = profilePayload(totalXp: 400);
    env.local.seed(CloudDoc.profile, payload);
    env.server.seedDocument(env.userId, CloudDoc.profile, payload, version: 3);

    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.uploaded, isEmpty);
    expect(result.dataOrNull!.merged, isEmpty);
    expect(env.server.writeCount, 0);
    expect(
      env.stateStore.accountState(env.userId).docs[CloudDoc.profile]!.version,
      3,
    );
  });

  test('expired access token is refreshed once and the sync retried', () async {
    final env = await buildEnv();
    env.local.seed(CloudDoc.profile, profilePayload());
    final oldToken = env.session.accessToken;
    env.server.expiredTokens.add(oldToken);

    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.uploaded, [CloudDoc.profile]);
    expect(env.auth.currentSession!.accessToken, isNot(oldToken));
  });

  test('preferRemote overwrites a conflicting local document on first sync',
      () async {
    final env = await buildEnv();
    env.server.seedDocument(
      env.userId,
      CloudDoc.profile,
      profilePayload(name: 'Cloud', totalXp: 300),
      version: 1,
    );
    env.local.seed(CloudDoc.profile, profilePayload(name: 'Local', totalXp: 900));

    final result = await env.sync.sync(
      env.session,
      policy: FirstSyncPolicy.preferRemote,
    );
    expect(result.isSuccess, isTrue);
    expect(result.dataOrNull!.downloaded, [CloudDoc.profile]);
    expect(env.server.writeCount, 0);
    expect(env.local.documents[CloudDoc.profile]!['name'], 'Cloud');
  });

  test('hasLocalProgress and hasRemoteProgress reflect real data', () async {
    final env = await buildEnv();
    expect((await env.sync.hasLocalProgress()).dataOrNull, isFalse);
    expect((await env.sync.hasRemoteProgress(env.session)).dataOrNull, isFalse);

    env.local.seed(CloudDoc.profile, profilePayload());
    expect((await env.sync.hasLocalProgress()).dataOrNull, isTrue);

    await env.sync.sync(env.session);
    expect((await env.sync.hasRemoteProgress(env.session)).dataOrNull, isTrue);
  });

  test('sync fails gracefully when the cloud is unreachable', () async {
    final env = await buildEnv();
    env.server.offline = true;
    final result = await env.sync.sync(env.session);
    expect(result.isSuccess, isFalse);
    expect(result.failureOrNull, isA<CloudNetworkFailure>());
  });
}
