import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/companions/domain/services/wardrobe_sets.g.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/hero_character_painter.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_armory_sheet.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/customize_hero_button.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_sanctuary_scene.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  for (final (world, language) in [
    (WorldMode.adult, 'en'),
    (WorldMode.children, 'fa'),
  ]) {
    testWidgets('Fit, compare, buy and save a look from Home in $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(844, 390);
      addTearDown(tester.view.reset);
      final premium = world.isAdult
          ? SanctuaryBackdrop.skydock
          : SanctuaryBackdrop.snowbell;
      final premiumLook = wardrobeSets.singleWhere(
        (s) => s.setting == premium.id,
      );
      SharedPreferences.setMockInitialValues({
        'app_settings_v1': jsonEncode({
          'sfxEnabled': false,
          'musicEnabled': false,
          'ttsEnabled': false,
          'worldMode': world.name,
          'localeCode': language,
          'hasSelectedWorld': true,
          'hasCompletedPlacement': true,
          'hasCompletedOnboarding': true,
          'userCefrLevel': 'A1',
        }),
        'player_profile_v1': jsonEncode({
          'coins': 2000,
          'ownedShopItemIds': premiumLook.equipment.values.toList(),
          'stageRecords': {
            'wildpaw_isle_1': {'stageId': 'wildpaw_isle_1', 'stars': 1},
          },
        }),
      });
      await sl.reset();
      final database = AppDatabase.memory();
      await initServiceLocator(databaseOverride: database);
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await sl.reset();
        await database.close();
      });
      Future<void> frames([int count = 6]) async {
        for (var i = 0; i < count; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pump();
        expect(finder.hitTestable(), findsOneWidget);
        await tester.tap(finder);
        // Let the application BLoC and its asynchronous storage queue drain.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 35)),
        );
        await frames();
        expect(tester.takeException(), isNull);
      }

      await tester.runAsync(() async {
        await tester.pumpWidget(const LexiconRealmsApp());
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      await frames(12);
      final look = wardrobeSets.firstWhere((s) => s.world == world);
      final customize = find.byType(CustomizeHeroButton);
      final bloc = tester.element(customize).read<ProgressionBloc>();
      final original = bloc.state.profile;
      final hero = original.activeCompanionIdFor(world);
      await tap(customize);
      await tap(find.byKey(const ValueKey(ArmoryTab.looks)));
      final card = find.byKey(ValueKey('look-${look.key}'));
      final alternate = wardrobeSets.singleWhere(
        (s) => s.key == (world.isAdult ? 'rosalie' : 'jubilee'),
      );
      final secondCard = find.byKey(ValueKey('look-${alternate.key}'));
      // The first row offers both styles. Trying the alternate must not buy
      // its pieces or carry any of them into the next fitting.
      expect(tester.getTopLeft(secondCard).dy, tester.getTopLeft(card).dy);
      await tap(secondCard);
      final preview = find.byKey(const Key('live-fitting'));
      Map<String, String> fitting() =>
          tester.widget<CompanionFigure>(preview).equippedItems;
      expect(fitting(), alternate.equipment);
      await tester.binding.handlePopRoute();
      await frames();
      expect(bloc.state.profile, original);
      for (final viewport in const [
        Size(320, 568),
        Size(568, 320),
        Size(390, 844),
        Size(768, 1024),
        Size(1440, 900),
        Size(2560, 720),
        Size(844, 390),
      ]) {
        tester.view.physicalSize = viewport;
        await frames(2);
        expect(tester.takeException(), isNull, reason: '$viewport');
        expect(card, findsOneWidget);
      }
      await tap(card);
      expect(fitting(), look.equipment);
      for (final viewport in const [
        Size(320, 568),
        Size(568, 320),
        Size(390, 844),
        Size(768, 1024),
        Size(1440, 900),
        Size(2560, 720),
        Size(844, 390),
      ]) {
        tester.view.physicalSize = viewport;
        await frames(2);
        expect(tester.takeException(), isNull, reason: '$viewport');
        expect(preview.hitTestable(), findsOneWidget);
        expect(tester.getSize(preview).shortestSide, greaterThan(160));
        expect(
          find.byKey(const Key('apply-scenery')).hitTestable(),
          findsOneWidget,
        );
      }
      final first = look.pieces.first;
      await tap(find.byKey(const Key('compare-one')));
      await tap(find.byKey(ValueKey('pick-${first.id}')));
      expect(fitting(), {
        ...original.equippedItemsFor(hero),
        first.slot.storageKey: first.id,
      });
      await tap(find.byKey(const Key('compare-all')));
      expect(fitting(), look.equipment);
      expect(bloc.state.profile, original);
      expect(find.byKey(const Key('equip-look')), findsNothing);
      await tap(find.byKey(const Key('apply-scenery')));
      expect(bloc.state.profile, original);
      var coins = original.coins;
      for (final item in look.pieces) {
        await tap(find.byKey(ValueKey('pick-${item.id}')));
        await tap(find.byKey(ValueKey('apply-${item.id}')));
        coins -= item.costCoins;
        expect(bloc.state.profile.coins, coins);
        expect(bloc.state.profile.ownedShopItemIds, contains(item.id));
      }
      final last = look.pieces.last;
      await tap(find.byKey(ValueKey('apply-${last.id}')));
      expect(bloc.state.profile.equippedItemsFor(hero), isNot(look.equipment));
      await tap(find.byKey(const Key('equip-look')));
      expect(bloc.state.profile.coins, coins);
      expect(bloc.state.profile.equippedItemsFor(hero), look.equipment);
      await tester.binding.handlePopRoute();
      await frames();

      // Owning the whole costume must never confer its paid Home backdrop.
      final premiumCard = find.byKey(ValueKey('look-${premiumLook.key}'));
      await tester.scrollUntilVisible(
        premiumCard,
        230,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(premiumCard);
      expect(fitting(), premiumLook.equipment);
      final scenery = tester.widget<IconButton>(
        find.byKey(const Key('apply-scenery')),
      );
      expect(scenery.onPressed, isNull);
      expect(
        scenery.tooltip,
        tester.element(preview).l10n.armoryUnlockHomeScene,
      );
      await tap(find.byKey(const Key('equip-look')));
      expect(bloc.state.profile.coins, coins);
      expect(
        bloc.state.profile.ownedShopItemIds,
        isNot(contains(premium.ownershipKey)),
      );
      expect(bloc.state.profile.equippedItemsFor(hero), premiumLook.equipment);
      for (var i = 0; i < 2; i++) {
        await tester.binding.handlePopRoute();
        await frames();
      }
      expect(
        tester
            .widget<HeroSanctuaryScene>(find.byType(HeroSanctuaryScene))
            .backdrop,
        look.setting,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'Motion preference stops idle, gaze and taps without disabling input',
    (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Center(
            child: CompanionFigure.preview(
              companionId: 'knight_aldric',
              level: 1,
              interactive: true,
              equippedItems: wardrobeSets.first.equipment,
              onCharacterTap: (_, _) => taps++,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(CompanionFigure));
      await tester.pump(const Duration(milliseconds: 250));
      final paint = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is HeroCharacterPainter,
        ),
      );
      final painter = paint.painter! as HeroCharacterPainter;
      expect(taps, 1);
      expect(painter.clock!.isRunning, isFalse);
      expect(painter.reaction!.value, 0);
      expect(painter.gaze, Offset.zero);
    },
  );
}
