import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/story_models.dart';
import '../../domain/repositories/story_repository.dart';
import 'story_reader_page.dart';

final class StoryLibraryPage extends StatefulWidget {
  const StoryLibraryPage({super.key});

  @override
  State<StoryLibraryPage> createState() => _StoryLibraryPageState();
}

class _StoryLibraryPageState extends State<StoryLibraryPage>
    with SingleTickerProviderStateMixin {
  late final StoryRepository _repo = sl<StoryRepository>();
  late final TabController _tabController;

  List<StorySummary> _downloaded = const [];
  List<StorySummary> _catalog = const [];
  bool _loadingDownloads = true;
  bool _loadingCatalog = false;
  String? _catalogError;

  final Set<String> _busyText = {};
  final Set<String> _busyAudio = {};
  final Map<String, double> _progress = {};
  String _sourceFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    unawaited(_refreshDownloads());
    unawaited(_loadCatalog());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshDownloads() async {
    try {
      final list = await _repo.getOfflineStories();
      if (mounted) {
        setState(() {
          _downloaded = list;
          _loadingDownloads = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingDownloads = false);
    }
  }

  Future<void> _loadCatalog({bool refresh = false}) async {
    if (_loadingCatalog) return;
    setState(() {
      _loadingCatalog = true;
      _catalogError = null;
    });
    try {
      final catalog = await _repo.getCatalog(refresh: refresh);
      if (mounted) {
        setState(() {
          _catalog = catalog;
          _loadingCatalog = false;
        });
      }
      await _refreshDownloads();
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingCatalog = false;
          _catalogError = '$e';
        });
      }
    }
  }

  Future<void> _downloadText(StorySummary s) async {
    if (_busyText.contains(s.uid)) return;
    setState(() {
      _busyText.add(s.uid);
      _progress[s.uid] = 0;
    });
    try {
      await _repo.downloadStory(
        s.uid,
        onProgress: (p) {
          if (mounted) setState(() => _progress[s.uid] = p);
        },
      );
      await _refreshDownloads();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.storyDownloadTextDone)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.storyDownloadFailed)));
    } finally {
      if (mounted) setState(() => _busyText.remove(s.uid));
    }
  }

  Future<void> _downloadAudio(StorySummary s) async {
    if (_busyAudio.contains(s.uid)) return;
    setState(() {
      _busyAudio.add(s.uid);
      _progress[s.uid] = 0;
    });
    try {
      await _repo.downloadAudio(
        s.uid,
        onProgress: (p) {
          if (mounted) setState(() => _progress[s.uid] = p);
        },
      );
      await _refreshDownloads();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.storyDownloadAudioDone)),
      );
    } catch (_) {
      await _refreshDownloads();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.storyDownloadAudioPartial)),
      );
    } finally {
      if (mounted) setState(() => _busyAudio.remove(s.uid));
    }
  }

  Future<void> _openStory(StorySummary s) async {
    final matches = _downloaded.where((o) => o.uid == s.uid);
    final local = matches.isEmpty ? null : matches.first;
    if (local == null) {
      await _downloadText(s);
      if (!_downloaded.any((o) => o.uid == s.uid)) return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => StoryReaderPage(storyUid: s.uid)),
    );
    await _refreshDownloads();
  }

  Future<void> _confirmDeleteAll() async {
    final l10n = context.l10n;
    final ml = MaterialLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.storyDeleteAllDownloads),
        content: Text(l10n.storyDeleteAllConfirm),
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
      await _repo.deleteAllDownloadedStories();
      await _refreshDownloads();
    }
  }

  void _showLicenseInfo(StorySummary s) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(s.title),
        content: SingleChildScrollView(
          child: SelectableText(
            '${s.attributionSummary}\n\n'
            '${l10n.storyLicenseLabel}: ${s.license.url}\n'
            'Source: ${s.sourceUrl}',
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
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
                            l10n.storiesTitle,
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            l10n.storiesSubtitle,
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
                padding: const EdgeInsets.all(14),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textSecondary,
                    tabs: [
                      Tab(text: l10n.storyOfflineTab),
                      Tab(text: l10n.storyCatalogTab),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    RefreshIndicator(
                      onRefresh: _refreshDownloads,
                      child: _buildDownloadedList(l10n),
                    ),
                    RefreshIndicator(
                      onRefresh: () => _loadCatalog(refresh: true),
                      child: _buildCatalogList(l10n),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDownloadedList(AppLocalizations l10n) {
    if (_loadingDownloads) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_downloaded.isEmpty) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        children: [
          const SizedBox(height: 100),
          Icon(
            Icons.download_for_offline_rounded,
            size: 56,
            color: AppColors.pink.withValues(alpha: 0.8),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.storyEmptyOffline,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => _tabController.animateTo(1),
            icon: const Icon(Icons.cloud_download_rounded, size: 18),
            label: Text(l10n.storyCatalogTab),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
      itemCount: _downloaded.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.storyDownloadedOnly,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _confirmDeleteAll,
                  icon: const Icon(
                    Icons.delete_sweep_rounded,
                    size: 18,
                    color: AppColors.danger,
                  ),
                  label: Text(
                    l10n.storyDeleteAllDownloads,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final s = _downloaded[i - 1];
        return _StoryCard(
          s: s,
          offlineReady: true,
          busyText: false,
          busyAudio: _busyAudio.contains(s.uid),
          progress: _progress[s.uid] ?? 0,
          onOpen: () => _openStory(s),
          onDownloadAudio: s.audioDownloaded ? null : () => _downloadAudio(s),
          onDelete: () async {
            await _repo.deleteDownloadedStory(s.uid);
            await _refreshDownloads();
          },
          onInfo: () => _showLicenseInfo(s),
          l10n: l10n,
        );
      },
    );
  }

  Widget _buildCatalogList(AppLocalizations l10n) {
    if (_loadingCatalog && _catalog.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final filtered = _catalog.where((s) {
      if (_sourceFilter == 'lida') return s.provider == StoryProvider.lida;
      if (_sourceFilter == 'gsn') {
        return s.provider == StoryProvider.globalStorybooks;
      }
      return true;
    }).toList();
    final offlineIds = {for (final s in _downloaded) s.uid: s};

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
      itemCount: filtered.isEmpty ? 2 : filtered.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _sourceFilter == 'all',
                        onSelected: (_) =>
                            setState(() => _sourceFilter = 'all'),
                      ),
                      ChoiceChip(
                        label: const Text('LIDA'),
                        selected: _sourceFilter == 'lida',
                        onSelected: (_) =>
                            setState(() => _sourceFilter = 'lida'),
                      ),
                      ChoiceChip(
                        label: const Text('Global SB'),
                        selected: _sourceFilter == 'gsn',
                        onSelected: (_) =>
                            setState(() => _sourceFilter = 'gsn'),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.storyRefreshCatalog,
                  onPressed: _loadingCatalog
                      ? null
                      : () => _loadCatalog(refresh: true),
                  icon: _loadingCatalog
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.accent,
                        ),
                ),
              ],
            ),
          );
        }
        if (filtered.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              _catalogError != null
                  ? '${l10n.storyEmptyCatalog}\n\n$_catalogError'
                  : l10n.storyEmptyCatalog,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          );
        }
        final s = filtered[i - 1];
        final local = offlineIds[s.uid];
        final downloaded = local != null;
        return _StoryCard(
          s: local ?? s,
          offlineReady: downloaded,
          busyText: _busyText.contains(s.uid),
          busyAudio: _busyAudio.contains(s.uid),
          progress: _progress[s.uid] ?? 0,
          onOpen: () => _openStory(local ?? s),
          onDownloadText: downloaded ? null : () => _downloadText(s),
          onDownloadAudio: (local != null && !local.audioDownloaded)
              ? () => _downloadAudio(s)
              : null,
          onDelete: null,
          onInfo: () => _showLicenseInfo(s),
          l10n: l10n,
        );
      },
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.s,
    required this.offlineReady,
    required this.busyText,
    required this.busyAudio,
    required this.progress,
    required this.onOpen,
    this.onDownloadText,
    this.onDownloadAudio,
    this.onDelete,
    required this.onInfo,
    required this.l10n,
  });

  final StorySummary s;
  final bool offlineReady;
  final bool busyText;
  final bool busyAudio;
  final double progress;
  final VoidCallback onOpen;
  final VoidCallback? onDownloadText;
  final VoidCallback? onDownloadAudio;
  final VoidCallback? onDelete;
  final VoidCallback onInfo;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final providerLabel = s.provider == StoryProvider.lida
        ? 'LIDA Stories'
        : 'Global Storybooks';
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
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    s.title,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: onInfo,
                iconSize: 20,
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            providerLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _badge(
                s.license.code,
                s.license.isNonCommercial || s.license.shareAlike
                    ? AppColors.gold
                    : AppColors.success,
              ),
              if (s.level.isNotEmpty) _badge(s.level, AppColors.primary),
              _badge(
                l10n.storySectionsCount(s.sectionCount),
                AppColors.textMuted,
              ),
              if (offlineReady)
                _badge(l10n.storyDownloadedBadge, AppColors.success),
              if (s.audioDownloaded)
                _badge(l10n.storyAudioOfflineBadge, AppColors.accent),
            ],
          ),
          if (s.author.isNotEmpty || s.illustrator.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              [
                if (s.author.isNotEmpty) s.author,
                if (s.illustrator.isNotEmpty) s.illustrator,
              ].join(' • '),
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
          if (busyText || busyAudio) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress > 0 ? progress : null),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: offlineReady
                        ? AppColors.primary
                        : AppColors.bgElevated,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                  ),
                  onPressed: (busyText || busyAudio) ? null : onOpen,
                  icon: Icon(
                    offlineReady
                        ? Icons.auto_stories_rounded
                        : Icons.download_rounded,
                    size: 18,
                  ),
                  label: Text(
                    offlineReady ? l10n.storyOpenReader : l10n.storyDownload,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              if (onDownloadAudio != null && !kIsWeb) ...[
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: l10n.storyDownloadAudio,
                  onPressed: busyAudio ? null : onDownloadAudio,
                  icon: const Icon(
                    Icons.download_for_offline_rounded,
                    size: 20,
                  ),
                ),
              ],
              if (onDownloadText != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: busyText ? null : onDownloadText,
                  child: Text(l10n.storyDownload),
                ),
              ],
              if (onDelete != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: l10n.storyDeleteOffline,
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.danger,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
