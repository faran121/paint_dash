abstract final class GameConstants {
  // Road layout
  static const int laneCount = 3;
  static const double roadWidthRatio = 0.88;

  // Player
  static const double playerYRatio = 0.72;
  static const double playerWidth = 44.0;
  static const double playerHeight = 56.0;
  static const double laneSwitchSpeed = 12.0;

  // Scroll speed
  static const double baseScrollSpeed = 280.0;
  static const double maxScrollSpeed = 680.0;
  static const double speedRampPerMeter = 0.18;

  // Trail
  static const double trailMaxAge = 4.0;
  static const double trailPointIntervalSec = 0.018;
  static const double trailLaneWidthFraction = 0.82;
  static const double washRadius = 160.0;

  // Spawn distances (world pixels between spawns)
  static const double minSpawnGap = 180.0;
  static const double maxSpawnGap = 380.0;
  static const double spawnLeadDistance = 80.0;

  // Collectibles
  static const int coinValue = 5;
  static const int colorBoostScore = 50;
  static const double comboWindowSec = 2.5;
  static const int maxCombo = 20;

  // Rainbow gate
  static const double rainbowDurationSec = 4.0;
  static const int rainbowScoreBonus = 200;

  // Scoring
  static const double scorePerMeter = 1.0;
  static const double scorePerPaintedSegment = 0.5;

  // Difficulty
  static const double difficultyRampStartMeters = 50.0;

  // Haptics / feedback
  static const double shakeDuration = 0.25;
  static const double shakeAmplitude = 6.0;

  // Physics pixels per meter conversion
  static const double pixelsPerMeter = 100.0;
}
