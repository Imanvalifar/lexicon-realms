import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_markdown_parser.dart';
import 'package:lexicon_realms/features/story_reader/data/services/story_word_lookup.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/reader_word_status.dart';
import 'package:lexicon_realms/features/story_reader/domain/entities/story_models.dart';

const _lidaWeatherMd = '''# The weather

##
It is sunny.

##
It is cloudy.

##
It is cold.

##
* License: CC BY
* Text: Espen Stranger-Johannessen
* Illustration: Tuva Akselsen Sandersen, Josefine Madsen
* Language: en
''';

void main() {
  const parser = StoryMarkdownParser();

  test('parses LIDA markdown sections, credits and CC BY 4.0 license', () {
    final parsed = parser.parse(
      markdown: _lidaWeatherMd,
      provider: StoryProvider.lida,
      sourceId: '0023',
      filename: '0023_the-weather.md',
      remoteAudioUrlBuilder: (i) =>
          'https://lidastories.net/media/audio/en/0023/mp3/0${i + 2}.mp3',
    );
    expect(parsed.summary.title, 'The weather');
    expect(parsed.sections.length, 3);
    expect(parsed.sections[0].text, 'It is sunny.');
    expect(parsed.sections[2].text, 'It is cold.');
    expect(parsed.summary.author, 'Espen Stranger-Johannessen');
    expect(parsed.summary.license.code, 'CC BY 4.0');
    expect(parsed.summary.license.canBundleInApk, isTrue);
    expect(parsed.sections[0].remoteAudioUrl, contains('mp3/02.mp3'));
  });

  test('per-story NC / NC-SA licenses are flagged as non-bundlable', () {
    final ncSa = StoryLicense.parse(
      'CC BY-NC-SA',
      provider: StoryProvider.lida,
    );
    expect(ncSa.isNonCommercial, isTrue);
    expect(ncSa.shareAlike, isTrue);
    expect(ncSa.canBundleInApk, isFalse);
    expect(ncSa.url, 'https://creativecommons.org/licenses/by-nc-sa/4.0/');

    final sbcNc = StoryLicense.parse(
      '[CC-BY-NC]',
      provider: StoryProvider.globalStorybooks,
    );
    expect(sbcNc.isNonCommercial, isTrue);
    expect(sbcNc.canBundleInApk, isFalse);
    expect(sbcNc.url, 'https://creativecommons.org/licenses/by-nc/3.0/');
  });

  test(
    'knowledge status derivation rules for unknown/learning/known/ignored',
    () {
      expect(
        ReaderWordKnowledge.deriveStatus(
          explicitStatus: null,
          attempts: 0,
          mastery: 0,
          correctCount: 0,
        ),
        ReaderWordStatus.unknown,
      );
      expect(
        ReaderWordKnowledge.deriveStatus(
          explicitStatus: null,
          attempts: 2,
          mastery: 0.4,
          correctCount: 1,
        ),
        ReaderWordStatus.learning,
      );
      expect(
        ReaderWordKnowledge.deriveStatus(
          explicitStatus: null,
          attempts: 6,
          mastery: 0.88,
          correctCount: 5,
        ),
        ReaderWordStatus.known,
      );
      // Explicit override always wins.
      expect(
        ReaderWordKnowledge.deriveStatus(
          explicitStatus: ReaderWordStatus.ignored,
          attempts: 9,
          mastery: 0.95,
          correctCount: 9,
        ),
        ReaderWordStatus.ignored,
      );
    },
  );

  test(
    'bestSenseIndex prefers contextual sense using articles and word overlap',
    () {
      final senses = [
        (pos: 'noun', def: 'financial institution that keeps money'),
        (pos: 'noun', def: 'edge or bank of a river or lake'),
        (pos: 'noun', def: 'row of seats or aircraft seats'),
      ];
      // "He sat on the bank of the river and watched the water" -> river sense.
      final idx = StoryWordLookup.bestSenseIndexForSenses(
        senses: senses,
        contextSentence:
            'He sat on the bank of the river and watched the water',
        tokenSurface: 'bank',
      );
      expect(idx, equals(1));
    },
  );
}
