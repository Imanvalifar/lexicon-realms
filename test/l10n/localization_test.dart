import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

void main() {
  group('AppLocalizations EN/FA', () {
    test('both locales expose the full catalog with no missing keys', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final fa = lookupAppLocalizations(const Locale('fa'));

      expect(en.appTitle, 'Lexicon Realms');
      expect(fa.appTitle, 'سرزمین‌های واژه');
      expect(en.isPersian, isFalse);
      expect(fa.isPersian, isTrue);

      expect(en.rankTitle(1), 'Novice Explorer');
      expect(fa.rankTitle(1), 'ماجراجوی تازه‌کار');
      expect(en.rankTitle(25), 'Grand Linguist');
      expect(fa.rankTitle(25), 'استاد بزرگ زبان');

      expect(en.modeLabel(GameMode.wordCatcher), 'Word Catcher');
      expect(fa.modeLabel(GameMode.wordCatcher), 'شکار واژه');
      expect(en.modeInstruction(GameMode.runeBridge), contains('Tap runes'));
      expect(fa.modeInstruction(GameMode.runeBridge), contains('رون'));

      expect(en.achievementTitle('first_words'), 'First Steps');
      expect(fa.achievementTitle('first_words'), 'گام‌های نخست');
      expect(en.questTitle('daily_correct_20'), 'Answer 20 challenges correctly');
      expect(fa.questTitle('daily_correct_20'), contains('۲۰'));

      expect(en.wordsCount(12), '12 words');
      expect(fa.wordsCount(12), contains('واژه'));
      expect(en.learnFromMistakes(1), 'Learn from your 1 mistake');
      expect(en.learnFromMistakes(3), 'Learn from your 3 mistakes');
      expect(fa.learnFromMistakes(3), contains('اشتباه'));
    });

    test('localizedDomain helpers cover all identifiers', () {
      final fa = lookupAppLocalizations(const Locale('fa'));
      for (final mode in GameMode.values) {
        expect(fa.modeLabel(mode), isNotEmpty);
        expect(fa.modeTagline(mode), isNotEmpty);
        expect(fa.modeInstruction(mode), isNotEmpty);
      }
      for (final level in [1, 3, 6, 10, 15, 20, 25]) {
        expect(fa.rankTitle(level), isNotEmpty);
      }
    });

    test('realm, stage, boss, category and POS names are localized', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final fa = lookupAppLocalizations(const Locale('fa'));

      expect(en.realmName('verdant_woods'), 'Verdant Woods');
      expect(fa.realmName('verdant_woods'), isNot('Verdant Woods'));
      expect(fa.realmName('crystal_caverns'), isNot('Crystal Caverns'));
      expect(fa.realmName('sky_citadel'), isNot('Sky Citadel'));
      expect(fa.realmName('babel_citadel'), isNot('Citadel of Babel'));
      expect(fa.realmSubtitle('verdant_woods'), isNot('Catch the falling words of nature'));

      // Every campaign stage id resolves to a non-English Persian title.
      const stageIds = [
        'verdant_woods_1', 'verdant_woods_2', 'verdant_woods_3',
        'verdant_woods_4', 'verdant_woods_5', 'verdant_woods_6',
        'crystal_caverns_1', 'crystal_caverns_2', 'crystal_caverns_3',
        'crystal_caverns_4', 'crystal_caverns_5', 'crystal_caverns_6',
        'sky_citadel_1', 'sky_citadel_2', 'sky_citadel_3',
        'sky_citadel_4', 'sky_citadel_5', 'sky_citadel_6',
        'babel_citadel_1', 'babel_citadel_2', 'babel_citadel_3',
        'babel_citadel_4', 'babel_citadel_5', 'babel_citadel_6',
      ];
      for (final id in stageIds) {
        final title = fa.stageTitle(id);
        expect(title, isNotEmpty, reason: id);
        expect(title, isNot(en.stageTitle(id)), reason: id);
      }
      expect(fa.stageTitle('unknown_stage', fallback: 'Fallback'), 'Fallback');
      expect(fa.sessionTitle(null, 'Smart SRS Review', isSrsReview: true), fa.srsReviewTitle);

      expect(fa.bossName('Bramble Beast'), isNot('Bramble Beast'));
      expect(fa.bossName(null), fa.babelTitan);
      expect(fa.bossTitle('Final Sovereign of the English Tongue'), isNot('Final Sovereign of the English Tongue'));

      expect(fa.categoryLabel('Animals'), isNot('Animals'));
      expect(fa.categoryLabel('Food & Drink'), isNot('Food & Drink'));
      expect(fa.categoryLabel('Unknown Category'), 'Unknown Category');
      expect(fa.posLabel('noun'), isNot('noun'));
      expect(fa.posLabel('adverb'), isNot('adverb'));
    });
  });

  group('GameLayout responsive viewport', () {
    test('landscape 16:9 matches canonical 1280x720', () {
      final layout = GameLayout.fromViewport(const Size(1280, 720));
      expect(layout.isLandscape, isTrue);
      expect(layout.width, closeTo(1280, 0.01));
      expect(layout.height, closeTo(720, 0.01));
    });

    test('portrait phone fills full screen with 720 short side', () {
      final layout = GameLayout.fromViewport(const Size(392, 819));
      expect(layout.isPortrait, isTrue);
      expect(layout.width, closeTo(720, 0.01));
      expect(layout.height, closeTo(720 * (819 / 392), 0.01));
      expect(layout.hudBottomY, lessThan(layout.groundY));
      expect(layout.groundY, lessThan(layout.height));
    });

    test('wide landscape phone keeps 720 short side and expands width', () {
      final layout = GameLayout.fromViewport(const Size(2400, 1080));
      expect(layout.isLandscape, isTrue);
      expect(layout.height, closeTo(720, 0.01));
      expect(layout.width, closeTo(1600, 0.01));
    });

    test('aspect ratio always matches viewport so camera never letterboxes', () {
      for (final size in const [
        Size(392, 819),
        Size(360, 800),
        Size(1080, 2400),
        Size(2400, 1080),
        Size(1440, 900),
      ]) {
        final layout = GameLayout.fromViewport(size);
        expect(layout.width / layout.height, closeTo(size.width / size.height, 0.001));
      }
    });
  });
}
