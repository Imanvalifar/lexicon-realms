import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_rank_card.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_sanctuary_scene.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/word_of_day_card.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'Hero changes from Settings without altering the Home scenery, XP or gear',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settingsJson = jsonEncode({
        'sfxEnabled': false,
        'musicEnabled': false,
        'ttsEnabled': false,
        'persianHintsEnabled': false,
        'localeCode': 'en',
        'worldMode': 'adult',
        'hasSelectedWorld': true,
        'hasCompletedPlacement': true,
        'userCefrLevel': 'A1',
      });
      SharedPreferences.setMockInitialValues({
        'app_settings_v1': settingsJson,
        'player_profile_v1': jsonEncode({'coins': 2000}),
      });

      await tester.runAsync(() => sl.reset());
      final db = AppDatabase.memory();
      addTearDown(db.close);
      await initServiceLocator(databaseOverride: db);

      Future<void> pumpFrames(int n) async {
        for (var i = 0; i < n; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await tester.runAsync(() async {
        await tester.pumpWidget(const LexiconRealmsApp());
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await pumpFrames(12);

      // The next quest is asynchronous, especially on busy build hosts.
      final curriculum = tester
          .element(find.byType(HeroSanctuaryScene))
          .read<CurriculumCubit>();
      if (curriculum.state.status == CurriculumStatus.loading) {
        await tester.runAsync(
          () => curriculum.stream
              .firstWhere((s) => s.status != CurriculumStatus.loading)
              .timeout(const Duration(seconds: 20)),
        );
        await pumpFrames(2);
      }
      expect(curriculum.state.status, CurriculumStatus.ready);

      // App boots in English; Home has NO character/gender switcher avatars.
      // The hero nameplate shows the player's own name, never a fixed hero name.
      expect(find.text('Explorer'), findsOneWidget);
      expect(find.text('Sir Aldric'), findsNothing);
      expect(find.text('Continue Adventure'), findsOneWidget);
      expect(find.byType(HeroBustAvatar), findsNothing);
      expect(find.byType(HeroRankCard), findsNothing);
      expect(find.byType(WordOfDayCard), findsNothing);

      // Background colors snapshot before any gender change.
      final sceneBefore = tester.widget<HeroSanctuaryScene>(
        find.byType(HeroSanctuaryScene),
      );
      final bgAccentBefore = sceneBefore.accentColor;
      final bgSecondaryBefore = sceneBefore.secondaryColor;

      // Starter look is torn rags, rusty weapon and no hat/offhand/cape.
      final startLayer = HeroVisualCatalog.resolveLayers(
        'knight_aldric',
        const {},
      );
      expect(startLayer.bodyPath, endsWith('outfit_rags_knight.svg'));
      expect(startLayer.weaponPath, endsWith('weapon_rusty_sword.svg'));
      expect(startLayer.hatPath, isNull);
      expect(startLayer.offhandPath, isNull);
      expect(startLayer.backPath, isNull);

      // Tap hero -> speech bubble appears and first-time hint disappears.
      expect(find.text('Tap your hero to talk'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('active_home_hero')));
      await pumpFrames(5);
      expect(find.text('Tap your hero to talk'), findsNothing);
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);

      final context = tester.element(find.text('Explorer'));
      final bloc = context.read<ProgressionBloc>();

      // Level, XP & coin badges sit to the LEFT of the hero in one vertical column.
      final heroCenter = tester.getCenter(
        find.byKey(const ValueKey('active_home_hero')),
      );
      expect(find.text('Lv.1'), findsOneWidget);
      expect(find.text('Lv.1 · Squire'), findsNothing);
      final bonusBadges = find.text('+5%');
      expect(bonusBadges, findsNWidgets(2));
      final levelPos = tester.getCenter(find.text('Lv.1'));
      final xpPos = tester.getCenter(bonusBadges.at(0));
      final coinPos = tester.getCenter(bonusBadges.at(1));
      for (final pos in [levelPos, xpPos, coinPos]) {
        expect(pos.dx, lessThan(heroCenter.dx));
        expect(pos.dx, closeTo(levelPos.dx, 0.5));
      }
      expect(levelPos.dy, lessThan(xpPos.dy));
      expect(xpPos.dy, lessThan(coinPos.dy));
      expect((levelPos.dy + coinPos.dy) / 2, closeTo(heroCenter.dy, 100));

      // "NEXT QUEST" is gone from above the button; it is now its subtitle.
      expect(find.textContaining('NEXT QUEST'), findsNothing);
      final continueButton = tester.widget<JuicyButton>(
        find.widgetWithText(JuicyButton, 'Continue Adventure'),
      );
      expect(continueButton.subtitle, isNotNull);
      expect(continueButton.subtitle, contains(' · '));

      // Renaming the player immediately renames the character on Home.
      bloc.add(const PlayerNameChanged('Aria'));
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await pumpFrames(6);
      expect(find.text('Aria'), findsOneWidget);
      expect(find.text('Explorer'), findsNothing);

      // Gender is chosen in Profile below the name — never on Home.
      await tester.tap(find.byTooltip('Profile'));
      await pumpFrames(10);
      expect(find.text('Active Hero'), findsOneWidget);
      final nameFieldCenter = tester.getCenter(find.byType(TextField));
      final genderCenter = tester.getCenter(find.text('Active Hero'));
      expect(genderCenter.dy, greaterThan(nameFieldCenter.dy));

      final coinsBefore = bloc.state.profile.coins;
      await tester.tap(find.text('Lady Lyra'));
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await pumpFrames(6);
      expect(bloc.state.profile.activeAdultCompanionId, 'knight_lyra');
      expect(bloc.state.profile.coins, coinsBefore);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 350)),
      );
      await pumpFrames(12);
      expect(find.text('Active Hero'), findsNothing);
      // Switching gender keeps the player's name on the character.
      expect(find.text('Aria'), findsOneWidget);
      expect(find.text('Lady Lyra'), findsNothing);
      expect(find.byType(HeroBustAvatar), findsNothing);

      // Background colors unchanged after gender change.
      var scene = tester.widget<HeroSanctuaryScene>(
        find.byType(HeroSanctuaryScene),
      );
      expect(scene.accentColor, bgAccentBefore);
      expect(scene.secondaryColor, bgSecondaryBefore);

      // Buy armor outfit and crown on the avatar.
      await tester.runAsync(() async {
        bloc.add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'knight_lyra',
            itemId: 'outfit_dawn_regalia',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 150));
        bloc.add(
          const ShopItemPurchasedOrEquipped(
            companionId: 'knight_lyra',
            itemId: 'head_royal_crown',
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await pumpFrames(10);

      final equipped = bloc.state.profile.equippedItemsFor('knight_lyra');
      expect(
        equipped[CompanionItemSlot.outfit.storageKey],
        'outfit_dawn_regalia',
      );
      expect(
        equipped[CompanionItemSlot.headgear.storageKey],
        'head_royal_crown',
      );
      final figureWidget = tester.widget<CompanionFigure>(
        find.byKey(const ValueKey('active_home_hero')),
      );
      expect(figureWidget.equippedItems, equipped);
      final gearedLayer = HeroVisualCatalog.resolveLayers(
        'knight_lyra',
        equipped,
      );
      expect(gearedLayer.bodyPath, isNot(contains('rags')));

      // Snapshot progression and bonuses to verify gender-only changes.
      final snapshotLevel = bloc.state.profile.level;
      final snapshotCompanionLevel = bloc.state.profile.companionLevel(
        'knight_lyra',
      );
      final snapshotXpBonus = bloc.state.profile.totalXpBonusPercent(
        WorldMode.adult,
      );
      final snapshotCoinBonus = bloc.state.profile.totalCoinBonusPercent(
        WorldMode.adult,
      );

      // Armory exposes all six categories with item purchases.
      await tester.tap(find.byTooltip('Customize Hero'));
      await pumpFrames(12);
      for (final label in [
        'Heroes',
        'Handhelds',
        'Outfits',
        'Headgear',
        'Accessories',
        'Cloaks',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);

      // Hero switches in Profile preserve XP, bonuses, equipment and background.
      await tester.tap(find.byTooltip('Close'));
      await pumpFrames(12);
      await tester.tap(find.byTooltip('Profile'));
      await pumpFrames(10);

      await tester.tap(find.text('Sir Aldric'));
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 180)),
      );
      await pumpFrames(6);
      expect(bloc.state.profile.activeAdultCompanionId, 'knight_aldric');
      expect(bloc.state.profile.level, snapshotLevel);
      expect(
        bloc.state.profile.companionLevel('knight_aldric'),
        snapshotCompanionLevel,
      );
      expect(
        bloc.state.profile.totalXpBonusPercent(WorldMode.adult),
        snapshotXpBonus,
      );
      expect(
        bloc.state.profile.totalCoinBonusPercent(WorldMode.adult),
        snapshotCoinBonus,
      );
      expect(bloc.state.profile.equippedItemsFor('knight_aldric'), equipped);
      expect(
        HeroVisualCatalog.resolveLayers(
          'knight_aldric',
          bloc.state.profile.equippedItemsFor('knight_aldric'),
        ).bodyPath,
        gearedLayer.bodyPath,
      );

      await tester.tap(find.text('Lady Lyra'));
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 180)),
      );
      await pumpFrames(6);
      expect(bloc.state.profile.activeAdultCompanionId, 'knight_lyra');
      expect(bloc.state.profile.level, snapshotLevel);
      expect(
        bloc.state.profile.companionLevel('knight_lyra'),
        snapshotCompanionLevel,
      );
      expect(
        bloc.state.profile.totalXpBonusPercent(WorldMode.adult),
        snapshotXpBonus,
      );
      expect(
        bloc.state.profile.totalCoinBonusPercent(WorldMode.adult),
        snapshotCoinBonus,
      );

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.runAsync(
        () async => Future<void>.delayed(const Duration(milliseconds: 350)),
      );
      await pumpFrames(12);
      scene = tester.widget<HeroSanctuaryScene>(
        find.byType(HeroSanctuaryScene),
      );
      expect(scene.accentColor, bgAccentBefore);
      expect(scene.secondaryColor, bgSecondaryBefore);
      expect(find.byType(HeroBustAvatar), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() => sl.reset());
    },
  );

  testWidgets(
    'Children world also has no Home character switcher and resolves legacy IDs',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final settingsJson = jsonEncode({
        'sfxEnabled': false,
        'musicEnabled': false,
        'ttsEnabled': false,
        'persianHintsEnabled': false,
        'localeCode': 'en',
        'worldMode': 'children',
        'hasSelectedWorld': true,
        'hasCompletedPlacement': true,
        'userCefrLevel': 'A1',
      });
      SharedPreferences.setMockInitialValues({
        'app_settings_v1': settingsJson,
        'player_profile_v1': jsonEncode({
          'activeAdultCompanionId': 'animal_bear',
        }),
      });

      await tester.runAsync(() => sl.reset());
      final db = AppDatabase.memory();
      addTearDown(db.close);
      await initServiceLocator(databaseOverride: db);

      await tester.runAsync(() async {
        await tester.pumpWidget(const LexiconRealmsApp());
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(find.text('Explorer'), findsOneWidget);
      expect(find.text('Continue Adventure'), findsOneWidget);
      expect(find.byType(HeroBustAvatar), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byTooltip('Open Play Box'));
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Play Box'), findsOneWidget);
      expect(find.text('Weapons'), findsNothing);
      expect(find.text('Shields'), findsNothing);
      expect(find.text('Handhelds'), findsNothing);
      expect(find.text('Accessories'), findsNothing);
      for (final label in [
        'Buddies',
        'Toys',
        'Outfits',
        'Hats',
        'Treasures',
        'Wings',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(() => sl.reset());
    },
  );
}
