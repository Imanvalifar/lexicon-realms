import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/domain/entities/companion.dart';
import 'package:lexicon_realms/features/companions/domain/entities/gear_motion.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/wardrobe_sets.g.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/wardrobe_artwork.g.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/gear_painter.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('outfits have five independently localized parts and one setting', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final fa = lookupAppLocalizations(const Locale('fa'));
    final seen = <String>{};
    for (final mode in WorldMode.values) {
      final settings = {
        ...RealmArt.islands.keys,
        for (final scene in SanctuaryArt.forWorld(mode)) scene.id,
      };
      for (final look in wardrobeSets.where((s) => s.world == mode)) {
        expect(settings.remove(look.setting), isTrue, reason: look.key);
        expect(look.names.keys.toSet(), CompanionItemSlot.values.toSet());
        expect(wardrobeName(en, look.key), look.name);
        expect(wardrobeName(fa, look.key), matches(RegExp(r'[آ-ی]')));
        for (final item in look.pieces) {
          expect(seen.add(item.id), isTrue);
          expect(CompanionCatalog.itemById(item.id), item);
          expect(CompanionCatalog.setsByItem[item.id], look);
          expect(wardrobeName(en, item.id), item.name);
          expect(wardrobeName(fa, item.id), matches(RegExp(r'[آ-ی]')));
        }
        for (final hero in CompanionCatalog.companionsFor(mode)) {
          final rig = HeroVisualCatalog.resolveLayers(hero.id, look.equipment);
          for (final id in look.equipment.values) {
            expect(rig.allPaths, contains(HeroVisualCatalog.itemAssetPath(id)));
          }
          expect(rig.accents, isNotEmpty);
          expect(rig.accents.keys.every(rig.allPaths.contains), isTrue);
        }
      }
      expect(settings, isEmpty, reason: "Missing looks for $mode");
    }
    expect(seen.length, wardrobeSets.length * 5);
    expect(
      CompanionCatalog.allItems.map((e) => e.id).toSet(),
      hasLength(72 + seen.length),
    );
  });

  test('distinct geometry, unobstructed eyes and filled hand positions', () {
    final seen = <String>{};
    for (final id in CompanionCatalog.setsByItem.keys) {
      final item = CompanionCatalog.itemById(id)!;
      final raw = File(HeroVisualCatalog.itemAssetPath(id)!).readAsStringSync();
      final geometry = RegExp(r'<(path|ellipse|rect|g) [^>]+')
          .allMatches(raw)
          .map((m) => m[0]!.split(' fill=')[0])
          .join();
      expect(seen.add(geometry), isTrue, reason: 'Duplicate drawing $id');
      final svg = SvgPictureCache.parseString(raw);
      if (item.slot == CompanionItemSlot.headgear) {
        for (final part in svg.paths) {
          final bounds = part.path.getBounds().inflate(part.strokeWidth / 2);
          expect(
            bounds.overlaps(const Rect.fromLTRB(106, 115, 254, 151)),
            isFalse,
            reason: id,
          );
        }
      }
      if (item.slot == CompanionItemSlot.weaponOrToy) {
        final hand = item.worldMode.isChildren
            ? const Rect.fromLTRB(249, 252, 302, 299)
            : const Rect.fromLTRB(250, 263, 277, 288);
        expect(
          svg.paths.any((p) => p.path.getBounds().overlaps(hand)),
          isTrue,
          reason: id,
        );
      }
    }
  });

  test(
    'wrong slot, world and unknown IDs fall back to a complete character',
    () {
      for (final hero in CompanionCatalog.allCompanions) {
        final rig = HeroVisualCatalog.resolveLayers(hero.id, {
          'headgear': 'outfit_hart',
          'outfit': 'kid_toy_diver',
          'weaponOrToy': hero.worldMode.isChildren
              ? 'weapon_hart'
              : 'kid_toy_diver',
          'cloakOrAura': 'not_registered',
        });
        expect(
          rig.allPaths,
          HeroVisualCatalog.resolveLayers(hero.id, const {}).allPaths,
        );
        expect(rig.accents, isEmpty);
      }
    },
  );

  for (final move in GearMove.values) {
    test(
      'the ${move.name} accent moves and leaves the transform intact',
      () async {
        expect(wardrobeAccents.values.any((a) => a.kind == move), isTrue);
        for (final density in [.38, 1.0]) {
          Future<List<int>> render(double t) async {
            final recorder = PictureRecorder();
            final c = Canvas(recorder);
            final depth = c.getSaveCount();
            GearPainter.paint(c, GearAccent(move, 48, 48, 18), t, density);
            expect(c.getSaveCount(), depth);
            final p = recorder.endRecording();
            final image = await p.toImage(96, 96);
            try {
              return (await image.toByteData())!.buffer.asUint8List();
            } finally {
              image.dispose();
              p.dispose();
            }
          }

          final first = await render(.38);
          final last = await render(1.15);
          expect(first.any((v) => v != 0), isTrue);
          expect(first, isNot(equals(last)));
        }
      },
    );
  }
}
