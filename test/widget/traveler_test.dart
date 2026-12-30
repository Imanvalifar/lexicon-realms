import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/core/environment/environment_quality.dart';
import 'package:lexicon_realms/core/environment/passage.dart';
import 'package:lexicon_realms/core/environment/sanctuary_profiles.dart';
import 'package:lexicon_realms/core/environment/scenery.dart';
import 'package:lexicon_realms/core/environment/scenery_renderer.dart';

const _side = 256;

Future<Uint8List> _snapshot(
  SceneryRenderer painter,
  double phase,
  double density,
) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final saves = canvas.getSaveCount();
  painter.paint(canvas, const Size.square(256), phase, density: density);
  expect(canvas.getSaveCount(), saves);
  final picture = recorder.endRecording();
  final frame = await picture.toImage(_side, _side);
  try {
    final data = await frame.toByteData();
    return data!.buffer.asUint8List();
  } finally {
    frame.dispose();
    picture.dispose();
  }
}

void main() {
  test(
    'every scene has a route and the two banks avoid the road and joins',
    () {
      final cast = <Traveler>{};
      final profiles = [
        ...sanctuaryProfiles.values,
        ...realmProfiles.values,
        ...adultPanels.values,
        ...kidPanels.values,
      ];
      expect(profiles, hasLength(236));
      for (final profile in profiles) {
        expect(profile.passages, isNotEmpty);
        for (final path in profile.passages) {
          cast.add(path.actor);
          expect(path.startX, isNot(path.endX));
          if (!profile.panel) continue;
          expect(
            math.max(path.startX, path.endX) <= 30 ||
                math.min(path.startX, path.endX) >= 70,
            isTrue,
          );
          final top = math.min(path.startY, path.endY) - math.max(0, path.rise);
          final bottom =
              math.max(path.startY, path.endY) - math.min(0, path.rise);
          expect(top, greaterThan(14));
          expect(bottom, lessThan(81));
        }
      }
      expect(cast, Traveler.values.toSet());
    },
  );

  test(
    'intersecting rails occlude only the traveler even when cropped',
    () async {
      const rail = Foreground(400, 200, [
        [(196, 60), (204, 60), (204, 180), (196, 180)],
        [(175, 121), (225, 121), (225, 126), (175, 126)],
      ]);
      const profile = Scenery(
        [],
        aspect: 2,
        passages: [
          Passage(Traveler.courier, 50, 75, 51, 75, scale: 6, foreground: rail),
        ],
      );
      final painter = SceneryRenderer(profile);
      for (final t in [0.0, 2.0, 4.0, 7.0]) {
        final rgba = await _snapshot(painter, t, 1);
        var visible = 0;
        var occluded = 0;
        for (var i = 0; i < _side * _side; i++) {
          final x = i % _side;
          final y = i ~/ _side;
          final covered =
              (x >= 124 && x <= 131 && y >= 79 && y <= 228) ||
              (x >= 98 && x <= 157 && y >= 156 && y <= 159);
          final alpha = rgba[i * 4 + 3];
          if (covered && alpha > 0) occluded++;
          if (!covered && alpha == 255) visible++;
        }
        expect(visible, greaterThan(80));
        expect(occluded, 0, reason: 'post and rail at time $t');
      }
    },
  );

  test('neighboring flights remain separate even at different speeds', () {
    for (final entry in {...realmProfiles, ...sanctuaryProfiles}.entries) {
      final profile = entry.value;
      final ratio = profile.aspect!;
      final width = 504 * math.max(1.0, ratio);
      final height = 504 * math.max(1.0, 1 / ratio);
      List<Offset> samples(Passage p) => [
        for (var i = 0; i <= 50; i++)
          Offset(
            (p.startX + (p.endX - p.startX) * i / 50) * width / 100,
            (p.startY +
                    (p.endY - p.startY) * i / 50 -
                    4 * p.rise * (i / 50) * (1 - i / 50)) *
                height /
                100,
          ),
      ];
      final paths = profile.passages;
      for (var i = 0; i < paths.length; i++) {
        for (final b in paths.skip(i + 1)) {
          final a = paths[i];
          final other = samples(b);
          final closest = samples(a)
              .expand((p) => other.map((q) => (p - q).distance))
              .reduce(math.min);
          expect(
            closest,
            greaterThan(19 * (a.scale + b.scale)),
            reason: '${entry.key} ${a.actor} and ${b.actor}',
          );
        }
      }
    }
  });

  for (final actor in Traveler.values) {
    test(
      '${actor.name} keeps an opaque core through travel, turns and quality changes',
      () async {
        final profile = Scenery(
          const [],
          passages: [Passage(actor, 28, 65, 72, 50, rise: 4, scale: 4)],
        );
        final painter = SceneryRenderer(profile);
        const turn = 7 * (1 - .61 / math.pi);
        final centers = <double>[];
        for (final (phase, quality) in [
          (0.0, EnvironmentQuality.low),
          (turn / 2, EnvironmentQuality.medium),
          (turn, EnvironmentQuality.high),
          (turn + 4.9, EnvironmentQuality.ultra),
          (turn + 7, EnvironmentQuality.automatic),
        ]) {
          final data = await _snapshot(painter, phase, quality.intensity);
          var opaque = 0;
          var xTotal = 0;
          for (var i = 3; i < data.length; i += 4) {
            if (data[i] != 255) continue;
            opaque++;
            xTotal += (i ~/ 4) % _side;
          }
          expect(opaque, greaterThan(55), reason: '$phase $quality');
          centers.add(xTotal / opaque);
        }
        expect(centers[2] - centers.first, greaterThan(74));
        expect(centers[2] - centers.last, greaterThan(75));
        final thumbnail = await _snapshot(
          SceneryRenderer(profile, preview: true),
          1,
          1,
        );
        expect(thumbnail.any((byte) => byte != 0), isFalse);
      },
    );
  }
}
