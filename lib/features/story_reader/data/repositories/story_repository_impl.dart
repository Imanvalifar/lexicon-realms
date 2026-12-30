import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle, Uint8List;
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../../library/data/download_request.dart';
import '../../../library/domain/download_control.dart';
import '../../../library/domain/reviewed_edition.dart';
import '../../domain/entities/story_models.dart';
import '../../domain/repositories/story_repository.dart';
import '../../domain/services/story_lemma_resolver.dart';
import '../../domain/services/story_tokenizer.dart';
import '../datasources/local_story_data_source.dart';
import '../services/story_markdown_parser.dart';

/// Online-fetch + user-downloaded local persistence implementation.
///
/// - An included, reviewed edition uses the same validation and SQLite import as a download.
/// - Catalog metadata comes from official GitHub repositories (LIDA / SBC) and
///   is cached in `app_meta` only after being fetched for the user.
/// - Story text, token->lemma mappings and downloaded narration MP3s are stored
///   locally ONLY after the user downloads them, and persist offline.
final class StoryRepositoryImpl implements StoryRepository {
  StoryRepositoryImpl({
    required LocalStoryDataSource local,
    required Future<StoryLemmaResolver> Function() resolverProvider,
    required Future<Directory> Function() audioDirectoryProvider,
    http.Client? httpClient,
    this.editions,
    StoryTokenizer tokenizer = const StoryTokenizer(),
    StoryMarkdownParser markdownParser = const StoryMarkdownParser(),
  }) : _local = local,
       _resolverProvider = resolverProvider,
       _audioDirProvider = audioDirectoryProvider,
       _http = httpClient ?? http.Client(),
       _tokenizer = tokenizer,
       _parser = markdownParser;

  static const catalogCacheKey = 'online_story_catalog_cache_v1';

  /// Production installs supply the license-reviewed, revision-pinned index.
  final Future<Map<String, ReviewedEdition>> Function()? editions;
  final LocalStoryDataSource _local;
  final Future<StoryLemmaResolver> Function() _resolverProvider;
  final Future<Directory> Function() _audioDirProvider;
  final http.Client _http;
  final StoryTokenizer _tokenizer;
  final StoryMarkdownParser _parser;

  List<StorySummary>? _cachedCatalog;
  final Map<String, List<String?>> _catalogAudioUrls = {};
  Future<List<StorySummary>>? _inflightCatalogFetch;

  String _sectionAudioUrl(StoryProvider provider, String sourceId, int i) {
    final nn = (i + 2).toString().padLeft(2, '0');
    return switch (provider) {
      StoryProvider.lida =>
        'https://lidastories.net/media/audio/en/$sourceId/mp3/$nn.mp3',
      StoryProvider.globalStorybooks =>
        'https://gitlab.com/global-asp/gsn-audio/-/raw/master/en/$sourceId/mp3/$nn.mp3',
    };
  }

  List<StorySection> _sectionsFromParsed(
    StoryProvider provider,
    String sourceId,
    List<StorySection> parsed,
  ) {
    return [
      for (final s in parsed)
        StorySection(
          id: s.id,
          index: s.index,
          text: s.text,
          remoteAudioUrl: _sectionAudioUrl(provider, sourceId, s.index),
        ),
    ];
  }

  List<TokenizedSection> _tokenizeSections(
    List<StorySection> sections,
    StoryLemmaResolver resolver,
  ) {
    return [
      for (final s in sections)
        TokenizedSection(
          section: s,
          tokens: resolver.resolveSection(
            _tokenizer.tokenize(s.text, sectionId: s.id),
          ),
        ),
    ];
  }

  @override
  Future<List<StorySummary>> getOfflineStories() async {
    await _local.purgeLegacyBundledStories();
    return _local.listSavedStories();
  }

