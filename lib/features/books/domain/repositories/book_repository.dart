import '../../../library/domain/download_control.dart';
import '../../../story_reader/domain/entities/story_models.dart';
import '../entities/book_models.dart';

abstract interface class BookRepository {
  /// Live search across LibriVox and Gutenberg (Gutendex / OPDS), cached in SQLite.
  Future<List<MatchedBook>> search(
    String query, {
    String? nextGutenbergUrl,
    bool useCache = true,
  });

  Future<List<MatchedBook>> discover({bool refresh = false});

  Future<List<MatchedBook>> getDownloadedBooks();

  Future<MatchedBook?> getBook(String uid);

  /// Downloads book text (EPUB/HTML/TXT) only on user request and stores it locally.
  Future<MatchedBook> downloadBookText(
    String uid, {
    void Function(double progress)? onProgress,
    DownloadControl? control,
  });

  /// Lazily tokenizes and Openjam-lemma-maps one chapter, caching tokens in SQLite.
  Future<List<StoryToken>> getChapterTokens(String uid, int chapterNumber);

  /// Downloads one chapter MP3 with HTTP Range resumption; stores under app storage.
  Future<void> downloadChapterAudio(
    String uid,
    int chapterNumber, {
    void Function(double progress)? onProgress,
    DownloadControl? control,
  });

  Future<void> savePlaybackPosition(
    String uid,
    int chapterNumber,
    int positionMs,
  );

  Future<void> deleteBook(String uid);

  Future<void> deleteAllDownloadedBooks();
}
