enum NarrationSpeed {
  slow(0.75, '0.75×'),
  normal(1.0, '1.0×'),
  fast(1.25, '1.25×');

  const NarrationSpeed(this.rate, this.label);

  final double rate;
  final String label;
}
