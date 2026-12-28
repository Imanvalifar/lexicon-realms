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
import '../widgets/book_chapter_audio_bar.dart';
import '../widgets/book_chapter_header.dart';
import '../widgets/book_chapter_text_view.dart';
import '../widgets/book_download_text_prompt.dart';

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
                                    BookChapterHeader(
                                      book: book,
                                      chapterNumber: state.chapterNumber,
                                      l10n: l10n,
                                    ),
                                    BookChapterTextView(cubit: _cubit),
                                  ],
                                )
                              : BookDownloadTextPrompt(
                                  book: book,
                                  downloading: state.isDownloadingText,
                                  progress: state.textProgress,
                                  onDownload: _cubit.downloadText,
                                  l10n: l10n,
                                ),
                        ),
                        BookChapterAudioBar(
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
