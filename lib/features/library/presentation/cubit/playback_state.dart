import '../../domain/listening_title.dart';
import '../../domain/reading_position.dart';

enum PlayerStatus {
  idle,
  loading,
  playing,
  buffering,
  paused,
  complete,
  failed,
}

enum PlaybackIssue {
  recording,
  unavailable,
  voice,
  noVoice,
  disabled,
  storage,
  noPersian,
  noEnglish,
  noPair,
}

class PlaybackState {
  const PlaybackState({
    this.title,
    this.index = 0,
    this.mode = NarrationMode.recording,
    this.status = PlayerStatus.idle,
    this.rate = 1,
    this.issue,
    this.unit = 0,
    this.unitCount = 0,
    this.utterance,
    this.tokenId,
    this.persianRange,
    this.sleepUntil,
    this.sleepAtEnd = false,
  });
  final ListeningTitle? title;
  final int index;
  final NarrationMode mode;
  final PlayerStatus status;
  final double rate;
  final PlaybackIssue? issue;
  final int unit;
  final int unitCount;
  final Utterance? utterance;
  final String? tokenId;
  final (int, int)? persianRange;
  final DateTime? sleepUntil;
  final bool sleepAtEnd;

  ListeningPart? get part => title?.parts.elementAtOrNull(index);
  String? get uid => title?.item.uid;
  bool get playing =>
      status == PlayerStatus.playing || status == PlayerStatus.buffering;
  bool get busy =>
      status == PlayerStatus.loading || status == PlayerStatus.buffering;
  bool get speaking => mode != NarrationMode.recording;
  bool get hasTimer => sleepAtEnd || sleepUntil != null;

  PlaybackState copyWith({
    PlayerStatus? status,
    double? rate,
    PlaybackIssue? issue,
    bool clearIssue = false,
    int? unit,
    int? unitCount,
    Utterance? utterance,
    String? tokenId,
    (int, int)? persianRange,
    bool clearWord = false,
    DateTime? sleepUntil,
    bool? sleepAtEnd,
    bool clearTimer = false,
  }) => PlaybackState(
    title: title,
    index: index,
    mode: mode,
    status: status ?? this.status,
    rate: rate ?? this.rate,
    issue: clearIssue ? null : issue ?? this.issue,
    unit: unit ?? this.unit,
    unitCount: unitCount ?? this.unitCount,
    utterance: utterance ?? this.utterance,
    tokenId: clearWord ? null : tokenId ?? this.tokenId,
    persianRange: clearWord ? null : persianRange ?? this.persianRange,
    sleepUntil: clearTimer ? null : sleepUntil ?? this.sleepUntil,
    sleepAtEnd: clearTimer ? false : sleepAtEnd ?? this.sleepAtEnd,
  );
}
