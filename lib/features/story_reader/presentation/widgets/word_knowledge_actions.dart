import '../../domain/entities/reader_word_status.dart';
import '../../domain/entities/story_models.dart';

/// Shared word-knowledge contract so both StoryReader and BookReader can open
/// the same interactive word detail sheet backed by the single persisted
/// `StoryKnowledgeStore`.
abstract interface class WordKnowledgeActions {
  Future<void> pronounce(String word);
  ReaderWordStatus statusFor(String? lemmaId);
  Future<void> markLemmaStatus({
    required String lemmaId,
    required String lemmaEnglish,
    required ReaderWordStatus status,
  });
  Future<void> reviewLemma({
    required String lemmaId,
    required String lemmaEnglish,
    required bool knewIt,
  });
  Future<void> recordTokenEncounter(StoryToken token);
  Future<void> clearOverride({
    required String lemmaId,
    required String lemmaEnglish,
  });
}
