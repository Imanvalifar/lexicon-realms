import 'package:flutter_test/flutter_test.dart';
import 'package:lexicon_realms/features/games/treasure_quest/domain/treasure_trail.dart';

void main() {
  test('Reversing a move returns the gem and prevents point farming', () {
    final t = TreasureTrail(lanes: 3, children: true, seed: 1);
    expect(t.visit(4), isTrue);
    expect(t.reward, 20);
    expect(t.visit(7), isTrue);
    expect(t.reward, 0);
    expect(t.visit(4), isTrue);
    expect(t.reward, 20);
    expect(t.visit(0), isFalse);
    expect(t.visit(-1), isFalse);
  });

  test('Every chest has a route carrying all gems, with no diagonal moves', () {
    for (final kids in [false, true]) {
      for (final lanes in [3, 4]) {
        for (var seed = 0; seed < 12; seed++) {
          final t = TreasureTrail(lanes: lanes, children: kids, seed: seed);
          final reached = <int>{};
          void explore() {
            if (t.head < lanes && t.collected == t.gems.length) {
              reached.add(t.head);
            }
            if (reached.length == lanes) return;
            final from = t.head;
            for (final next in [from - lanes, from + 1, from - 1, from + lanes]) {
              if (t.path.contains(next) || !t.visit(next)) continue;
              explore();
              expect(t.visit(from), isTrue);
            }
          }
          explore();
          expect(reached, hasLength(lanes), reason: 'seed=$seed, lanes=$lanes');
          expect(t.rocks.isEmpty, kids);
        }
      }
    }
  });
}
