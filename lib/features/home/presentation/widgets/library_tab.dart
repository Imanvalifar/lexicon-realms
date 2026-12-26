import 'dart:async';

import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/books/domain/entities/book_models.dart';
import 'package:lexicon_realms/features/books/domain/repositories/book_repository.dart';
import 'package:lexicon_realms/features/books/presentation/pages/book_library_page.dart';
import 'package:lexicon_realms/features/books/presentation/pages/book_reader_page.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/story_models.dart';
import 'package:lexicon_realms/features/story_reader/domain/repositories/story_repository.dart';
import 'package:lexicon_realms/features/story_reader/presentation/pages/story_library_page.dart';
import 'package:lexicon_realms/features/story_reader/presentation/pages/story_reader_page.dart';
import 'package:material_ui/material_ui.dart';

import 'library/library_book_card.dart';
import 'library/library_story_card.dart';

enum _LibraryFilter { all, stories, books, offline }

/// Unified Reading Library tab merging Illustrated Stories and Classic Books.
class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key});

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  late final StoryRepository _storyRepo = sl<StoryRepository>();
  late final BookRepository _bookRepo = sl<BookRepository>();
  final TextEditingController _searchCtrl = TextEditingController();

  _LibraryFilter _filter = _LibraryFilter.all;
  String _query = '';
  List<StorySummary> _stories = const [];
  Set<String> _downloadedStoryUids = const {};
  List<MatchedBook> _books = const [];
  bool _loading = true;
  final Set<String> _busyIds = {};
  final Map<String, double> _progress = {};

  @override
  void initState() {
    super.initState();
    unawaited(_loadAll());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    try {
      final downloadedStories = await _storyRepo.getOfflineStories();
      final downloadedBooks = await _bookRepo.getDownloadedBooks();
      List<StorySummary> catalog = const [];
      try {
        catalog = await _storyRepo.getCatalog();
      } catch (_) {}

      final mergedStories = <String, StorySummary>{
        for (final s in catalog) s.uid: s,
        for (final s in downloadedStories) s.uid: s,
      };
      if (mounted) {
        setState(() {
          _stories = mergedStories.values.toList();
          _downloadedStoryUids = {for (final s in downloadedStories) s.uid};
          _books = downloadedBooks;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _searchBooksOnline() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() => _loading = true);
    try {
      final found = await _bookRepo.search(q);
      final downloaded = await _bookRepo.getDownloadedBooks();
      final merged = <String, MatchedBook>{
        for (final b in downloaded) b.uid: b,
        for (final b in found) b.uid: b,
      };
      if (mounted) {
        setState(() {
          _books = merged.values.toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _downloadStory(StorySummary story) async {
    setState(() {
      _busyIds.add(story.uid);
      _progress[story.uid] = 0;
    });
    try {
      await _storyRepo.downloadStory(
        story.uid,
        onProgress: (p) {
          if (mounted) setState(() => _progress[story.uid] = p);
        },
      );
      await _loadAll();
    } finally {
      if (mounted) setState(() => _busyIds.remove(story.uid));
    }
  }

  Future<void> _downloadBook(MatchedBook book) async {
    setState(() {
      _busyIds.add(book.uid);
      _progress[book.uid] = 0;
    });
    try {
      await _bookRepo.downloadBookText(
        book.uid,
        onProgress: (p) {
          if (mounted) setState(() => _progress[book.uid] = p);
        },
      );
      await _loadAll();
    } finally {
      if (mounted) setState(() => _busyIds.remove(book.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final q = _query.trim().toLowerCase();

    final stories = _stories.where((s) {
      if (_filter == _LibraryFilter.books) return false;
      if (_filter == _LibraryFilter.offline && !_downloadedStoryUids.contains(s.uid)) return false;
      if (q.isEmpty) return true;
      return s.title.toLowerCase().contains(q) || s.author.toLowerCase().contains(q);
    }).toList();

    final books = _books.where((b) {
      if (_filter == _LibraryFilter.stories) return false;
      if (_filter == _LibraryFilter.offline && !b.textDownloaded) return false;
      if (q.isEmpty) return true;
      return b.title.toLowerCase().contains(q) || b.authorLine.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      onSubmitted: (_) => _searchBooksOnline(),
                      decoration: InputDecoration(
                        hintText: 'Search stories & classic books...',
                        prefixIcon: Icon(Icons.search_rounded, color: palette.accent),
                        filled: true,
                        fillColor: palette.bgSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: palette.borderSubtle),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Story Catalog',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const StoryLibraryPage()),
                    ),
                    icon: const Icon(Icons.auto_stories_rounded),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filledTonal(
                    tooltip: 'Classic Book Catalog',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const BookLibraryPage()),
                    ),
                    icon: const Icon(Icons.library_books_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterPill(
                      label: 'All',
                      selected: _filter == _LibraryFilter.all,
                      onTap: () => setState(() => _filter = _LibraryFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Stories (${_stories.length})',
                      selected: _filter == _LibraryFilter.stories,
                      onTap: () => setState(() => _filter = _LibraryFilter.stories),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Books (${_books.length})',
                      selected: _filter == _LibraryFilter.books,
                      onTap: () => setState(() => _filter = _LibraryFilter.books),
                    ),
                    const SizedBox(width: 8),
                    _FilterPill(
                      label: 'Offline',
                      selected: _filter == _LibraryFilter.offline,
                      onTap: () => setState(() => _filter = _LibraryFilter.offline),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : (stories.isEmpty && books.isEmpty)
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.menu_book_rounded, size: 52, color: palette.textMuted),
                            const SizedBox(height: 10),
                            Text(
                              'No stories or books match yet. Search above or open a catalog!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: palette.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadAll,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                        children: [
                          for (final s in stories)
                            LibraryStoryCard(
                              story: s,
                              isDownloaded: _downloadedStoryUids.contains(s.uid),
                              isBusy: _busyIds.contains(s.uid),
                              progress: _progress[s.uid],
                              onOpen: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => StoryReaderPage(storyUid: s.uid),
                                ),
                              ),
                              onDownload: () => _downloadStory(s),
                            ),
                          for (final b in books)
                            LibraryBookCard(
                              book: b,
                              isBusy: _busyIds.contains(b.uid),
                              progress: _progress[b.uid],
                              onOpen: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => BookReaderPage(bookUid: b.uid),
                                ),
                              ),
                              onDownload: () => _downloadBook(b),
                            ),
                        ],
                      ),
                    ),
        ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: palette.primary.withValues(alpha: 0.25),
      onSelected: (_) => onTap(),
    );
  }
}
