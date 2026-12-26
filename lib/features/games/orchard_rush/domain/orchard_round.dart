import 'dart:math' as math;
import 'dart:ui';

/// Runtime geometry in local logical pixels. A launch is a ballistic arc
/// inside a lane, so a word never passes behind another word or the HUD.
class OrchardRound {
  OrchardRound({
    required this.answers,
    required this.correctIndex,
    required this.children,
    required this.speed,
    required this.seed,
    this.still = false,
  }) : assert(answers.isNotEmpty),
       assert(correctIndex >= 0 && correctIndex < answers.length);

  final List<String> answers;
  final int correctIndex;
  final bool children;
  final double speed;
  final int seed;
  final bool still;
  double elapsed = 0;
  double effectAge = 0;
  int? selected;
  int? retry;
  double retryAge = 0;
  bool collected = false;
  bool hinted = false;
  bool relaxed = false;
  bool get complete => selected != null;
  bool get success => selected == correctIndex;
  double get period => (children ? 6.8 : 4.7) /
      speed.clamp(0.82, children ? 1.08 : 1.55);
  int get points => success && collected && !hinted ? 40 : 0;

  void advance(double dt) {
    // Drop suspended time and cap long frames to prevent teleporting.
    final step = dt.clamp(0.0, 0.05).toDouble();
    if (complete) {
      effectAge += step;
    } else if (!still) {
      elapsed += step * (relaxed || hinted ? 0.40 : 1);
    }
    if (retry != null) retryAge += step;
  }

  /// Children get a second look at the same prompt after their first slip.
  /// The rejected fruit stays disabled, preventing one stroke costing twice.
  bool choose(int index) {
    if (complete || index < 0 || index >= answers.length || retry == index) {
      return false;
    }
    if (children && index != correctIndex && retry == null) {
      retry = index;
      return true;
    }
    selected = index;
    return true;
  }

  FruitPose pose(int index, Size size) {
    final count = answers.length;
    final cols = size.width < 525 && size.height > size.width * 0.67 &&
            count > 2
        ? 2
        : count;
    final rows = (count / cols).ceil();
    final w = size.width / cols;
    final gutter = rows > 1 ? math.min(38.0, size.height * 0.13) : 0.0;
    final h = (size.height - gutter) / rows;
    final row = index ~/ cols;
    final col = index % cols;
    final inRow = math.min(cols, count - row * cols);
    final phase = (elapsed / period + ((seed * 7 + index * 3) % 13) / 13) % 1;
    final height = still ? 0.5 : 4 * phase * (1 - phase);
    final r = math.max(8.0, math.min(59.0, math.min(w * 0.32, h * 0.23)));
    final labelHeight = math.min(34.0, h * 0.25);
    final homeX = (col + 0.5 + (cols - inRow) / 2) * w;
    final x = homeX + (still ? 0 : math.sin(phase * 2 * math.pi) * w * 0.045);
    final travel = math.max(0.0, h - r * 2 - labelHeight - 14);
    final y = (row + 1) * h + row * gutter - r - labelHeight - 6 - travel * height;
    return FruitPose(
      center: Offset(x, y),
      radius: r,
      tag: Rect.fromCenter(
        center: Offset(x, y + r + labelHeight * 0.42),
        width: math.min(206.0, w * 0.90),
        height: labelHeight,
      ),
      angle: still ? 0 : math.sin(phase * math.pi * 2) * (children ? 0.08 : 0.21),
    );
  }

  Offset star(Size size) {
    final split = size.width < 525 && size.height > size.width * 0.67;
    final x = answers.length.isEven || split ? size.width * 0.5 : size.width / 3;
    return Offset(x, size.height * (0.50 + (still ? 0 :
        math.sin(elapsed * 1.7 + seed) * (split ? 0.0 : 0.21))));
  }

  /// Resolve the first intersection in travel order, even between two distant
  /// pointer events. Swiping across the whole board never guesses every word.
  bool stroke(Offset start, Offset end, Size size) {
    if (complete || size.isEmpty) return false;
    var nearest = double.infinity;
    int? hit;
    for (var i = 0; i < answers.length; i++) {
      if (retry == i) continue;
      final fruit = pose(i, size);
      final distance = circleEntry(start, end, fruit.center, fruit.radius + 3);
      final tag = rectEntry(start, end, fruit.tag);
      final entry = math.min(distance, tag);
      if (entry < nearest) {
        nearest = entry;
        hit = i;
      }
    }
    final spark = circleEntry(start, end, star(size), 18);
    if (!hinted && spark.isFinite && spark <= nearest) collected = true;
    return hit != null && choose(hit);
  }

  static double circleEntry(Offset a, Offset b, Offset c, double radius) {
    final offset = a - c;
    final delta = b - a;
    final distance = offset.distanceSquared - radius * radius;
    if (distance <= 0) return 0;
    final len = delta.distanceSquared;
    if (len < 0.00001) return double.infinity;
    final dot = offset.dx * delta.dx + offset.dy * delta.dy;
    final discriminant = dot * dot - len * distance;
    if (discriminant < 0) return double.infinity;
    final t = (-dot - math.sqrt(discriminant)) / len;
    return t >= 0 && t <= 1 ? t : double.infinity;
  }

  static double rectEntry(Offset a, Offset b, Rect rect) {
    var near = 0.0;
    var far = 1.0;
    for (final (base, step, low, high) in [
      (a.dx, b.dx - a.dx, rect.left, rect.right),
      (a.dy, b.dy - a.dy, rect.top, rect.bottom),
    ]) {
      if (step.abs() < 0.00001) {
        if (base < low || base > high) return double.infinity;
        continue;
      }
      final first = (low - base) / step;
      final last = (high - base) / step;
      near = math.max(near, math.min(first, last));
      far = math.min(far, math.max(first, last));
      if (near > far) return double.infinity;
    }
    return near;
  }
}

class FruitPose {
  const FruitPose({
    required this.center,
    required this.radius,
    required this.tag,
    required this.angle,
  });

  final Offset center;
  final double radius;
  final Rect tag;
  final double angle;
}
