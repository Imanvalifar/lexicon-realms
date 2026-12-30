import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lexicon_realms/core/error/failures.dart';
import 'package:lexicon_realms/core/result/result.dart';
import 'package:lexicon_realms/features/cloud/data/datasources/arianet_api_client.dart';
import 'package:lexicon_realms/features/cloud/data/services/sync_merger.dart';
import 'package:lexicon_realms/features/cloud/data/services/sync_state_store.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_auth_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/repositories/cloud_sync_repository.dart';
import 'package:lexicon_realms/features/cloud/domain/services/local_sync_source.dart';
import 'package:lexicon_realms/features/progression/data/models/player_profile_model.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';

final class CloudSyncRepositoryImpl implements CloudSyncRepository {
  CloudSyncRepositoryImpl({
    required ArianetApiClient api,
    required LocalSyncSource local,
    required SyncStateStore stateStore,
    required CloudAuthRepository auth,
    SyncMerger merger = const SyncMerger(),
    DateTime Function()? clock,
  })  : _api = api,
        _local = local,
        _stateStore = stateStore,
        _auth = auth,
        _merger = merger,
        _clock = clock ?? DateTime.now;

  static const int _maxConflictAttempts = 3;

  final ArianetApiClient _api;
  final LocalSyncSource _local;
  final SyncStateStore _stateStore;
  final CloudAuthRepository _auth;
  final SyncMerger _merger;
  final DateTime Function() _clock;

  @override
  Future<Result<bool>> hasLocalProgress() async {
    try {
      for (final doc in CloudDoc.values) {
        final payload = await _local.read(doc);
        if (_payloadHasProgress(doc, payload)) return const Success(true);
      }
      return const Success(false);
    } catch (e) {
      return ErrorResult(CloudSyncFailure('Could not inspect local progress: $e'));
    }
  }

  @override
  Future<Result<bool>> hasRemoteProgress(CloudSession session) async {
    try {
      final hasProgress = await _runWithSession(session, (active) async {
        final documents = await _api.fetchDocuments(
          accessToken: active.accessToken,
          userId: active.user.id,
        );
        return documents.any((doc) => _payloadHasProgress(doc.doc, doc.payload));
      });
      return Success(hasProgress);
    } on CloudFailure catch (failure) {
      return ErrorResult(failure);
    } catch (e) {
      return ErrorResult(CloudSyncFailure('Could not inspect cloud progress: $e'));
    }
  }

  @override
  Future<Result<SyncReport>> sync(
    CloudSession session, {
    FirstSyncPolicy policy = FirstSyncPolicy.merge,
  }) async {
    try {
      final report =
          await _runWithSession(session, (active) => _sync(active, policy));
      return Success(report);
    } on CloudFailure catch (failure) {
      return ErrorResult(failure);
    } catch (e) {
      return ErrorResult(CloudSyncFailure('Sync failed: $e'));
    }
  }

  Future<T> _runWithSession<T>(
    CloudSession session,
    Future<T> Function(CloudSession active) action,
  ) async {
    try {
      return await action(session);
    } on CloudApiException catch (e) {
      final failure = e.failure;
      if (failure is CloudAuthFailure &&
          (failure.code == 'unauthorized' || failure.code == 'session_expired')) {
        final refreshed = await _auth.refreshSession();
        if (refreshed case Success(:final data)) {
          try {
            return await action(data);
          } on CloudApiException catch (retryError) {
            throw _toFailure(retryError.failure);
          }
        }
        throw _toFailure(failure);
      }
      throw _toFailure(failure);
    } on CloudFailure catch (failure) {
      throw _toFailure(failure);
    } catch (e) {
      throw CloudSyncFailure('Sync failed: $e');
    }
  }

  CloudFailure _toFailure(CloudFailure failure) => failure;

  Future<SyncReport> _sync(CloudSession session, FirstSyncPolicy policy) async {
    final userId = session.user.id;
    final token = session.accessToken;
    final clientId = await _stateStore.clientId();
    final remoteList = await _api.fetchDocuments(accessToken: token, userId: userId);
    final remoteByDoc = <CloudDoc, CloudDocument>{
      for (final doc in remoteList) doc.doc: doc,
    };

    final uploaded = <CloudDoc>[];
    final downloaded = <CloudDoc>[];
    final merged = <CloudDoc>[];

    for (final doc in CloudDoc.values) {
      await _syncDocument(
        session: session,
        doc: doc,
        remote: remoteByDoc[doc],
        policy: policy,
        clientId: clientId,
        uploaded: uploaded,
        downloaded: downloaded,
        merged: merged,
      );
    }

    final syncedAt = _clock();
    await _stateStore.setLastSyncAt(userId, syncedAt);
    return SyncReport(
      uploaded: List.unmodifiable(uploaded),
      downloaded: List.unmodifiable(downloaded),
      merged: List.unmodifiable(merged),
      syncedAt: syncedAt,
    );
  }

