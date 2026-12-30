/// An articulated accent in the 360 × 460 character rig. Coordinates are
/// local to its host part and follow that part through each reaction.
enum GearMove {
  gear,
  needle,
  clock,
  firefly,
  glint,
  orbit,
  moth,
  bubbles,
  flame,
  bee,
  drops,
  steam,
  wheel,
  note,
  rays,
  snow,
  constellation,
  current,
  propeller,
  petals,
  hearts,
}

class GearAccent {
  const GearAccent(this.kind, this.x, this.y, this.radius);

  final GearMove kind;
  final double x, y, radius;
}
