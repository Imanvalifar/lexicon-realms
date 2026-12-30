import 'dart:async';

import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../books/presentation/pages/book_reader_page.dart';
import '../../story_reader/presentation/pages/story_reader_page.dart';
import '../data/listening_catalog.dart';
import '../data/segment_buffer.dart';
import '../domain/library_item.dart';
import '../domain/reader_preferences.dart';
import '../domain/reading_position.dart';
import 'cubit/download_cubit.dart';
import 'cubit/library_cubit.dart';
import 'cubit/playback_cubit.dart';
import 'pages/details_page.dart';
import 'pages/player_page.dart';
import 'widgets/reading_theme.dart';

Future<void> showReadingRoute(BuildContext context, Widget page) async {
  final settings = page is PlayerPage
      ? const RouteSettings(name: PlayerPage.routeName)
      : null;
  final route = MediaQuery.disableAnimationsOf(context)
      ? PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (_, _, _) => ReadingTheme(child: page),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        )
      : MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ReadingTheme(child: page),
        );
  await Navigator.of(context).push(route);
  await sl<LibraryCubit>().refreshLocal();
}

Future<void> viewDetails(BuildContext context, LibraryItem item) =>
    showReadingRoute(context, DetailsPage(item));

Future<LibraryItem?> _ensureText(
  BuildContext context,
  LibraryItem entry,
) async {
  final shelf = sl<LibraryCubit>();
  final item = shelf.state.find(entry.uid) ?? entry;
  if (item.savedText) return item;
  final downloads = sl<DownloadCubit>();
  if (downloads.state[item.uid]?.busy == true) return null;
  final success = await downloads.start(item, DownloadKind.text);
  if (!success) {
    if (context.mounted &&
        downloads.state[item.uid]?.status != TransferStatus.cancelled) {
      context.notice(context.l10n.storyDownloadFailed);
    }
    return null;
  }
  await shelf.refreshLocal();
  final saved = shelf.state.find(item.uid);
  if (saved?.savedText != true && context.mounted) {
    context.notice(context.l10n.libraryUnavailableItem);
  }
  return saved?.savedText == true ? saved : null;
}

// Only request a small, reviewed parallel text when the reader chose it.
// A failed or cancelled transfer stays visible for explicit retry.
Future<LibraryItem> _pairedText(LibraryItem item) async {
  final file = item.edition?.persian;
  if (item.hasPersian || file == null || file.bytes > 64 * 1024) return item;
  final downloads = sl<DownloadCubit>();
  final shelf = sl<LibraryCubit>();
  if (!await canWarmNetwork()) return item;
  final current = shelf.state.find(item.uid);
  if (current == null || !current.savedText || current.hasPersian) {
    return current ?? item;
  }
  final transfer = downloads.state[item.uid];
  if (transfer?.busy == true || transfer?.retryable == true) return current;
  if (await downloads.start(current, DownloadKind.persian)) {
    await shelf.refreshLocal();
    return shelf.state.find(item.uid) ?? current;
  }
  return current;
}

Future<void> readItem(
  BuildContext context,
  LibraryItem entry, {
  ReadingPosition? at,
  int? part,
}) async {
  final item = await _ensureText(context, entry);
  if (item == null || !context.mounted) return;
  if (context.reader.language != ReadingMode.english) {
    unawaited(_pairedText(item));
  }
  ReadingPosition? start = at;
  if (part != null) {
    start = ReadingPosition(uid: item.uid, activity: Activity.read, part: part);
  }
  if (start == null) {
    try {
      start = await sl<ProgressStore>().find(item.uid, Activity.read);
    } catch (_) {
      if (context.mounted) context.notice(context.l10n.libraryStorageError);
    }
  }
  if (!context.mounted) return;
  if (start?.completed == true) start = null;
  await showReadingRoute(
    context,
    item.story != null
        ? StoryReaderPage(storyUid: item.uid, item: item, initial: start)
        : BookReaderPage(bookUid: item.uid, item: item, initial: start),
  );
}

