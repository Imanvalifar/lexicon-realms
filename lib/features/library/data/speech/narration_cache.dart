import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:lexicon_realms/core/services/tts/voice_provider.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';

/// Only generated clips live here. Downloaded book and recording paths are
/// neither read nor accepted from database rows. Never persist raw sentences.
class NarrationCache {
  NarrationCache(this._db, Directory root)
    : _folder = Directory('${root.path}/utterances');
  final AppDatabase _db;
  final Directory _folder;
  Future<void>? _ready;
  Future<void> _tail = Future.value();
  int _bytes = 0;
  int get bytes => _bytes;
  int _limit = 64;
  int get limitMiB => _limit;
  static const options = [0, 32, 64, 128, 256];
  static const _maxClip = 8 * 1024 * 1024;
  static final _key = RegExp(r'^[0-9a-f]{64}$');

  static String key(
    SpeechRequest phrase, {
    required String engine,
    required String version,
    required String voice,
    required String normalization,
  }) {
    final style = phrase.style;
    return sha256
        .convert(
          utf8.encode(
            jsonEncode([
              engine,
              version,
              normalization,
              voice,
              phrase.language.code,
              style.rate,
              style.pitch,
              phrase.text,
            ]),
          ),
        )
        .toString();
  }

  File _clip(String key) {
    if (!_key.hasMatch(key)) throw const FormatException('Invalid clip digest');
    return File('${_folder.path}/$key.wav');
  }

  Future<T> _serial<T>(Future<T> Function() action) {
    final job = _tail.then((_) async {
      try {
        await (_ready ??= _initialize());
      } catch (_) {
        _ready = null;
        rethrow;
      }
      return action();
    });
    _tail = job.then<void>((_) {}, onError: (Object _) {});
    return job;
  }

  Future<void> _initialize() async {
    await _folder.create(recursive: true);
    await _db.customStatement(
      'CREATE TABLE IF NOT EXISTS speech_cache (id TEXT PRIMARY KEY, bytes INTEGER NOT NULL, digest TEXT NOT NULL, used INTEGER NOT NULL)',
    );
    await _db.customStatement(
      'CREATE TABLE IF NOT EXISTS speech_limits (id INTEGER PRIMARY KEY, mib INTEGER NOT NULL)',
    );
    final saved = await _db
        .customSelect('SELECT mib FROM speech_limits WHERE id=1')
        .getSingleOrNull();
    if (saved != null && options.contains(saved.read<int>('mib'))) {
      _limit = saved.read<int>('mib');
    }
    final rows = await _db
        .customSelect('SELECT id, bytes FROM speech_cache')
        .get();
    _bytes = 0;
    final keep = <String>{};
    for (final row in rows) {
      final id = row.read<String>('id');
      final n = row.read<int>('bytes');
      if (_key.hasMatch(id) &&
          n >= 44 &&
          n <= _maxClip &&
          await _clip(id).exists() &&
          await _clip(id).length() == n) {
        _bytes += n;
        keep.add(_clip(id).path);
      } else {
        await _db.customStatement('DELETE FROM speech_cache WHERE id=?', [id]);
      }
    }
    await for (final entity in _folder.list(followLinks: false)) {
      if (entity is File && !keep.contains(entity.path)) await entity.delete();
    }
    await _trim(_limit * 1024 * 1024);
  }

  Future<void> refresh() => _serial(() async {});
  Future<void> setLimit(int value) => _serial(() async {
    if (!options.contains(value)) throw ArgumentError.value(value);
    await _db.customStatement(
      'INSERT OR REPLACE INTO speech_limits VALUES (1,?)',
      [value],
    );
    _limit = value;
    await _trim(value * 1024 * 1024);
  });
  Future<void> clear() => _serial(() => _trim(0));
  Future<void> _remove(String id, int bytes) async {
    final file = _clip(id);
    if (await file.exists()) await file.delete();
    await _db.customStatement('DELETE FROM speech_cache WHERE id=?', [id]);
    _bytes -= bytes;
  }

  Future<void> _trim(int limit) async {
    if (_bytes <= limit) return;
    final rows = await _db
        .customSelect('SELECT id,bytes FROM speech_cache ORDER BY used,rowid')
        .get();
    for (final row in rows) {
      if (_bytes <= limit) break;
      await _remove(row.read('id'), row.read('bytes'));
    }
  }

  static Future<String> _hash(Uint8List audio) =>
      Isolate.run(() => sha256.convert(audio).toString());
  Future<Uint8List?> read(String id) => _serial(() async {
    final row = await _db
        .customSelect(
          'SELECT bytes,digest FROM speech_cache WHERE id=?',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    final file = _clip(id);
    final size = row.read<int>('bytes');
    if (await file.exists() &&
        await file.length() == size &&
        size <= _maxClip) {
      final data = await file.readAsBytes();
      if (await _hash(data) == row.read<String>('digest')) {
        await _db.customStatement('UPDATE speech_cache SET used=? WHERE id=?', [
          DateTime.now().microsecondsSinceEpoch,
          id,
        ]);
        return data;
      }
    }
    await _remove(id, size);
    return null;
  });
  Future<void> write(String id, Uint8List audio) => _serial(() async {
    if (_limit == 0 || audio.length < 44 || audio.length > _maxClip) return;
    final target = _clip(id);
    final row = await _db
        .customSelect(
          'SELECT bytes FROM speech_cache WHERE id=?',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    if (row != null) await _remove(id, row.read('bytes'));
    await _trim(_limit * 1024 * 1024 - audio.length);
    final temp = File('${target.path}.part');
    final hash = await _hash(audio);
    try {
      await temp.writeAsBytes(audio, flush: true);
      await temp.rename(target.path);
      await _db.customStatement('INSERT INTO speech_cache VALUES(?,?,?,?)', [
        id,
        audio.length,
        hash,
        DateTime.now().microsecondsSinceEpoch,
      ]);
      _bytes += audio.length;
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  });
}
