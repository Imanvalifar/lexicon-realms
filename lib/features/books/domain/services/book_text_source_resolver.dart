import 'package:flutter/foundation.dart' show kIsWeb;

/// Mirror-aware candidate builder for Project Gutenberg book text downloads.
///
/// Project Gutenberg's canonical domain (`www.gutenberg.org`) is subject to
/// access restrictions. Downloads use only the Foundation mirror or
/// an operator-approved HTTPS mirror supporting the same paths on web.
final class BookTextSourceResolver {
  const BookTextSourceResolver();

  /// Official PG LAF (Project Gutenberg Literary Archive Foundation) mirror.
  static const String pglafOrigin = 'https://gutenberg.pglaf.org';

  static const _webMirror = String.fromEnvironment('LEXICON_GUTENBERG_MIRROR');
  static bool get available => !kIsWeb || _validMirror;
  static bool get _validMirror {
    final uri = Uri.tryParse(_webMirror);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        uri.origin == _webMirror &&
        uri.host != 'www.gutenberg.org';
  }

  static String downloadUrl(String url) =>
      kIsWeb && _validMirror ? url.replaceFirst(pglafOrigin, _webMirror) : url;

  /// Canonical Project Gutenberg host.
  static const String canonicalOrigin = 'https://www.gutenberg.org';

  static const List<String> mirrorOrigins = [pglafOrigin, canonicalOrigin];

  static String? extractGutenbergId(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final u = Uri.tryParse(url.trim());
    if (u != null && u.host.toLowerCase().contains('gutenberg')) {
      for (final seg in u.pathSegments) {
        final clean = seg.split('.').first;
        final m = RegExp(r'^(\d+)$').firstMatch(clean);
        if (m != null) return m.group(1);
        final pg = RegExp(r'^pg(\d+)').firstMatch(seg);
        if (pg != null) return pg.group(1);
      }
      final q = u.queryParameters['id'];
      if (q != null && RegExp(r'^\d+$').hasMatch(q)) return q;
    }
    final re = RegExp(r'gutenberg\.org/(?:etext|ebooks)/(\d+)');
    return re.firstMatch(url)?.group(1);
  }

  /// Builds deduplicated candidate downloads (mirror-first, EPUB/HTML preferred
  /// before TXT for the same origin, but all raced concurrently).
  List<BookTextDownloadCandidate> candidates({
    String? gutenbergId,
    String? urlTextSource,
    List<BookTextDownloadCandidate> knownFormats = const [],
  }) {
    final list = <BookTextDownloadCandidate>[];
    final seen = <String>{};

    void add(String url, String format) {
      final clean = url.trim();
      if (clean.isEmpty || !clean.startsWith('https://')) return;
      if (seen.add(clean)) {
        list.add(BookTextDownloadCandidate(url: clean, format: format));
      }
    }

    final gid = gutenbergId ?? extractGutenbergId(urlTextSource);
    if (gid != null) {
      for (final origin in mirrorOrigins) {
        add('$origin/cache/epub/$gid/pg$gid-images.epub', 'epub');
      }
      for (final origin in mirrorOrigins) {
        add('$origin/cache/epub/$gid/pg$gid-images.html', 'html');
      }
      for (final origin in mirrorOrigins) {
        add('$origin/cache/epub/$gid/pg$gid.txt', 'txt');
      }
    }

    // Preserve exact edition-specific format paths reported by Gutendex/OPDS,
    // rewritten to both the official mirror and canonical host.
    for (final known in knownFormats) {
      final fmt = normalizeFormat(known.format, known.url);
      final uri = Uri.tryParse(known.url);
      if (uri != null &&
          uri.host.toLowerCase().endsWith('gutenberg.org') &&
          uri.host.toLowerCase().contains('gutenberg')) {
        for (final origin in mirrorOrigins) {
          add('$origin${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}', fmt);
        }
      } else {
        add(known.url, fmt);
      }
    }

    // Non-Gutenberg source text (e.g. an archive.org text file) as fallback.
    if (urlTextSource != null && !urlTextSource.contains('gutenberg.org')) {
      final lower = urlTextSource.toLowerCase();
      if (lower.startsWith('https://') &&
          (lower.endsWith('.txt') ||
              lower.endsWith('.html') ||
              lower.endsWith('.htm'))) {
        add(urlTextSource, normalizeFormat('', lower));
      }
    }

    // Canonical host EPUB/HTML alternates last.
    if (gid != null) {
      add('$canonicalOrigin/ebooks/$gid.epub3.images', 'epub');
      add('$canonicalOrigin/ebooks/$gid.txt.utf-8', 'txt');
    }
    return list;
  }

  static String normalizeFormat(String formatOrMime, String url) {
    final m = formatOrMime.toLowerCase();
    if (m == 'epub' || m.startsWith('application/epub')) return 'epub';
    if (m == 'html' || m.startsWith('text/html')) return 'html';
    if (m == 'txt' || m.startsWith('text/plain')) return 'txt';
    final path = (Uri.tryParse(url)?.path ?? url).toLowerCase();
    if (path.endsWith('.epub')) return 'epub';
    if (path.endsWith('.html') || path.endsWith('.htm')) return 'html';
    return 'txt';
  }
}

class BookTextDownloadCandidate {
  const BookTextDownloadCandidate({required this.url, required this.format});

  final String url;

  /// One of `epub`, `html`, `txt`.
  final String format;
}
