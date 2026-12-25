import '../entities/story_models.dart';

/// Deterministic story tokenizer.
///
/// Produces an ordered sequence of [StoryToken] objects where concatenating
/// every token's [StoryToken.text] reproduces the exact input paragraph byte for
/// byte (including double spaces, newlines, em-dashes, curly quotes and
/// punctuation). Every word occurrence gets a stable token ID derived from its
/// immutable position inside its immutable section.
final class StoryTokenizer {
  const StoryTokenizer();

  static final RegExp _wordPattern = RegExp(
    r"[A-Za-zÀ-ÖØ-öø-ÿ0-9]+(?:[’'\-][A-Za-zÀ-ÖØ-öø-ÿ0-9]+)*",
  );

  static final RegExp _sentenceEndPattern = RegExp(r'[.!?]');

  List<StoryToken> tokenize(String text, {required String sectionId}) {
    final matches = _wordPattern.allMatches(text).toList();
    final raw = <({String text, bool isWord})>[];
    var cursor = 0;
    for (final m in matches) {
      if (m.start > cursor) {
        raw.add((text: text.substring(cursor, m.start), isWord: false));
      }
      raw.add((text: m.group(0)!, isWord: true));
      cursor = m.end;
    }
    if (cursor < text.length) {
      raw.add((text: text.substring(cursor), isWord: false));
    }

    final result = <StoryToken>[];
    var sentenceIndex = 0;
    var charOffset = 0;
    for (var i = 0; i < raw.length; i++) {
      final piece = raw[i];
      final start = charOffset;
      charOffset += piece.text.length;
      result.add(
        StoryToken(
          id: '$sectionId:t$i',
          index: i,
          text: piece.text,
          isWord: piece.isWord,
          sentenceIndex: sentenceIndex,
          startChar: start,
          endChar: charOffset,
        ),
      );
      if (!piece.isWord) {
        if (_sentenceEndPattern.hasMatch(piece.text)) {
          // Avoid treating decimal points (3.5) as sentence endings.
          final prevIsDigit = i > 0 && RegExp(r'\d$').hasMatch(raw[i - 1].text);
          final nextIsDigit =
              i + 1 < raw.length && RegExp(r'^\d').hasMatch(raw[i + 1].text);
          if (!(prevIsDigit && nextIsDigit)) {
            sentenceIndex++;
          }
        }
      }
    }
    return result;
  }
}
