import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/download_control.dart';

/// One in-flight fetch per reviewed digest. A reader, a player and an
/// explicit download can leave independently without cancelling each other.
class SegmentBuffer {
  static const maxAheadBytes = 512 * 1024;
  final _pending = <String, _Fetch>{};
  final _recent = <String, Uint8List>{};

  Future<Uint8List> read(
    String key,
    DownloadControl consumer,
    Future<Uint8List> Function(DownloadControl) load,
  ) async {
    consumer.check();
    final cached = _recent[key];
    if (cached != null) return cached;
    final fetch = _pending.putIfAbsent(key, () => _Fetch(load));
    fetch.listeners.add(consumer);
    try {
      final bytes = await Future.any([
        fetch.bytes,
        consumer.aborted.then<Uint8List>(
          (_) => throw const DownloadCancelled(),
        ),
      ]);
      consumer.check();
      if (bytes.length <= maxAheadBytes && !fetch.source.cancelled) {
        _recent[key] = bytes;
        if (_recent.length > 2) _recent.remove(_recent.keys.first);
      }
      return bytes;
    } finally {
      fetch.listeners.remove(consumer);
      if (fetch.listeners.isEmpty) {
        fetch.source.cancel();
        if (identical(_pending[key], fetch)) _pending.remove(key);
      }
    }
  }

  void clear() {
    for (final fetch in _pending.values) {
      fetch.source.cancel();
    }
    _pending.clear();
    _recent.clear();
  }
}

class _Fetch {
  _Fetch(Future<Uint8List> Function(DownloadControl) load) {
    source = DownloadControl(
      onBytes: (n, total) {
        for (final user in listeners) {
          if (!user.cancelled) user.onBytes?.call(n, total);
        }
      },
    );
    bytes = Future.microtask(() => load(source));
  }
  final listeners = <DownloadControl>{};
  late final DownloadControl source;
  late final Future<Uint8List> bytes;
}

/// Unknown data/power policy means demand-only playback.
Future<bool> canWarmNetwork() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
  try {
    return await const MethodChannel('lexicon_realms/reading')
            .invokeMethod<bool>('canPrefetch')
            .timeout(const Duration(seconds: 1)) ??
        false;
  } catch (_) {
    return false;
  }
}
