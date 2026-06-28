import 'package:audioplayers/audioplayers.dart';
import '../../core/constants/asset_paths.dart';

class AudioService {
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();

  bool _sfxEnabled = true;
  bool _musicEnabled = true;
  bool _initialized = false;

  Future<void> initialize() async {
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    _initialized = true;
  }

  void setSfxEnabled(bool enabled) => _sfxEnabled = enabled;
  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
    if (!enabled) _musicPlayer.stop();
  }

  Future<void> startMusic() async {
    if (!_initialized || !_musicEnabled) return;
    // Non-critical: never let a missing/undecodable track crash gameplay.
    try {
      await _musicPlayer.play(AssetSource(AssetPaths.musicGameplay));
    } catch (_) {}
  }

  Future<void> stopMusic() async => _musicPlayer.stop();

  Future<void> _playSfx(String path) async {
    if (!_sfxEnabled) return;
    try {
      await _sfxPlayer.play(AssetSource(path));
    } catch (_) {}
  }

  Future<void> playColorBoost() => _playSfx(AssetPaths.sfxColorBoost);
  Future<void> playCoinCollect() => _playSfx(AssetPaths.sfxCoinCollect);
  Future<void> playWaterPuddle() => _playSfx(AssetPaths.sfxWaterPuddle);
  Future<void> playEraser() => _playSfx(AssetPaths.sfxEraser);
  Future<void> playRainbowGate() => _playSfx(AssetPaths.sfxRainbowGate);
  Future<void> playGameOver() => _playSfx(AssetPaths.sfxGameOver);
  Future<void> playButtonTap() => _playSfx(AssetPaths.sfxButtonTap);
  Future<void> playCombo() => _playSfx(AssetPaths.sfxCombo);

  Future<void> dispose() async {
    await _sfxPlayer.dispose();
    await _musicPlayer.dispose();
  }
}
