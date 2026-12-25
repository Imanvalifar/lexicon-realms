import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/session/domain/entities/challenge.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/challenge_factory.dart';
import 'package:lexicon_realms/features/session/domain/services/difficulty_adjuster.dart';

import '../helpers/test_fixtures.dart';

void main() {
  late final bundle = loadBundleFromDisk();

  SessionConfig cfg(GameMode mode) => SessionConfig(
        title: 'Test ${mode.name}',
        mode: mode,
        goalCount: 8,
        maxHearts: 4,
        cefrLevels: const ['A1', 'A2', 'B1', 'B2'],
        categories: const [],
        rewardXp: 100,
        rewardCoins: 50,
        seed: 1234,
      );

  List<String> letterBag(List<String> items) {
    final bag = <String>[];
    for (final s in items) {
      bag.addAll(s.toLowerCase().split(''));
    }
    bag.sort();
    return bag;
  }

  group('Curriculum assets integrity', () {
    test('contains 482+ unique words, 18 category maps and 180 stages', () {
      expect(bundle.words.length, greaterThanOrEqualTo(480));
      expect(bundle.words.map((w) => w.id).toSet().length, bundle.words.length);
      expect(bundle.maps.length, 18);
      expect(bundle.stages.length, 180);
      expect(bundle.sentences.length, greaterThanOrEqualTo(90));
      expect(bundle.clozeItems.length, greaterThanOrEqualTo(30));
    });
  });

  group('ChallengeFactory strategies', () {
    final factory = ChallengeFactory();

    test('WordCatcher builds unique options containing correctAnswer', () {
      final list = factory.create(config: cfg(GameMode.wordCatcher), bundle: bundle);
      expect(list.length, 8 + 14);
      for (final c in list) {
        expect(c.options, contains(c.correctAnswer));
        expect(c.options.toSet().length, c.options.length);
        expect(c.kind, ChallengeKind.meaningToWord);
        expect(c.wordId, isNotNull);
      }
    });

    test('SpellForge letter pool covers every target letter and shuffles decoys', () {
      final list = factory.create(config: cfg(GameMode.spellForge), bundle: bundle);
      expect(list, isNotEmpty);
      for (final c in list) {
        expect(c.options.length, greaterThan(c.correctAnswer.length));
        final poolLetters = letterBag(c.options);
        final targetLetters = letterBag([c.correctAnswer])..sort();
        final sortedPool = [...poolLetters]..sort();
        final bag = [...sortedPool];
        for (final ch in targetLetters) {
          expect(bag.remove(ch), true, reason: 'Missing letter $ch for ${c.correctAnswer}');
        }
      }
    });

    test('RuneBridge emits scrambled tokens that are permutations of sentence tokens', () {
      final list = factory.create(config: cfg(GameMode.runeBridge), bundle: bundle);
      expect(list, isNotEmpty);
      for (final c in list) {
        final targetTokens = [...c.correctAnswer.split(' ')]..sort();
        final optTokens = [...c.options]..sort();
        expect(optTokens, targetTokens);
        expect(c.correctAnswer, isNotEmpty);
        expect(c.explanationEn, isNotNull);
      }
    });

    test('BossBattle produces valid synonym, antonym, cloze and meaning challenges', () {
      final list = factory.create(config: cfg(GameMode.bossBattle), bundle: bundle);
      expect(list, isNotEmpty);
      final kinds = list.map((c) => c.kind).toSet();
      expect(kinds.length, greaterThanOrEqualTo(3));
      for (final c in list) {
        expect(c.options, contains(c.correctAnswer));
        expect(c.options.toSet().length, c.options.length, reason: 'Duplicate options for ${c.prompt}');
        expect(c.options.length, 4);
        if (c.kind == ChallengeKind.cloze) {
          expect(c.prompt, contains('_____'));
          expect(c.spokenText, isNot(contains('_____')));
        }
      }
    });

    test('priority SRS word IDs are prioritized at the front of target queue', () {
      final priority = bundle.words.take(5).map((w) => w.id).toList();
      final list = factory.create(
        config: cfg(GameMode.wordCatcher),
        bundle: bundle,
        priorityWordIds: priority,
      );
      final firstFiveWordIds = list.take(5).map((c) => c.wordId).toSet();
      expect(firstFiveWordIds.containsAll(priority), true);
    });

    test('seeded factory produces deterministic challenge order', () {
      final a = factory.create(config: cfg(GameMode.wordCatcher), bundle: bundle);
      final b = factory.create(config: cfg(GameMode.wordCatcher), bundle: bundle);
      expect(a.map((e) => e.correctAnswer).toList(), b.map((e) => e.correctAnswer).toList());
    });
  });

  group('FlowDifficultyStrategy', () {
    test('adjusts speed and cap smoothly within safe bounds', () {
      const strategy = FlowDifficultyStrategy();
      final hot = strategy.adjust(currentStreak: 9, consecutiveMisses: 0, accuracySoFar: 0.98);
      final struggling = strategy.adjust(currentStreak: 0, consecutiveMisses: 3, accuracySoFar: 0.4);

      expect(hot.speedMultiplier, greaterThan(struggling.speedMultiplier));
      expect(hot.speedMultiplier, inInclusiveRange(0.78, 1.5));
      expect(struggling.speedMultiplier, inInclusiveRange(0.78, 1.5));
      expect(hot.maxMultiplierCap, inInclusiveRange(5, 6));
    });
  });
}