  Future<void> _syncDocument({
    required CloudSession session,
    required CloudDoc doc,
    required CloudDocument? remote,
    required FirstSyncPolicy policy,
    required String clientId,
    required List<CloudDoc> uploaded,
    required List<CloudDoc> downloaded,
    required List<CloudDoc> merged,
  }) async {
    final userId = session.user.id;
    final token = session.accessToken;
    final localPayload = await _local.read(doc);
    final localHash = _hash(localPayload);
    final localHasProgress = _payloadHasProgress(doc, localPayload);
    final known = _stateStore.accountState(userId).docs[doc];
    var currentRemote = remote;

    for (var attempt = 0; attempt < _maxConflictAttempts; attempt++) {
      if (currentRemote == null) {
        if (!localHasProgress) return;
        try {
          final inserted = await _api.insertDocument(
            accessToken: token,
            userId: userId,
            doc: doc,
            payload: localPayload,
            clientId: clientId,
          );
          await _stateStore.saveDocState(
            userId,
            doc,
            version: inserted.version,
            hash: localHash,
          );
          uploaded.add(doc);
          return;
        } on CloudApiException catch (e) {
          if (e.failure.code == 'conflict') {
            currentRemote = await _api.fetchDocument(
              accessToken: token,
              userId: userId,
              doc: doc,
            );
            if (currentRemote != null) continue;
          }
          rethrow;
        }
      }

      final remote = currentRemote;
      final remoteHash = _hash(remote.payload);

      if (known == null) {
        if (!localHasProgress) {
          await _applyRemote(userId, doc, remote, downloaded, localPayload);
          return;
        }
        if (remoteHash == localHash) {
          await _stateStore.saveDocState(
            userId,
            doc,
            version: remote.version,
            hash: localHash,
          );
          return;
        }
        if (policy == FirstSyncPolicy.preferRemote) {
          await _applyRemote(userId, doc, remote, downloaded, localPayload);
          return;
        }
        if (policy == FirstSyncPolicy.preferLocal) {
          final updated = await _pushLocal(
            token: token,
            userId: userId,
            doc: doc,
            payload: localPayload,
            expectedVersion: remote.version,
            clientId: clientId,
          );
          if (updated != null) {
            await _stateStore.saveDocState(
              userId,
              doc,
              version: updated.version,
              hash: localHash,
            );
            uploaded.add(doc);
            return;
          }
          currentRemote = await _fetchOrNull(token, userId, doc);
          if (currentRemote == null) continue;
          continue;
        }
        final resolved = await _mergeAndPush(
          token: token,
          userId: userId,
          doc: doc,
          localPayload: localPayload,
          remote: remote,
          clientId: clientId,
          downloaded: downloaded,
          merged: merged,
        );
        if (resolved) return;
        currentRemote = await _fetchOrNull(token, userId, doc);
        if (currentRemote == null) continue;
        continue;
      }

      final localChanged = localHash != known.hash;
      final remoteChanged = remote.version != known.version;

      if (!localChanged && !remoteChanged) return;

      if (localChanged && !remoteChanged) {
        if (remoteHash == localHash) {
          await _stateStore.saveDocState(
            userId,
            doc,
            version: remote.version,
            hash: localHash,
          );
          return;
        }
        final updated = await _pushLocal(
          token: token,
          userId: userId,
          doc: doc,
          payload: localPayload,
          expectedVersion: known.version,
          clientId: clientId,
        );
        if (updated != null) {
          await _stateStore.saveDocState(
            userId,
            doc,
            version: updated.version,
            hash: localHash,
          );
          uploaded.add(doc);
          return;
        }
        currentRemote = await _fetchOrNull(token, userId, doc);
        if (currentRemote == null) continue;
        continue;
      }

      if (!localChanged && remoteChanged) {
        await _applyRemote(userId, doc, remote, downloaded, localPayload);
        return;
      }

      final resolved = await _mergeAndPush(
        token: token,
        userId: userId,
        doc: doc,
        localPayload: localPayload,
        remote: remote,
        clientId: clientId,
        downloaded: downloaded,
        merged: merged,
      );
      if (resolved) return;
      currentRemote = await _fetchOrNull(token, userId, doc);
      if (currentRemote == null) continue;
    }

    throw const CloudSyncFailure(
      'Could not resolve a sync conflict, please try again',
      code: 'conflict',
    );
  }

