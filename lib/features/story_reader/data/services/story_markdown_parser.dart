import '../../domain/entities/story_models.dart';

/// Shared Markdown parser for both official source repositories:
/// - LIDA Stories: `global-asp/lida-source`
/// - Global Storybooks / Storybooks Canada: `global-asp/sbc-source`
///
/// Format: `# Title`, sections separated by `##` lines, and trailing metadata
/// bullets (`* License: ...`, `* Text: ...`, `* Illustration: ...`).
/// Provider-specific remote audio URL layouts are injected via callbacks so
/// this parser and the UI stay decoupled from content providers.
final class StoryMarkdownParser {
  const StoryMarkdownParser();

  static String sourcePageUrl(StoryProvider provider, String sourceId) {
    return switch (provider) {
      StoryProvider.lida => 'https://lidastories.net/uk/stories/en/$sourceId/',
      StoryProvider.globalStorybooks =>
        'https://storybookscanada.ca/stories/en/$sourceId/',
    };
  }

  static String markdownRawUrl(StoryProvider provider, String filename) {
    final repo = provider == StoryProvider.lida ? 'lida-source' : 'sbc-source';
    return 'https://raw.githubusercontent.com/global-asp/$repo/master/en/$filename';
  }

  ({StorySummary summary, List<StorySection> sections}) parse({
    required String markdown,
    required StoryProvider provider,
    required String sourceId,
    required String filename,
    String? narratorOverride,
    String? levelOverride,
    String? bundledAssetPrefix,
    String? Function(int sectionIndex)? remoteAudioUrlBuilder,
  }) {
    final lines = markdown.replaceAll('\r\n', '\n').split('\n');
    var title = '';
    final sectionBuffers = <List<String>>[];
    final meta = <String, String>{};

    var current = <String>[];
    void flushSection() {
      final joined = current.join('\n').trim();
      if (joined.isNotEmpty) sectionBuffers.add(List<String>.of(current));
      current = [];
    }

    var inMeta = false;
    for (final rawLine in lines) {
      final trimmed = rawLine.trim();
      if (trimmed.startsWith('* ') && trimmed.contains(':')) {
        inMeta = true;
      }
      if (inMeta) {
        if (trimmed.startsWith('* ')) {
          final body = trimmed.substring(2);
          final colon = body.indexOf(':');
          if (colon > 0) {
            meta[body.substring(0, colon).trim().toLowerCase()] = body
                .substring(colon + 1)
                .trim();
          }
        }
        continue;
      }

      if (trimmed.startsWith('# ') && title.isEmpty) {
        title = trimmed.substring(2).trim();
        continue;
      }
      if (trimmed == '##' || trimmed.startsWith('## ')) {
        flushSection();
        final inline = trimmed.substring(2).trim();
        if (inline.isNotEmpty) current.add(inline);
        continue;
      }
      current.add(rawLine);
    }
    flushSection();

    final licenseRaw = meta['license'] ?? 'CC BY';
    final license = StoryLicense.parse(licenseRaw, provider: provider);
    final uid = '${provider.wireName}:$sourceId';
    final sections = <StorySection>[];
    for (var i = 0; i < sectionBuffers.length; i++) {
      // Preserve paragraph breaks inside a section while trimming outer blank lines.
      final cleaned = sectionBuffers[i]
          .join('\n')
          .replaceAll(RegExp(r'\n{3,}'), '\n\n')
          .trim();
      sections.add(
        StorySection(
          id: 's$i',
          index: i,
          text: cleaned,
          bundledAudioAsset: bundledAssetPrefix != null
              ? '${bundledAssetPrefix}_${(i + 1).toString().padLeft(2, '0')}.mp3'
              : null,
          remoteAudioUrl: remoteAudioUrlBuilder?.call(i),
        ),
      );
    }

    final summary = StorySummary(
      uid: uid,
      provider: provider,
      sourceId: sourceId,
      title: title.isEmpty ? 'Story $sourceId' : title,
      level: levelOverride ?? '',
      author: meta['text'] ?? '',
      illustrator: meta['illustration'] ?? '',
      narrator: narratorOverride,
      license: license,
      sourceUrl: sourcePageUrl(provider, sourceId),
      markdownUrl: markdownRawUrl(provider, filename),
      bundled: bundledAssetPrefix != null,
      sectionCount: sections.length,
      sectionAudioBundled: bundledAssetPrefix != null,
    );
    return (summary: summary, sections: sections);
  }
}
