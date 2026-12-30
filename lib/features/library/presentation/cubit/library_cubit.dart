import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/library_repository.dart';
import '../../domain/catalog_record.dart';
import '../../domain/library_item.dart';
import '../../domain/reading_position.dart';
import 'download_cubit.dart';

class LibraryState {
  const LibraryState({
    this.items = const [],
    this.history = const [],
    this.records = const [],
    this.loading = false,
    this.offline = false,
    this.storageFailed = false,
    this.query = '',
  });
  final List<LibraryItem> items;
  final List<CatalogRecord> records;
  final List<ReadingPosition> history;
  final bool loading;
  final bool offline;
  final bool storageFailed;
  final String query;

  LibraryItem? find(String uid) =>
      items.where((item) => item.uid == uid).firstOrNull;
  ReadingPosition? checkpoint(String uid, Activity activity) =>
      history.where((p) => p.uid == uid && p.activity == activity).firstOrNull;
  // The store returns the newest activity first. Never translate between a
  // reader scroll offset and an audio position, even for the same section.
  List<LibraryItem> get continuing {
    final byId = {
      for (final item in items)
        if (item.savedText) item.uid: item,
    };
    final editions = <String, LibraryItem>{};
    for (final mark in history) {
      final item = byId[mark.uid];
      if (item != null && !mark.completed) {
        editions.putIfAbsent(item.canonical, () => item);
      }
    }
    return editions.values.toList();
  }

  ReadingPosition? latest(String uid) =>
      history.where((p) => p.uid == uid && !p.completed).firstOrNull;

  List<LibraryItem> get recommended {
    final signals = items
        .where((it) => it.downloaded || history.any((p) => p.uid == it.uid))
        .toList();
    if (signals.isEmpty) return [];
    final weighted = <(LibraryItem, int)>[];
    for (final item in items) {
      if (signals.contains(item)) continue;
      var score = 0;
      for (final s in signals) {
        if (item.author.isNotEmpty && item.author == s.author) score += 5;
        if (item.genre.isNotEmpty && item.genre == s.genre) score += 3;
        if (item.level.isNotEmpty && item.level == s.level) score += 2;
      }
      if (score > 0) weighted.add((item, score));
    }
    weighted.sort((a, b) => b.$2.compareTo(a.$2));
    return weighted.take(6).map((p) => p.$1).toList();
  }
}

class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this._repo, DownloadCubit transfers)
    : super(const LibraryState()) {
    _changes = transfers.stream.listen((next) {
      if (next.entries.any(
        (e) => !e.value.busy && !identical(_last[e.key], e.value),
      )) {
        unawaited(refreshLocal());
      }
      _last = next;
    });
  }
  final LibraryRepository _repo;
  late final StreamSubscription<Map<String, Transfer>> _changes;
  Map<String, Transfer> _last = const {};
  CatalogPolicy? _policy;
  int _request = 0;
  Future<void>? _refresh;
  bool _readPending = false;
  bool _loading = false;
  bool _storageFailed = false;
  bool _partial = false;
  String _query = '';
  List<CatalogRecord> _records = const [];
  LibrarySnapshot _shelf = const LibrarySnapshot([], []);

  void _publish() {
    if (!isClosed) {
      emit(
        LibraryState(
          items: _shelf.items,
          records: _records,
          history: _shelf.history,
          loading: _loading,
          query: _query,
          storageFailed: _storageFailed,
          offline: _partial,
        ),
      );
    }
  }

  /// The transfer listener and the opening route both request the saved
  /// edition. Neither may return while a newer shelf read is still pending.
  Future<void> refreshLocal() {
    if (isClosed || _policy == null) return Future.value();
    _readPending = true;
    return _refresh ??= Future.microtask(_readShelf);
  }

  Future<void> _readShelf() async {
    try {
      while (_readPending && !isClosed) {
        _readPending = false;
        final policy = _policy!;
        try {
          final snapshot = await _repo.shelf(policy);
          if (_readPending || policy != _policy || isClosed) continue;
          _shelf = snapshot;
          _storageFailed = false;
        } catch (_) {
          if (_readPending || policy != _policy || isClosed) continue;
          _storageFailed = true;
        }
        _publish();
      }
    } finally {
      _refresh = null;
    }
  }

  Future<void> load(CatalogPolicy policy, {bool refresh = false}) async {
    if (!refresh &&
        _policy?.children == policy.children &&
        _policy?.usPublicDomain == policy.usPublicDomain) {
      return refreshLocal();
    }
    if (_policy?.children != policy.children ||
        _policy?.usPublicDomain != policy.usPublicDomain) {
      _shelf = const LibrarySnapshot([], []);
      _query = '';
      _records = const [];
    }
    _policy = policy;
    final version = ++_request;
    _loading = true;
    _partial = false;
    _publish();
    await refreshLocal();
    if (version == _request && !isClosed) {
      await _fetch(policy, version, refresh);
    }
  }

  void filter(String query) {
    _query = query.trim();
    _records = const [];
    _request++;
    _loading = false;
    _publish();
  }

  Future<void> search(String value, {bool retry = false}) async {
    final policy = _policy;
    if (policy == null) return;
    final q = value.trim();
    if (q.isEmpty) return filter('');
    if (_loading && _query == q) return;
    if (q != _query) _records = const [];
    _query = q;
    _loading = true;
    _publish();
    await _fetch(policy, ++_request, retry);
  }

  Future<void> _fetch(CatalogPolicy policy, int version, bool refresh) async {
    try {
      final next = await _repo.online(policy, _query, refresh: refresh);
      if (isClosed || version != _request) return;
      _partial = next.partial;
      _records = next.records;
      _shelf = next;
    } catch (_) {
      if (version != _request) return;
      _partial = true;
    } finally {
      if (version == _request) {
        _loading = false;
        _publish();
      }
    }
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
