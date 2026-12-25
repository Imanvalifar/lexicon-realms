import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// On-demand pronunciation audio cache with an LRU size limit and pinning.
///
/// Audio is never bundled in the APK. Files are downloaded only when played,
/// reused offline afterwards, and evicted least-recently-used first. Pinned
/// files are never evicted.
final class AudioCacheService {
  AudioCacheService({
    required Future<List<int>> Function(String url) download,
    required Future<Directory> Function() directoryProvider,
    this.maxBytes = 40 * 1024 * 1024,
    DateTime Function()? clock,
  }) : _download = download,
       _directoryProvider = directoryProvider,
       _clock = clock ?? DateTime.now;

  final Future<List<int>> Function(String url) _download;
  final Future<Directory> Function() _directoryProvider;
  final int maxBytes;
  final DateTime Function() _clock;

  Directory? _dir;
  Map<String, _CacheEntry>? _entries;

  static const String _indexName = 'audio_cache_index.json';

  Future<File?> getCachedFile(String url) async {
    await _ensureLoaded();
    final entry = _entries![_fileName(url)];
    if (entry == null) return null;
    final file = File(p.join(_dir!.path, _fileName(url)));
    if (!file.existsSync()) {
      _entries!.remove(_fileName(url));
      await _saveIndex();
      return null;
    }
    entry.lastUsed = _clock().millisecondsSinceEpoch;
    await _saveIndex();
    return file;
  }

  /// Returns a local file for [url], downloading it on first use.
  /// Returns null when the download fails (callers fall back to TTS).
  Future<File?> resolve(String url) async {
    final cached = await getCachedFile(url);
    if (cached != null) return cached;
    await _ensureLoaded();
    final name = _fileName(url);
    try {
      final bytes = await _download(url);
      if (bytes.isEmpty) return null;
      final file = File(p.join(_dir!.path, name));
      await file.writeAsBytes(bytes, flush: true);
      _entries![name] = _CacheEntry(
        url: url,
        size: bytes.length,
        lastUsed: _clock().millisecondsSinceEpoch,
        pinned: _entries![name]?.pinned ?? false,
      );
      await _saveIndex();
      await prune();
      return file;
    } catch (_) {
      return null;
    }
  }

  Future<void> pin(String url) async {
    await _ensureLoaded();
    final name = _fileName(url);
    final existing = _entries![name];
    if (existing != null) {
      existing.pinned = true;
    } else {
      _entries![name] = _CacheEntry(
        url: url,
        size: 0,
        lastUsed: _clock().millisecondsSinceEpoch,
        pinned: true,
      );
    }
    await _saveIndex();
  }

  Future<void> unpin(String url) async {
    await _ensureLoaded();
    final entry = _entries![_fileName(url)];
    if (entry == null) return;
    entry.pinned = false;
    await _saveIndex();
    await prune();
  }

  Future<bool> isPinned(String url) async {
    await _ensureLoaded();
    return _entries![_fileName(url)]?.pinned ?? false;
  }

  Future<int> totalBytes() async {
    await _ensureLoaded();
    var total = 0;
    for (final e in _entries!.values) {
      total += e.size;
    }
    return total;
  }

  /// Evicts least-recently-used, non-pinned files until the cache fits
  /// [maxBytes]. Returns the number of evicted files.
  Future<int> prune() async {
    await _ensureLoaded();
    var total = _entries!.values.fold<int>(0, (sum, e) => sum + e.size);
    if (total <= maxBytes) return 0;
    final evictable = _entries!.entries.where((e) => !e.value.pinned).toList()
      ..sort((a, b) => a.value.lastUsed.compareTo(b.value.lastUsed));
    var evicted = 0;
    for (final e in evictable) {
      if (total <= maxBytes) break;
      final file = File(p.join(_dir!.path, e.key));
      if (file.existsSync()) file.deleteSync();
      total -= e.value.size;
      _entries!.remove(e.key);
      evicted++;
    }
    await _saveIndex();
    return evicted;
  }

  Future<void> clear({bool includePinned = false}) async {
    await _ensureLoaded();
    final keys = _entries!.keys
        .where((k) => includePinned || !(_entries![k]?.pinned ?? false))
        .toList();
    for (final k in keys) {
      final file = File(p.join(_dir!.path, k));
      if (file.existsSync()) file.deleteSync();
      _entries!.remove(k);
    }
    await _saveIndex();
  }

  Future<void> _ensureLoaded() async {
    if (_entries != null && _dir != null) return;
    final base = await _directoryProvider();
    _dir = Directory(p.join(base.path, 'audio_cache'));
    if (!_dir!.existsSync()) _dir!.createSync(recursive: true);
    _entries = {};
    final indexFile = File(p.join(_dir!.path, _indexName));
    if (indexFile.existsSync()) {
      try {
        final raw =
            json.decode(indexFile.readAsStringSync()) as Map<String, dynamic>;
        raw.forEach((name, value) {
          final m = value as Map<String, dynamic>;
          _entries![name] = _CacheEntry(
            url: m['url'] as String? ?? '',
            size: (m['size'] as num?)?.toInt() ?? 0,
            lastUsed: (m['lastUsed'] as num?)?.toInt() ?? 0,
            pinned: m['pinned'] as bool? ?? false,
          );
        });
      } catch (_) {
        _entries = {};
      }
    }
  }

  Future<void> _saveIndex() async {
    if (_dir == null || _entries == null) return;
    final file = File(p.join(_dir!.path, _indexName));
    final payload = {
      for (final e in _entries!.entries)
        e.key: {
          'url': e.value.url,
          'size': e.value.size,
          'lastUsed': e.value.lastUsed,
          'pinned': e.value.pinned,
        },
    };
    await file.writeAsString(json.encode(payload), flush: true);
  }

  /// Deterministic 32-bit hash (djb2) so cache file names are stable across
  /// launches. 32-bit arithmetic is exact on both the VM and JavaScript.
  static String _fileName(String url) {
    var hash = 5381;
    for (final unit in url.codeUnits) {
      hash = ((hash * 33) + unit) & 0xFFFFFFFF;
    }
    return '${hash.toRadixString(16).padLeft(8, '0')}.mp3';
  }
}

class _CacheEntry {
  _CacheEntry({
    required this.url,
    required this.size,
    required this.lastUsed,
    required this.pinned,
  });

  final String url;
  int size;
  int lastUsed;
  bool pinned;
}
