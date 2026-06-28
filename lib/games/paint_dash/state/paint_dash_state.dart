import '../models/paint_color.dart';
import '../models/trail_style.dart';

enum GameStatus { idle, running, paused, gameOver }

class PaintDashState {
  const PaintDashState({
    required this.status,
    required this.score,
    required this.coins,
    required this.combo,
    required this.distanceMeters,
    required this.selectedColor,
    required this.selectedTrail,
    required this.totalCoins,
    required this.highScore,
    required this.unlockedColors,
    required this.unlockedTrails,
    required this.sfxEnabled,
    required this.musicEnabled,
    required this.hapticsEnabled,
  });

  final GameStatus status;
  final int score;
  final int coins;
  final int combo;
  final double distanceMeters;
  final PaintColor selectedColor;
  final TrailStyle selectedTrail;
  final int totalCoins;
  final int highScore;
  final List<int> unlockedColors;
  final List<int> unlockedTrails;
  final bool sfxEnabled;
  final bool musicEnabled;
  final bool hapticsEnabled;

  static PaintDashState initial({
    int highScore = 0,
    int totalCoins = 0,
    List<int>? unlockedColors,
    List<int>? unlockedTrails,
    int selectedColorIndex = 0,
    int selectedTrailIndex = 0,
    bool sfxEnabled = true,
    bool musicEnabled = true,
    bool hapticsEnabled = true,
  }) {
    return PaintDashState(
      status: GameStatus.idle,
      score: 0,
      coins: 0,
      combo: 0,
      distanceMeters: 0,
      selectedColor: PaintColor.values[selectedColorIndex],
      selectedTrail: TrailStyle.values[selectedTrailIndex],
      totalCoins: totalCoins,
      highScore: highScore,
      unlockedColors: unlockedColors ?? [0],
      unlockedTrails: unlockedTrails ?? [0],
      sfxEnabled: sfxEnabled,
      musicEnabled: musicEnabled,
      hapticsEnabled: hapticsEnabled,
    );
  }

  PaintDashState copyWith({
    GameStatus? status,
    int? score,
    int? coins,
    int? combo,
    double? distanceMeters,
    PaintColor? selectedColor,
    TrailStyle? selectedTrail,
    int? totalCoins,
    int? highScore,
    List<int>? unlockedColors,
    List<int>? unlockedTrails,
    bool? sfxEnabled,
    bool? musicEnabled,
    bool? hapticsEnabled,
  }) {
    return PaintDashState(
      status: status ?? this.status,
      score: score ?? this.score,
      coins: coins ?? this.coins,
      combo: combo ?? this.combo,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      selectedColor: selectedColor ?? this.selectedColor,
      selectedTrail: selectedTrail ?? this.selectedTrail,
      totalCoins: totalCoins ?? this.totalCoins,
      highScore: highScore ?? this.highScore,
      unlockedColors: unlockedColors ?? this.unlockedColors,
      unlockedTrails: unlockedTrails ?? this.unlockedTrails,
      sfxEnabled: sfxEnabled ?? this.sfxEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
