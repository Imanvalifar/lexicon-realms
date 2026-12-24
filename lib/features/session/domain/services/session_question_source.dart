import '../entities/challenge.dart';
import '../entities/session_config.dart';

/// Optional strategy that supplies session challenges from a richer question
/// generator. Returning `null` (or an empty list) lets the session fall back to
/// the classic [ChallengeFactory] strategies.
abstract interface class SessionQuestionSource {
  Future<List<Challenge>?> generate(
    SessionConfig config, {
    List<String> priorityWordIds = const [],
  });
}
