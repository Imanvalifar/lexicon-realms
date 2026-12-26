/// Cells are numbered from the chest edge toward the start. Rotation
/// transposes the view only. A clear top row always leads to every chest.
class TreasureTrail {
  TreasureTrail({required this.lanes, required this.children, required int seed})
      : assert(lanes > 0) {
    final start = (rows - 1) * lanes + lanes ~/ 2;
    path.add(start);
    // The central pass stays open. Two clear rows near the exits let
    // players collect the last gem and still reach any answer.
    gems.add((rows - 2) * lanes + seed % lanes);
    gems.add((seed + 1) % lanes);
    if (!children) {
      gems.add(2 * lanes + lanes ~/ 2);
      if (lanes >= 3) {
        final gap = 1 + seed % (lanes - 1);
        for (var i = 0; i < lanes; i++) {
          if (i != gap && i != lanes ~/ 2) rocks.add(2 * lanes + i);
        }
      }
    }
  }

  final int lanes;
  final bool children;
  final path = <int>[];
  final gems = <int>{};
  final rocks = <int>{};
  int get rows => children ? 3 : 5;
  int get head => path.last;
  int get collected => gems.where(path.contains).length;
  int get reward => collected * (children ? 20 : 15);

  bool visit(int cell) {
    if (cell < 0 || cell >= rows * lanes || rocks.contains(cell)) return false;
    final dx = ((cell % lanes) - (head % lanes)).abs();
    final dy = ((cell ~/ lanes) - (head ~/ lanes)).abs();
    if (dx + dy != 1) return false;
    if (path.length > 1 && path[path.length - 2] == cell) {
      path.removeLast();
    } else {
      if (path.contains(cell)) return false;
      path.add(cell);
    }
    return true;
  }
}
