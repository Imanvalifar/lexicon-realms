import 'package:drift/drift.dart';

import '../../vocabulary/data/database/app_database.dart';
import '../domain/reading_position.dart';

/// Independent of downloaded files and the replaceable dictionary. Each title
/// owns two cursors, so listening never overwrites a reading position.
class SqliteProgressStore implements ProgressStore {
  SqliteProgressStore(this.db);
  final AppDatabase db;
  Future<void>? _ready;

  static const _fields = '''
    uid TEXT NOT NULL, activity TEXT NOT NULL, part INTEGER NOT NULL,
    scroll REAL NOT NULL, position_ms INTEGER NOT NULL,duration_ms INTEGER NOT NULL,
    mode TEXT NOT NULL,sentence INTEGER NOT NULL,completed INTEGER NOT NULL,updated_at INTEGER NOT NULL
  ''';
  Future<void> _ensure() => _ready ??= _create();
  Future<void> _create() async {
    try {
      await db.customStatement(
        'CREATE TABLE IF NOT EXISTS library_positions ($_fields,PRIMARY KEY(uid,activity))',
      );
      await db.customStatement(
        'CREATE TABLE IF NOT EXISTS library_bookmarks (id INTEGER PRIMARY KEY,$_fields,'
        'UNIQUE(uid,activity,part,scroll,position_ms,mode,sentence))',
      );
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  Future<void> _write(ReadingPosition p, {bool bookmark = false}) async {
    await _ensure();
    final sql = bookmark
        ? 'INSERT OR IGNORE INTO library_bookmarks'
        : 'INSERT OR REPLACE INTO library_positions';
    await db.customStatement(
      '$sql (uid,activity,part,scroll,position_ms,duration_ms,mode,sentence,completed,updated_at) '
      'VALUES (?,?,?,?,?,?,?,?,?,?)',
      [
        p.uid,
        p.activity.name,
        p.part,
        p.scroll.clamp(0.0, 1.0),
        p.milliseconds < 0 ? 0 : p.milliseconds,
        p.durationMs,
        p.mode.name,
        p.sentence,
        p.completed ? 1 : 0,
        DateTime.now().millisecondsSinceEpoch,
      ],
    );
  }

  ReadingPosition _read(QueryRow r) => ReadingPosition(
    uid: r.read<String>('uid'),
    activity: Activity.values.byName(r.read<String>('activity')),
    part: r.read<int>('part'),
    scroll: r.read<double>('scroll'),
    milliseconds: r.read<int>('position_ms'),
    durationMs: r.read<int>('duration_ms'),
    sentence: r.read<int>('sentence'),
    mode: NarrationMode.values.firstWhere(
      (m) => m.name == r.read<String>('mode'),
      orElse: () => NarrationMode.english,
    ),
    completed: r.read<int>('completed') == 1,
    bookmarkId: r.data['id'] as int?,
  );

  @override
  Future<void> save(ReadingPosition position) => _write(position);
  @override
  Future<void> bookmark(ReadingPosition position) =>
      _write(position, bookmark: true);
  @override
  Future<ReadingPosition?> find(String uid, Activity activity) async {
    await _ensure();
    final row = await db
        .customSelect(
          'SELECT * FROM library_positions WHERE uid=? AND activity=?',
          variables: [Variable(uid), Variable(activity.name)],
        )
        .getSingleOrNull();
    return row == null ? null : _read(row);
  }

  @override
  Future<List<ReadingPosition>> recent() async {
    await _ensure();
    final rows = await db
        .customSelect(
          'SELECT * FROM library_positions ORDER BY updated_at DESC,rowid DESC',
        )
        .get();
    return rows.map(_read).toList();
  }

  @override
  Future<List<ReadingPosition>> bookmarks(String uid) async {
    await _ensure();
    final rows = await db
        .customSelect(
          'SELECT * FROM library_bookmarks WHERE uid=? ORDER BY id DESC',
          variables: [Variable(uid)],
        )
        .get();
    return rows.map(_read).toList();
  }

  @override
  Future<void> removeBookmark(int id) async {
    await _ensure();
    await db.customStatement('DELETE FROM library_bookmarks WHERE id=?', [id]);
  }
}
