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
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/gear_painter.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/hero_character_painter.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

const _formal = {
  'consul': 'merchant_guild_isle',
  'overture': 'parley_point',
  'atelier': 'artisans_dockyard',
  'dean': 'scholars_spire',
  'gazette': 'clockwork_quay',
};

// Alternate outfits reuse an existing fitting-room scene. Each world must
// still have exactly one original outfit for every reachable setting.
const _alternates = {
  WorldMode.adult: {
    ..._formal,
    'rosalie': 'apothecary_atoll',
    'cinnamon': 'cobble_cottage_isle',
    'lagoon': 'prism_reef',
    'marigold': 'wildpaw_isle',
    'nocturne': 'lantern_opera',
    'lunaria': 'emerald_wilds',
  },
  WorldMode.children: {
    'prefect': 'scholars_spire',
    'grad': 'crown_of_honor',
    'choir': 'parley_point',
    'jubilee': 'buttonberry',
    'biscuit': 'hearthstone_village',
    'minnow': 'prism_reef',
    'violet': 'firefly',
    'jellybean': 'kitewind_bluffs',
    'cygnet': 'lantern_opera',
  },
};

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
      final alternates = {..._alternates[mode]!};
      expect(settings, containsAll(alternates.values));
      final keys = <String>{};
      for (final look in wardrobeSets.where((s) => s.world == mode)) {
        expect(keys.add(look.key), isTrue, reason: look.key);
        final alternate = alternates.remove(look.key);
        if (alternate != null) {
          expect(look.setting, alternate, reason: look.key);
        } else {
          expect(settings.remove(look.setting), isTrue, reason: look.key);
        }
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
      expect(alternates, isEmpty, reason: 'Missing alternate looks for $mode');
    }
    expect(seen.length, wardrobeSets.length * 5);
    expect(
      CompanionCatalog.allItems.map((e) => e.id).toSet(),
      hasLength(72 + seen.length),
    );
  });

  test('handheld poses and hair layers follow the individual pieces', () {
    const hero = 'weaver_nima';
    final plain = HeroVisualCatalog.resolveLayers(hero, const {});
    for (final key in _alternates[WorldMode.adult]!.keys) {
      final look = wardrobeSets.singleWhere((s) => s.key == key);
      final props = {...look.equipment};
      final hat = props.remove(CompanionItemSlot.headgear.storageKey);
      final inHand = HeroVisualCatalog.resolveLayers(hero, props);
      expect(inHand.steadyGrip, isTrue, reason: key);
      expect(
        inHand.headPath,
        _formal.containsKey(key)
            ? endsWith('head_formal_nima.svg')
            : plain.headPath,
      );
      final dressed = HeroVisualCatalog.resolveLayers(hero, {
        CompanionItemSlot.headgear.storageKey: hat!,
      });
      expect(dressed.steadyGrip, isFalse);
      expect(dressed.weaponPath, plain.weaponPath);
      expect(dressed.eyesPath, plain.eyesPath);
      expect(dressed.headPath, endsWith('head_nima_curls.svg'));
      expect(dressed.hatPath, HeroVisualCatalog.itemAssetPath(hat));
    }
  });

  test(
    'only the tailored body changes the portrait, preserving eyes and hats',
    () {
      final portraits = <String>{};
      expect(tailoredOutfits, {for (final key in _formal.keys) 'outfit_$key'});
      for (final hero in CompanionCatalog.companionsFor(WorldMode.adult)) {
        final base = HeroVisualCatalog.resolveLayers(hero.id, const {});
        final formal = HeroVisualCatalog.resolveLayers(hero.id, const {
          'outfit': 'outfit_consul',
        });
        expect(formal.headPath, isNot(base.headPath));
        expect(portraits.add(formal.headPath), isTrue);
        for (final key in _formal.keys) {
          final look = wardrobeSets.singleWhere((s) => s.key == key);
          final outfit = HeroVisualCatalog.resolveLayers(
            hero.id,
            look.equipment,
          );
          expect(outfit.headPath, formal.headPath);
          expect(outfit.eyesPath, base.eyesPath);
          expect(outfit.enableBlink, isTrue);
          final accessories = {...look.equipment}..remove('outfit');
          final without = HeroVisualCatalog.resolveLayers(hero.id, accessories);
          expect(without.headPath, isNot(formal.headPath));
          expect(without.hatPath, outfit.hatPath);
          expect(without.bodyPath, base.bodyPath);
          expect(without.eyesPath, base.eyesPath);
        }
      }
      expect(portraits, hasLength(8));
    },
  );

  test('right-hand grips remain in front of gloves and paws during a cast', () async {
    const cases = {'prefect', 'grad', 'choir', 'rosalie', 'hart'};
    final looks = [
      HeroVisualCatalog.resolveLayers('knight_lyra', const {}),
      for (final look in wardrobeSets.where(
        (look) => _formal.containsKey(look.key) || cases.contains(look.key),
      ))
        HeroVisualCatalog.resolveLayers(
          look.world.isAdult ? 'knight_lyra' : 'animal_fox',
          look.equipment,
        ),
    ];
    for (final rig in looks) {
      final tool = rig.weaponPath ?? rig.toyPath!;
      final parts = {
        for (final path in rig.allPaths)
          path: SvgPictureCache.parseString(File(path).readAsStringSync()),
      };
      for (final casting in [false, true]) {
        // Sample the palm on the 360 × 460 rig. At mid-cast the entire
        // figure rises ten units, with a small extra bob for toys.
        final grip = rig.isAnimal
            ? const Offset(282, 280)
            : const Offset(264, 276);
        Future<List<int>> sample(Map<String, ParsedSvg> layers) async {
          final recorder = PictureRecorder();
          final canvas = Canvas(recorder)
            ..translate(12 - grip.dx, 12 - grip.dy + (casting ? 10 : 0));
          HeroCharacterPainter(
            layer: rig,
            parts: layers,
            timeSec: casting ? .63 : 0,
            level: 1,
            reactionProgress: casting ? .5 : 0,
            reactionKind: HeroReaction.cast,
            primaryColor: const Color(0xff556677),
            secondaryColor: const Color(0xffccddff),
          ).paint(canvas, const Size(360, 460));
          final picture = recorder.endRecording();
          final image = await picture.toImage(24, 24);
          try {
            return (await image.toByteData())!.buffer.asUint8List();
          } finally {
            image.dispose();
            picture.dispose();
          }
        }

        final isolated = await sample({tool: parts[tool]!});
        final dressed = await sample(parts);
        // Compare only solid ink, since antialiased edges blend with the glove.
        var visible = 0;
        for (var i = 0; i < isolated.length; i += 4) {
          if (isolated[i + 3] != 255) continue;
          if (dressed[i] == isolated[i] &&
              dressed[i + 1] == isolated[i + 1] &&
              dressed[i + 2] == isolated[i + 2]) {
            visible++;
          }
        }
        expect(visible, greaterThan(100), reason: '$tool, casting=$casting');
      }
    }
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
