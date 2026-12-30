import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:lexicon_realms/core/services/tts/voice_storage.dart';
import 'package:path/path.dart' as p;

import '../../domain/download_control.dart';
import 'narration_cache.dart';

typedef PackFile = ({String name, int size, String sha256});
typedef OpenPackFile = Future<Stream<List<int>>> Function(
  PackFile file,
  int offset,
  DownloadControl control,
);

/// The catalog is supplied by a reviewed build, never by download metadata.
class PackSpec {
  const PackSpec({
    required this.id,
    required this.version,
    required this.title,
    required this.files,
    required this.treeHash,
    required this.installedBytes,
    this.tarRoot,
  });
  final String id, version, title, treeHash;
  final String? tarRoot;
  final int installedBytes;
  final List<PackFile> files;
  int get bytes => files.fold(0, (n, f) => n + f.size);
  void validate() {
    final segment = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]{0,100}$');
    final digest = RegExp(r'^[a-f0-9]{64}$');
    if (!segment.hasMatch(id) ||
        !segment.hasMatch(version) ||
        !digest.hasMatch(treeHash) ||
        files.isEmpty ||
        files.map((f) => f.name).toSet().length != files.length ||
        files.any(
          (f) =>
              !segment.hasMatch(f.name) ||
              f.size <= 0 ||
              !digest.hasMatch(f.sha256),
        ) ||
        (tarRoot != null &&
            (files.length != 1 || !segment.hasMatch(tarRoot!))) ||
        installedBytes <= 0) {
      throw const FormatException('Invalid pack');
    }
  }
}

Future<bool> _validTree(Directory dir, PackSpec spec) => Isolate.run(() async {
  final data = <String, String>{};
  var total = 0;
  await for (final e in dir.list(recursive: true, followLinks: false)) {
    if (e is Link) return false;
    if (e is! File) continue;
    total += await e.length();
    if (total > spec.installedBytes) return false;
    final name = p.relative(e.path, from: dir.path).replaceAll('\\', '/');
    data[name] = (await sha256.bind(e.openRead()).first).toString();
  }
  final inventory = StringBuffer();
  for (final key in data.keys.toList()..sort()) {
    inventory.write('$key\u0000${data[key]}\n');
  }
  return total == spec.installedBytes &&
      sha256.convert(utf8.encode(inventory.toString())).toString() ==
          spec.treeHash;
});

/// Called only after checking the compressed object's trusted SHA-256.
Future<void> _unpack(File input, Directory target, PackSpec spec) =>
    Isolate.run(() {
      final tar = BZip2Decoder().decodeBytes(
        input.readAsBytesSync(),
        verify: true,
        maxOutputSize: spec.installedBytes + 2 * 1024 * 1024,
      );
      final items = TarDecoder().decodeBytes(tar, verify: true);
      var bytes = 0;
      for (final entry in items) {
        final parts = entry.name.split('/');
        if (entry.isSymbolicLink ||
            parts.first != spec.tarRoot ||
            parts.contains('..') ||
            entry.name.contains('\\') ||
            entry.name.contains(':')) {
          throw const FormatException('Unsafe archive entry');
        }
        if (!entry.isFile) continue;
        final name = p.joinAll([target.path, ...parts.skip(1)]);
        bytes += entry.size;
        if (bytes > spec.installedBytes || !p.isWithin(target.path, name)) {
          throw const FormatException('Bad pack layout');
        }
        final file = File(name);
        file.parent.createSync(recursive: true);
        file.writeAsBytesSync(entry.content);
      }
    });

class VoicePackStore extends VoiceStorage {
  VoicePackStore(
    this.root,
    this.cache,
    this.catalog, {
    required this.open,
    this.verifyRuntime,
    required this.freeBytes,
  }) {
    for (final spec in catalog) {
      spec.validate();
    }
    if (catalog.map((v) => v.id).toSet().length != catalog.length) {
      throw const FormatException('Duplicate pack');
    }
  }
  final Directory root;
  final NarrationCache cache;
  final List<PackSpec> catalog;
  final OpenPackFile open;
  final Future<void> Function(Directory, DownloadControl)? verifyRuntime;
  final Future<int> Function(Directory dir) freeBytes;
  final _state = <String, PackInfo>{};
  final _active = <String, DownloadControl>{};
  bool _closed = false;
  Future<void>? _ready;
  Future<void> Function()? releaseEngines;
  @override
  int get limitMiB => cache.limitMiB;
  @override
  int get cachedBytes => cache.bytes;
  @override
  List<PackInfo> get packs => [
    for (final spec in catalog)
      if (_state[spec.id] != null) _state[spec.id]!,
  ];
  void _notify() {
    if (!_closed) notifyListeners();
  }

  void _set(PackSpec spec, PackStatus status, [int received = 0]) {
    _state[spec.id] = (
      id: spec.id,
      title: spec.title,
      version: spec.version,
      bytes: spec.bytes,
      installedBytes: spec.installedBytes,
      received: received,
      status: status,
    );
    _notify();
  }

  @override
  Future<void> setLimit(int mebibytes) async {
    await cache.setLimit(mebibytes);
    _notify();
  }

  @override
  Future<void> clearCache() async {
    await cache.clear();
    _notify();
  }

