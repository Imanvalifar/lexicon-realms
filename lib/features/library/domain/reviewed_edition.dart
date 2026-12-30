import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../story_reader/domain/entities/story_models.dart';

String textDigest(String text) => sha256.convert(utf8.encode(text)).toString();

/// Publisher file and revision reviewed together. Never silently upgrade a
/// translation or a child-facing story to an unreviewed revision.
class EditionFile {
  EditionFile(Map<String, dynamic> json, String root, String lang)
    : uri = Uri.parse(
        '$root/$lang/${Uri.encodeComponent(json['file'] as String)}',
      ),
      bytes = json['bytes'] as int,
      digest = json['sha256'] as String,
      translator = json['translator'] as String?;
  final Uri uri;
  final int bytes;
  final String digest;
  final String? translator;

  String decode(Uint8List data) {
    if (data.length != bytes || sha256.convert(data).toString() != digest) {
      throw const FormatException('Unreviewed edition');
    }
    return utf8.decode(data);
  }
}

/// A byte-exact range of complete, independently decoded MP3 frames in a
/// reviewed publisher section. The player is only given this range. A delayed
/// position notification can never leak the next word or an announcement.
class ReviewedClip {
  ReviewedClip(Map<String, dynamic> data, this.uri)
    : textHash = data['text'] as String,
      audioHash = data['source'] as String,
      bytes = data['bytes'] as int,
      startByte = data['fromByte'] as int,
      endByte = data['toByte'] as int,
      startMs = data['startMs'] as int,
      endMs = data['endMs'] as int,
      durationMs = data['duration'] as int,
      cues = [
        for (final pair in data['cues'] as List)
          ((pair as List)[0] as int, pair[1] as int),
      ];

  final Uri uri;
  final String textHash;
  final String audioHash;
  final int bytes;
  final int startByte;
  final int endByte;
  final int startMs;
  final int endMs;
  final int durationMs;
  final List<(int, int)> cues;

  bool matches(String text) =>
      textDigest(text) == textHash &&
      startByte >= 0 &&
      endByte <= bytes &&
      endByte > startByte &&
      startMs >= 0 &&
      durationMs > 0 &&
      (endMs - startMs - durationMs).abs() <= 1;

  Uint8List extract(Uint8List original, String text) {
    if (!matches(text) ||
        original.length != bytes ||
        sha256.convert(original).toString() != audioHash) {
      throw const FormatException('Recording and edition must match');
    }
    return Uint8List.sublistView(original, startByte, endByte);
  }

  List<WordTiming> timings(TokenizedSection section) {
    if (!matches(section.section.text)) return const [];
    final words = section.tokens.where((t) => t.isWord).toList();
    if (words.length != cues.length) return const [];
    final result = <WordTiming>[];
    var last = 0;
    for (final (i, (start, end)) in cues.indexed) {
      if (start < last || end <= start || end > durationMs) return const [];
      result.add(WordTiming(tokenId: words[i].id, startMs: start, endMs: end));
      last = end;
    }
    return result;
  }

  String? wordAt(List<WordTiming> timings, int ms) {
    for (final cue in timings) {
      if (ms >= cue.startMs && ms < cue.endMs) return cue.tokenId;
    }
    return null;
  }
}

class ReviewedEdition {
  const ReviewedEdition({
    required this.summary,
    required this.english,
    required this.children,
    required this.genre,
    required this.credits,
    this.opening = '',
    this.sectionDigest = '',
    this.originalSource,
    this.included = false,
    this.illustrationAliases = const {},
    required this.clips,
    this.persian,
  });
  final StorySummary summary;
  final EditionFile english;
  final EditionFile? persian;
  final bool children;
  final String genre;
  final List<String> credits;
  final String opening;
  final String sectionDigest;
  final String? originalSource;
  final bool included;
  // Identical publisher illustrations may serve several pages of one edition.
  final Map<int, int> illustrationAliases;
  String get assetDirectory =>
      'assets/library/${summary.provider.wireName}_${summary.sourceId}';
  String illustration(int page) {
    final prefix = summary.provider == StoryProvider.lida ? 'lida' : 'sbc';
    final requested = children ? page : 1;
    final number = (illustrationAliases[requested] ?? requested)
        .toString()
        .padLeft(2, '0');
    return 'assets/images/library/${prefix}_${summary.sourceId}_$number.jpg';
  }

