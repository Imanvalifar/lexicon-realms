/// One instance per session page. Stores logical tile indices instead of
/// Flame objects or pixel coordinates, so a new camera can restore a board.
class RoundMemory {
  int _round = -1;
  final picks = <int>[];
  final hidden = <int>{};
  bool clean = true;
  bool guide = false;
  double? seconds;
  double rhythm = 0;
  bool? charged;

  void begin(int index) {
    if (_round == index) return;
    _round = index;
    picks.clear();
    hidden.clear();
    clean = true;
    guide = false;
    seconds = null;
    rhythm = 0;
    charged = null;
  }

  /// In children's mode a misplaced first tile gets a visual cue.
  /// Only assistance and corrections cancel a clean-build bonus.
  bool accept({required bool children, required bool matches}) {
    if (children && !matches && !guide) {
      guide = true;
      clean = false;
      return false;
    }
    guide = false;
    return true;
  }
}
