import '../entities/book_models.dart';

/// Matches independent Project Gutenberg text records with LibriVox recordings.
///
/// Priority order:
/// 1. Exact normalized title
/// 2. Author match
/// 3. LibriVox `url_text_source` (authoritative edition link)
/// 4. Edition compatibility (versions, abridgements, copyright, host)
/// 5. Chapter structure compatibility
///
/// A matching title alone never guarantees identical text editions: the result
/// always carries explicit reasons and an [editionWarning] when evidence is weak.
class BookMatcher {
  const BookMatcher();

  static final RegExp _gutenbergIdPattern = RegExp(
    r'gutenberg\.org/(?:ebooks|etext|files|cache/epub)/(\d+)',
    caseSensitive: false,
  );
  static final RegExp _pgTxtPattern = RegExp(
    r'pg(\d+)\.txt',
    caseSensitive: false,
  );

  static String? extractGutenbergId(String? urlTextSource) {
    if (urlTextSource == null || urlTextSource.isEmpty) return null;
    final m = _gutenbergIdPattern.firstMatch(urlTextSource);
    if (m != null) return m.group(1);
    final p = _pgTxtPattern.firstMatch(urlTextSource);
    return p?.group(1);
  }

  static String normalizeTitle(String raw) {
    var s = raw
        .toLowerCase()
        .replaceAll('’', "'")
        .replaceAll('“', '"')
        .replaceAll('”', '"');
    s = s.replaceAll(
      RegExp(r'\([^)]*\)'),
      ' ',
    ); // remove "(version 3)", "(abridged)"
    s = s.replaceAll(RegExp(r'\[[^\]]*\]'), ' ');
    s = s.replaceAll(RegExp(r"[^a-z0-9' ]+"), ' ');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String withoutLeadingArticle(String normalized) =>
      normalized.replaceFirst(RegExp(r'^(a|an|the)\s+'), '');

  static bool _sameAuthor(List<BookAuthor> a, List<BookAuthor> b) {
    if (a.isEmpty || b.isEmpty) return false;
    for (final x in a) {
      for (final y in b) {
        if (x.surname.isNotEmpty && x.surname == y.surname) return true;
      }
    }
    return false;
  }

  static bool _sameFullAuthor(List<BookAuthor> a, List<BookAuthor> b) {
    for (final x in a) {
      for (final y in b) {
        final xn = x.displayName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z ]'), '')
            .trim();
        final yn = y.displayName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z ]'), '')
            .trim();
        if (xn.isNotEmpty && xn == yn) return true;
        final xReordered = '${x.firstName ?? ''} ${x.lastName ?? ''}'
            .toLowerCase()
            .trim();
        final yReordered = '${y.firstName ?? ''} ${y.lastName ?? ''}'
            .toLowerCase()
            .trim();
        if (xReordered.isNotEmpty && xReordered == yReordered) return true;
      }
    }
    return false;
  }

  BookMatchResult match({
    required GutenbergBook gutenberg,
    required LibriVoxAudiobook librivox,
    int? textChapterCount,
  }) {
    var score = 0.0;
    final reasons = <String>[];
    final warnings = <String>[];

    final gutenbergFromLv = extractGutenbergId(librivox.urlTextSource);
    final matchedByTextSource =
        gutenbergFromLv != null && gutenbergFromLv == gutenberg.id;

    // 3. LibriVox url_text_source is the authoritative edition link.
    if (matchedByTextSource) {
      score += 100;
      reasons.add(
        'LibriVox url_text_source links to Gutenberg eBook #${gutenberg.id}',
      );
    } else if (gutenbergFromLv != null) {
      score -= 55;
      warnings.add(
        'LibriVox source text points to Gutenberg #$gutenbergFromLv, not #${gutenberg.id}',
      );
    }

    // 1. Exact normalized title.
    final gt = normalizeTitle(gutenberg.title);
    final lt = normalizeTitle(librivox.title);
    final exactTitle = gt == lt;
    final exactIgnoringArticle =
        !exactTitle && withoutLeadingArticle(gt) == withoutLeadingArticle(lt);
    if (exactTitle) {
      score += 45;
      reasons.add('Exact normalized title match');
    } else if (exactIgnoringArticle) {
      score += 35;
      reasons.add('Exact title match ignoring leading article');
    } else {
      final gw = gt.split(' ').where((w) => w.length > 2).toSet();
      final lw = lt.split(' ').where((w) => w.length > 2).toSet();
      final overlap = gw.intersection(lw).length;
      final jaccard = gw.isEmpty || lw.isEmpty
          ? 0.0
          : overlap / gw.union(lw).length.toDouble();
      if (jaccard >= 0.6) {
        score += 15 * jaccard;
        reasons.add('Partial title overlap (${(jaccard * 100).round()}%)');
        warnings.add('Titles differ — editions may not be identical');
      } else {
        score -= 60;
        warnings.add('Titles do not match');
      }
    }

    // 2. Author match (Gutenberg "Carroll, Lewis" vs LibriVox first/last name).
    if (_sameFullAuthor(gutenberg.authors, librivox.authors)) {
      score += 42;
      reasons.add('Exact author match');
    } else if (_sameAuthor(gutenberg.authors, librivox.authors)) {
      score += 30;
      reasons.add('Author surname match');
    } else {
      score -= 30;
      warnings.add('Authors differ');
    }

    // 4. Edition compatibility.
    final lowerLvTitle = librivox.title.toLowerCase();
    if (lowerLvTitle.contains('abridged')) {
      score -= 25;
      warnings.add('Abridged recording — may omit chapters of the full text');
    }
    if (lowerLvTitle.contains('(version')) {
      warnings.add(
        'LibriVox edition version noted in title — verify text edition',
      );
    }
    if (librivox.urlTextSource != null &&
        !librivox.urlTextSource!.contains('gutenberg.org')) {
      score -= 10;
      warnings.add(
        'LibriVox source text hosted outside Project Gutenberg — check its license',
      );
    }
    if (gutenberg.copyright == false) {
      score += 5;
      reasons.add('Gutenberg text declared public domain (copyright=false)');
    } else if (gutenberg.copyright == true) {
      score -= 40;
      warnings.add('Gutenberg text is marked copyrighted');
    }

    // 5. Chapter structure compatibility (only when text chapters were parsed).
    double? chapterCompatibility;
    if (textChapterCount != null && textChapterCount > 0) {
      final diff = (librivox.numSections - textChapterCount).abs();
      if (diff == 0) {
        chapterCompatibility = 1.0;
        score += 15;
        reasons.add('Chapter counts match ($textChapterCount chapters)');
      } else if (diff <= 2) {
        chapterCompatibility = 1.0 - diff * 0.2;
        score += 5;
        reasons.add(
          'Chapter counts close (${librivox.numSections} tracks vs $textChapterCount text chapters)',
        );
      } else {
        chapterCompatibility = 0.0;
        score -= 10;
        warnings.add(
          'Chapter count differs: ${librivox.numSections} audio tracks vs $textChapterCount text chapters',
        );
      }
    }

    final hasAuthor = _sameAuthor(gutenberg.authors, librivox.authors);
    final plausible =
        matchedByTextSource ||
        ((exactTitle || exactIgnoringArticle) && hasAuthor && score >= 50);

    if (!plausible) {
      warnings.add('Insufficient evidence for a matching edition');
    }
    if (!matchedByTextSource &&
        (exactTitle || exactIgnoringArticle) &&
        hasAuthor) {
      warnings.add(
        'Matched by title + author only (no url_text_source link): verify text edition before redistribution',
      );
    }

    return BookMatchResult(
      score: score.clamp(0, 100),
      reasons: reasons,
      matchedByTextSource: matchedByTextSource,
      editionWarning: warnings.isEmpty ? null : warnings.join(' • '),
      chapterCompatibilityScore: chapterCompatibility,
      gutenbergIdFromTextSource: gutenbergFromLv,
    );
  }
}
