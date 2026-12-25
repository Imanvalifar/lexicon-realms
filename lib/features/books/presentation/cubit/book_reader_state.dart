import 'package:equatable/equatable.dart';

import '../../../story_reader/domain/entities/story_models.dart';
import '../../domain/entities/book_models.dart';

final class BookReaderState extends Equatable {
  const BookReaderState({
    this.loading = true,
    this.error,
    this.book,
    this.chapterNumber = 1,
    this.tokens = const [],
    this.chapterVersion = 0,
    this.isDownloadingText = false,
    this.textProgress = 0,
    this.isDownloadingAudio = false,
    this.audioProgress = 0,
    this.isPlaying = false,
    this.audioLoading = false,
    this.positionMs = 0,
    this.durationMs = 0,
    this.playbackRate = 1.0,
    this.audioNotice,
    this.audioNoticeDetail,
    this.textDownloadNotice = 0,
    this.activeTokenId,
  });

  final bool loading;
  final String? error;
  final MatchedBook? book;
  final int chapterNumber;
  final List<StoryToken> tokens;
  final int chapterVersion;
  final bool isDownloadingText;
  final double textProgress;
  final bool isDownloadingAudio;
  final double audioProgress;
  final bool isPlaying;
  final bool audioLoading;
  final int positionMs;
  final int durationMs;
  final double playbackRate;
  final String? audioNotice;
  final String? audioNoticeDetail;
  final int textDownloadNotice;
  final String? activeTokenId;

  @override
  List<Object?> get props => [
    loading,
    error,
    book,
    chapterNumber,
    tokens,
    chapterVersion,
    isDownloadingText,
    textProgress,
    isDownloadingAudio,
    audioProgress,
    isPlaying,
    audioLoading,
    positionMs,
    durationMs,
    playbackRate,
    audioNotice,
    audioNoticeDetail,
    textDownloadNotice,
    activeTokenId,
  ];

  BookReaderState copyWith({
    bool? loading,
    String? error,
    bool clearError = false,
    MatchedBook? book,
    int? chapterNumber,
    List<StoryToken>? tokens,
    int? chapterVersion,
    bool? isDownloadingText,
    double? textProgress,
    bool? isDownloadingAudio,
    double? audioProgress,
    bool? isPlaying,
    bool? audioLoading,
    int? positionMs,
    int? durationMs,
    double? playbackRate,
    String? audioNotice,
    String? audioNoticeDetail,
    bool clearAudioNotice = false,
    int? textDownloadNotice,
    String? activeTokenId,
    bool clearActiveToken = false,
  }) {
    return BookReaderState(
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
      book: book ?? this.book,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      tokens: tokens ?? this.tokens,
      chapterVersion: chapterVersion ?? this.chapterVersion,
      isDownloadingText: isDownloadingText ?? this.isDownloadingText,
      textProgress: textProgress ?? this.textProgress,
      isDownloadingAudio: isDownloadingAudio ?? this.isDownloadingAudio,
      audioProgress: audioProgress ?? this.audioProgress,
      isPlaying: isPlaying ?? this.isPlaying,
      audioLoading: audioLoading ?? this.audioLoading,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      playbackRate: playbackRate ?? this.playbackRate,
      audioNotice: clearAudioNotice ? null : (audioNotice ?? this.audioNotice),
      audioNoticeDetail: clearAudioNotice
          ? null
          : (audioNoticeDetail ?? this.audioNoticeDetail),
      textDownloadNotice: textDownloadNotice ?? this.textDownloadNotice,
      activeTokenId: clearActiveToken
          ? null
          : (activeTokenId ?? this.activeTokenId),
    );
  }
}
