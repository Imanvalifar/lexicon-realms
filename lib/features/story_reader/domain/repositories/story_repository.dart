import '../../../library/domain/download_control.dart';
import '../entities/story_models.dart';

/// Provider-agnostic contract for offline and online story content.
/// UI depends only on this interface and never on LIDA or Global Storybooks
/// URL layouts or Markdown formats directly.
abstract interface class StoryRepository {
  /// Returns ONLY stories the user explicitly downloaded and stored on device.
  /// No bundled/hardcoded stories exist in the app package.
  Future<List<StorySummary>> getOfflineStories();

  /// Online story catalog fetched live from official source repositories.
  /// Metadata cache in SQLite speeds subsequent opens; [refresh] forces a
  /// fresh network fetch.
  Future<List<StorySummary>> getCatalog({bool refresh = false});

  /// Returns a story from local SQLite (offline). Null if not downloaded/imported.
  Future<({StoryContent content, List<TokenizedSection> tokenized})?>
  getLocalStory(String uid);

  /// Downloads structured story text from its official Markdown source repo,
  /// tokenizes and resolves canonical lemmas, and stores it in SQLite for
  /// offline reading. Progress is independent of story download state.
  Future<StorySummary> downloadStory(
    String uid, {
    void Function(double progress)? onProgress,
    DownloadControl? control,
  });

  /// Downloads section narration MP3s for offline playback, validating that
  /// responses are genuine MP3 audio (never HTML verification pages).
  /// Throws [StoryAudioDownloadException] on failure while leaving story text intact.
  Future<void> downloadAudio(
    String uid, {
    void Function(double progress)? onProgress,
  });

  Future<void> deleteDownloadedStory(String uid);

  /// Removes all user-downloaded stories and audio files from device storage.
  /// Vocabulary knowledge and learning progress are kept intact.
  Future<void> deleteAllDownloadedStories();
}

final class StoryAudioDownloadException implements Exception {
  const StoryAudioDownloadException(
    this.message, {
    this.completed = 0,
    this.total = 0,
  });
  final String message;
  final int completed;
  final int total;

  @override
  String toString() => message;
}
