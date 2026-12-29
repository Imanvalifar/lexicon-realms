import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/companion_figure.dart';
import 'package:lexicon_realms/features/home/domain/entities/sanctuary_backdrop.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/backdrop_picker.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/customize_hero_button.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_bonus_rack.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_sanctuary_scene.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/themed_bottom_nav_bar.dart';
import 'package:lexicon_realms/features/profile/presentation/widgets/profile_sheet.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'legacy saves, independent Home settings and unknown IDs round-trip',
    () {
      final defaults = AppSettings.fromJson({});
      expect(defaults.backdropFor(WorldMode.adult), 'terrace');
      expect(defaults.backdropFor(WorldMode.children), 'buttonberry');
      final custom = defaults.copyWith(
        adultBackdrop: SanctuaryArt.followJourney,
        childBackdrop: 'future',
      );
      final back = AppSettings.fromJson(custom.toJson());
      expect(back, custom);
      expect(
        back.copyWith(childBackdrop: 'firefly').adultBackdrop,
        SanctuaryArt.followJourney,
      );
    },
  );
  for (final (mode, language) in [('adult', 'en'), ('children', 'fa')]) {
    testWidgets('Home keeps the whole hero and actions in reach in $language', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(844, 390);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'app_settings_v1': jsonEncode({
          'sfxEnabled': false,
          'musicEnabled': false,
          'ttsEnabled': false,
          'worldMode': mode,
          'localeCode': language,
          'adultBackdrop': 'feast_harbor',
          'childBackdrop': 'feast_harbor',
          'hasSelectedWorld': true,
          'hasCompletedPlacement': true,
          'hasCompletedOnboarding': true,
          'userCefrLevel': 'A1',
        }),
        'player_profile_v1': jsonEncode({'coins': 2000}),
      });
      await sl.reset();
      final database = AppDatabase.memory();
      await initServiceLocator(databaseOverride: database);
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await sl.reset();
        await database.close();
      });
      await tester.runAsync(() async {
        await tester.pumpWidget(const LexiconRealmsApp());
        await Future<void>.delayed(const Duration(milliseconds: 900));
      });
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      for (final viewport in const [
        Size(844, 390),
        Size(568, 320),
        Size(740, 360),
        Size(932, 430),
        Size(320, 568),
        Size(390, 844),
        Size(768, 1024),
        Size(1024, 768),
        Size(1366, 768),
        Size(1920, 1080),
        Size(2560, 720),
        Size(3440, 1440),
        Size(5120, 1440),
      ]) {
        tester.view.physicalSize = viewport;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: '$viewport');
        final hero = find.byKey(const ValueKey('active_home_hero'));
        final cta = find.byType(JuicyButton);
        final gear = find.byType(CustomizeHeroButton);
        final bar = tester.getRect(find.byType(ThemedBottomNavBar));
        for (final element in [hero, cta, gear, find.byType(HeroBonusRack)]) {
          final rect = tester.getRect(element);
          expect(
            rect.top,
            greaterThanOrEqualTo(0),
            reason: '$viewport $element',
          );
          expect(
            rect.bottom,
            lessThanOrEqualTo(bar.top + .1),
            reason: '$viewport $element',
          );
          expect(rect.left, greaterThanOrEqualTo(-.1));
          expect(rect.right, lessThanOrEqualTo(viewport.width + .1));
        }
        for (final element in [hero, cta, gear]) {
          expect(
            element.hitTestable(),
            findsOneWidget,
            reason: '$viewport $element',
          );
          expect(
            tester.getSize(element).shortestSide,
            greaterThanOrEqualTo(44),
          );
        }
        expect(tester.getRect(hero).overlaps(tester.getRect(cta)), isFalse);
      }
      // Simulate a notch and system gesture area with large text. Keep
      // motion off while checking that input, speech and upgrades still work.
      tester.platformDispatcher.textScaleFactorTestValue = 1.65;
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final upgrade = find.byTooltip(
        language == 'en' ? 'Upgrade · 80' : 'ارتقا · 80',
      );
      final hero = find.byKey(const ValueKey('active_home_hero'));
      for (final (size, padding) in const [
        (Size(320, 568), FakeViewPadding(top: 38, bottom: 24)),
        (Size(390, 844), FakeViewPadding(top: 47, bottom: 34)),
        (Size(568, 320), FakeViewPadding(left: 44, right: 39, bottom: 21)),
        (Size(844, 390), FakeViewPadding(left: 44, right: 39, bottom: 21)),
      ]) {
        tester.view.physicalSize = size;
        tester.view.viewPadding = padding;
        tester.view.padding = padding;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final actor = tester.widget<CompanionFigure>(hero);
        expect(actor.showPedestal, isFalse);
        expect(actor.contact, isNotNull);
        for (final target in [
          hero,
          upgrade,
          find.byType(JuicyButton),
          find.byType(CustomizeHeroButton),
          find.byType(ProfileAvatarButton),
          find.byIcon(Icons.landscape_rounded),
          find.byIcon(Icons.settings_rounded),
          find.byIcon(Icons.shopping_bag_outlined),
        ]) {
          expect(target.hitTestable(), findsOneWidget, reason: '$target $size');
          final bounds = tester.getRect(target.hitTestable());
          expect(bounds.top, greaterThanOrEqualTo(padding.top));
          expect(bounds.left, greaterThanOrEqualTo(padding.left));
          expect(bounds.right, lessThanOrEqualTo(size.width - padding.right));
          expect(
            bounds.bottom,
            lessThanOrEqualTo(
              tester.getTopLeft(find.byType(ThemedBottomNavBar)).dy,
            ),
          );
        }
        expect(tester.takeException(), isNull, reason: '$size');
      }
      final standing = tester.getRect(hero);
      await tester.tap(hero);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
      final progression = tester.element(hero).read<ProgressionBloc>();
      final balance = progression.state.profile.coins;
      await tester.tap(upgrade);
      await tester.pump();
      if (progression.state.profile.coins == balance) {
        await tester.runAsync(
          () => progression.stream
              .firstWhere((s) => s.profile.coins != balance)
              .timeout(const Duration(seconds: 8)),
        );
      }
      expect(progression.state.profile.coins, balance - 80);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.widget<CompanionFigure>(hero).level, 2);
      expect(tester.getRect(hero), standing);
      expect(tester.takeException(), isNull);
      tester.view.resetPadding();
      tester.view.resetViewPadding();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.pump();
      await tester.tap(find.byIcon(Icons.landscape_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(BackdropPicker), findsOneWidget);
      final current = mode == 'adult' ? 'terrace' : 'buttonberry';
      expect(
        tester
            .widget<HeroSanctuaryScene>(find.byType(HeroSanctuaryScene))
            .backdrop,
        current,
      );
      final lockedIsland = find.byKey(const ValueKey('backdrop_wildpaw_isle'));
      expect(
        tester
            .widget<InkWell>(
              find.descendant(of: lockedIsland, matching: find.byType(InkWell)),
            )
            .onTap,
        isNull,
      );
      final premium = mode == 'adult'
          ? SanctuaryBackdrop.skydock
          : SanctuaryBackdrop.snowbell;
      final paidTile = find.byKey(ValueKey('backdrop_${premium.id}'));
      final beforePurchase = progression.state.profile.coins;
      await tester.tap(paidTile);
      await tester.pump();
      if (progression.state.profile.coins == beforePurchase) {
        await tester.runAsync(
          () => progression.stream
              .firstWhere((s) => s.profile.coins != beforePurchase)
              .timeout(const Duration(seconds: 8)),
        );
      }
      await tester.pump();
      expect(
        progression.state.profile.coins,
        beforePurchase - premium.costCoins,
      );
      expect(find.byType(BackdropPicker), findsOneWidget);
      final next = mode == 'adult' ? 'saffron' : 'firefly';
      await tester.tap(find.byKey(ValueKey('backdrop_$next')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester
            .widget<HeroSanctuaryScene>(find.byType(HeroSanctuaryScene))
            .backdrop,
        next,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
