import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/billing/domain/entities/billing_models.dart';
import 'package:lexicon_realms/features/billing/domain/repositories/billing_repository.dart';
import 'package:lexicon_realms/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:lexicon_realms/features/billing/presentation/pages/store_page.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sibapp_fakes.dart';

void main() {
  const output = String.fromEnvironment('STORE_CAPTURES');
  for (final (language, configured) in [
    ('en', false),
    ('fa', true),
    ('en', true),
  ]) {
    testWidgets('Home to store $language (fixture backend: $configured)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        'app_settings_v1': jsonEncode({
          'sfxEnabled': false,
          'musicEnabled': false,
          'ttsEnabled': false,
          'worldMode': 'adult',
          'localeCode': language,
          'hasSelectedWorld': true,
          'hasCompletedPlacement': true,
          'hasCompletedOnboarding': true,
          'userCefrLevel': 'A1',
        }),
      });
      await sl.reset();
      final db = AppDatabase.memory();
      final fake = TestBilling();
      final boundary = GlobalKey();
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await sl.reset();
        await db.close();
      });
      await tester.runAsync(() async {
        if (output.isNotEmpty) {
          for (final name in [
            'Nunito',
            'Vazirmatn',
            'Fredoka',
            'Literata',
            'NotoSansArabic',
            'MaterialIcons',
            'packages/cupertino_icons/CupertinoIcons',
          ]) {
            final path = switch (name) {
              'MaterialIcons' => 'fonts/MaterialIcons-Regular.otf',
              'NotoSansArabic' => 'assets/fonts/NotoSansArabic-Regular.ttf',
              'packages/cupertino_icons/CupertinoIcons' =>
                'packages/cupertino_icons/assets/CupertinoIcons.ttf',
              _ => 'assets/fonts/$name.ttf',
            };
            final loader = FontLoader(name)..addFont(rootBundle.load(path));
            await loader.load();
          }
        }
        await initServiceLocator(databaseOverride: db);
        if (configured) {
          await sl.unregister<BillingRepository>();
          sl.registerSingleton<BillingRepository>(
            fake.build(),
            dispose: (r) => r.dispose(),
          );
        }
        await tester.pumpWidget(
          RepaintBoundary(key: boundary, child: const LexiconRealmsApp()),
        );
        await Future<void>.delayed(const Duration(milliseconds: 700));
      });
      Future<void> frames([int count = 6]) async {
        for (var i = 0; i < count; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull);
      }

      Future<void> capture(String label) async {
        if (output.isEmpty) return;
        await tester.runAsync(() async {
          final render =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await render.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('$output/$label-$language.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pump();
        await tester.tap(finder);
        await frames();
      }

      await frames(12);
      await tap(find.byIcon(Icons.shopping_bag_outlined));
      final store = find.byType(StorePage);
      expect(store, findsOneWidget);
      final l10n = tester.element(store).l10n;
      expect(l10n.isPersian, language == 'fa');
      expect(find.text(l10n.storeFree), findsOneWidget);
      expect(fake.events, isEmpty);
      if (!configured) {
        expect(
          sl<BillingCubit>().provider,
          const String.fromEnvironment('BILLING_DISTRIBUTION') == 'sibapp'
              ? StoreProvider.sibApp
              : StoreProvider.none,
        );
        expect(find.text(l10n.storeBuy), findsNothing);
        await capture('unconfigured');
        await tap(find.text(l10n.storeRedeemCode));
        expect(find.text(l10n.storeCodeLabel), findsOneWidget);
        return;
      }
      expect(find.text(l10n.storeBazaarNote), findsNothing);
      await capture('catalog');
      await tap(find.text(l10n.storeBuy).first);
      await capture('consent');
      await tap(find.text(l10n.storeCancel));
      expect(fake.events, isEmpty);
      await tap(find.text(l10n.storeBuy).first);
      await tap(find.text(l10n.storeConsentContinue));
      expect(fake.events, contains('open:package_Short'));
      expect(find.text(l10n.storePending), findsOneWidget);
      await capture('pending');
      fake.offline = true;
      await tester.runAsync(() async {
        fake.callbacks.add(null);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await frames();
      expect(find.text(l10n.storeVerifyFailed), findsOneWidget);
      await capture('offline');
      fake.offline = false;
      await tap(find.text(l10n.storeCheck));
      await tap(find.text(l10n.storeDismiss));
      expect(find.text(l10n.storePending), findsNothing);
      tester.view.physicalSize = const Size(320, 568);
      await frames();
      tester.view.physicalSize = const Size(844, 390);
      await frames();
      expect(fake.coins, 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