  Directory _base(PackSpec spec) =>
      Directory(p.join(root.path, 'voices', spec.id));
  Directory _final(PackSpec spec) =>
      Directory(p.join(_base(spec).path, spec.treeHash));
  Directory _staging(PackSpec spec) =>
      Directory('${_final(spec).path}.partial');
  String? installedPath(String id) {
    if (_state[id]?.status != PackStatus.installed) return null;
    return _final(catalog.singleWhere((s) => s.id == id)).path;
  }

  Future<void> ensureReady() => _ready ??= _initialize();
  Future<void> _initialize() async {
    try {
      await root.create(recursive: true);
      for (final spec in catalog) {
        if (await _final(spec).exists()) {
          final ok = await _validTree(_final(spec), spec);
          _set(spec, ok ? PackStatus.installed : PackStatus.damaged);
        } else {
          _set(
            spec,
            await _staging(spec).exists()
                ? PackStatus.interrupted
                : PackStatus.available,
          );
        }
      }
      await cache.refresh();
      _notify();
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  @override
  Future<void> refresh() async {
    await ensureReady();
    if (_active.isNotEmpty) return;
    _notify();
  }

  @override
  void cancel(String id) => _active[id]?.cancel();

  Future<void> _copy(
    PackFile asset,
    File file,
    DownloadControl control,
    void Function(int) report,
  ) async {
    var offset = await file.exists() ? await file.length() : 0;
    if (offset > asset.size) {
      await file.delete();
      offset = 0;
    }
    if (offset < asset.size) {
      final stream = await open(asset, offset, control);
      final sink = file.openWrite(mode: FileMode.append);
      try {
        await for (final data in stream.timeout(const Duration(seconds: 25))) {
          control.check();
          offset += data.length;
          if (offset > asset.size) {
            throw const FormatException('Oversized pack');
          }
          sink.add(data);
          report(offset);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
    }
    if (offset != asset.size) {
      throw const FileSystemException('Incomplete pack');
    }
    if (!await _matches(file, asset.sha256)) {
      await file.delete();
      throw const FormatException('Bad model digest');
    }
  }

  static Future<bool> _matches(File file, String digest) => Isolate.run(
    () async => (await sha256.bind(file.openRead()).first).toString() == digest,
  );

  @override
  Future<void> install(String id) async {
    await ensureReady();
    if (_closed || _active.isNotEmpty || installedPath(id) != null) return;
    final spec = catalog.singleWhere((s) => s.id == id);
    final control = DownloadControl();
    _active[id] = control;
    _set(spec, PackStatus.installing);
    final stage = _staging(spec);
    try {
      final out = Directory(p.join(stage.path, 'verified'));
      final incoming = spec.tarRoot == null ? out : stage;
      var remaining = spec.bytes;
      for (final asset in spec.files) {
        final partial = File(p.join(incoming.path, asset.name));
        if (await partial.exists()) {
          final size = await partial.length();
          if (size <= asset.size) remaining -= size;
        }
      }
      control.check();
      final required =
          remaining +
          (spec.tarRoot == null ? 0 : spec.installedBytes) +
          8 * 1024 * 1024;
      if (await freeBytes(root) < required) {
        _set(spec, PackStatus.lowSpace);
        return;
      }
      await stage.create(recursive: true);
      if (spec.tarRoot != null && await out.exists()) {
        await out.delete(recursive: true);
      }
      await out.create(recursive: true);
      var done = 0;
      final clock = Stopwatch()..start();
      for (final asset in spec.files) {
        control.check();
        final file = File(p.join(incoming.path, asset.name));
        await _copy(asset, file, control, (count) {
          if (clock.elapsedMilliseconds >= 100 || count == asset.size) {
            _set(spec, PackStatus.installing, done + count);
            clock.reset();
          }
        });
        done += asset.size;
        control.check();
        if (spec.tarRoot != null) await _unpack(file, out, spec);
      }
      control.check();
      if (!await _validTree(out, spec)) {
        throw const FormatException('Bad installed digest');
      }
      control.check();
      await verifyRuntime?.call(out, control);
      control.check();
      final target = _final(spec);
      if (await target.exists()) await target.delete(recursive: true);
      control.check();
      await out.rename(target.path);
      _set(spec, PackStatus.installed, spec.bytes);
      try {
        await stage.delete(recursive: true);
        await for (final old in _base(spec).list(followLinks: false)) {
          if (old is Directory &&
              old.path != target.path &&
              RegExp(r'^[a-f0-9]{64}$').hasMatch(p.basename(old.path))) {
            await old.delete(recursive: true);
          }
        }
      } on FileSystemException {
        /* Old versions are never used for inference. */
      }
    } on FormatException {
      _set(spec, PackStatus.damaged);
    } catch (_) {
      _set(
        spec,
        control.cancelled ? PackStatus.interrupted : PackStatus.failed,
      );
    } finally {
      _active.remove(id);
      _notify();
    }
  }

  @override
  Future<void> remove(String id) async {
    if (_active.isNotEmpty) return;
    final spec = catalog.singleWhere((s) => s.id == id);
    await releaseEngines?.call();
    final directory = _base(spec);
    if (await directory.exists()) await directory.delete(recursive: true);
    _set(spec, PackStatus.available);
  }

  @override
  void dispose() {
    _closed = true;
    for (final control in _active.values) {
      control.cancel();
    }
    super.dispose();
  }
}