  Future<List<StorySummary>> _loadCachedCatalogJson() async {
    final raw = await _local.database.readAppMeta(catalogCacheKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final doc = json.decode(raw) as Map<String, dynamic>;
      final list = <StorySummary>[];
      for (final item in (doc['stories'] as List<dynamic>)) {
        final m = item as Map<String, dynamic>;
        final summary = StorySummary.fromJson(
          m['summary'] as Map<String, dynamic>,
        );
        list.add(summary);
        final urls = (m['sectionAudioUrls'] as List<dynamic>?)
            ?.map((e) => e as String?)
            .toList();
        if (urls != null) _catalogAudioUrls[summary.uid] = urls;
      }
      _cachedCatalog = list;
      return list;
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveCatalogCache(List<StorySummary> list) async {
    final doc = {
      'stories': [
        for (final s in list)
          {
            'summary': s.toJson(),
            'sectionAudioUrls': [
              for (var i = 0; i < s.sectionCount; i++)
                _catalogAudioUrls[s.uid] != null &&
                        i < _catalogAudioUrls[s.uid]!.length
                    ? _catalogAudioUrls[s.uid]![i]
                    : _sectionAudioUrl(s.provider, s.sourceId, i),
            ],
          },
      ],
    };
    await _local.database.writeAppMeta(catalogCacheKey, json.encode(doc));
  }

  @override
  Future<List<StorySummary>> getCatalog({bool refresh = false}) async {
    await _local.purgeLegacyBundledStories();
    final reviewed = await editions?.call();
    if (reviewed != null) {
      return [for (final entry in reviewed.values) entry.summary];
    }
    if (!refresh) {
      if (_cachedCatalog != null) {
        return _mergeCatalogWithLocal(_cachedCatalog!);
      }
      final cached = await _loadCachedCatalogJson();
      if (cached.isNotEmpty) return _mergeCatalogWithLocal(cached);
    }

    _inflightCatalogFetch ??= _fetchLiveCatalog();
    try {
      final fetched = await _inflightCatalogFetch!;
      if (fetched.isNotEmpty) return await _mergeCatalogWithLocal(fetched);
    } finally {
      _inflightCatalogFetch = null;
    }
    final fallback = _cachedCatalog ?? await _loadCachedCatalogJson();
    return _mergeCatalogWithLocal(fallback);
  }

  Future<List<StorySummary>> _mergeCatalogWithLocal(
    List<StorySummary> catalog,
  ) async {
    final offline = {for (final s in await _local.listSavedStories()) s.uid: s};
    return [for (final s in catalog) _mergeCatalogEntry(s, offline[s.uid])];
  }

  StorySummary _mergeCatalogEntry(StorySummary s, StorySummary? local) {
    if (local == null) {
      return StorySummary(
        uid: s.uid,
        provider: s.provider,
        sourceId: s.sourceId,
        title: s.title,
        level: s.level,
        author: s.author,
        illustrator: s.illustrator,
        narrator: s.narrator,
        license: s.license,
        sourceUrl: s.sourceUrl,
        markdownUrl: s.markdownUrl,
        bundled: false,
        sectionCount: s.sectionCount,
        sectionAudioBundled: false,
        audioDownloaded: false,
      );
    }
    return StorySummary(
      uid: s.uid,
      provider: s.provider,
      sourceId: s.sourceId,
      title: local.title.isNotEmpty ? local.title : s.title,
      level: local.level.isNotEmpty ? local.level : s.level,
      author: local.author.isNotEmpty ? local.author : s.author,
      illustrator: local.illustrator.isNotEmpty
          ? local.illustrator
          : s.illustrator,
      narrator: local.narrator ?? s.narrator,
      license: local.license,
      sourceUrl: local.sourceUrl,
      markdownUrl: local.markdownUrl,
      bundled: false,
      sectionCount: s.sectionCount,
      sectionAudioBundled: false,
      audioDownloaded: local.audioDownloaded,
    );
  }

  /// Fetches file listings from GitHub Contents API (fallback: GitHub HTML tree
  /// page when unauthenticated API rate limit is hit) and downloads Markdown
  /// files in small concurrent batches from `raw.githubusercontent.com`.
  Future<List<StorySummary>> _fetchLiveCatalog() async {
    final all = <StorySummary>[];
    final fileSpecs = <(StoryProvider, String, String, String)>[];

    for (final provider in StoryProvider.values) {
      final repo = provider == StoryProvider.lida
          ? 'lida-source'
          : 'sbc-source';
      var filenames = <String>[];
      try {
        const headers = {
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'LexiconRealms-App',
        };
        final apiUrl =
            'https://api.github.com/repos/global-asp/$repo/contents/en';
        final resp = await _http
            .get(Uri.parse(apiUrl), headers: headers)
            .timeout(const Duration(seconds: 20));
        if (resp.statusCode == 200) {
          final list = json.decode(resp.body) as List<dynamic>;
          for (final item in list) {
            final name =
                (item as Map<String, dynamic>)['name'] as String? ?? '';
            if (RegExp(r'^\d{4}_.+\.md$').hasMatch(name)) filenames.add(name);
          }
        }
      } catch (_) {}

      if (filenames.isEmpty) {
        try {
          final htmlResp = await _http
              .get(
                Uri.parse('https://github.com/global-asp/$repo/tree/master/en'),
                headers: const {'User-Agent': 'Mozilla/5.0'},
              )
              .timeout(const Duration(seconds: 20));
          if (htmlResp.statusCode == 200) {
            final matches = RegExp(r'(\d{4}_[^"/\\]+\.md)')
                .allMatches(htmlResp.body);
            filenames = {for (final m in matches) m.group(1)!}.toList()..sort();
          }
        } catch (_) {}
      }

      filenames.sort();
      for (final f in filenames) {
        final id = f.split('_').first;
        final url = StoryMarkdownParser.markdownRawUrl(provider, f);
        fileSpecs.add((provider, id, f, url));
      }
    }

    for (var i = 0; i < fileSpecs.length; i += 8) {
      final batch = fileSpecs.sublist(
        i,
        i + 8 > fileSpecs.length ? fileSpecs.length : i + 8,
      );
      await Future.wait([
        for (final spec in batch)
          () async {
            try {
              final r = await _http
                  .get(
                    Uri.parse(spec.$4),
                    headers: const {'Accept': 'text/plain, */*'},
                  )
                  .timeout(const Duration(seconds: 25));
              final body = r.body;
              if (r.statusCode != 200 || !body.trimLeft().startsWith('#')) {
                return;
              }
              final parsed = _parser.parse(
                markdown: body,
                provider: spec.$1,
                sourceId: spec.$2,
                filename: spec.$3,
              );
              final sections = _sectionsFromParsed(
                spec.$1,
                spec.$2,
                parsed.sections,
              );
              _catalogAudioUrls[parsed.summary.uid] = [
                for (final s in sections) s.remoteAudioUrl,
              ];
              all.add(
                StorySummary(
                  uid: parsed.summary.uid,
                  provider: spec.$1,
                  sourceId: spec.$2,
                  title: parsed.summary.title,
                  level: parsed.summary.level,
                  author: parsed.summary.author,
                  illustrator: parsed.summary.illustrator,
                  narrator: parsed.summary.narrator,
                  license: parsed.summary.license,
                  sourceUrl: parsed.summary.sourceUrl,
                  markdownUrl: parsed.summary.markdownUrl,
                  bundled: false,
                  sectionCount: sections.length,
                  sectionAudioBundled: false,
                  audioDownloaded: false,
                ),
              );
            } catch (_) {
              // Skip individual file failure; other stories still listed.
            }
          }(),
      ]);
    }

    all.sort((a, b) {
      final p = a.provider.index.compareTo(b.provider.index);
      return p != 0 ? p : a.sourceId.compareTo(b.sourceId);
    });
    if (all.isNotEmpty) {
      _cachedCatalog = all;
      await _saveCatalogCache(all);
    }
    return all;
  }

  @override
  Future<({StoryContent content, List<TokenizedSection> tokenized})?>
  getLocalStory(String uid) async {
    await _local.purgeLegacyBundledStories();
    final local = await _local.getStory(uid);
    if (local != null && editions != null) {
      final entry = (await editions!())[uid];
      if (entry == null || !entry.matchesText(local.tokenized)) {
        throw const FormatException('Unreviewed local edition');
      }
    }
    return local;
  }

  @override
  Future<StorySummary> downloadStory(
    String uid, {
    void Function(double progress)? onProgress,
    DownloadControl? control,
  }) async {
    await _local.purgeLegacyBundledStories();
    control?.check();
    final existing = await getLocalStory(uid);
    if (existing != null) {
      onProgress?.call(1);
      return existing.content.summary;
    }
    final reviewed = await editions?.call();
    if (reviewed != null) {
      final entry = reviewed[uid];
      if (entry == null) throw StateError('Unsupported story');
      _cachedCatalog = [entry.summary];
    }
    if (_cachedCatalog == null) {
      await _loadCachedCatalogJson();
    }
    if (_cachedCatalog == null || _cachedCatalog!.isEmpty) {
      await getCatalog();
    }
    StorySummary? entry;
    for (final s in (_cachedCatalog ?? const [])) {
      if (s.uid == uid) {
        entry = s;
        break;
      }
    }
    if (entry == null) {
      throw StateError('Story not found in online catalog: $uid');
    }

    onProgress?.call(0.1);
    final edition = reviewed?[uid];
    final file = edition?.english;
    final bytes = edition != null && edition.included
        ? Uint8List.sublistView(
            await rootBundle.load('${edition.assetDirectory}/en.md'),
          )
        : await fetchBytes(
            _http,
            Uri.parse(entry.markdownUrl),
            limit: 1024 * 1024,
            expected: file?.bytes,
            control: control,
          );
    control?.check();
    final markdown = file?.decode(bytes) ?? utf8.decode(bytes);
    if (!markdown.trimLeft().startsWith('#')) {
      throw const FormatException('Invalid story');
    }
    onProgress?.call(0.6);

    final filename = entry.markdownUrl.split('/').last;
    final parsed = _parser.parse(
      markdown: markdown,
      provider: entry.provider,
      sourceId: entry.sourceId,
      filename: filename,
      levelOverride: entry.level,
      narratorOverride: entry.narrator,
      remoteAudioUrlBuilder: (i) =>
          _sectionAudioUrl(entry!.provider, entry.sourceId, i),
    );
    final sections = _sectionsFromParsed(
      entry.provider,
      entry.sourceId,
      parsed.sections,
    );
    final summary = StorySummary(
      uid: entry.uid,
      provider: entry.provider,
      sourceId: entry.sourceId,
      title: parsed.summary.title.isNotEmpty
          ? parsed.summary.title
          : entry.title,
      level: parsed.summary.level.isNotEmpty
          ? parsed.summary.level
          : entry.level,
      author: parsed.summary.author.isNotEmpty
          ? parsed.summary.author
          : entry.author,
      illustrator: parsed.summary.illustrator.isNotEmpty
          ? parsed.summary.illustrator
          : entry.illustrator,
      narrator: entry.narrator ?? parsed.summary.narrator,
      license: reviewed?[uid]?.summary.license ?? parsed.summary.license,
      sourceUrl: entry.sourceUrl,
      markdownUrl: entry.markdownUrl,
      bundled: false,
      sectionCount: sections.length,
      sectionAudioBundled: false,
      audioDownloaded: false,
    );
    if (!parsed.summary.license.canBundleInApk ||
        !summary.license.canBundleInApk ||
        sections.isEmpty ||
        (file != null &&
            (summary.sectionCount != entry.sectionCount ||
                summary.title != entry.title))) {
      throw const FormatException('Unapproved story edition');
    }
    control?.check();
    final resolver = await _resolverProvider();
    onProgress?.call(0.85);
    final tokenized = _tokenizeSections(sections, resolver);
    if (reviewed != null && !reviewed[uid]!.matchesText(tokenized)) {
      throw const FormatException('Section text differs from edition');
    }
    control?.check();
    await _local.saveStory(summary: summary, tokenized: tokenized);
    onProgress?.call(1.0);
    return summary;
  }

  @override
  Future<void> downloadAudio(
    String uid, {
    void Function(double progress)? onProgress,
  }) async {
    if (kIsWeb) {
      // Browsers cannot persist downloaded MP3 files for offline playback;
      // narration still streams from the remote audio URL.
      throw UnsupportedError(
        'Offline audio downloads are not available on the web. '
        'Narration streams online instead.',
      );
    }
    final local = await getLocalStory(uid);
    if (local == null) {
      throw const StoryAudioDownloadException('Download story text first.');
    }
    final sections = local.content.sections;
    final summary = local.content.summary;

    final targets = [
      for (final s in sections)
        if (s.localAudioPath == null || !File(s.localAudioPath!).existsSync())
          s,
    ];
    if (targets.isEmpty) {
      await _local.markAudioDownloaded(uid, true);
      onProgress?.call(1.0);
      return;
    }

    final baseDir = await _audioDirProvider();
    final dir = Directory(
      p.join(baseDir.path, 'story_audio', uid.replaceAll(':', '_')),
    );
    if (!dir.existsSync()) dir.createSync(recursive: true);

    var completed = sections.length - targets.length;
    final failures = <String>[];

    for (final sec in targets) {
      final candidates = _audioCandidates(
        summary.provider,
        summary.sourceId,
        sec,
      );
      List<int>? mp3Bytes;
      for (final candidate in candidates) {
        for (var attempt = 0; attempt < 2 && mp3Bytes == null; attempt++) {
          try {
            final response = await _http
                .get(
                  Uri.parse(candidate),
                  headers: const {'Accept': 'audio/mpeg, audio/*, */*'},
                )
                .timeout(const Duration(seconds: 40));
            if (response.statusCode == 429 && attempt == 0) {
              await Future<void>.delayed(const Duration(seconds: 2));
              continue;
            }
            if (response.statusCode == 200 &&
                _looksLikeMp3(response.bodyBytes)) {
              mp3Bytes = response.bodyBytes;
              break;
            }
          } catch (_) {
            // Try next candidate / retry.
          }
        }
        if (mp3Bytes != null) break;
      }

      if (mp3Bytes != null) {
        final outFile = File(p.join(dir.path, '${sec.id}.mp3'));
        outFile.writeAsBytesSync(mp3Bytes, flush: true);
        await _local.updateSectionAudioPath(
          storyUid: uid,
          sectionId: sec.id,
          localAudioPath: outFile.path,
        );
      } else {
        failures.add(sec.id);
      }
      completed++;
      onProgress?.call(completed / sections.length);
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    final after = await _local.getStory(uid);
    final hasLocal =
        after != null &&
        after.content.sections.any(
          (s) =>
              s.localAudioPath != null && File(s.localAudioPath!).existsSync(),
        );
    if (failures.isEmpty) {
      await _local.markAudioDownloaded(uid, true);
    } else if (hasLocal) {
      await _local.markAudioDownloaded(uid, false);
      throw StoryAudioDownloadException(
        '${failures.length} audio files could not be saved; saved partial audio remains available offline.',
        completed: sections.length - failures.length,
        total: sections.length,
      );
    } else {
      throw StoryAudioDownloadException(
        'Audio download failed (source may block non-browser requests or require connectivity). Story text is saved offline and device voice is available.',
        completed: 0,
        total: sections.length,
      );
    }
  }

  List<String> _audioCandidates(
    StoryProvider provider,
    String sourceId,
    StorySection sec,
  ) {
    final urls = <String>[if (sec.remoteAudioUrl != null) sec.remoteAudioUrl!];
    final nn = (sec.index + 2).toString().padLeft(2, '0');
    final siteUrl =
        'https://storybookscanada.ca/audio/en/$sourceId/mp3/$nn.mp3';
    final gitlabUrl =
        'https://gitlab.com/global-asp/gsn-audio/-/raw/master/en/$sourceId/mp3/$nn.mp3';
    if (provider == StoryProvider.globalStorybooks) {
      if (!urls.contains(gitlabUrl)) urls.add(gitlabUrl);
      if (!urls.contains(siteUrl)) urls.add(siteUrl);
    }
    return urls;
  }

  static bool _looksLikeMp3(List<int> b) {
    if (b.length < 1000) return false;
    if (b.first == 0x3c) return false;
    final hasId3 =
        b.length >= 3 && b[0] == 0x49 && b[1] == 0x44 && b[2] == 0x33;
    final hasSync = b[0] == 0xFF && (b[1] & 0xE0) == 0xE0;
    return hasId3 || hasSync;
  }

  @override
  Future<void> deleteDownloadedStory(String uid) =>
      _local.removeDownloadedStory(uid);

  @override
  Future<void> deleteAllDownloadedStories() =>
      _local.clearAllDownloadedStories();
}