  bool matchesSections(Iterable<StorySection> parts) =>
      sectionDigest.isNotEmpty &&
      textDigest(parts.map((p) => p.text).join('\u0000')) == sectionDigest;

  /// Confirm that the actual reader spans still reproduce the approved text,
  /// including previously downloaded and locally tokenized editions.
  bool matchesText(List<TokenizedSection> tokens) =>
      matchesSections(tokens.map((t) => t.section)) &&
      tokens.indexed.every(
        (entry) =>
            entry.$2.section.index == entry.$1 &&
            entry.$2.tokens.map((t) => t.text).join() == entry.$2.section.text,
      );
  final List<ReviewedClip> clips;

  static Map<String, ReviewedEdition> parse(
    String json, {
    bool nativeAssets = false,
  }) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    final result = <String, ReviewedEdition>{};
    for (final row in (data['editions'] as List).cast<Map<String, dynamic>>()) {
      final provider = StoryProvider.values.firstWhere(
        (p) => p.wireName == row['provider'],
      );
      final source = (data['sources'] as Map)[provider.wireName] as Map;
      final id = row['id'] as String;
      final lida = provider == StoryProvider.lida;
      final license = row['license'];
      final approved =
          license == 'CC BY 4.0' || (!lida && license == 'CC BY 3.0');
      if (!approved || !RegExp(r'^\d{4}$').hasMatch(id)) {
        continue;
      }
      final root =
          'https://raw.githubusercontent.com/${source['repo']}/${source['commit']}';
      final en = EditionFile(row['en'] as Map<String, dynamic>, root, 'en');
      final fa = row['fa'] == null
          ? null
          : EditionFile(row['fa'] as Map<String, dynamic>, root, 'fa');
      final summary = StorySummary(
        uid: '${provider.wireName}:$id',
        provider: provider,
        sourceId: id,
        title: row['title'] as String,
        level: 'Level ${row['level']}',
        author: row['author'] as String,
        illustrator: row['illustrator'] as String,
        narrator: row['narrator'] as String?,
        license: StoryLicense.parse(license as String, provider: provider),
        sourceUrl: lida
            ? 'https://lidastories.net/uk/stories/en/$id/'
            : 'https://storybookscanada.ca/stories/en/$id/',
        markdownUrl: en.uri.toString(),
        bundled: false,
        sectionCount: row['sections'] as int,
      );
      final clips = <ReviewedClip>[];
      for (final (i, item) in ((row['clips'] as List?) ?? []).indexed) {
        final page = (i + 2).toString().padLeft(2, '0');
        final uri = lida
            ? Uri.https('lidastories.net', '/media/audio/en/$id/mp3/$page.mp3')
            : Uri.parse(
                'https://gitlab.com/api/v4/projects/6909116/repository/files/en%2F$id%2Fmp3%2F$page.mp3/raw?ref=master',
              );
        clips.add(ReviewedClip(item as Map<String, dynamic>, uri));
      }
      result[summary.uid] = ReviewedEdition(
        summary: summary,
        english: en,
        persian: fa,
        included: nativeAssets && row['included'] == true,
        illustrationAliases: {
          for (final entry
              in ((row['illustrationAliases'] as Map?) ?? {}).entries)
            int.parse(entry.key as String): entry.value as int,
        },
        children: row['children'] == true,
        genre: row['genre'] as String,
        opening: row['opening'] as String? ?? '',
        sectionDigest: row['sectionsHash'] as String? ?? '',
        originalSource: row['original'] as String?,
        credits: [
          for (final entry in ((row['contributors'] as Map?) ?? {}).entries)
            '${entry.key} · ${entry.value}',
        ],
        clips: clips.length == summary.sectionCount ? clips : const [],
      );
    }
    return result;
  }
}