Future<void> listenItem(
  BuildContext context,
  LibraryItem entry, {
  ReadingPosition? at,
  int? part,
  NarrationMode? mode,
  bool expand = true,
  bool onlyThisPart = false,
  bool resumeLast = false,
}) async {
  final player = sl<PlaybackCubit>();
  final selection = player.beginSelection();
  var item = await _ensureText(context, entry);
  if (item == null ||
      !context.mounted ||
      !player.selectionIsCurrent(selection) ||
      ModalRoute.of(context)?.isCurrent == false) {
    return;
  }
  try {
    if (context.reader.language != ReadingMode.english ||
        mode?.paired == true ||
        mode == NarrationMode.persian) {
      final original = item;
      item = await _pairedText(item)
          .timeout(const Duration(seconds: 3), onTimeout: () => original);
      if (!context.mounted ||
          !player.selectionIsCurrent(selection) ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
    }
    final same =
        player.state.uid == item.uid &&
        player.state.title?.item.hasPersian == item.hasPersian;
    if (same && at == null && part == null && mode == null) {
      if (!player.state.playing && !player.state.busy) {
        unawaited(player.toggle());
      }
      if (expand) await showPlayer(context);
      return;
    }
    final title = await sl<ListeningCatalog>().load(item);
    if (!context.mounted ||
        !player.selectionIsCurrent(selection) ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    if (title.parts.isEmpty) throw StateError('No readable chapters');
    if (resumeLast && at == null) {
      at = await sl<ProgressStore>().find(item.uid, Activity.listen);
      if (!context.mounted ||
          !player.selectionIsCurrent(selection) ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
    }
    final opening = player.open(
      title,
      part: part,
      resume: at,
      mode: mode,
      autoAdvance: !onlyThisPart,
    );
    if (expand) {
      await showReadingRoute(
        context,
        PlayerPage(opening: opening, requestedUid: item.uid),
      );
    } else {
      await opening;
    }
  } catch (_) {
    if (context.mounted) context.notice(context.l10n.libraryUnavailableItem);
  }
}

Future<void> showPlayer(BuildContext context) =>
    showReadingRoute(context, const PlayerPage());

Future<void> addBookmark(BuildContext context, ReadingPosition? current) async {
  if (current == null) return;
  try {
    await sl<ProgressStore>().bookmark(current);
    if (context.mounted) context.notice(context.l10n.libraryBookmarkAdded);
  } catch (_) {
    if (context.mounted) context.notice(context.l10n.libraryStorageError);
  }
}

Future<void> showBookmarks(
  BuildContext context,
  LibraryItem item, {
  ValueChanged<ReadingPosition>? onRead,
  ValueChanged<ReadingPosition>? onListen,
}) async {
  final store = sl<ProgressStore>();
  final labels = context.l10n;
  try {
    final entries = await store.bookmarks(item.uid);
    if (!context.mounted) return;
    final selected = await showModalBottomSheet<ReadingPosition>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: context.panel,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      labels.libraryBookmarks,
                      style: context.heading(21),
                    ),
                  ),
                  const GuideButton(GuideId.bookmarks),
                ],
              ),
              const SizedBox(height: 16),
              if (entries.isEmpty)
                GuideTarget(
                  GuideId.bookmarks,
                  0,
                  child: Text(
                    labels.libraryNoBookmarks,
                    style: context.bodyCopy(),
                  ),
                ),
              for (final entry in entries)
                GuideTarget.when(
                  entry == entries.first,
                  GuideId.bookmarks,
                  0,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      entry.activity == Activity.read
                          ? Icons.auto_stories_outlined
                          : Icons.headphones_rounded,
                      color: context.accent,
                    ),
                    title: Text(
                      context.partLabel(item, entry.part),
                      style: context.bodyCopy(16, context.ink),
                    ),
                    subtitle: Text(
                      entry.activity == Activity.read
                          ? '${labels.libraryReading} · ${(item.fraction(entry) * 100).round()}%'
                          : entry.mode == NarrationMode.recording
                          ? clockLabel(entry.milliseconds)
                          : labels.librarySentence(entry.sentence + 1),
                      style: context.bodyCopy(14),
                    ),
                    trailing: GuideTarget.when(
                      entry == entries.first,
                      GuideId.bookmarks,
                      1,
                      child: IconButton(
                        tooltip: labels.libraryDeleteBookmark,
                        color: context.muted,
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () async {
                          try {
                            await store.removeBookmark(entry.bookmarkId!);
                            if (ctx.mounted) {
                              update(() => entries.remove(entry));
                            }
                          } catch (_) {
                            if (ctx.mounted) {
                              ctx.notice(labels.libraryStorageError);
                            }
                          }
                        },
                      ),
                    ),
                    onTap: () => Navigator.pop(ctx, entry),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (!context.mounted || selected == null) return;
    if (selected.activity == Activity.listen) {
      if (onListen != null) return onListen(selected);
      await listenItem(context, item, at: selected);
    } else {
      if (onRead != null) return onRead(selected);
      await readItem(context, item, at: selected);
    }
  } catch (_) {
    if (context.mounted) context.notice(labels.libraryStorageError);
  }
}
