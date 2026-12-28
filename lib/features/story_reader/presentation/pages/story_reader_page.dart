import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/story_repository.dart';
import '../cubit/story_reader_cubit.dart';
import '../cubit/story_reader_state.dart';
import '../theme/story_reader_theme.dart';
import '../widgets/story_attribution_footer.dart';
import '../widgets/story_legend_bar.dart';
import '../widgets/story_narration_bar.dart';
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
                StoryLegendBar(theme: readerTheme),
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
                          return StoryAttributionFooter(summary: summary);
                        },
                      );
                    },
                  ),
                ),
                StoryNarrationBar(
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
