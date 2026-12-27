import 'prism_course.dart';

/// All contacts and bonuses are computed in course space, independently of
/// widget size, animation duration and the number of frames actually drawn.
class PrismLine {
  PrismLine(PrismCourse table, this.shot, {this.assisted = false})
      : pickups = [
          for (final star in table.stars)
            shot.pickup(star, table.radius + table.starRadius * 0.82),
        ];

  final PrismShot shot;
  final bool assisted;
  final List<double> pickups;

  int get bonus {
    if (assisted || shot.pocket == null) return 0;
    return (shot.banks > 0 ? 30 : 0) +
        (pickups.any((t) => t.isFinite) ? 20 : 0);
  }
}

class PrismRound {
  PrismRound(this.course, this.answer);

  PrismCourse course;
  final int answer;
  PrismLine? line;
  int? rejected;
  int? selected;
  bool rolling = false;
  bool hinted = false;
  bool retry = false;

  bool get complete => selected != null;
  bool get correct => selected == answer;
  bool get ready => !complete && !rolling;
  int get bonus => correct && !hinted ? line?.bonus ?? 0 : 0;

  // During a roll keep the exact collision path. At rest fit the table to
  // the available space again so bumpers stay circular after a rotation.
  void fit(double depth) {
    if (!ready || (course.depth - depth).abs() < 0.0001) return;
    course = PrismCourse(
      lanes: course.lanes,
      children: course.children,
      seed: course.seed,
      depth: depth,
    );
    final old = line;
    if (old == null) return;
    if (old.assisted) {
      lineUp(old.shot.pocket!);
    } else {
      aim(old.shot.angle);
    }
  }

  void aim(double angle) {
    if (!ready) return;
    line = PrismLine(course, course.shoot(angle));
    retry = false;
  }

  void lineUp(int lane) {
    if (!ready || lane < 0 || lane >= course.lanes || rejected == lane) return;
    line = PrismLine(course, course.assist(lane), assisted: true);
    retry = false;
  }

  bool hint() {
    if (!ready || hinted) return false;
    hinted = true;
    lineUp(answer);
    return true;
  }

  bool launch() {
    if (!ready || line == null) return false;
    rolling = true;
    return true;
  }

  /// Returns true only for the one contact that submits an answer.
  bool settle() {
    if (!rolling || complete) return false;
    rolling = false;
    final lane = line!.shot.pocket;
    if (lane == null || lane == rejected ||
        (course.children && lane != answer && rejected == null)) {
      if (lane != null) rejected = lane;
      line = null;
      retry = true;
      return false;
    }
    selected = lane;
    return true;
  }
}
