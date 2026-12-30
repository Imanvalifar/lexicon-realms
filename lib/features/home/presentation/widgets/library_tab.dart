import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/library/domain/library_item.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/download_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/cubit/library_cubit.dart';
import 'package:lexicon_realms/features/library/presentation/pages/reader_settings_page.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/catalog_results.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/continue_carousel.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/shelf_sections.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/transfer_panel.dart';
import 'package:lexicon_realms/features/settings/presentation/widgets/settings_drawer.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

enum ShelfFilter {
  explore,
  audio,
  downloads,
  books,
  stories,
  all,
  recommended,
  continuing,
  genre,
}

class LibraryTab extends StatelessWidget {
  const LibraryTab({
    super.key,
    this.active = true,
    this.initialFilter = ShelfFilter.explore,
  });
  final bool active;
  final ShelfFilter initialFilter;

  @override
  Widget build(BuildContext context) =>
      ReadingTheme(child: _Shelf(active, initialFilter));
}

class _Shelf extends StatefulWidget {
  const _Shelf(this.active, this.initial);
  final bool active;
  final ShelfFilter initial;
  @override
  State<_Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<_Shelf> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  final _cubit = sl<LibraryCubit>();
  late ShelfFilter _filter = widget.initial;
  String _genre = '';
  (bool, bool)? _loaded;
  bool _searching = false;
  bool _waiting = false;

  CatalogPolicy get _policy => CatalogPolicy(
    children: !context.worldPalette.mode.isAdult,
    usPublicDomain:
        const String.fromEnvironment('LEXICON_CATALOG_REGION') == 'US',
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleLoad();
  }

  @override
  void didUpdateWidget(_Shelf oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _scheduleLoad(revisit: true);
  }

