import 'package:equatable/equatable.dart';

import '../../domain/entities/story_models.dart';

final class StoryReaderState extends Equatable {
  const StoryReaderState({
    this.loading = true,
    this.downloading = false,
    this.error,
    this.summary,
    this.sections = const [],
    this.sectionVersions = const {},
    this.activeTokenId,
    this.activeSectionId,
    this.isPlaying = false,
    this.audioLoading = false,
    this.playbackSectionIndex = 0,
    this.playbackAll = false,
    this.playbackRate = 1.0,
    this.audioNotice,
  });

  final bool loading;
  final bool downloading;
  final String? error;
  final StorySummary? summary;
  final List<TokenizedSection> sections;

  /// Per-section version counters. Only sections whose tokens changed status
  /// or contain the active spoken word increment their version, allowing O(1)
  /// `buildWhen` checks that skip untouched paragraphs.
  final Map<String, int> sectionVersions;

  /// Spoken word token ID — non-null ONLY when verified timings exist.
  final String? activeTokenId;
  final String? activeSectionId;
  final bool isPlaying;
  final bool audioLoading;
  final int playbackSectionIndex;
  final bool playbackAll;
  final double playbackRate;
  final String? audioNotice;

  @override
  List<Object?> get props => [
    loading,
    downloading,
    error,
    summary,
    sections,
    sectionVersions,
    activeTokenId,
    activeSectionId,
    isPlaying,
    audioLoading,
    playbackSectionIndex,
    playbackAll,
    playbackRate,
    audioNotice,
  ];

  StoryReaderState copyWith({
    bool? loading,
    bool? downloading,
    String? error,
    bool clearError = false,
    StorySummary? summary,
    List<TokenizedSection>? sections,
    Map<String, int>? sectionVersions,
    String? activeTokenId,
    bool clearActiveToken = false,
    String? activeSectionId,
    bool clearActiveSection = false,
    bool? isPlaying,
    bool? audioLoading,
    int? playbackSectionIndex,
    bool? playbackAll,
    double? playbackRate,
    String? audioNotice,
    bool clearAudioNotice = false,
  }) {
    return StoryReaderState(
      loading: loading ?? this.loading,
      downloading: downloading ?? this.downloading,
      error: clearError ? null : (error ?? this.error),
      summary: summary ?? this.summary,
      sections: sections ?? this.sections,
      sectionVersions: sectionVersions ?? this.sectionVersions,
      activeTokenId: clearActiveToken
          ? null
          : (activeTokenId ?? this.activeTokenId),
      activeSectionId: clearActiveSection
          ? null
          : (activeSectionId ?? this.activeSectionId),
      isPlaying: isPlaying ?? this.isPlaying,
      audioLoading: audioLoading ?? this.audioLoading,
      playbackSectionIndex: playbackSectionIndex ?? this.playbackSectionIndex,
      playbackAll: playbackAll ?? this.playbackAll,
      playbackRate: playbackRate ?? this.playbackRate,
      audioNotice: clearAudioNotice ? null : (audioNotice ?? this.audioNotice),
    );
  }
}
