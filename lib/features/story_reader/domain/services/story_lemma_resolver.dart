import '../entities/story_models.dart';

final class LemmaInfo {
  const LemmaInfo(this.id, this.english, this.freq);
  final String id;
  final String english;
  final int freq;
}

final class FormCandidate {
  const FormCandidate(this.lemmaId, this.lemma, this.freq);
  final String lemmaId;
  final String lemma;
  final int freq;
}

final class ExprInfo {
  const ExprInfo({
    required this.id,
    required this.text,
    required this.words,
    required this.headLemmaId,
  });
  final String id;
  final String text;
  final List<String> words;
  final String? headLemmaId;
}

final class WordResolution {
  const WordResolution(this.lemmaId, this.lemma, this.candidateLemmaIds);
  static const empty = WordResolution(null, null, []);
  final String? lemmaId;
  final String? lemma;
  final List<String> candidateLemmaIds;
}

/// Snapshot of dictionary lookup tables used for lemma resolution.
/// Loaded once from SQLite in a handful of queries and cached in memory so
/// token resolution never performs per-word SQL queries.
final class StoryLemmaSnapshot {
  const StoryLemmaSnapshot({
    required this.lemmasByEnglish,
    required this.forms,
    required this.expressionsByFirstWord,
  });

  final Map<String, LemmaInfo> lemmasByEnglish;
  final Map<String, List<FormCandidate>> forms;
  final Map<String, List<ExprInfo>> expressionsByFirstWord;
}

/// Maps story tokens to canonical Openjam lemmas.
///
/// Strictly uses dictionary data (`word_forms` inflection table and exact
/// `words.english` lemmas) plus explicit possessive/contraction rules. Never
/// applies blind suffix stripping or heuristic stemming. Unresolved tokens
/// remain unlinked (`lemmaId == null`) without affecting the original text.
final class StoryLemmaResolver {
  StoryLemmaResolver(this._snapshot);

  final StoryLemmaSnapshot _snapshot;
  final Map<String, WordResolution> _cache = {};

  static final Map<String, List<String>> _contractions = {
    "don't": ['do'],
    "doesn't": ['does', 'do'],
    "didn't": ['do'],
    "won't": ['will'],
    "wouldn't": ['would'],
    "can't": ['can'],
    "cannot": ['can'],
    "couldn't": ['could'],
    "isn't": ['is', 'be'],
    "aren't": ['are', 'be'],
    "wasn't": ['was', 'be'],
    "weren't": ['were', 'be'],
    "hasn't": ['has', 'have'],
    "haven't": ['have'],
    "hadn't": ['had', 'have'],
    "shouldn't": ['should'],
    "mustn't": ['must'],
    "needn't": ['need'],
    "let's": ['let'],
    "that's": ['that'],
    "it's": ['it'],
    "he's": ['he'],
    "she's": ['she'],
    "what's": ['what'],
    "who's": ['who'],
    "where's": ['where'],
    "there's": ['there'],
    "here's": ['here'],
    "when's": ['when'],
    "how's": ['how'],
    "i'm": ['i'],
    "you're": ['you'],
    "we're": ['we'],
    "they're": ['they'],
    "i've": ['i'],
    "we've": ['we'],
    "you've": ['you'],
    "they've": ['they'],
    "i'll": ['i'],
    "you'll": ['you'],
    "we'll": ['we'],
    "they'll": ['they'],
    "he'll": ['he'],
    "she'll": ['she'],
    "i'd": ['i'],
    "you'd": ['you'],
    "we'd": ['we'],
    "they'd": ['they'],
    "he'd": ['he'],
    "she'd": ['she'],
  };

  static String cleanSurface(String raw) =>
      raw.toLowerCase().replaceAll('’', "'").trim();

  /// Resolves one surface word (without expression context) to a canonical lemma.
  WordResolution resolveWord(String rawSurface) {
    final surface = cleanSurface(rawSurface);
    if (surface.isEmpty) return WordResolution.empty;
    final cached = _cache[surface];
    if (cached != null) return cached;

    final bases = <String>[];
    void addBase(String? b) {
      if (b != null && b.isNotEmpty && !bases.contains(b)) bases.add(b);
    }

    final contraction = _contractions[surface];
    if (contraction != null) {
      for (final c in contraction) {
        addBase(c);
      }
    } else if (surface.endsWith("'s") && surface.length > 2) {
      addBase(surface.substring(0, surface.length - 2));
      addBase(surface);
    } else if (surface.endsWith("s'") && surface.length > 3) {
      addBase(surface.substring(0, surface.length - 1));
    } else {
      addBase(surface);
    }

    for (final base in bases) {
      // 1. Inflection forms table (`went` -> `go`, `better` -> `good` + `well`).
      final formCandidates = _snapshot.forms[base];
      if (formCandidates != null && formCandidates.isNotEmpty) {
        final result = WordResolution(
          formCandidates.first.lemmaId,
          formCandidates.first.lemma,
          [for (final c in formCandidates) c.lemmaId],
        );
        _cache[surface] = result;
        return result;
      }
      // 2. Exact canonical lemma in words table.
      final lemma = _snapshot.lemmasByEnglish[base];
      if (lemma != null) {
        final result = WordResolution(lemma.id, lemma.english, [lemma.id]);
        _cache[surface] = result;
        return result;
      }
    }

    _cache[surface] = WordResolution.empty;
    return WordResolution.empty;
  }

  /// Resolves an entire tokenized section (including multiword expressions).
  List<StoryToken> resolveSection(List<StoryToken> tokens) {
    final out = List<StoryToken>.of(tokens);
    var i = 0;
    while (i < out.length) {
      if (!out[i].isWord) {
        i++;
        continue;
      }

      // Multiword expression matching at the start of an expression span.
      final candidates =
          _snapshot.expressionsByFirstWord[cleanSurface(out[i].text)];
      var matchedExpr = false;
      if (candidates != null) {
        for (final expr in candidates) {
          final matchedIndices = <int>[i];
          var cursor = i + 1;
          while (matchedIndices.length < expr.words.length &&
              cursor < out.length) {
            final t = out[cursor];
            if (t.isWord) {
              matchedIndices.add(cursor);
            } else if (t.text.trim().isNotEmpty) {
              break; // Non-whitespace punctuation breaks simple phrase span.
            }
            cursor++;
          }
          if (matchedIndices.length != expr.words.length) continue;
          var matches = true;
          for (var k = 0; k < expr.words.length; k++) {
            if (cleanSurface(out[matchedIndices[k]].text) != expr.words[k]) {
              matches = false;
              break;
            }
          }
          if (!matches) continue;

          for (final idx in matchedIndices) {
            final t = out[idx];
            final r = resolveWord(t.text);
            out[idx] = t.copyWith(
              lemmaId: r.lemmaId,
              lemma: r.lemma,
              candidateLemmaIds: r.candidateLemmaIds,
              expressionId: expr.id,
              expressionText: expr.text,
            );
          }
          i = matchedIndices.last + 1;
          matchedExpr = true;
          break;
        }
      }
      if (matchedExpr) continue;

      final single = resolveWord(out[i].text);
      out[i] = out[i].copyWith(
        lemmaId: single.lemmaId,
        lemma: single.lemma,
        candidateLemmaIds: single.candidateLemmaIds,
      );
      i++;
    }
    return out;
  }
}
