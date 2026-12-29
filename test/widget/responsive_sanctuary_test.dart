import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/backdrop_picker.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/customize_hero_button.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_bonus_rack.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/hero_sanctuary_scene.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/themed_bottom_nav_bar.dart';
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
      tester.view.physicalSize = const Size(844, 390);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.landscape_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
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
