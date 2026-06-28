import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/paint_color.dart';
import '../models/trail_style.dart';
import 'paint_dash_state.dart';
import 'paint_dash_providers.dart';

class PaintDashController extends Notifier<PaintDashState> {
  @override
  PaintDashState build() {
    final storage = ref.read(storageServiceProvider);
    return PaintDashState.initial(
      highScore: storage.highScore,
      totalCoins: storage.totalCoins,
      unlockedColors: storage.unlockedColors,
      unlockedTrails: storage.unlockedTrails,
      selectedColorIndex: storage.selectedColor,
      selectedTrailIndex: storage.selectedTrail,
      sfxEnabled: storage.sfxEnabled,
      musicEnabled: storage.musicEnabled,
      hapticsEnabled: storage.hapticsEnabled,
    );
  }

  void startGame() {
    state = state.copyWith(
      status: GameStatus.running,
      score: 0,
      coins: 0,
      combo: 0,
      distanceMeters: 0,
    );
    ref.read(analyticsServiceProvider).logGameStart();
  }

  void pauseGame() => state = state.copyWith(status: GameStatus.paused);

  void resumeGame() => state = state.copyWith(status: GameStatus.running);

  void addScore(int points) =>
      state = state.copyWith(score: state.score + points);

  void addCoins(int count) =>
      state = state.copyWith(coins: state.coins + count);

  void updateCombo(int combo) => state = state.copyWith(combo: combo);

  void updateDistance(double meters) =>
      state = state.copyWith(distanceMeters: meters);

  Future<void> endGame(double distanceMeters, int paintedSegments) async {
    final isNewHighScore = state.score > state.highScore;
    final storage = ref.read(storageServiceProvider);

    final newHighScore = isNewHighScore ? state.score : state.highScore;
    final newTotalCoins = state.totalCoins + state.coins;

    await Future.wait([
      if (isNewHighScore) storage.setHighScore(state.score),
      storage.addCoins(state.coins),
      storage.addDistance(distanceMeters),
      storage.incrementRunCount(),
      if (state.combo > storage.maxCombo) storage.setMaxCombo(state.combo),
    ]);

    ref
        .read(analyticsServiceProvider)
        .logGameOver(score: state.score, distanceMeters: distanceMeters);

    state = state.copyWith(
      status: GameStatus.gameOver,
      highScore: newHighScore,
      totalCoins: newTotalCoins,
      distanceMeters: distanceMeters,
    );
  }

  Future<void> selectColor(PaintColor color) async {
    final index = color.index;
    state = state.copyWith(selectedColor: color);
    await ref.read(storageServiceProvider).setSelectedColor(index);
    ref.read(analyticsServiceProvider).logShopPurchase(color.displayName, 0);
  }

  Future<void> selectTrail(TrailStyle trail) async {
    final index = trail.index;
    state = state.copyWith(selectedTrail: trail);
    await ref.read(storageServiceProvider).setSelectedTrail(index);
  }

  Future<bool> purchaseColor(PaintColor color) async {
    final storage = ref.read(storageServiceProvider);
    final spent = await storage.spendCoins(color.unlockCost);
    if (!spent) return false;

    final newUnlocked = [...state.unlockedColors, color.index];
    await storage.setUnlockedColors(newUnlocked);
    state = state.copyWith(
      unlockedColors: newUnlocked,
      totalCoins: storage.totalCoins,
    );
    ref
        .read(analyticsServiceProvider)
        .logShopPurchase(color.displayName, color.unlockCost);
    return true;
  }

  Future<bool> purchaseTrail(TrailStyle trail) async {
    final storage = ref.read(storageServiceProvider);
    final spent = await storage.spendCoins(trail.unlockCost);
    if (!spent) return false;

    final newUnlocked = [...state.unlockedTrails, trail.index];
    await storage.setUnlockedTrails(newUnlocked);
    state = state.copyWith(
      unlockedTrails: newUnlocked,
      totalCoins: storage.totalCoins,
    );
    return true;
  }

  Future<void> setSfxEnabled(bool enabled) async {
    state = state.copyWith(sfxEnabled: enabled);
    ref.read(audioServiceProvider).setSfxEnabled(enabled);
    await ref.read(storageServiceProvider).setSfxEnabled(enabled);
  }

  Future<void> setMusicEnabled(bool enabled) async {
    state = state.copyWith(musicEnabled: enabled);
    ref.read(audioServiceProvider).setMusicEnabled(enabled);
    await ref.read(storageServiceProvider).setMusicEnabled(enabled);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    state = state.copyWith(hapticsEnabled: enabled);
    ref.read(hapticServiceProvider).setEnabled(enabled);
    await ref.read(storageServiceProvider).setHapticsEnabled(enabled);
  }

  Future<void> applyDoubleCoinReward() async {
    final bonus = state.coins;
    final storage = ref.read(storageServiceProvider);
    await storage.addCoins(bonus);
    state = state.copyWith(totalCoins: storage.totalCoins);
  }
}
