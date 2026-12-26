import 'dart:async';

import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/book_models.dart';
import '../../domain/repositories/book_repository.dart';
import 'book_reader_page.dart';

final class BookLibraryPage extends StatefulWidget {
  const BookLibraryPage({super.key});

  @override
  State<BookLibraryPage> createState() => _BookLibraryPageState();
}

class _BookLibraryPageState extends State<BookLibraryPage>
    with SingleTickerProviderStateMixin {
  late final BookRepository _repo = sl<BookRepository>();
  late final TabController _tabs;
  late final TextEditingController _searchController;

  List<MatchedBook> _results = const [];
  List<MatchedBook> _downloaded = const [];
  bool _loadingResults = false;
  String? _error;
  final Set<String> _downloading = {};
  final Map<String, double> _progress = {};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _searchController = TextEditingController();
    unawaited(_refreshDownloaded());
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshDownloaded() async {
    try {
      final list = await _repo.getDownloadedBooks();
      if (mounted) setState(() => _downloaded = list);
    } catch (_) {}
  }

  Future<void> _search({bool refresh = false}) async {
    final q = _searchController.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loadingResults = true;
      _error = null;
    });
    try {
      final list = await _repo.search(q, useCache: !refresh);
      if (mounted) {
        setState(() {
          _results = list;
          _loadingResults = false;
        });
      }
      await _refreshDownloaded();
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingResults = false;
          _error = '$e';
        });
      }
    }
  }

  Future<void> _downloadText(MatchedBook b) async {
    if (_downloading.contains(b.uid)) return;
    setState(() {
      _downloading.add(b.uid);
      _progress[b.uid] = 0;
    });
    try {
      await _repo.downloadBookText(
        b.uid,
        onProgress: (p) {
          if (mounted) setState(() => _progress[b.uid] = p);
        },
      );
      await _refreshDownloaded();
      if (mounted) {
        setState(() {
          _results = [
            for (final item in _results)
              item.uid == b.uid
                  ? MatchedBook(
                      uid: item.uid,
                      gutenbergId: item.gutenbergId,
                      librivoxId: item.librivoxId,
                      gutenbergBook: item.gutenbergBook,
                      librivoxBook: item.librivoxBook,
                      chapters: item.chapters,
                      score: item.score,
                      matchReasons: item.matchReasons,
                      editionWarning: item.editionWarning,
                      matchedByTextSource: item.matchedByTextSource,
                      chapterCompatibilityScore: item.chapterCompatibilityScore,
                      legal: item.legal,
                      textDownloaded: true,
                      textFormat: item.textFormat,
                      downloadedAt: DateTime.now(),
                    )
                  : item,
          ];
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _downloading.remove(b.uid));
    }
  }

  Future<void> _openBook(MatchedBook b) async {
    if (!b.textDownloaded) {
      await _downloadText(b);
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BookReaderPage(bookUid: b.uid)),
    );
    await _refreshDownloaded();
  }

  Future<void> _confirmDelete(MatchedBook b) async {
    final l10n = context.l10n;
    final ml = MaterialLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.booksDeleteBook),
        content: Text(l10n.booksDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(ml.cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              ml.okButtonLabel,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deleteBook(b.uid);
      await _refreshDownloaded();
      if (mounted) {
        setState(() {
          _results = [
            for (final r in _results)
              if (r.uid != b.uid) r,
          ];
        });
      }
    }
  }

  void _showLegal(BookLegalMetadata legal) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.booksLegalInfo),
        content: SingleChildScrollView(
          child: SelectableText(
            '${l10n.booksCopyrightStatus}: ${legal.copyrightStatus}\n'
            '${l10n.booksLicenseStatus}: ${legal.licenseVerificationStatus.label}\n'
            '${l10n.booksSourceGutenberg} / ${l10n.booksSourceLibrivox}: ${legal.sourceProviders.join(' + ')}\n'
            'Author: ${legal.author}\n'
            '${l10n.booksReader}: ${legal.reader}\n'
            '${l10n.booksRecordingUrl}: ${legal.recordingUrl}\n'
            '${l10n.booksSourceTextUrl}: ${legal.sourceTextUrl}\n\n'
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.booksTitle,
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            l10n.booksSubtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _search(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.booksSearchHint,
                          hintStyle: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.accent,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: AppColors.bgSurface.withValues(alpha: 0.9),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: _loadingResults ? null : () => _search(),
                      icon: _loadingResults
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.search_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    ActionChip(
                      label: const Text('Alice in Wonderland'),
                      avatar: const Icon(
                        Icons.auto_fix_high_rounded,
                        size: 15,
                        color: AppColors.gold,
                      ),
                      onPressed: () {
                        _searchController.text = 'Alice in Wonderland';
                        _tabs.animateTo(0);
                        _search(refresh: true);
                      },
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: l10n.booksRefresh,
                      onPressed: _loadingResults
                          ? null
                          : () => _search(refresh: true),
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.accent,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TabBar(
                    controller: _tabs,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textSecondary,
                    tabs: [
                      Tab(text: l10n.booksTabSearch),
                      Tab(text: l10n.booksTabDownloaded),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [_buildResults(l10n), _buildDownloaded(l10n)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults(AppLocalizations l10n) {
    if (_loadingResults && _results.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_results.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 100),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const Icon(
                    Icons.library_books_rounded,
                    size: 56,
                    color: AppColors.accent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.booksEmptySearch,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.booksNetworkHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
      itemCount: _results.length + 1,
      itemBuilder: (context, i) {
        if (i == _results.length) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              l10n.booksNetworkHint,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          );
        }
        final b = _results[i];
        final local = _downloaded.where((d) => d.uid == b.uid).firstOrNull;
        final downloaded = local?.textDownloaded ?? b.textDownloaded;
        return _BookCard(
          book: local ?? b,
          downloaded: downloaded,
          busy: _downloading.contains(b.uid),
          progress: _progress[b.uid] ?? 0,
          onDownload: () => _downloadText(b),
          onOpen: () => _openBook(local ?? b),
          onLegal: () => _showLegal(b.legal),
          onDelete: downloaded ? () => _confirmDelete(local ?? b) : null,
          l10n: l10n,
        );
      },
    );
  }

  Widget _buildDownloaded(AppLocalizations l10n) {
    if (_downloaded.isEmpty) {
      return ListView(
        children: [
          const SizedBox(height: 100),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const Icon(
                    Icons.download_for_offline_rounded,
                    size: 56,
                    color: AppColors.pink,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.booksEmptyDownloaded,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
      itemCount: _downloaded.length,
      itemBuilder: (context, i) {
        final b = _downloaded[i];
        return _BookCard(
          book: b,
          downloaded: true,
          busy: _downloading.contains(b.uid),
          progress: _progress[b.uid] ?? 0,
          onDownload: () => _downloadText(b),
          onOpen: () => _openBook(b),
          onLegal: () => _showLegal(b.legal),
          onDelete: () => _confirmDelete(b),
          l10n: l10n,
        );
      },
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({
    required this.book,
    required this.downloaded,
    required this.busy,
    required this.progress,
    required this.onDownload,
    required this.onOpen,
    required this.onLegal,
    this.onDelete,
    required this.l10n,
  });

  final MatchedBook book;
  final bool downloaded;
  final bool busy;
  final double progress;
  final VoidCallback onDownload;
  final VoidCallback onOpen;
  final VoidCallback onLegal;
  final VoidCallback? onDelete;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final coverUrl = book.coverUrl;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgSurface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: coverUrl != null
                    ? Image.network(
                        coverUrl,
                        width: 56,
                        height: 76,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _coverPlaceholder(),
                      )
                    : _coverPlaceholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.authorLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (book.legal.reader.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.booksReader}: ${book.legal.reader}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.booksLegalInfo,
                visualDensity: VisualDensity.compact,
                onPressed: onLegal,
                icon: const Icon(
                  Icons.gavel_rounded,
                  size: 19,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (book.gutenbergId != null)
                _badge(
                  '${l10n.booksSourceGutenberg} #${book.gutenbergId}',
                  AppColors.success,
                ),
              if (book.librivoxId != null)
                _badge(
                  '${l10n.booksSourceLibrivox} #${book.librivoxId}',
                  AppColors.primary,
                ),
              if (book.matchedByTextSource)
                _badge(l10n.booksMatchedBySource, AppColors.accent),
              if (book.score >= 50)
                _badge(
                  l10n.booksMatchScore(book.score.round()),
                  AppColors.pink,
                ),
              if (book.chapters.isNotEmpty)
                _badge(
                  '${book.chapters.length} ${l10n.booksChapters.toLowerCase()}',
                  AppColors.textMuted,
                ),
              _badge(
                book.legal.licenseVerificationStatus.label,
                AppColors.gold,
              ),
              if (downloaded) _badge(l10n.booksOfflineOnly, AppColors.success),
            ],
          ),
          if (book.editionWarning != null) ...[
            const SizedBox(height: 8),
            Text(
              '⚠  ${l10n.booksEditionWarning}: ${book.editionWarning}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.gold,
                height: 1.4,
              ),
            ),
          ],
          if (book.matchReasons.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              book.matchReasons.take(2).join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppColors.textMuted,
              ),
            ),
          ],
          if (busy) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress > 0 ? progress : null),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: downloaded
                        ? AppColors.primary
                        : AppColors.bgElevated,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  onPressed: busy ? null : (downloaded ? onOpen : onDownload),
                  icon: Icon(
                    downloaded
                        ? Icons.auto_stories_rounded
                        : Icons.download_rounded,
                    size: 18,
                  ),
                  label: Text(
                    busy
                        ? '${l10n.booksDownloadText} (${(progress * 100).round()}%)'
                        : (downloaded
                              ? l10n.booksReadChapter
                              : l10n.booksDownloadText),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              if (downloaded && !busy && onDelete != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: l10n.booksDeleteBook,
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                    size: 20,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _coverPlaceholder() => Container(
    width: 56,
    height: 76,
    color: AppColors.bgElevated,
    child: const Icon(Icons.menu_book_rounded, color: AppColors.accent),
  );

  Widget _badge(String text, Color c) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: c.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: c),
    ),
  );
}
