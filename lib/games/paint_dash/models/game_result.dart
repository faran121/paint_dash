class GameResult {
  const GameResult({
    required this.score,
    required this.coins,
    required this.distanceMeters,
    required this.maxCombo,
    required this.isNewHighScore,
    required this.paintedSegments,
  });

  final int score;
  final int coins;
  final double distanceMeters;
  final int maxCombo;
  final bool isNewHighScore;
  final int paintedSegments;
}
