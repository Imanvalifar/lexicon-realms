import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/story_reader/domain/services/story_tokenizer.dart';

void main() {
  const tokenizer = StoryTokenizer();

  test(
    'preserves every character, space, punctuation and paragraph verbatim',
    () {
      const samples = [
        "It is sunny. It is hot!",
        '“Don’t touch my dog’s bone,” said Tom — he was right.  Two  spaces.',
        'He left his house. He ate with a very long fork!',
        'Well-known children’s toys cost 3.5 dollars.',
        'First line\n\nSecond paragraph keeps its break.',
        'Trailing space   and   leading    ',
      ];
      for (final text in samples) {
        final tokens = tokenizer.tokenize(text, sectionId: 's0');
        expect(
          tokens.map((t) => t.text).join(),
          equals(text),
          reason: 'Round-trip failed for: $text',
        );
        expect(tokens.first.startChar, equals(0));
        expect(tokens.last.endChar, equals(text.length));
        for (var i = 1; i < tokens.length; i++) {
          expect(tokens[i].startChar, equals(tokens[i - 1].endChar));
        }
        // IDs are unique and deterministic.
        final ids = tokens.map((t) => t.id).toSet();
        expect(ids.length, equals(tokens.length));
        final again = tokenizer.tokenize(text, sectionId: 's0');
        expect(
          again.map((t) => t.id).toList(),
          tokens.map((t) => t.id).toList(),
        );
      }
    },
  );

  test('marks words vs punctuation tokens and keeps contractions possessives whole', () {
    final tokens = tokenizer.tokenize(
      "Don't touch children's toys, Mr. Brown!",
      sectionId: 's1',
    );
    final words = tokens.where((t) => t.isWord).map((t) => t.text).toList();
    expect(words, ["Don't", 'touch', "children's", 'toys', 'Mr', 'Brown']);
    expect(
      tokens
          .where((t) => !t.isWord)
          .every(
            (t) => t.text.trim().isEmpty || RegExp(r'[^\w\s]').hasMatch(t.text),
          ),
      isTrue,
    );
  });

  test('tracks sentence boundaries and ignores decimal points', () {
    final t1 = tokenizer.tokenize(
      'Cost is 3.5 dollars. It is sunny! Ready?',
      sectionId: 's',
    );
    final dollars = t1.firstWhere((t) => t.text == 'dollars');
    final sunny = t1.firstWhere((t) => t.text == 'sunny');
    final ready = t1.firstWhere((t) => t.text == 'Ready');
    expect(dollars.sentenceIndex, equals(0));
    expect(sunny.sentenceIndex, equals(1));
    expect(ready.sentenceIndex, equals(2));
  });
}
