import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/app.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_card.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_lesson.dart';
import 'package:lexicon_realms/features/vocabulary/data/database/app_database.dart';
import 'package:lexicon_realms/features/vocabulary/data/datasources/local_vocabulary_data_source.dart';
import 'package:lexicon_realms/features/vocabulary/domain/entities/vocabulary_models.dart'
    as vocab;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const captureDir = String.fromEnvironment('GUIDE_CAPTURES');

class GuideDriver {
  GuideDriver(this.tester, this.kids, {String? language, this.size})
    : language = language ?? (kids ? 'fa' : 'en');
  final String language;
  final Size? size;
  final WidgetTester tester;
  final bool kids;
  final boundary = GlobalKey();
  late final AppDatabase db;
  Finder get home => find.byKey(const Key('active_home_hero'));
  BuildContext get context => tester.element(home);
  Finder key(String value) => find.byKey(ValueKey(value));
  Future<void> start({Future<void> Function()? configure}) async {
    if (captureDir.isNotEmpty) {
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = shadows);
    }
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize =
        size ?? (kids ? const Size(844, 390) : const Size(390, 844));
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'app_settings_v1': jsonEncode({
        'sfxEnabled': false,
        'musicEnabled': false,
        'ttsEnabled': false,
        'darkMode': !kids,
        'worldMode': kids ? 'children' : 'adult',
        'localeCode': language,
        'hasSelectedWorld': true,
        'hasCompletedPlacement': true,
        'hasCompletedOnboarding': true,
        'userCefrLevel': 'A1',
      }),
    });
    await tester.runAsync(() async {
      await sl.reset();
      for (final (family, path) in [
        ('Nunito', 'assets/fonts/Nunito.ttf'),
        ('Literata', 'assets/fonts/Literata.ttf'),
        ('Vazirmatn', 'assets/fonts/Vazirmatn.ttf'),
        ('NotoSansArabic', 'assets/fonts/NotoSansArabic-Regular.ttf'),
        ('Fredoka', 'assets/fonts/Fredoka.ttf'),
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      ]) {
        final loader = FontLoader(family)..addFont(rootBundle.load(path));
        await loader.load();
      }
      db = AppDatabase.memory();
      // Supply real offline questions for the transition into scored play.
      final local = LocalVocabularyDataSource(db);
      final words = jsonDecode(
        File('assets/data/vocabulary.json').readAsStringSync(),
      ) as List;
      for (final w in words.take(40)) {
        final id = w['id'] as String;
        await local.cacheEntry(
          vocab.VocabularyEntry(
            id: id,
            dictionaryId: id,
            english: w['word'],
            level: w['level'],
            primaryCategory: w['category'],
            senses: [
              vocab.WordSense(
                id: '$id:s1',
                wordId: id,
                partOfSpeech: w['pos'],
                senseOrder: 1,
                definitionEn: w['definitionEn'],
                translationFa: w['translationFa'],
                exampleEn: w['exampleEn'],
              ),
            ],
          ),
        );
      }
      await initServiceLocator(databaseOverride: db);
      await configure?.call();
      await tester.pumpWidget(
        RepaintBoundary(key: boundary, child: const LexiconRealmsApp()),
      );
      await Future<void>.delayed(const Duration(milliseconds: 900));
    });
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await drain(sl.reset());
      await tester.runAsync(db.close);
    });
    await frames(12);
    expect(home, findsOneWidget);
  }

  // The player and Drift schedule callbacks on both the real engine and
  // the test clock. Drain both before closing the in-memory database.
  Future<void> drain(Future<void> task) async {
    var finished = false;
    final result = task.whenComplete(() => finished = true);
    for (int retry = 0; retry < 15 && !finished; retry++) {
      await settle(20);
    }
    expect(finished, isTrue);
    await result;
  }

  Future<void> frames([int count = 6]) async {
    for (int i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
  }

  Future<void> settle([int ms = 90]) async {
    await frames(2);
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: ms)),
    );
    await frames();
  }

  Future<void> tap(Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    expect(f.hitTestable(), findsOneWidget);
    await tester.tap(f);
    await settle(30);
  }

  Future<void> shot(String name, {String? locale}) async {
    if (captureDir.isNotEmpty) await settle(275);
    final card = find.byType(GuideCard);
    if (card.evaluate().isNotEmpty) {
      final layout = find.ancestor(
        of: card,
        matching: find.byWidgetPredicate(
          (w) => w is CustomSingleChildLayout && w.delegate is GuidePosition,
        ),
      );
      final position =
          tester.widget<CustomSingleChildLayout>(layout).delegate
              as GuidePosition;
      final target = position.target;
      if (const {
        'scenery',
        'account',
        'profile',
        'atlas',
        'review',
        'trophies',
        'voices',
      }.contains(name)) {
        expect(target, isNotNull, reason: 'Missing spotlight in $name');
      }
      if (target != null) {
        expect(
          tester.getRect(card).overlaps(target.inflate(6)),
          isFalse,
          reason: 'Covered spotlight in $name',
        );
      }
    }
    if (captureDir.isEmpty) return;
    final box =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final img = await box.toImage(pixelRatio: 1);
      final out = Directory(
        '$captureDir/${kids ? 'children' : 'adult'}-${locale ?? language}',
      )..createSync(recursive: true);
      File('${out.path}/$name.png').writeAsBytesSync(
        (await img.toByteData(format: ui.ImageByteFormat.png))!.buffer
            .asUint8List(),
      );
      img.dispose();
    });
  }
}
