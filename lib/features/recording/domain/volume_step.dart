enum VolumeStep {
  quieter(-6.0),
  normal(0.0),
  louder(6.0);

  const VolumeStep(this.gainDb);

  final double gainDb;
}
