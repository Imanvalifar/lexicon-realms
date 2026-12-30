import 'package:audio_service/audio_service.dart' as media;
import 'package:flutter/foundation.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

import 'cubit/playback_cubit.dart';
import 'cubit/playback_state.dart';

/// Mirror the reader's clock. Speech has real utterance boundaries, but no
/// verified wall-clock offsets. Apple renders rewind as a timed interval.
media.PlaybackState systemControls(PlaybackCubit player, AppLocalizations l) {
  final state = player.state;
  final active = state.playing || state.busy;
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final jumps = !state.speaking || android;
  final toggle = active
      ? media.MediaControl.pause.copyWith(label: l.libraryPause)
      : media.MediaControl.play.copyWith(label: l.libraryPlay);
  final stop = media.MediaControl.stop.copyWith(label: l.storyStop);
  final previous = media.MediaControl.skipToPrevious.copyWith(
    label: l.libraryPrevious,
  );
  final next = media.MediaControl.skipToNext.copyWith(label: l.libraryNext);
  final back = media.MediaControl.rewind.copyWith(
    label: state.speaking ? l.libraryPreviousSentence : l.libraryRewind,
    androidIcon: state.speaking ? null : 'drawable/ic_back_15',
  );
  final forward = media.MediaControl.fastForward.copyWith(
    label: state.speaking ? l.libraryNextSentence : l.libraryForward,
    androidIcon: state.speaking ? null : 'drawable/ic_ahead_15',
  );
  final canBack = jumps && player.canJump(-1);
  final canForward = jumps && player.canJump(1);
  final canPrevious = !state.busy && player.canMove(-1);
  final canNext = !state.busy && player.canMove(1);
  // API 33+ uses session actions, with at most two free slots between
  // chapters. Keep Stop first among audio_service's converted custom actions.
  // Legacy MediaStyle shows at most five buttons. The other chapter action
  // stays available to Bluetooth clients through the session action mask.
  final controls = [
    stop,
    if (canBack) back,
    toggle,
    if (canForward) forward,
    if (canNext) next,
    if (canPrevious && !(android && canNext && canBack && canForward)) previous,
  ];
  final compact = [
    if (canBack) back else if (controls.contains(previous)) previous,
    toggle,
    if (canForward) forward else if (canNext) next,
  ];
  if (compact.length < 3) compact.add(stop);
  final duration = player.totalMs;
  final position = duration > 0 ? player.elapsedMs : player.positionMs.value;
  return media.PlaybackState(
    controls: controls,
    androidCompactActionIndices: compact.map(controls.indexOf).toList(),
    systemActions: {
      if (canPrevious) media.MediaAction.skipToPrevious,
      if (canNext) media.MediaAction.skipToNext,
      if (player.canSeek) media.MediaAction.seek,
      // The Darwin adapter exposes playback rate. On Android the pinned
      // adapter forwards an unmatched action bit for setSpeed.
      if (!android && !kIsWeb && !state.busy && !state.speaking)
        media.MediaAction.setSpeed,
    },
    processingState: switch (state.status) {
      PlayerStatus.loading => media.AudioProcessingState.loading,
      PlayerStatus.buffering => media.AudioProcessingState.buffering,
      _ => media.AudioProcessingState.ready,
    },
    playing: active,
    speed: android && (state.speaking || state.busy) ? 0 : state.rate,
    updatePosition: Duration(milliseconds: position),
  );
}
