import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/games/orchard_rush/domain/orchard_round.dart';

void main() {
  OrchardRound start({bool kids = false, bool still = false, int count = 4}) =>
      OrchardRound(
        answers: ['pear', 'apple', 'lemon', 'plum'].take(count).toList(),
        correctIndex: 0,
        children: kids,
        speed: 1.5,
        seed: 7,
        still: still,
      );

  test('A fast swipe selects only the first fruit in travel order', () {
    const field = Size(720, 190);
    final round = start(still: true);
    final y = round.pose(0, field).center.dy;
    expect(round.stroke(Offset(720, y), Offset(0, y), field), isTrue);
    expect(round.selected, 3);
    expect(round.stroke(Offset(0, y), Offset(720, y), field), isFalse);
    expect(round.choose(0), isFalse);
    expect(round.points, 0);
  });

  test('Bonus requires a star before the answer and no hint', () {
    const size = Size(360, 480);
    for (final hinted in [false, true]) {
      final round = start(still: true)..hinted = hinted;
      final label = round.pose(0, size).tag.center;
      expect(round.stroke(round.star(size), label, size), isTrue);
      expect(round.success, isTrue);
      expect(round.points, hinted ? 0 : 40);
    }
  });

  test('Kids can retry once and never repeat the rejected choice', () {
    final round = start(kids: true);
    expect(round.choose(1), isTrue);
    expect(round.complete, isFalse);
    expect(round.choose(1), isFalse);
    expect(round.choose(0), isTrue);
    expect(round.success, isTrue);
    final missed = start(kids: true)..choose(1)..choose(2);
    expect(missed.complete, isTrue);
    expect(missed.success, isFalse);
  });

  test('Short phones, portrait, and tablet lanes keep targets readable', () {
    for (final size in const [Size(320, 260), Size(568, 150), Size(390, 510),
        Size(1024, 540)]) {
      for (final count in [3, 4]) {
        final round = start(count: count);
        for (var tick = 0; tick < 140; tick++) {
          final labels = <Rect>[];
          for (var i = 0; i < count; i++) {
            final pose = round.pose(i, size);
            expect(pose.tag.left >= 0 && pose.tag.right <= size.width &&
                pose.tag.bottom <= size.height &&
                pose.center.dy >= pose.radius, isTrue);
            expect(labels.any(pose.tag.overlaps), isFalse);
            labels.add(pose.tag);
          }
          round.advance(0.05);
        }
      }
    }
  });

  test('Long frame is capped, slow mode slows, still mode never drifts', () {
    final round = start()..advance(10);
    expect(round.elapsed, 0.05);
    round..relaxed = true..advance(0.05);
    expect(round.elapsed, closeTo(0.07, 0.00001));
    expect((start(still: true)..advance(0.05)).elapsed, 0);
  });
}
