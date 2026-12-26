import 'dart:convert';
import 'dart:math';

import 'package:lexicon_realms/core/services/storage_service.dart';
import 'package:lexicon_realms/features/cloud/domain/entities/cloud_models.dart';

class DocSyncState {
  const DocSyncState({required this.version, required this.hash});

  final int version;
  final String hash;
}

class AccountSyncState {
  const AccountSyncState({
    this.docs = const {},
    this.lastSyncAt,
  });

  final Map<CloudDoc, DocSyncState> docs;
  final DateTime? lastSyncAt;
}

final class SyncStateStore {
  SyncStateStore(this._storage) : _state = _load(_storage);

  static const String _storageKey = 'cloud_sync_state_v1';

  final StorageService _storage;
  final Map<String, dynamic> _state;

  static Map<String, dynamic> _load(StorageService storage) {
    final raw = storage.readString(_storageKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? Map<String, dynamic>.from(decoded) : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  Future<String> clientId() async {
    final existing = _state['clientId'];
    if (existing is String && existing.isNotEmpty) return existing;
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final generated =
        bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    _state['clientId'] = generated;
    await _persist();
    return generated;
  }

  AccountSyncState accountState(String userId) {
    final accounts = _accounts();
    final account = accounts[userId];
    if (account is! Map) return const AccountSyncState();
    final docsRaw = account['docs'];
    final docs = <CloudDoc, DocSyncState>{};
    if (docsRaw is Map) {
      for (final entry in docsRaw.entries) {
        final doc = CloudDoc.fromWire('${entry.key}');
        final value = entry.value;
        if (doc == null || value is! Map) continue;
        final version = (value['version'] as num?)?.toInt();
        final hash = value['hash'];
        if (version == null || hash is! String) continue;
        docs[doc] = DocSyncState(version: version, hash: hash);
      }
    }
    final lastSyncMs = (account['lastSyncAt'] as num?)?.toInt();
    return AccountSyncState(
      docs: docs,
      lastSyncAt: lastSyncMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastSyncMs),
    );
  }

  Future<void> saveDocState(
    String userId,
    CloudDoc doc, {
    required int version,
    required String hash,
  }) async {
    final account = _accountForWrite(userId);
    final docs = account['docs'] is Map
        ? Map<String, dynamic>.from(account['docs'] as Map)
        : <String, dynamic>{};
    docs[doc.wireName] = {'version': version, 'hash': hash};
    account['docs'] = docs;
    await _persist();
  }

  Future<void> setLastSyncAt(String userId, DateTime at) async {
    final account = _accountForWrite(userId);
    account['lastSyncAt'] = at.millisecondsSinceEpoch;
    await _persist();
  }

  Map<String, dynamic> _accounts() {
    final accounts = _state['accounts'];
    return accounts is Map ? Map<String, dynamic>.from(accounts) : <String, dynamic>{};
  }

  Map<String, dynamic> _accountForWrite(String userId) {
    final accounts = _accounts();
    final existing = accounts[userId];
    final account = existing is Map
        ? Map<String, dynamic>.from(existing)
        : <String, dynamic>{};
    accounts[userId] = account;
    _state['accounts'] = accounts;
    return account;
  }

  Future<void> _persist() =>
      _storage.writeString(_storageKey, jsonEncode(_state));
}
