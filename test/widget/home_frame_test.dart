import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/core/environment/sanctuary_art.dart';
import 'package:lexicon_realms/core/widgets/realm_scene.dart';
import 'package:lexicon_realms/features/companions/presentation/painters/foot_contact.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/courtyard.dart';
import 'package:lexicon_realms/features/home/presentation/widgets/journey/home_frame.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test(
    'Every Home painting has a measured floor, including journey and old saves',
    () {
      final keys = <String>{};
      for (final mode in WorldMode.values) {
        for (final wide in [false, true]) {
          HomePainting resolve(String? id, [String? map]) =>
              HomePainting.resolve(
                world: mode,
                wide: wide,
                backdrop: id,
                mapId: map,
              );
          for (final id in RealmArt.islands.keys) {
            expect(
              resolve(SanctuaryArt.followJourney, '${id}_3').art,
              resolve(id).art,
            );
          }
          expect(resolve('retired').art, SanctuaryArt.initial(mode).art(wide));
          expect(resolve(null).art, resolve('retired').art);
          expect(
            resolve(SanctuaryArt.followJourney, 'missing').art,
            resolve('wildpaw_isle').art,
          );
          for (final id in [
            ...RealmArt.islands.keys,
            ...SanctuaryArt.forWorld(mode).map((s) => s.id),
          ]) {
            final painting = resolve(id);
            final key = painting.art.key.split('/').last;
            keys.add(key);
            expect(painting.ground, same(courtyards[key]));
            expect(
              painting.profile.aspect,
              closeTo(painting.art.width / painting.art.height, .0001),
              reason: key,
            );
            expect(painting.ground.far, lessThan(painting.ground.near));
            expect(painting.ground.near, lessThan(1));
          }
        }
      }
      expect(keys, hasLength(64));
      expect(courtyards.keys.toSet(), keys);
    },
  );

  test('A single cover transform fits the scene and pins the soles clear of the HUD', () {
    for (final mode in WorldMode.values) {
      for (final id in [
        ...RealmArt.islands.keys,
        ...SanctuaryArt.forWorld(mode).map((s) => s.id),
      ]) {
        for (final size in const [
          Size(320, 568),
          Size(390, 844),
          Size(576, 1280),
          Size(568, 320),
          Size(844, 390),
          Size(412, 915),
          Size(768, 1024),
          Size(1024, 768),
          Size(1280, 720),
          Size(1920, 1080),
          Size(2560, 720),
          Size(5120, 1440),
        ]) {
          for (final insets in [
            const EdgeInsets.only(bottom: 66),
            if (size.width >= size.height)
              const EdgeInsets.fromLTRB(44, 0, 39, 87)
            else
              const EdgeInsets.fromLTRB(0, 47, 0, 100),
          ]) {
            final scene = HomePainting.resolve(
              world: mode,
              wide: size.width >= size.height,
              backdrop: id,
            );
            final f = HomeFrame.fit(scene, size, insets);
            final why = '${scene.art.key} $size $insets';
            final safe = insets.deflateRect(Offset.zero & size).inflate(.001);
            final rect = f.image.inflate(.001);
            expect(
              rect.contains(f.window.topLeft) &&
                  rect.contains(f.window.bottomRight) &&
                  rect.contains(f.hero.bottomRight) &&
                  rect.contains(f.hero.topLeft),
              isTrue,
              reason: why,
            );
            expect(
              f.image.width / f.image.height,
              closeTo(scene.art.width / scene.art.height, 1e-7),
              reason: why,
            );
            expect(
              f.depth,
              inInclusiveRange(scene.ground.far, scene.ground.near),
            );
            final feet = f.project(scene.ground.x, f.depth);
            expect(
              (feet -
                      Offset(
                        f.hero.center.dx,
                        f.hero.top + FootContact.baseline * f.hero.height,
                      ))
                  .distance,
              lessThan(.001),
              reason: why,
            );
            final items = [
              f.header,
              f.hero,
              f.tools,
              f.play,
              f.identity,
              f.bonuses,
              f.message,
            ];
            for (final (i, r) in items.indexed) {
              expect(
                safe.contains(r.topLeft) && safe.contains(r.bottomRight),
                isTrue,
                reason: '$why $i $r',
              );
              for (var j = 0; j < i; j++) {
                expect(
                  r.deflate(.001).overlaps(items[j]),
                  isFalse,
                  reason: '$why $i $r vs $j ${items[j]}',
                );
              }
            }
            expect(f.window.width, size.width);
            expect(f.window.top, lessThanOrEqualTo(f.identity.bottom));
            expect(f.window.bottom, greaterThanOrEqualTo(f.play.center.dy));
            expect(f.hero.height, greaterThan(112), reason: why);
            if (size == const Size(844, 390)) {
              expect(f.hero.height, greaterThan(220), reason: why);
            }
            expect(f.play.height, greaterThanOrEqualTo(44));
          }
        }
      }
    }
  });
}
