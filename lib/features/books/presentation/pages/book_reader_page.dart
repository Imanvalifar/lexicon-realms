import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book_models.dart';
import '../cubit/book_reader_cubit.dart';
import '../cubit/book_reader_state.dart';
import '../widgets/book_chapter_text_view.dart';

final class BookReaderPage extends StatefulWidget {
  const BookReaderPage({super.key, required this.bookUid});

  final String bookUid;

  @override
  State<BookReaderPage> createState() => _BookReaderPageState();
}

class _BookReaderPageState extends State<BookReaderPage> {
  late final BookReaderCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = sl<BookReaderCubit>()..openBook(widget.bookUid);
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  void _showChapters(BookReaderState state) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.bgSurface,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: _cubit,
        child: BlocBuilder<BookReaderCubit, BookReaderState>(
          builder: (ctx, liveState) {
            final book = liveState.book;
            if (book == null) return const SizedBox.shrink();
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (liveState.isDownloadingAudio)
                    LinearProgressIndicator(
                      value: liveState.audioProgress > 0
                          ? liveState.audioProgress
                          : null,
                    ),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: book.chapters.length,
                      itemBuilder: (ctx, i) {
                        final ch = book.chapters[i];
                        final selected = ch.number == liveState.chapterNumber;
                        return ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          tileColor: selected
                              ? AppColors.primary.withValues(alpha: 0.18)
                              : null,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.25,
                            ),
                            child: Text('${ch.number}'),
                          ),
                          title: Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              ch.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (ch.durationSeconds != null)
                                _formatDuration(ch.durationSeconds!),
                              if (ch.isDownloaded) l10n.storyAudioOfflineBadge,
                            ].join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!kIsWeb &&
                                  !ch.isDownloaded &&
                                  ch.listenUrl.isNotEmpty)
                                IconButton(
                                  tooltip: l10n.booksDownloadChapter,
                                  onPressed: liveState.isDownloadingAudio
                                      ? null
                                      : () => unawaited(
                                          _cubit.downloadChapterAudio(
                                            ch.number,
                                          ),
                                        ),
                                  icon: const Icon(
                                    Icons.download_for_offline_rounded,
                                    color: AppColors.accent,
                                  ),
                                ),
                              IconButton(
                                tooltip: l10n.storyPlayNarration,
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  unawaited(_cubit.playChapter(ch.number));
                                },
                                icon: const Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.of(ctx).pop();
                            unawaited(_cubit.selectChapter(ch.number));
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _showLegalDialog(BookLegalMetadata legal) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.booksLegalInfo),
        content: SingleChildScrollView(
          child: SelectableText(
            '${l10n.storiesTitle}: ${legal.originalTitle}\n'
            '${l10n.booksSourceGutenberg} / ${l10n.booksSourceLibrivox}: ${legal.sourceProviders.join(' + ')}\n'
            'Author: ${legal.author}\n'
            '${l10n.booksReader}: ${legal.reader}\n'
            '${l10n.booksRecordingUrl}: ${legal.recordingUrl}\n'
            '${l10n.booksSourceTextUrl}: ${legal.sourceTextUrl}\n'
            '${l10n.booksCopyrightStatus}: ${legal.copyrightStatus}\n'
            '${l10n.booksLicenseStatus}: ${legal.licenseVerificationStatus.label}\n\n'
            '${l10n.booksAttribution}:\n${legal.attribution}',
            style: const TextStyle(fontSize: 12.5, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(MaterialLocalizations.of(ctx).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  static String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<BookReaderCubit, BookReaderState>(
            listenWhen: (p, n) =>
                p.audioNotice != n.audioNotice && n.audioNotice != null,
            listener: (context, state) {
              final msg = state.audioNotice == 'no_audio_source'
                  ? l10n.booksNoAudioSource
                  : (state.audioNotice == 'audio_download_failed'
                        ? l10n.booksAudioDownloadFailed
                        : l10n.booksPlaybackFailed);
              final detail = state.audioNoticeDetail;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    detail != null && detail.isNotEmpty
                        ? '$msg\n($detail)'
                        : msg,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 6),
                  action: state.audioNotice == 'audio_download_failed'
                      ? SnackBarAction(
                          label: l10n.storyRetry,
                          onPressed: _cubit.downloadCurrentChapterAudio,
                        )
                      : SnackBarAction(
                          label: l10n.booksTtsSpeak,
                          onPressed: _cubit.speakChapterWithTts,
                        ),
                ),
              );
              _cubit.clearAudioNotice();
            },
          ),
          BlocListener<BookReaderCubit, BookReaderState>(
            listenWhen: (p, n) => p.textDownloadNotice != n.textDownloadNotice,
            listener: (context, state) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.booksTextDownloadFailed),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
        child: BlocBuilder<BookReaderCubit, BookReaderState>(
          builder: (context, state) {
            final book = state.book;
            return Scaffold(
              backgroundColor: AppColors.bgDeep,
              appBar: AppBar(
                backgroundColor: AppColors.bgDeep,
                elevation: 0,
                title: Text(
                  book?.title ?? l10n.booksTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  if (book != null && book.chapters.isNotEmpty)
                    IconButton(
                      tooltip: l10n.booksChapters,
                      onPressed: () => _showChapters(state),
                      icon: const Icon(
                        Icons.list_alt_rounded,
                        color: AppColors.accent,
                      ),
                    ),
                  if (book != null)
                    IconButton(
                      tooltip: l10n.booksLegalInfo,
                      onPressed: () => _showLegalDialog(book.legal),
                      icon: const Icon(
                        Icons.gavel_rounded,
                        color: AppColors.gold,
                      ),
                    ),
                ],
              ),
              body: state.loading
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.error!, textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => _cubit.openBook(widget.bookUid),
                              child: Text(l10n.storyRetry),
                            ),
                          ],
                        ),
                      ),
                    )
                  : book == null
                  ? const SizedBox.shrink()
                  : Column(
                      children: [
                        if (state.isDownloadingText)
                          LinearProgressIndicator(value: state.textProgress),
                        Expanded(
                          child: book.textDownloaded
                              ? ListView(
                                  padding: const EdgeInsets.only(bottom: 100),
                                  children: [
                                    _BookChapterHeader(
                                      book: book,
                                      chapterNumber: state.chapterNumber,
                                      l10n: l10n,
                                    ),
                                    BookChapterTextView(cubit: _cubit),
                                  ],
                                )
                              : _DownloadTextPrompt(
                                  book: book,
                                  downloading: state.isDownloadingText,
                                  progress: state.textProgress,
                                  onDownload: _cubit.downloadText,
                                  l10n: l10n,
                                ),
                        ),
                        _ChapterAudioBar(
                          cubit: _cubit,
                          state: state,
                          l10n: l10n,
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _BookChapterHeader extends StatelessWidget {
  const _BookChapterHeader({
    required this.book,
    required this.chapterNumber,
    required this.l10n,
  });

  final MatchedBook book;
  final int chapterNumber;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ch = book.chapters
        .where((c) => c.number == chapterNumber)
        .firstOrNull;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.booksChapterLabel(chapterNumber),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          if (ch != null && ch.title.isNotEmpty)
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                ch.title,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          if (ch?.readerLine.isNotEmpty ?? false)
            Text(
              '${l10n.booksReader}: ${ch!.readerLine}',
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          if (book.editionWarning != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${l10n.booksEditionWarning}: ${book.editionWarning}',
                style: const TextStyle(fontSize: 11.5, color: AppColors.gold),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DownloadTextPrompt extends StatelessWidget {
  const _DownloadTextPrompt({
    required this.book,
    required this.downloading,
    required this.progress,
    required this.onDownload,
    required this.l10n,
  });

  final MatchedBook book;
  final bool downloading;
  final double progress;
  final VoidCallback onDownload;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              size: 64,
              color: AppColors.accent,
            ),
            const SizedBox(height: 16),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(book.authorLine, textAlign: TextAlign.center),
            if (book.legal.reader.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                '${l10n.booksReader}: ${book.legal.reader}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                if (book.gutenbergId != null)
                  _pill(
                    '${l10n.booksSourceGutenberg} #${book.gutenbergId}',
                    AppColors.success,
                  ),
                if (book.librivoxId != null)
                  _pill(
                    '${l10n.booksSourceLibrivox} #${book.librivoxId}',
                    AppColors.primary,
                  ),
                if (book.matchedByTextSource)
                  _pill(l10n.booksMatchedBySource, AppColors.accent),
                _pill(
                  book.legal.licenseVerificationStatus.label,
                  AppColors.gold,
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (downloading)
              LinearProgressIndicator(value: progress > 0 ? progress : null),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: downloading ? null : onDownload,
              icon: const Icon(Icons.cloud_download_rounded),
              label: Text(l10n.booksDownloadText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: color),
    ),
  );
}

class _ChapterAudioBar extends StatelessWidget {
  const _ChapterAudioBar({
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
                      (canDownloadAudio || currentChapter?.isDownloaded == true))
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
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 0.75, child: Text('0.75×')),
                      PopupMenuItem(value: 1.0, child: Text('1.0×')),
                      PopupMenuItem(value: 1.25, child: Text('1.25×')),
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
