enum TrailStyle {
  classic('Classic', 0),
  splatter('Splatter', 300),
  drips('Drips', 300),
  waves('Waves', 400),
  neon('Neon Glow', 500);

  const TrailStyle(this.displayName, this.unlockCost);

  final String displayName;
  final int unlockCost;

  bool get isFree => unlockCost == 0;
}