  void _scheduleLoad({bool revisit = false}) {
    if (!widget.active) return;
    final policy = _policy;
    final key = (policy.children, policy.usPublicDomain);
    if (key == _loaded && !revisit) return;
    if (key != _loaded) {
      _filter = widget.initial;
      _genre = '';
      _searching = false;
      _search.clear();
      _waiting = true;
    }
    _loaded = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _loaded != key) return;
      unawaited(_cubit.load(policy));
      if (_waiting) setState(() => _waiting = false);
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _select(ShelfFilter filter, {String genre = ''}) {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _filter = filter;
      _genre = genre;
      _searching = false;
      _search.clear();
    });
    _cubit.filter('');
  }

  Future<void> _refresh() => _search.text.trim().isEmpty
      ? _cubit.load(_policy, refresh: true)
      : _cubit.search(_search.text, retry: true);

  @override
  Widget build(BuildContext context) {
    if (_loaded == null) return const SizedBox.shrink();
    return ColoredBox(
      color: context.paper,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: BlocBuilder<LibraryCubit, LibraryState>(
              bloc: _cubit,
              builder: (context, state) =>
                  BlocSelector<
                    DownloadCubit,
                    Map<String, Transfer>,
                    Set<String>
                  >(
                    bloc: sl<DownloadCubit>(),
                    selector: (entries) => entries.values
                        .where((t) => t.busy || t.retryable)
                        .map((t) => t.item.uid)
                        .toSet(),
                    builder: (context, transfers) => LayoutBuilder(
                      builder: (context, constraints) => _list(
                        context,
                        state,
                        transfers,
                        constraints.maxWidth,
                      ),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, LibraryState state) {
    final l = context.l10n;
    final large = MediaQuery.sizeOf(context).width > 660;
    final tabs = <ShelfFilter, String>{
      ShelfFilter.explore: l.libraryExplore,
      if (state.items.any((it) => it.canRecord) || _filter == ShelfFilter.audio)
        ShelfFilter.audio: l.libraryRecordings,
      ShelfFilter.downloads: l.libraryDownloads,
    };
    final selected = tabs.keys.toList().indexOf(_filter);
    final title = Row(
      children: [
        if (widget.initial != ShelfFilter.explore)
          BackButton(color: context.ink),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              l.libraryTitle,
              style: context.heading(large ? 25 : 20),
            ),
          ),
        ),
        GuideButton(
          _filter == ShelfFilter.downloads
              ? GuideId.downloads
              : GuideId.library,
          ready:
              widget.active &&
              !_waiting &&
              (!state.loading || state.items.isNotEmpty),
        ),
        if (large)
          IconButton(
            tooltip: l.libraryRefresh,
            onPressed: state.loading ? null : _refresh,
            color: context.ink,
            icon: const Icon(Icons.refresh_rounded),
          ),
        GuideTarget(
          GuideId.library,
          0,
          child: IconButton(
            tooltip: _searching ? l.libraryClose : l.librarySearch,
            color: context.ink,
            icon: Icon(_searching ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              if (_searching) {
                _select(ShelfFilter.explore);
              } else {
                if (_scroll.hasClients) _scroll.jumpTo(0);
                setState(() => _searching = true);
              }
            },
          ),
        ),
        IconButton(
          tooltip: l.librarySettings,
          color: context.ink,
          icon: const Icon(Icons.tune_rounded),
          onPressed: () => showReaderSettings(context),
        ),
        if (widget.initial == ShelfFilter.explore)
          IconButton(
            tooltip: l.settings,
            color: context.muted,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => openAppSettingsDrawer(context),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        if (_searching)
          TextField(
            controller: _search,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _cubit.filter,
            onSubmitted: _cubit.search,
            style: context.bodyCopy(16, context.ink),
            decoration: InputDecoration(
              filled: true,
              fillColor: context.panel,
              hintText: l.librarySearch,
              hintStyle: context.bodyCopy(15),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(18),
              ),
              suffixIcon: IconButton(
                tooltip: l.librarySearchOnline,
                onPressed: () => _cubit.search(_search.text),
                icon: Icon(Icons.search, color: context.accent),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, box) {
              final scrollable =
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(354) ||
                  large;
              return DefaultTabController(
                key: ValueKey((tabs.length, selected)),
                length: tabs.length,
                initialIndex: selected < 0 ? 0 : selected,
                animationDuration: context.motion,
                child: GuideTarget(
                  _filter == ShelfFilter.downloads
                      ? GuideId.downloads
                      : GuideId.library,
                  _filter == ShelfFilter.downloads ? 0 : 1,
                  child: TabBar(
                    onTap: (index) => _select(tabs.keys.elementAt(index)),
                    isScrollable: scrollable,
                    tabAlignment: scrollable
                        ? TabAlignment.start
                        : TabAlignment.fill,
                    dividerColor: context.muted.withValues(alpha: .18),
                    indicatorColor: context.accent,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelPadding: EdgeInsets.symmetric(
                      horizontal: scrollable ? 12 : 2,
                    ),
                    labelColor: context.accent,
                    unselectedLabelColor: context.muted,
                    labelStyle: context.bodyCopy(
                      14,
                      context.accent,
                      FontWeight.w900,
                    ),
                    unselectedLabelStyle: context.bodyCopy(14),
                    tabs: [
                      for (final text in tabs.values)
                        Tab(height: context.target, child: Text(text)),
                    ],
                  ),
                ),
              );
            },
          ),
        const SizedBox(height: 12),
        if (state.loading || _waiting)
          LinearProgressIndicator(
            color: context.accent,
            minHeight: 2,
            semanticsLabel: l.libraryLoading,
          ),
        if (state.storageFailed || state.offline)
          Row(
            children: [
              Expanded(
                child: Text(
                  state.storageFailed
                      ? l.libraryStorageError
                      : l.libraryUnavailable,
                  style: context.bodyCopy(14),
                ),
              ),
              TextButton(
                onPressed: _refresh,
                child: Text(
                  l.retry,
                  style: context.bodyCopy(14, context.accent),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _list(
    BuildContext context,
    LibraryState state,
    Set<String> transfers,
    double width,
  ) {
    final l = context.l10n;
    final items = _waiting ? <LibraryItem>[] : state.items;
    final recordings = items.where((e) => e.canRecord).toList();
    final saved = items.where((e) => e.downloaded).toList();
    final books = items.where((e) => e.book != null).toList();
    final stories = items.where((e) => e.story != null).toList();
    final continuing = state.continuing;
    final featured = <String>{};
    bool unused(LibraryItem item) => !featured.contains(item.canonical);
    final exploring =
        _filter == ShelfFilter.explore && !_searching && items.isNotEmpty;
    final rows = <Widget>[_header(context, state)];
    void rail(String title, List<LibraryItem> candidates, ShelfFilter filter) {
      final entries = candidates.where(unused).toList();
      if (entries.isEmpty) return;
      // Reserve only covers shown on this screen. All titles remain searchable.
      final gap =
          MediaQuery.sizeOf(context).width >= 840 &&
              MediaQuery.textScalerOf(context).scale(16) < 24
          ? 72
          : 36;
      final count = ShelfSection.capacity(context, width - gap);
      featured.addAll(entries.take(count).map((e) => e.canonical));
      rows.add(
        ShelfSection(
          title: title,
          items: entries,
          showAll: () => _select(filter),
        ),
      );
    }

    if (exploring) {
      if (continuing.isNotEmpty) {
        featured.addAll(continuing.map((e) => e.canonical));
        rows.add(
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(l.libraryContinue, style: context.heading(18)),
                ),
              ),
              if (continuing.length > 1)
                TextButton(
                  onPressed: () => _select(ShelfFilter.continuing),
                  child: Text(
                    l.libraryViewAll,
                    style: context.bodyCopy(14, context.accent),
                  ),
                ),
            ],
          ),
        );
        rows.add(ContinueCarousel(continuing, state));
      }
      final candidates = items.where(unused);
      final introduction = state.history.isEmpty
          ? candidates.where((item) => item.included).firstOrNull
          : null;
      final first = introduction ?? candidates.firstOrNull;
      if (first != null) {
        featured.add(first.canonical);
        rows.add(Spotlight(first));
      }
      rail(l.libraryRecommended, state.recommended, ShelfFilter.recommended);
      rail(l.libraryFeatured, books, ShelfFilter.books);
      rail(l.libraryRecordings, recordings, ShelfFilter.audio);
      final genres = items
          .map((e) => e.genre)
          .where((g) => g.isNotEmpty)
          .toSet();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 25, bottom: 10),
          child: Text(l.libraryCollections, style: context.heading(20)),
        ),
      );
      rows.add(
        Wrap(
          spacing: 7,
          children: [
            if (stories.isNotEmpty)
              ReadingChoice(
                l.storiesTitle,
                icon: Icons.auto_stories_outlined,
                selected: false,
                onTap: () => _select(ShelfFilter.stories),
              ),
            if (books.isNotEmpty)
              ReadingChoice(
                l.libraryBooks,
                icon: Icons.collections_bookmark_outlined,
                selected: false,
                onTap: () => _select(ShelfFilter.books),
              ),
            ReadingChoice(
              l.libraryAll,
              icon: Icons.library_books_outlined,
              selected: false,
              onTap: () => _select(ShelfFilter.all),
            ),
          ],
        ),
      );
      if (genres.isNotEmpty) {
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 8),
            child: Text(l.libraryCategories, style: context.heading(20)),
          ),
        );
        rows.add(
          Wrap(
            spacing: 7,
            children: [
              for (final genre in genres.take(10))
                ReadingChoice(
                  context.labelFor(genre),
                  selected: false,
                  onTap: () => _select(ShelfFilter.genre, genre: genre),
                ),
            ],
          ),
        );
      }
    }
    final (name, pool) = switch (_filter) {
      ShelfFilter.continuing => (l.libraryContinue, continuing),
      ShelfFilter.recommended => (l.libraryRecommended, state.recommended),
      ShelfFilter.audio => (l.libraryRecordings, recordings),
      ShelfFilter.books => (l.libraryBooks, books),
      ShelfFilter.stories => (l.storiesTitle, stories),
      ShelfFilter.downloads => (
        l.libraryDownloads,
        items.where((e) => e.downloaded || transfers.contains(e.uid)).toList(),
      ),
      ShelfFilter.genre => (
        context.labelFor(_genre),
        items.where((e) => e.genre == _genre).toList(),
      ),
      _ => (l.libraryAll, items),
    };
    final visible = _searching
        ? items.where((e) => e.matches(state.query)).toList()
        : exploring
        ? pool.where(unused).toList()
        : pool;
    final downloads = !_searching && _filter == ShelfFilter.downloads;
    final showCatalog = _searching && state.records.isNotEmpty;
    if (!showCatalog &&
        !exploring &&
        visible.isEmpty &&
        !state.loading &&
        !_waiting) {
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 55),
          child: Column(
            children: [
              Icon(
                _searching
                    ? Icons.search_off_rounded
                    : downloads
                    ? Icons.download_for_offline_outlined
                    : Icons.local_library_outlined,
                color: context.accent,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                _searching
                    ? l.libraryNoResults
                    : downloads
                    ? l.libraryNoDownloads
                    : l.libraryEmpty,
                textAlign: TextAlign.center,
                style: context.heading(21),
              ),
              const SizedBox(height: 9),
              Text(
                _searching
                    ? l.librarySearchHint
                    : downloads
                    ? l.libraryNoDownloadsHint
                    : l.libraryEmptyHint,
                textAlign: TextAlign.center,
                style: context.bodyCopy(),
              ),
              const SizedBox(height: 20),
              if (downloads)
                ReadingButton(
                  l.libraryExplore,
                  Icons.auto_stories_rounded,
                  onPressed: () => _select(ShelfFilter.explore),
                )
              else
                ReadingButton(
                  _searching ? l.librarySearchOnline : l.libraryRefresh,
                  Icons.refresh_rounded,
                  onPressed: _refresh,
                ),
            ],
          ),
        ),
      );
    } else if (visible.isNotEmpty) {
      rows.add(
        Padding(
          padding: EdgeInsets.only(top: exploring ? 26 : 8, bottom: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${_searching
                    ? l.libraryAll
                    : exploring
                    ? l.libraryExplore
                    : name}  ·  ${visible.length}',
                style: context.heading(20),
              ),
              if (downloads && saved.length > 1)
                TextButton(
                  onPressed: () => removeDownloads(context, saved),
                  child: Text(
                    l.libraryRemoveAll,
                    style: context.bodyCopy(14, context.accent),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    final columns =
        MediaQuery.sizeOf(context).width >= 840 &&
            MediaQuery.textScalerOf(context).scale(16) < 24
        ? 2
        : 1;
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          columns == 1 ? 18 : 36,
          4,
          columns == 1 ? 18 : 36,
          34,
        ),
        itemCount:
            rows.length +
            (visible.length / columns).ceil() +
            (showCatalog ? 1 : 0),
        itemBuilder: (context, i) {
          if (i < rows.length) return rows[i];
          final start = (i - rows.length) * columns;
          if (start >= visible.length) return CatalogResults(state.records);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var n = 0; n < columns; n++) ...[
                if (n > 0) const SizedBox(width: 32),
                Expanded(
                  child: start + n >= visible.length
                      ? const SizedBox.shrink()
                      : EditionRow(
                          visible[start + n],
                          resume: state,
                          transfer:
                              downloads ||
                              transfers.contains(visible[start + n].uid),
                        ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
