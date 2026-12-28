import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/constants/narration_speed.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/book_reader_cubit.dart';
import '../cubit/book_reader_state.dart';

class BookChapterAudioBar extends StatelessWidget {
  const BookChapterAudioBar({
    super.key,
    required this.cubit,
    required this.state,
    required this.l10n,
  });

  final BookReaderCubit cubit;
  final BookReaderState state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final book = state.book;
    final totalChapters = book?.chapters.length ?? 1;
    final currentChapter = book?.chapters
        .where((c) => c.number == state.chapterNumber)
        .firstOrNull;
    final canDownloadAudio =
        currentChapter != null &&
        currentChapter.listenUrl.isNotEmpty &&
        !currentChapter.isDownloaded;
    return Material(
      color: AppColors.bgSurface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.isDownloadingAudio) ...[
                LinearProgressIndicator(
                  value: state.audioProgress > 0 ? state.audioProgress : null,
                ),
                Text(
                  '${(state.audioProgress * 100).round()}%',
                  style: const TextStyle(fontSize: 11, color: AppColors.accent),
                ),
              ],
              AnimatedBuilder(
                animation: Listenable.merge([
                  cubit.positionMs,
                  cubit.durationMs,
                ]),
                builder: (context, _) {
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
              Row(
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
                  IconButton(
                    onPressed: state.chapterNumber > 1
                        ? () => cubit.selectChapter(state.chapterNumber - 1)
                        : null,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  IconButton(
                    onPressed: state.chapterNumber < totalChapters
                        ? () => cubit.selectChapter(state.chapterNumber + 1)
                        : null,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                  Expanded(
                    child: Text(
                      '${l10n.booksChapterLabel(state.chapterNumber)} / $totalChapters',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (!kIsWeb &&
                      (canDownloadAudio ||
                          currentChapter?.isDownloaded == true))
                    IconButton(
                      tooltip: l10n.booksDownloadChapter,
                      onPressed: canDownloadAudio && !state.isDownloadingAudio
                          ? cubit.downloadCurrentChapterAudio
                          : null,
                      icon: Icon(
                        currentChapter?.isDownloaded == true
                            ? Icons.download_done_rounded
                            : Icons.download_for_offline_rounded,
                        color: currentChapter?.isDownloaded == true
                            ? AppColors.success
                            : AppColors.accent,
                      ),
                    ),
                  PopupMenuButton<double>(
                    onSelected: (v) => cubit.setPlaybackRate(v),
                    itemBuilder: (_) => [
                      for (final speed in NarrationSpeed.values)
                        PopupMenuItem(
                          value: speed.rate,
                          child: Text(speed.label),
                        ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${state.playbackRate.toStringAsFixed(2)}×',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.booksTtsSpeak,
                    onPressed: cubit.speakChapterWithTts,
                    icon: const Icon(
                      Icons.record_voice_over_rounded,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
