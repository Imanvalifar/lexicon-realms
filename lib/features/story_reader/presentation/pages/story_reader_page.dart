import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/story_models.dart';
import '../../domain/repositories/story_repository.dart';
import '../cubit/story_reader_cubit.dart';
import '../cubit/story_reader_state.dart';
import '../theme/story_reader_theme.dart';
import '../widgets/story_paragraph_view.dart';

final class StoryReaderPage extends StatefulWidget {
  const StoryReaderPage({super.key, required this.storyUid});

  final String storyUid;

  @override
  State<StoryReaderPage> createState() => _StoryReaderPageState();
}

class _StoryReaderPageState extends State<StoryReaderPage> {
  late final StoryReaderCubit _cubit;
  double _fontSize = 22.0;
  bool _underline = true;
  bool _downloadingAudio = false;
  double _audioProgress = 0;

  @override
  void initState() {
    super.initState();
    _cubit = sl<StoryReaderCubit>()..loadStory(widget.storyUid);
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _downloadAudio() async {
    if (_downloadingAudio) return;
    setState(() {
      _downloadingAudio = true;
      _audioProgress = 0;
    });
    final repo = sl<StoryRepository>();
    final l10n = context.l10n;
    try {
      await repo.downloadAudio(
        widget.storyUid,
        onProgress: (p) => setState(() => _audioProgress = p),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.storyDownloadAudioDone)));
      await _cubit.loadStory(widget.storyUid);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.storyDownloadAudioPartial)));
      await _cubit.loadStory(widget.storyUid);
    } finally {
      if (mounted) setState(() => _downloadingAudio = false);
    }
  }

  void _showReadingSettings() {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bgSurface,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.storyTextSize,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                Slider(
                  min: 17,
                  max: 30,
                  divisions: 13,
                  value: _fontSize,
                  onChanged: (v) {
                    setModalState(() => _fontSize = v);
                    setState(() {});
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.storyLegendUnknown),
                  value: _underline,
                  onChanged: (v) {
                    setModalState(() => _underline = v);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    final ext =
        baseTheme.extension<StoryReaderTheme>() ??
        const StoryReaderTheme.defaults();
    final readerTheme = ext.copyWith(
      baseFontSize: _fontSize,
      showUnknownUnderline: _underline,
    );
    final l10n = context.l10n;

    return BlocProvider.value(
      value: _cubit,
      child: Theme(
        data: baseTheme.copyWith(extensions: [readerTheme]),
        child: Scaffold(
          backgroundColor: AppColors.bgDeep,
          appBar: AppBar(
            backgroundColor: AppColors.bgDeep,
            elevation: 0,
            title: BlocBuilder<StoryReaderCubit, StoryReaderState>(
              bloc: _cubit,
              buildWhen: (p, n) => p.summary != n.summary,
              builder: (context, s) => Text(
                s.summary?.title ?? l10n.storiesTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            actions: [
              IconButton(
                tooltip: l10n.storyTextSize,
                onPressed: _showReadingSettings,
                icon: const Icon(
                  Icons.format_size_rounded,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          body: BlocListener<StoryReaderCubit, StoryReaderState>(
            bloc: _cubit,
            listenWhen: (p, n) =>
                p.audioNotice != n.audioNotice && n.audioNotice != null,
            listener: (context, state) {
              final msg = state.audioNotice == 'no_audio_source'
                  ? l10n.storyNoAudioNotice
                  : l10n.storyAudioFailedNotice;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(msg),
                  duration: const Duration(seconds: 4),
                  behavior: SnackBarBehavior.floating,
                  action: SnackBarAction(
                    label: l10n.storyUseTts,
                    onPressed: () =>
                        _cubit.speakSectionTts(state.playbackSectionIndex),
                  ),
                ),
              );
              _cubit.clearAudioNotice();
            },
            child: Column(
              children: [
                _LegendBar(theme: readerTheme),
                Expanded(
                  child: BlocBuilder<StoryReaderCubit, StoryReaderState>(
                    bloc: _cubit,
                    buildWhen: (p, n) =>
                        p.loading != n.loading ||
                        p.error != n.error ||
                        p.sections != n.sections ||
                        p.summary != n.summary,
                    builder: (context, state) {
                      if (state.loading && state.sections.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (state.error != null && state.sections.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  state.error!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () =>
                                      _cubit.loadStory(widget.storyUid),
                                  child: Text(l10n.storyRetry),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      final summary = state.summary;
                      return ListView.builder(
                        key: const PageStorageKey<String>('storyReaderScroll'),
                        padding: const EdgeInsets.only(top: 6, bottom: 24),
                        itemCount: state.sections.length + 1,
                        itemBuilder: (context, index) {
                          if (index < state.sections.length) {
                            final ts = state.sections[index];
                            return StoryParagraphView(
                              key: ValueKey(ts.section.id),
                              tokenized: ts,
                            );
                          }
                          if (summary == null) return const SizedBox.shrink();
                          return _AttributionFooter(summary: summary);
                        },
                      );
                    },
                  ),
                ),
                _NarrationBar(
                  cubit: _cubit,
                  downloadingAudio: _downloadingAudio,
                  audioProgress: _audioProgress,
                  onDownloadAudio: _downloadAudio,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendBar extends StatelessWidget {
  const _LegendBar({required this.theme});
  final StoryReaderTheme theme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          item(theme.unknownColor, l10n.storyLegendUnknown),
          item(theme.learningColor, l10n.storyLegendLearning),
          item(theme.knownColor, l10n.storyLegendKnown),
        ],
      ),
    );
  }
}

class _AttributionFooter extends StatelessWidget {
  const _AttributionFooter({required this.summary});
  final StorySummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.bgSurface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.storyLicenseLabel}: ${summary.license.code}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.accent,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              '${summary.attributionSummary}\n'
              '${summary.license.url}\n'
              '${summary.sourceUrl}',
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.left,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textMuted,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NarrationBar extends StatelessWidget {
  const _NarrationBar({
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
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 0.75, child: Text('0.75×')),
                          PopupMenuItem(value: 1.0, child: Text('1.0×')),
                          PopupMenuItem(value: 1.25, child: Text('1.25×')),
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
