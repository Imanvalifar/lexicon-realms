import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import '../../story_reader/data/services/story_markdown_parser.dart';
import '../../story_reader/domain/entities/story_models.dart';
import '../../vocabulary/data/database/app_database.dart';
import '../domain/download_control.dart';
import '../domain/reviewed_edition.dart';
import 'download_request.dart';
import 'segment_buffer.dart';

class ReviewedCatalog {
  Future<Map<String, ReviewedEdition>>? _load;
  Future<Map<String, ReviewedEdition>> read() => _load ??= rootBundle
      .loadString('assets/data/reading_editions.json')
      .then((raw) => ReviewedEdition.parse(raw, nativeAssets: !kIsWeb));
}

class StoredExtras {
  const StoredExtras({
    this.sections = 0,
    this.audioBytes = 0,
    this.translatedBytes = 0,
  });
  final int sections;
  final int audioBytes;
  final int translatedBytes;
  bool get translated => translatedBytes > 0;
  int get bytes => audioBytes + translatedBytes;
}

/// Source MP3s stay unchanged. Only the verified byte window is passed to
/// playback. Browser SQLite stores blobs because dart:io paths do not exist
/// there. Device SQLite only keeps a reference to a private app file.
class EditionStore {
  EditionStore(this._db, this._directory, {http.Client? client})
    : _client = client ?? http.Client();
  final AppDatabase _db;
  late final illustrations = IllustrationBundle(_db);
  final Future<Directory> Function() _directory;
  final http.Client _client;
  final _segments = SegmentBuffer();
  Future<void>? _ready;
  Future<void> _ensure() => _ready ??= _create();
  Future<void> _create() async {
    try {
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS reader_translations (
          uid TEXT PRIMARY KEY, digest TEXT NOT NULL, payload TEXT NOT NULL, bytes INTEGER NOT NULL
        )
      ''');
      await _db.customStatement('''
        CREATE TABLE IF NOT EXISTS reader_media (
          uid TEXT NOT NULL, part INTEGER NOT NULL, digest TEXT NOT NULL,
          file_path TEXT, payload BLOB, bytes INTEGER NOT NULL, PRIMARY KEY(uid,part)
        )
      ''');
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  Future<Map<String, StoredExtras>> list() async {
    await _ensure();
    final rows = await _db.customSelect('''
      SELECT uid,SUM(parts) AS parts,SUM(audio) AS audio,SUM(translated) AS translated FROM (
        SELECT uid,1 AS parts,bytes AS audio,0 AS translated FROM reader_media
        UNION ALL SELECT uid,0,0,bytes FROM reader_translations
      ) GROUP BY uid
    ''').get();
    return {
      for (final r in rows)
        r.read<String>('uid'): StoredExtras(
          sections: r.read<int>('parts'),
          audioBytes: r.read<int>('audio'),
          translatedBytes: r.read<int>('translated'),
        ),
    };
  }

  Future<List<String>?> translation(ReviewedEdition edition) async {
    final file = edition.persian;
    if (file == null) return null;
    if (edition.included) {
      final raw = await rootBundle.load('${edition.assetDirectory}/fa.md');
      return _parseTranslation(
        edition,
        file.decode(Uint8List.sublistView(raw)),
      );
    }
    await _ensure();
    final row = await _db
        .customSelect(
          'SELECT payload FROM reader_translations WHERE uid=? AND digest=?',
          variables: [Variable(edition.summary.uid), Variable(file.digest)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    return _parseTranslation(edition, row.read<String>('payload'));
  }

  List<String> _parseTranslation(ReviewedEdition edition, String raw) {
    final s = edition.summary;
    final parsed = const StoryMarkdownParser().parse(
      markdown: raw,
      provider: s.provider,
      sourceId: s.sourceId,
      filename: edition.persian!.uri.pathSegments.last,
    );
    if (textDigest(raw) != edition.persian!.digest ||
        !parsed.summary.license.canBundleInApk ||
        !RegExp(r'^\* Language:\s*fa\s*$', multiLine: true).hasMatch(raw) ||
        parsed.sections.length != s.sectionCount ||
        parsed.sections.any(
          (e) => !RegExp(r'[\u0600-\u06ff]').hasMatch(e.text),
        )) {
      throw const FormatException('Incompatible parallel edition');
    }
    return parsed.sections.map((e) => e.text).toList();
  }

  Future<void> downloadPersian(
    ReviewedEdition edition,
    DownloadControl control,
  ) async {
    final file = edition.persian;
    if (file == null) throw const FormatException('No reviewed translation');
    await _ensure();
    if (await translation(edition) != null) return;
    final data = await fetchBytes(
      _client,
      file.uri,
      limit: 1024 * 1024,
      expected: file.bytes,
      control: control,
    );
    final text = file.decode(data);
    _parseTranslation(edition, text);
    control.check();
    await _db.customStatement(
      'INSERT OR REPLACE INTO reader_translations(uid,digest,payload,bytes) VALUES(?,?,?,?)',
      [edition.summary.uid, file.digest, text, data.length],
    );
  }

  Future<Uint8List?> _local(
    String uid,
    int index,
    ReviewedClip clip,
    StorySection section,
  ) async {
    final row = await _db
        .customSelect(
          'SELECT file_path,payload FROM reader_media WHERE uid=? AND part=? AND digest=?',
          variables: [Variable(uid), Variable(index), Variable(clip.audioHash)],
        )
        .getSingleOrNull();
    Uint8List? data = row?.readNullable<Uint8List>('payload');
    final name =
        row?.readNullable<String>('file_path') ?? section.localAudioPath;
    if (data == null && !kIsWeb && name != null) {
      final file = File(name);
      if (await file.exists() && await file.length() == clip.bytes) {
        data = await file.readAsBytes();
      }
    }
    if (data != null) {
      try {
        clip.extract(data, section.text);
        return data;
      } on FormatException {
        // A previous edition, partial file, or changed bytes are never playable.
      }
    }
    if (row != null) {
      await _db.customStatement(
        'DELETE FROM reader_media WHERE uid=? AND part=?',
        [uid, index],
      );
    }
    return null;
  }

  Future<Uint8List> recording(
    ReviewedEdition edition,
    StorySection section,
    DownloadControl control, {
    bool save = false,
    bool localOnly = false,
    int completed = 0,
    int? total,
  }) async {
    await _ensure();
    final uid = edition.summary.uid;
    final index = section.index;
    final clip = edition.clips[index];
    if (!clip.matches(section.text)) {
      throw const FormatException('Displayed text has changed');
    }
    if (edition.included) {
      final page = (index + 2).toString().padLeft(2, '0');
      final bytes = await _segments.read(clip.audioHash, control, (
        source,
      ) async {
        final asset = await rootBundle.load(
          '${edition.assetDirectory}/$page.mp3',
        );
        source.check();
        final raw = Uint8List.sublistView(asset);
        clip.extract(raw, section.text);
        return raw;
      });
      control.check();
      return clip.extract(bytes, section.text);
    }
    final local = await _local(uid, index, clip, section);
    control.check();
    if (local == null && localOnly) throw const DownloadCancelled();
    final request = DownloadControl(
      onBytes: (n, _) =>
          control.onBytes?.call(completed + n, total ?? clip.bytes),
    );
    if (local == null) unawaited(control.aborted.then((_) => request.cancel()));
    final original =
        local ??
        await _segments.read(clip.audioHash, request, (source) async {
          final raw = await fetchBytes(
            _client,
            clip.uri,
            limit: clip.bytes,
            expected: clip.bytes,
            control: source,
          );
          // No failed, mismatched or partial file may enter the shared buffer.
          clip.extract(raw, section.text);
          return raw;
        });
    final window = clip.extract(original, section.text);
    control.check();
    if (save) {
      String? fileName;
      if (!kIsWeb) {
        final folder = await _directory();
        await folder.create(recursive: true);
        fileName = path.join(folder.path, '${clip.audioHash}.mp3');
        if (local == null || !await File(fileName).exists()) {
          final staging = File('$fileName.part');
          try {
            await staging.writeAsBytes(original, flush: true);
            control.check();
            await staging.rename(fileName);
          } finally {
            if (await staging.exists()) await staging.delete();
          }
        }
      }
      await _db.customStatement(
        'INSERT OR REPLACE INTO reader_media(uid,part,digest,file_path,payload,bytes) VALUES(?,?,?,?,?,?)',
        [
          uid,
          index,
          clip.audioHash,
          fileName,
          kIsWeb ? original : null,
          original.length,
        ],
      );
      control.onBytes?.call(completed + original.length, total);
    }
    return window;
  }

  Future<void> downloadAudio(
    ReviewedEdition edition,
    StoryContent content,
    DownloadControl control,
  ) async {
    final clips = edition.clips;
    if (clips.isEmpty || content.sections.length != clips.length) {
      throw const FormatException('No aligned edition');
    }
    final total = clips.fold<int>(0, (sum, c) => sum + c.bytes);
    var completed = 0;
    for (final section in content.sections) {
      control.check();
      await recording(
        edition,
        section,
        control,
        save: true,
        completed: completed,
        total: total,
      );
      completed += clips[section.index].bytes;
    }
  }

  Future<void> remove(String uid) async {
    await _ensure();
    final files = await _db
        .customSelect(
          'SELECT file_path FROM reader_media WHERE uid=? AND file_path IS NOT NULL AND digest NOT IN (SELECT digest FROM reader_media WHERE uid<>?)',
          variables: [Variable(uid), Variable(uid)],
        )
        .get();
    if (!kIsWeb) {
      for (final row in files) {
        final file = File(row.read<String>('file_path'));
        if (await file.exists()) await file.delete();
      }
    }
    if (kIsWeb) await illustrations.remove(uid);
    await _db.transaction(() async {
      await _db.customStatement('DELETE FROM reader_media WHERE uid=?', [uid]);
      await _db.customStatement('DELETE FROM reader_translations WHERE uid=?', [
        uid,
      ]);
    });
  }

  void dispose() {
    _segments.clear();
    _client.close();
  }
}

/// Web assets are fetched lazily. Keep art for saved editions available even
/// on a first offline reader visit. Native assets already ship with the app.
class IllustrationBundle extends CachingAssetBundle {
  IllustrationBundle(this.db, {AssetBundle? assets})
    : _assets = assets ?? rootBundle;
  final AppDatabase db;
  final AssetBundle _assets;
  final _pending = <String, Future<ByteData>>{};
  Future<void>? _ready;
  Future<void> _ensure() => _ready ??= db.customStatement(
    'CREATE TABLE IF NOT EXISTS reader_art (asset TEXT PRIMARY KEY, uid TEXT, payload BLOB NOT NULL)',
  );

  Future<void> save(ReviewedEdition edition, DownloadControl control) async {
    final count = edition.children ? edition.summary.sectionCount + 1 : 1;
    for (var page = 1; page <= count; page++) {
      control.check();
      final key = edition.illustration(page);
      final data = await load(key);
      control.check();
      await db.customStatement(
        'INSERT OR IGNORE INTO reader_art(asset,uid,payload) VALUES(?,?,?)',
        [key, edition.summary.uid, Uint8List.sublistView(data)],
      );
    }
  }

  Future<void> remove(String uid) async {
    await _ensure();
    await db.customStatement('DELETE FROM reader_art WHERE uid=?', [uid]);
  }

  @override
  Future<ByteData> load(String key) => _pending.putIfAbsent(
    key,
    () => _read(key).whenComplete(() {
      _pending.remove(key);
    }),
  );

  Future<ByteData> _read(String key) async {
    await _ensure();
    final row = await db
        .customSelect(
          'SELECT payload FROM reader_art WHERE asset=?',
          variables: [Variable(key)],
        )
        .getSingleOrNull();
    if (row != null) {
      return ByteData.sublistView(row.read<Uint8List>('payload'));
    }
    return _assets.load(key);
  }
}
