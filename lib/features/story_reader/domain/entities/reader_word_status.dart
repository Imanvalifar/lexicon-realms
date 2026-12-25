/// Explicit vocabulary knowledge states used for personalized story coloring.
///
/// Knowledge is keyed exclusively by the canonical Openjam lemma ID (`words.id`),
/// never by an inflected surface form and never by story content.
enum ReaderWordStatus {
  unknown,
  learning,
  known,
  ignored;

  String get wireName => name;

  static ReaderWordStatus fromWireName(String? raw) {
    return switch (raw) {
      'learning' => ReaderWordStatus.learning,
      'known' => ReaderWordStatus.known,
      'ignored' => ReaderWordStatus.ignored,
      _ => ReaderWordStatus.unknown,
    };
  }
}

/// Persisted knowledge record for one canonical lemma, merged with the player's
/// game/SRS `learning_progress` counters when resolving the effective status.
final class ReaderWordKnowledge {
  const ReaderWordKnowledge({
    required this.lemmaId,
    required this.lemma,
    required this.status,
    required this.explicit,
    required this.firstEncounteredAt,
    this.lastReviewedAt,
    this.encounters = 0,
    this.correctCount = 0,
    this.incorrectCount = 0,
  });

  final String lemmaId;
  final String lemma;
  final ReaderWordStatus status;

  /// True when the user explicitly chose this status (overrides auto derivation).
  final bool explicit;

  final DateTime firstEncounteredAt;
  final DateTime? lastReviewedAt;
  final int encounters;
  final int correctCount;
  final int incorrectCount;

  /// Pure rule for deriving a status when the user has not explicitly overridden it.
  ///
  /// New/unassessed words stay [ReaderWordStatus.unknown] (merely encountering
  /// them while reading does not silently mark them "learning"). Game progress
  /// from `learning_progress` promotes practiced words to `learning` and
  /// mastered words to `known`.
  static ReaderWordStatus deriveStatus({
    required ReaderWordStatus? explicitStatus,
    required int attempts,
    required double mastery,
    required int correctCount,
  }) {
    if (explicitStatus != null) return explicitStatus;
    if (attempts > 0 || correctCount > 0) {
      if (mastery >= 0.80) {
        return ReaderWordStatus.known;
      }
      return ReaderWordStatus.learning;
    }
    return ReaderWordStatus.unknown;
  }

  ReaderWordKnowledge copyWith({
    ReaderWordStatus? status,
    bool? explicit,
    int? encounters,
    int? correctCount,
    int? incorrectCount,
    DateTime? lastReviewedAt,
  }) {
    return ReaderWordKnowledge(
      lemmaId: lemmaId,
      lemma: lemma,
      status: status ?? this.status,
      explicit: explicit ?? this.explicit,
      firstEncounteredAt: firstEncounteredAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      encounters: encounters ?? this.encounters,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
    );
  }
}
