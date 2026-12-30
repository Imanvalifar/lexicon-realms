import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/playback_cubit.dart';
import '../cubit/playback_state.dart';
import 'reading_theme.dart';

class PlayerControls extends StatefulWidget {
  const PlayerControls(this.state, {super.key});
  final PlaybackState state;

  @override
  State<PlayerControls> createState() => _PlayerControlsState();
}

class _PlayerControlsState extends State<PlayerControls> {
  final player = sl<PlaybackCubit>();
  double? _drag;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = widget.state;
    final playing = s.playing || s.busy;
    final voice = s.speaking;
    final enabled = !s.busy && s.status != PlayerStatus.failed;
    Widget move(int d) => IconButton(
      tooltip: d < 0 ? l.libraryPrevious : l.libraryNext,
      onPressed: !s.busy && player.canMove(d) ? () => player.move(d) : null,
      color: context.ink,
      icon: Icon(
        d < 0 ? Icons.skip_previous_rounded : Icons.skip_next_rounded,
        size: 29,
      ),
    );
    Widget jump(int d) => IconButton(
      tooltip: voice
          ? (d < 0 ? l.libraryPreviousSentence : l.libraryNextSentence)
          : (d < 0 ? l.libraryRewind : l.libraryForward),
      onPressed: enabled && (voice ? player.canJump(d) : player.totalMs > 0)
          ? () => player.jump(d)
          : null,
      color: context.ink,
      icon: voice
          ? Icon(d < 0 ? Icons.fast_rewind_rounded : Icons.fast_forward_rounded)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  d < 0 ? Icons.replay_rounded : Icons.forward_rounded,
                  size: 22,
                ),
                const Text('15', style: TextStyle(fontSize: 11)),
              ],
            ),
    );
    return Column(
      children: [
        ValueListenableBuilder<int>(
          valueListenable: player.positionMs,
          builder: (context, _, _) {
            final max = voice ? s.unitCount - 1 : player.totalMs;
            final value =
                (_drag ?? (voice ? s.unit : player.elapsedMs).toDouble()).clamp(
                  0.0,
                  max > 0 ? max.toDouble() : 1.0,
                );
            String label(int n) =>
                voice ? l.librarySentence(n + 1) : clockLabel(n);
            return Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    label: l.librarySeek,
                    child: Slider(
                      value: value,
                      max: max > 0 ? max.toDouble() : 1,
                      divisions: voice && max > 0 ? max : null,
                      activeColor: context.accent,
                      inactiveColor: context.ink.withValues(alpha: .13),
                      semanticFormatterCallback: (v) => label(v.round()),
                      onChanged: !enabled || max <= 0
                          ? null
                          : (v) => setState(() => _drag = v),
                      onChangeEnd: (v) {
                        setState(() => _drag = null);
                        if (voice) {
                          player.seekUnit(v.round());
                        } else {
                          player.seekAcross(v.round());
                        }
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 24,
                      children: [
                        Text(
                          s.busy
                              ? (s.playing
                                    ? l.libraryBuffering
                                    : l.libraryPreparing)
                              : label(value.round()),
                          style: context.bodyCopy(14),
                        ),
                        if (max > 0)
                          Text(label(max), style: context.bodyCopy(14)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              move(-1),
              jump(-1),
              IconButton.filled(
                tooltip: playing ? l.libraryPause : l.libraryPlay,
                onPressed: player.toggle,
                style: IconButton.styleFrom(
                  backgroundColor: context.tint,
                  foregroundColor: const Color(0xFF17233D),
                  fixedSize: Size.square(context.junior ? 76 : 66),
                ),
                icon: Icon(
                  playing
                      ? Icons.pause_rounded
                      : s.status == PlayerStatus.failed
                      ? Icons.refresh_rounded
                      : Icons.play_arrow_rounded,
                  size: 39,
                ),
              ),
              jump(1),
              move(1),
            ],
          ),
        ),
      ],
    );
  }
}
