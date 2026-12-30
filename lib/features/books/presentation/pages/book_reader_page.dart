import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/domain/reading_position.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/playback_state.dart';
import 'package:lexicon_realms/features/library/presentation/library_actions.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/mini_player.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reader_tools.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/book_reader_cubit.dart';
import '../cubit/book_reader_state.dart';
import '../widgets/book_chapter_audio_bar.dart';
import '../widgets/book_chapter_header.dart';
import '../widgets/book_chapter_text_view.dart';
import '../widgets/book_download_text_prompt.dart';

final class BookReaderPage extends StatefulWidget {
  const BookReaderPage({
    super.key,
    required this.bookUid,
    this.item,
    this.initial,
  });
  final String bookUid;
  final LibraryItem? item;
  final ReadingPosition? initial;
  @override
  State<BookReaderPage> createState() => _BookReaderPageState();
}

class _BookReaderPageState extends State<BookReaderPage> with ReadingCursor {
  final _cubit = sl<BookReaderCubit>();
  final _session = sl<PlaybackCubit>();
  late final StreamSubscription<PlaybackState> _follow;
  double _pending = 0;
  bool _ready = false;
  @override
  LibraryItem? get currentItem =>
      widget.item ??
      (_cubit.state.book == null ? null : LibraryItem.book(_cubit.state.book!));

  @override
  void initState() {
    super.initState();
    final chapters = widget.item?.chapters;
    final requested = widget.initial?.part;
    final number =
        chapters?.where((c) => c.number == requested).firstOrNull?.number ??
        chapters?.firstOrNull?.number ??
        1;
    _pending = widget.initial?.scroll ?? 0;
    unawaited(_cubit.openBook(widget.bookUid, chapterNumber: number));
    _follow = _session.stream
        .where((s) => s.uid == widget.bookUid && s.playing)
        .map((s) => s)
        .distinct((a, b) => a.index == b.index)
        .listen((s) {
          if (mounted && _cubit.state.chapterNumber != s.part!.number) {
            _change(s.part!.number);
          }
        });
  }

  @override
  ReadingPosition? currentPosition() {
    if (!_ready || !scroll.hasClients) return null;
    final max = scroll.position.maxScrollExtent;
    return ReadingPosition(
      uid: widget.bookUid,
      activity: Activity.read,
      part: _cubit.state.chapterNumber,
      scroll: max > 0 ? (scroll.offset / max).clamp(0, 1) : 0,
    );
  }

  void _change(int number, {double offset = 0}) {
    unawaited(flushCursor());
    setState(() => _ready = false);
    _pending = offset;
    unawaited(_cubit.selectChapter(number));
  }

  @override
  void restore(ReadingPosition mark) => _change(mark.part, offset: mark.scroll);
  void _restoreCurrent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      scroll.jumpTo(scroll.position.maxScrollExtent * _pending);
      setState(() => _ready = true);
      trackCursor();
    });
  }

  @override
  void dispose() {
    unawaited(_follow.cancel());
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: context.paper,
      bottomNavigationBar: const LibraryMiniPlayer(),
      appBar: readerBar(
        ready: _ready,
        onListen: () {
          final item = currentItem;
          if (item == null) return;
          listenItem(
            context,
            item,
            part: _cubit.state.chapterNumber,
            expand: false,
            mode: NarrationMode.english,
          );
        },
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<BookReaderCubit, BookReaderState>(
          bloc: _cubit,
          listenWhen: (a, b) => a.chapterVersion != b.chapterVersion && !_ready,
          listener: (_, _) => _restoreCurrent(),
          builder: (context, state) {
            if (state.error != null) {
              return Center(child: Text(l.libraryUnavailableItem));
            }
            final item = currentItem;
            if (!state.loading && item != null && !item.savedText) {
              return BookDownloadTextPrompt(item);
            }
            if (state.loading || item == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.tokens.isEmpty) {
              return Center(child: Text(l.libraryUnavailableItem));
            }
            final chapters = item.chapters;
            final index = chapters.indexWhere(
              (c) => c.number == state.chapterNumber,
            );
            if (index < 0) return Center(child: Text(l.libraryUnavailableItem));
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                // Calculate the exact chapter height before restoring a saved
                // fraction and offering the guide. A lazy list can estimate
                // the short footer as another chapter and jump to its end.
                child: SingleChildScrollView(
                  controller: scroll,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BookChapterHeader(
                        item: item,
                        chapterNumber: state.chapterNumber,
                        onChanged: _change,
                      ),
                      GuideTarget(
                        GuideId.reader,
                        0,
                        child: BookChapterTextView(
                          cubit: _cubit,
                          uid: widget.bookUid,
                        ),
                      ),
                      BookChapterAudioBar(
                        item: item,
                        index: index,
                        onChanged: _change,
                        onFinish: finish,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
