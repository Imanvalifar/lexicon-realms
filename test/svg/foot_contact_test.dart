import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/services/svg_picture_cache.dart';
import 'package:lexicon_realms/features/companions/domain/services/companion_catalog.dart';
import 'package:lexicon_realms/features/companions/domain/services/wardrobe_sets.g.dart';
import 'package:lexicon_realms/features/companions/presentation/catalog/hero_visual_catalog.dart';
import 'package:lexicon_realms/features/companions/presentation/models/hero_reaction.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/foot_contact.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/hero_character_painter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const width = 207, height = 230;
  const size = Size(207, 230);
  final cache = <String, ParsedSvg>{};
  Future<Uint8List> render(
    HeroLayerSpec rig, {
    HeroReaction? tap,
    bool loading = false,
  }) async {
    final recorder = PictureRecorder();
    HeroCharacterPainter(
      layer: rig,
      parts: {
        for (final path in rig.allPaths)
          if (!loading || path != rig.bodyPath)
            path: cache.putIfAbsent(
              path,
              () => SvgPictureCache.parseString(File(path).readAsStringSync()),
            ),
      },
      level: 10,
      timeSec: tap == null ? 0 : 1.68,
      quality: tap == HeroReaction.hop ? .45 : 1,
      primaryColor: const Color(0xffabcdef),
      secondaryColor: const Color(0xffefefef),
      contact: const FootContact(.6),
      showPedestal: false,
      reserveReactionSpace: true,
      reactionKind: tap ?? HeroReaction.flourish,
      reactionProgress: tap == null ? 0 : .64,
    ).paint(Canvas(recorder), size);
    final picture = recorder.endRecording();
    final raster = await picture.toImage(width, height);
    final bytes = (await raster.toByteData())!.buffer.asUint8List();
    raster.dispose();
    picture.dispose();
    return bytes;
  }

  test(
    'An incomplete Home rig never leaves a floating face, gear or shadow',
    () async {
      final rig = HeroVisualCatalog.resolveLayers(
        CompanionCatalog.defaultAdultId,
        const {},
      );
      expect(await render(rig, loading: true), everyElement(0));
    },
  );

  test(
    'Feet stay planted and faces opaque at rest, on tap and in outfits',
    () async {
      expect(size.aspectRatio, FootContact.aspect);
      final floor = (FootContact.baseline * height).floor();
      for (final hero in CompanionCatalog.allCompanions) {
        final outfits = wardrobeSets.where((s) => s.world == hero.worldMode);
        final base = HeroVisualCatalog.resolveLayers(hero.id, const {});
        final cases = [
          ('idle', base, null),
          for (final kind in HeroReaction.values) (kind.name, base, kind),
          for (final look in outfits)
            (
              look.key,
              HeroVisualCatalog.resolveLayers(hero.id, look.equipment),
              HeroReaction.hop,
            ),
        ];
        for (final (name, rig, tap) in cases) {
          final rgba = await render(rig, tap: tap);
          final why = '${hero.id} / $name';
          int alpha(int x, int y) => rgba[(width * y + x) * 4 + 3];
          expect(alpha(width ~/ 2, 80), 255, reason: why);
          for (final side in [-1, 1]) {
            final x = width ~/ 2 + side * (rig.isAnimal ? 21 : 30);
            // The last row of ink is anti-aliased. Immediately below that
            // only the feathered contact shade may remain.
            expect(alpha(x, floor - 2), greaterThan(240), reason: why);
            expect(alpha(x, floor + 2), inInclusiveRange(1, 155), reason: why);
          }
          expect(alpha(width ~/ 2, height - 1), 0, reason: why);
        }
      }
    },
  );
}
