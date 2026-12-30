enum Activity { read, listen }

enum NarrationMode {
  recording,
  english,
  persian,
  bilingual,
  persianFirst;

  bool get paired => this == bilingual || this == persianFirst;
}

class ReadingPosition {
  const ReadingPosition({
    required this.uid,
    required this.activity,
    required this.part,
    this.scroll = 0,
    this.milliseconds = 0,
    this.durationMs = 0,
    this.sentence = 0,
    this.mode = NarrationMode.recording,
    this.completed = false,
    this.bookmarkId,
  });
  final String uid;
  final Activity activity;
  final int part;
  final double scroll;
  final int milliseconds;
  final int durationMs;
  final int sentence;
  final NarrationMode mode;
  final bool completed;
  final int? bookmarkId;
  double get fraction => completed
      ? 1
      : activity == Activity.listen && durationMs > 0
      ? (milliseconds / durationMs).clamp(0, 1)
      : scroll.clamp(0, 1);
}

abstract interface class ProgressStore {
  Future<void> save(ReadingPosition position);
  Future<ReadingPosition?> find(String uid, Activity activity);
  Future<List<ReadingPosition>> recent();
  Future<void> bookmark(ReadingPosition position);
  Future<List<ReadingPosition>> bookmarks(String uid);
  Future<void> removeBookmark(int id);
}
