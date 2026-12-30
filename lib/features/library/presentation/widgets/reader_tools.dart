import 'dart:async';

import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../../story_reader/domain/entities/reader_word_status.dart';
import '../../../story_reader/presentation/theme/story_reader_theme.dart';
import '../../domain/library_item.dart';
import '../../domain/reading_position.dart';
import '../cubit/playback_cubit.dart';
import '../library_actions.dart';
import '../pages/reader_settings_page.dart';
import 'reading_theme.dart';

/// Read progress is independent of listening time. Store a fraction inside
/// the current section so changes of font size do not invalidate the cursor.
mixin ReadingCursor<T extends StatefulWidget> on State<T> {
  final scroll = ScrollController();
  late final AppLifecycleListener _life;
  Timer? _debounce;
  StreamSubscription<bool>? _listening;
  ReadingPosition? _latest;
  bool _finished = false;
  ReadingPosition? currentPosition();
  void restore(ReadingPosition mark);
  LibraryItem? get currentItem;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onInactive: flushCursor);
    if (sl.isRegistered<PlaybackCubit>()) {
      _listening = sl<PlaybackCubit>().stream
          .map((state) => state.title == null)
          .distinct()
          .listen((closed) {
            if (closed) unawaited(flushCursor());
          });
    }
    scroll.addListener(trackCursor);
  }

  void trackCursor() {
    if (!mounted || !scroll.hasClients || _finished) return;
    final position = currentPosition();
    if (position == null) return;
    _latest = position;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), flushCursor);
  }

  Future<void> flushCursor() async {
    _debounce?.cancel();
    final mark = _latest;
    if (mark == null || !sl.isRegistered<ProgressStore>()) return;
    _latest = null;
    try {
      await sl<ProgressStore>().save(mark);
    } catch (_) {
      if (mounted) context.notice(context.l10n.libraryStorageError);
    }
  }

  Future<void> finish() async {
    final item = currentItem;
    if (item == null || item.partCount == 0) return;
    _finished = true;
    _latest = ReadingPosition(
      uid: item.uid,
      activity: Activity.read,
      part: item.numberAt(item.partCount - 1),
      completed: true,
      scroll: 1,
    );
    await flushCursor();
    if (!mounted) return;
    context.notice(
      context.junior
          ? context.l10n.libraryWellDone
          : context.l10n.libraryFinished,
    );
    Navigator.maybePop(context);
  }

  PreferredSizeWidget readerBar({
    required VoidCallback onListen,
    required bool ready,
  }) {
    final l = context.l10n;
    final item = currentItem;
    return ReadingBar(
      l.booksReader,
      actions: [
        if (item != null) ...[
          GuideButton(GuideId.reader, ready: ready),
          GuideTarget(
            GuideId.reader,
            2,
            child: IconButton(
              tooltip: l.listen,
              onPressed: onListen,
              icon: const Icon(Icons.headphones_rounded),
            ),
          ),
          GuideTarget(
            GuideId.reader,
            1,
            child: IconButton(
              tooltip: l.libraryNewBookmark,
              onPressed: () => addBookmark(context, currentPosition()),
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
          ),
          IconButton(
            tooltip: l.libraryBookmarks,
            onPressed: () => showBookmarks(context, item, onRead: restore),
            icon: const Icon(Icons.bookmarks_outlined),
          ),
          IconButton(
            tooltip: l.librarySettings,
            onPressed: () => showReaderSettings(context),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ],
    );
  }

  @override
  void dispose() {
    _life.dispose();
    unawaited(_listening?.cancel());
    unawaited(flushCursor());
    scroll.dispose();
    super.dispose();
  }
}

TextStyle wordStyle(
  BuildContext context,
  ReaderWordStatus status, {
  bool spoken = false,
  bool sentence = false,
}) {
  final theme =
      Theme.of(context).extension<StoryReaderTheme>() ??
      const StoryReaderTheme.defaults();
  if (spoken) return theme.styleFor(status, isPlayback: true);
  final show = context.reader.highlightWords;
  final effective = show ? status : ReaderWordStatus.known;
  if (effective == ReaderWordStatus.unknown) {
    final color = context.darkPaper
        ? const Color(0xFFC0E7FF)
        : const Color(0xFF005A79);
    return TextStyle(
      color: color,
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: color.withValues(alpha: .7),
      backgroundColor: sentence ? context.accent.withValues(alpha: .22) : null,
    );
  }
  final base = theme.styleFor(effective);
  final color = context.darkPaper
      ? base.color
      : switch (effective) {
          ReaderWordStatus.unknown => const Color(0xFF005A87),
          ReaderWordStatus.learning => const Color(0xFF88430A),
          ReaderWordStatus.ignored => context.muted,
          ReaderWordStatus.known => context.ink,
        };
  return base.copyWith(
    color: color,
    decorationColor: color,
    backgroundColor: sentence ? context.accent.withValues(alpha: .22) : null,
  );
}
