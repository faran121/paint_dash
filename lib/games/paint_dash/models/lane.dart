import '../../../core/constants/game_constants.dart';

enum Lane {
  left,
  center,
  right;

  Lane get nextLeft => this == right
      ? center
      : this == center
      ? left
      : left;
  Lane get nextRight => this == left
      ? center
      : this == center
      ? right
      : right;

  double getX(double gameWidth) {
    final roadLeft = gameWidth * (1 - GameConstants.roadWidthRatio) / 2;
    final laneWidth =
        gameWidth * GameConstants.roadWidthRatio / GameConstants.laneCount;
    return roadLeft + laneWidth * index + laneWidth / 2;
  }

  double getLaneLeft(double gameWidth) {
    final roadLeft = gameWidth * (1 - GameConstants.roadWidthRatio) / 2;
    final laneWidth =
        gameWidth * GameConstants.roadWidthRatio / GameConstants.laneCount;
    return roadLeft + laneWidth * index;
  }

  double getLaneRight(double gameWidth) {
    final roadLeft = gameWidth * (1 - GameConstants.roadWidthRatio) / 2;
    final laneWidth =
        gameWidth * GameConstants.roadWidthRatio / GameConstants.laneCount;
    return roadLeft + laneWidth * (index + 1);
  }

  static double laneWidth(double gameWidth) =>
      gameWidth * GameConstants.roadWidthRatio / GameConstants.laneCount;
}
