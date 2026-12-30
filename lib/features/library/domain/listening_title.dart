import 'dart:typed_data';

import '../../../core/services/tts/voice_provider.dart';
import '../../story_reader/domain/entities/story_models.dart';
import 'download_control.dart';
import 'library_item.dart';
import 'reading_position.dart';

class ListeningTitle {
  const ListeningTitle(this.item, this.parts);
  final LibraryItem item;
  final List<ListeningPart> parts;
  int indexOf(int part) => parts.indexWhere((p) => p.number == part);
}

class ListeningPart {
  const ListeningPart({
    required this.number,
    required this.tokens,
    this.title,
    this.persian,
    this.audio,
    this.prepareAudio,
    this.timings = const [],
    this.durationMs = 0,
    this.verifiedAsset,
  });
  final int number;
  final String? title;
  final String? persian;
  final Future<List<StoryToken>> Function() tokens;
  final Future<Uint8List> Function(DownloadControl)? audio;
  final Future<void> Function(DownloadControl)? prepareAudio;
  final List<WordTiming> timings;
  final int durationMs;
  final String? verifiedAsset;

  bool supports(NarrationMode mode) => switch (mode) {
    NarrationMode.recording => audio != null || verifiedAsset != null,
    NarrationMode.english => true,
    NarrationMode.persian ||
    NarrationMode.bilingual ||
    NarrationMode.persianFirst => persian != null,
  };

  /// Timing gaps mean silence. Never infer a word from a duration fraction.
  String? tokenAt(int ms) {
    var lo = 0;
    var hi = timings.length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final cue = timings[mid];
      if (ms < cue.startMs) {
        hi = mid - 1;
      } else if (ms >= cue.endMs) {
        lo = mid + 1;
      } else {
        return cue.tokenId;
      }
    }
    return null;
  }

  Future<List<Utterance>> script(NarrationMode mode) async {
    final result = <Utterance>[];
    if (mode == NarrationMode.english || mode.paired) {
      var group = <StoryToken>[];
      var size = 0;
      void flush() {
        if (group.isEmpty) return;
        final text = group.map((t) => t.text).join();
        if (text.trim().isNotEmpty) {
          result.add(
            Utterance(
              text,
              VoiceLanguage.english,
              group.first.startChar,
              sentence: group.first.sentenceIndex,
              tokens: group,
            ),
          );
        }
        group = [];
        size = 0;
      }

      for (final token in await tokens()) {
        if (group.isNotEmpty &&
            (token.sentenceIndex != group.first.sentenceIndex ||
                size + token.text.length > 750)) {
          flush();
        }
        group.add(token);
        size += token.text.length;
      }
      flush();
    }
    if (mode == NarrationMode.english) return result;
    final translations = <Utterance>[];
    if (mode == NarrationMode.persian || mode.paired) {
      final text = persian!;
      var start = 0;
      for (final match in RegExp(r'[.!؟?…]+(?:\s+|$)|\n+|$').allMatches(text)) {
        final phrase = text.substring(start, match.end);
        if (phrase.trim().isNotEmpty) {
          translations.add(Utterance(phrase, VoiceLanguage.persian, start));
        }
        start = match.end;
      }
    }
    if (mode == NarrationMode.persian) return translations;
    // Only interleave sentences within the same approved parallel section.
    // Publishers sometimes merge or split sentences across translations.
    if (result.length != translations.length) return result;
    return [
      for (final (i, english) in result.indexed)
        if (mode == NarrationMode.persianFirst) ...[
          translations[i],
          english,
        ] else ...[
          english,
          translations[i],
        ],
    ];
  }
}

class Utterance {
  const Utterance(
    this.text,
    this.language,
    this.start, {
    this.sentence,
    this.tokens = const [],
  });
  final String text;
  final VoiceLanguage language;
  final int start;
  final int? sentence;
  final List<StoryToken> tokens;
  String? wordAt(int from, int to) {
    if (from < 0 || to <= from || to > text.length) return null;
    final words = tokens.where(
      (t) => t.isWord && t.startChar < start + to && t.endChar > start + from,
    );
    return words.length == 1 ? words.single.id : null;
  }
}
