import 'package:equatable/equatable.dart';

enum ChallengeKind {
  meaningToWord,
  spelling,
  sentenceOrder,
  synonymMatch,
  antonymMatch,
  wordToMeaning,
  cloze,
}

class Challenge extends Equatable {
  const Challenge({
    required this.id,
    required this.kind,
    required this.prompt,
    required this.options,
    required this.correctAnswer,
    required this.spokenText,
    this.promptFa,
    this.emoji,
    this.explanationEn,
    this.explanationFa,
    this.wordId,
  });

  final String id;
  final ChallengeKind kind;

  /// Main instruction, definition, word or fill-in-the-blank prompt.
  final String prompt;

  /// Unified choices container:
  /// - Multiple choice modes: candidate answers (includes [correctAnswer]).
  /// - Spelling: shuffled letters including decoys.
  /// - Sentence order: shuffled word tokens.
  final List<String> options;

  /// Exact expected answer string.
  final String correctAnswer;

  /// Text passed to TTS pronunciation on reveal/correct.
  final String spokenText;

  /// Optional Persian hint or translation support.
  final String? promptFa;

  final String? emoji;

  /// Pedagogical explanation shown during feedback.
  final String? explanationEn;
  final String? explanationFa;

  /// Linked vocabulary word for SM-2 Spaced Repetition tracking.
  final String? wordId;

  @override
  List<Object?> get props => [
        id,
        kind,
        prompt,
        options,
        correctAnswer,
        spokenText,
        promptFa,
        emoji,
        explanationEn,
        explanationFa,
        wordId,
      ];
}

class SessionMistake extends Equatable {
  const SessionMistake({
    required this.promptSummary,
    required this.correctAnswer,
    this.explanation,
    this.emoji,
  });

  final String promptSummary;
  final String correctAnswer;
  final String? explanation;
  final String? emoji;

  @override
  List<Object?> get props => [promptSummary, correctAnswer, explanation, emoji];
}