  Future<bool> _mergeAndPush({
    required String token,
    required String userId,
    required CloudDoc doc,
    required Map<String, dynamic> localPayload,
    required CloudDocument remote,
    required String clientId,
    required List<CloudDoc> downloaded,
    required List<CloudDoc> merged,
  }) async {
    final mergedPayload = _merger.merge(doc, localPayload, remote.payload);
    final mergedHash = _hash(mergedPayload);
    if (mergedHash == _hash(remote.payload)) {
      await _applyRemote(userId, doc, remote, downloaded, localPayload);
      return true;
    }
    final updated = await _api.updateDocument(
      accessToken: token,
      userId: userId,
      doc: doc,
      payload: mergedPayload,
      expectedVersion: remote.version,
      newVersion: remote.version + 1,
      clientId: clientId,
    );
    if (updated == null) return false;
    await _writeIfCurrent(doc, localPayload, mergedPayload);
    await _stateStore.saveDocState(
      userId,
      doc,
      version: updated.version,
      hash: mergedHash,
    );
    merged.add(doc);
    if (_hash(localPayload) != mergedHash) downloaded.add(doc);
    return true;
  }

  Future<CloudDocument?> _pushLocal({
    required String token,
    required String userId,
    required CloudDoc doc,
    required Map<String, dynamic> payload,
    required int expectedVersion,
    required String clientId,
  }) {
    return _api.updateDocument(
      accessToken: token,
      userId: userId,
      doc: doc,
      payload: payload,
      expectedVersion: expectedVersion,
      newVersion: expectedVersion + 1,
      clientId: clientId,
    );
  }

  Future<CloudDocument?> _fetchOrNull(
    String token,
    String userId,
    CloudDoc doc,
  ) async {
    try {
      return await _api.fetchDocument(
        accessToken: token,
        userId: userId,
        doc: doc,
      );
    } on CloudApiException {
      return null;
    }
  }

  // A wallet credit can land while a cloud request is in flight. Do not
  // replace a newer save with the response to an older request.
  Future<void> _writeIfCurrent(
    CloudDoc doc,
    Map<String, dynamic> before,
    Map<String, dynamic> after,
  ) async {
    if (doc == CloudDoc.profile && _hash(await _local.read(doc)) != _hash(before)) {
      throw const CloudSyncFailure('Profile changed during sync', code: 'conflict');
    }
    await _local.write(doc, after);
  }

  Future<void> _applyRemote(
    String userId,
    CloudDoc doc,
    CloudDocument remote,
    List<CloudDoc> downloaded,
    Map<String, dynamic> localPayload,
  ) async {
    await _writeIfCurrent(doc, localPayload, remote.payload);
    await _stateStore.saveDocState(
      userId,
      doc,
      version: remote.version,
      hash: _hash(remote.payload),
    );
    downloaded.add(doc);
  }

  bool _payloadHasProgress(CloudDoc doc, Map<String, dynamic> payload) {
    switch (doc) {
      case CloudDoc.profile:
        try {
          final profile = PlayerProfileModel.fromJson(payload);
          final initial = PlayerProfile.initial();
          return profile.coins != initial.coins ||
              profile.gems != initial.gems ||
              profile.name != PlayerProfile.defaultName ||
              profile.totalXp > 0 ||
              profile.level > 1 ||
              profile.totalStagesCompleted > 0 ||
              profile.stageRecords.isNotEmpty ||
              profile.encounteredWordIds.isNotEmpty ||
              profile.unlockedAchievementIds.isNotEmpty;
        } catch (_) {
          return false;
        }
      case CloudDoc.srs:
        return payload.isNotEmpty;
      case CloudDoc.vocabulary:
      case CloudDoc.reader:
        final words = payload['words'];
        return words is Map && words.isNotEmpty;
      case CloudDoc.settings:
        return payload['hasCompletedOnboarding'] == true ||
            payload['hasSelectedWorld'] == true ||
            payload['hasCompletedPlacement'] == true;
    }
  }

  String _hash(Map<String, dynamic> payload) {
    final canonical = _canonicalJson(payload);
    return sha256.convert(utf8.encode(canonical)).toString();
  }

  String _canonicalJson(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((k) => '$k').toList()..sort();
      final entries = keys.map(
        (key) => '${jsonEncode(key)}:${_canonicalJson(value[key])}',
      );
      return '{${entries.join(',')}}';
    }
    if (value is List) {
      return '[${value.map(_canonicalJson).join(',')}]';
    }
    return jsonEncode(value);
  }
}
