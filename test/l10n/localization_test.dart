import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/games/shared/game_layout.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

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

      expect(en.modeLabel(GameMode.prismPutt), 'Prism Putt');
      expect(fa.modeLabel(GameMode.prismPutt), 'گلف منشوری');
      expect(en.modeLabel(GameMode.orchardRush), 'Orchard Rush');
      expect(fa.modeLabel(GameMode.orchardRush), 'باغ واژه‌ها');
      expect(en.modeInstruction(GameMode.runeBridge), contains('trace words'));
      expect(fa.modeInstruction(GameMode.runeBridge), contains('واژه‌ها را به ترتیب'));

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

    test('map, stage, boss, category and POS names are localized', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final fa = lookupAppLocalizations(const Locale('fa'));

      expect(en.mapName('wildpaw_isle'), 'Wildpaw Isle');
      expect(fa.mapName('wildpaw_isle'), isNot('Wildpaw Isle'));
      expect(fa.mapName('feast_harbor'), isNot('Feast Harbor'));
      expect(fa.mapName('astral_observatory'), isNot('Astral Observatory'));
      expect(fa.mapSubtitle('wildpaw_isle'), isNot('Track the creatures of the tangled jungle'));
      expect(en.mapSubtitle('unknown', fallback: 'Fallback'), 'Fallback');

      // Every campaign stage id resolves to a non-English Persian title.
      const mapIds = [
        'wildpaw_isle',
        'feast_harbor',
        'emerald_wilds',
        'prism_reef',
        'hearthstone_village',
        'tailors_cove',
        'cobble_cottage_isle',
        'wayfarers_archipelago',
        'clockwork_quay',
        'apothecary_atoll',
        'artisans_dockyard',
        'scholars_spire',
        'merchant_guild_isle',
        'parley_point',
        'summit_of_trials',
        'crown_of_honor',
        'isle_of_riddles',
        'astral_observatory',
        'frostbound_fjord',
        'hourglass_sands',
        'wyrmfire_forge',
        'celestial_archive',
        'stormglass_reach',
        'lantern_opera',
        'amber_basin',
        'jade_highlands',
        'moonfen_crossing',
        'kitewind_bluffs',
      ];
      final stageIds = [
        for (final mapId in mapIds) for (var i = 1; i <= 10; i++) '${mapId}_$i',
      ];
      for (final id in stageIds) {
        final title = fa.stageTitle(id);
        expect(title, isNotEmpty, reason: id);
        expect(title, isNot(en.stageTitle(id)), reason: id);
      }
      expect(fa.stageTitle('unknown_stage', fallback: 'Fallback'), 'Fallback');
      expect(fa.sessionTitle(null, 'Smart SRS Review', isSrsReview: true), fa.srsReviewTitle);

      expect(fa.bossName('Grumbleclaw'), isNot('Grumbleclaw'));
      expect(fa.bossName('Astral Archon'), isNot('Astral Archon'));
      for (final name in [
        'Vesper Gale',
        'Miranel',
        'Clover',
        'Peaches',
        'Talas',
        'Meilin',
        'Pip',
        'Boba',
        'Ripple',
        'Tufty',
        'Neyra',
        'Avel',
      ]) {
        expect(fa.bossName(name), isNot(name));
      }
      for (final name in [
        'Keeper of the Stormglass',
        'Maestro of the Twin Masks',
        'Curator of Lost Ages',
        'Keeper of the Spring Harvest',
        'Ferrywoman of Songs',
        'Master of Tailwinds',
      ]) {
        expect(fa.bossTitle(name), isNot(name));
      }
      expect(fa.bossName(null), fa.babelTitan);
      expect(fa.bossTitle('Keeper of the Cosmic Observatory'), isNot('Keeper of the Cosmic Observatory'));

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
