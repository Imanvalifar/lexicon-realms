import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/constants/narration_speed.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/story_reader_cubit.dart';
import '../cubit/story_reader_state.dart';

class StoryNarrationBar extends StatelessWidget {
  const StoryNarrationBar({
    super.key,
    required this.cubit,
    required this.downloadingAudio,
    required this.audioProgress,
    required this.onDownloadAudio,
  });

  final StoryReaderCubit cubit;
  final bool downloadingAudio;
  final double audioProgress;
  final VoidCallback onDownloadAudio;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: AppColors.bgSurface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (downloadingAudio)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  child: LinearProgressIndicator(value: audioProgress),
                ),
              AnimatedBuilder(
                animation: Listenable.merge([
                  cubit.positionMs,
                  cubit.durationMs,
                ]),
                builder: (context, child) {
                  final pos = cubit.positionMs.value;
                  final dur = cubit.durationMs.value > 0
                      ? cubit.durationMs.value
                      : pos;
                  return SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 3,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 8,
                      ),
                    ),
                    child: Slider(
                      min: 0,
                      max: (dur > pos ? dur : pos + 1).toDouble(),
                      value: pos.clamp(0, dur > 0 ? dur : pos).toDouble(),
                      onChanged: (v) => cubit.seekTo(v.round()),
                    ),
                  );
                },
              ),
              BlocBuilder<StoryReaderCubit, StoryReaderState>(
                bloc: cubit,
                buildWhen: (p, n) =>
                    p.isPlaying != n.isPlaying ||
                    p.audioLoading != n.audioLoading ||
                    p.playbackRate != n.playbackRate ||
                    p.playbackSectionIndex != n.playbackSectionIndex,
                builder: (context, state) {
                  return Row(
                    children: [
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        onPressed: state.audioLoading
                            ? null
                            : cubit.togglePlayPause,
                        icon: state.audioLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(
                                state.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: l10n.storyPlayNarration,
                        onPressed: () => cubit.playAllFromCurrent(),
                        icon: const Icon(
                          Icons.playlist_play_rounded,
                          color: AppColors.accent,
                        ),
                      ),
                      IconButton(
                        onPressed: () => cubit.playSection(
                          state.playbackSectionIndex + 1 < state.sections.length
                              ? state.playbackSectionIndex + 1
                              : 0,
                        ),
                        icon: const Icon(
                          Icons.skip_next_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${state.playbackSectionIndex + 1}/${state.sections.isEmpty ? 1 : state.sections.length}  •  ${state.playbackRate.toStringAsFixed(2)}×',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      PopupMenuButton<double>(
                        tooltip: l10n.storyReadSpeed,
                        onSelected: (v) => cubit.setPlaybackRate(v),
                        itemBuilder: (_) => [
                          for (final speed in NarrationSpeed.values)
                            PopupMenuItem(
                              value: speed.rate,
                              child: Text(speed.label),
                            ),
                        ],
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            Icons.speed_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.storyUseTts,
                        onPressed: () =>
                            cubit.speakSectionTts(state.playbackSectionIndex),
                        icon: const Icon(
                          Icons.record_voice_over_rounded,
                          color: AppColors.gold,
                        ),
                      ),
                      if (!kIsWeb)
                        IconButton(
                          tooltip: l10n.storyDownloadAudio,
                          onPressed: downloadingAudio ? null : onDownloadAudio,
                          icon: const Icon(
                            Icons.download_for_offline_rounded,
                            color: AppColors.success,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
