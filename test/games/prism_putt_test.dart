import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/games/prism_putt/domain/prism_course.dart';
import 'package:lexicon_realms/features/games/prism_putt/domain/prism_round.dart';
import 'package:lexicon_realms/features/games/prism_putt/presentation/prism_viewport.dart';

void main() {
  test('every word has a repeatable bank shot and a guided shot', () {
    for (final children in [true, false]) {
      for (final lanes in [3, 4]) {
        for (final depth in [0.65, 1.35, 2.5, 3.4]) {
          for (var seed = 0; seed < 48; seed++) {
            final course = PrismCourse(
              lanes: lanes, children: children, seed: seed, depth: depth,
            );
            for (var i = 0; i < lanes; i++) {
              final route = course.routes[i];
              final replay = course.shoot(route.angle);
              expect(replay.pocket, i);
              expect(replay.banks, 1);
              expect(replay.points, route.points);
              expect(course.assist(i).pocket, i);
              for (final point in route.points) {
                expect(point.dx, inInclusiveRange(-1e-6, 1.000001));
                expect(point.dy, inInclusiveRange(-1e-6, depth + 1e-6));
              }
            }
          }
        }
      }
    }
  });

  test('rotation in flight preserves exactly one scored bank', () {
    final table = PrismCourse(lanes: 4, children: false, seed: 3, depth: 1.2);
    final round = PrismRound(table, 2);
    expect(round.launch(), isFalse);
    round.aim(table.routes[2].angle);
    expect(round.launch(), isTrue);
    round.fit(2.8);
    round.lineUp(3);
    expect(round.course, same(table));
    expect(round.settle(), isTrue);
    expect(round.selected, 2);
    expect(round.bonus, greaterThanOrEqualTo(30));
    expect(round.settle(), isFalse);
    expect(round.launch(), isFalse);
  });

  test('children retry once and assistance never adds a bonus', () {
    final table = PrismCourse(lanes: 3, children: true, seed: 4, depth: 1);
    final round = PrismRound(table, 0)..lineUp(2);
    expect(round.launch(), isTrue);
    expect(round.settle(), isFalse);
    expect(round.rejected, 2);
    round.lineUp(2);
    expect(round.launch(), isFalse);
    expect(round.hint(), isTrue);
    round.fit(1.7);
    expect(round.hint(), isFalse);
    expect(round.launch(), isTrue);
    expect(round.settle(), isTrue);
    expect(round.correct, isTrue);
    expect(round.bonus, 0);
  });

  test('touch and paint agree across orientation changes', () {
    for (final size in [const Size(320, 500), const Size(780, 194)]) {
      final view = PrismViewport(size, 4);
      final point = Offset(0.65, view.depth * 0.87);
      final screen = view.project(point, view.depth);
      expect(view.field.contains(screen), isTrue);
      expect((view.unproject(screen, view.depth) - point).distance, lessThan(1e-6));
    }
  });

  test('previous saves open the replacement game', () {
    expect(GameMode.fromDb('skyHop'), GameMode.prismPutt);
    expect(GameMode.fromDb('prismPutt'), GameMode.prismPutt);
  });
}
