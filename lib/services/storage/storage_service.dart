import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  // Keys
  static const _keyHighScore = 'high_score';
  static const _keyTotalCoins = 'total_coins';
  static const _keySelectedColor = 'selected_color';
  static const _keySelectedTrail = 'selected_trail';
  static const _keyUnlockedColors = 'unlocked_colors';
  static const _keyUnlockedTrails = 'unlocked_trails';
  static const _keyTotalDistance = 'total_distance';
  static const _keyTotalBoosts = 'total_boosts';
  static const _keyMaxCombo = 'max_combo';
  static const _keyRunCount = 'run_count';
  static const _keySfxEnabled = 'sfx_enabled';
  static const _keyMusicEnabled = 'music_enabled';
  static const _keyHapticsEnabled = 'haptics_enabled';

  int get highScore => _prefs.getInt(_keyHighScore) ?? 0;
  Future<void> setHighScore(int v) => _prefs.setInt(_keyHighScore, v);

  int get totalCoins => _prefs.getInt(_keyTotalCoins) ?? 0;
  Future<void> setTotalCoins(int v) => _prefs.setInt(_keyTotalCoins, v);
  Future<void> addCoins(int amount) => setTotalCoins(totalCoins + amount);
  Future<bool> spendCoins(int amount) async {
    if (totalCoins < amount) return false;
    await setTotalCoins(totalCoins - amount);
    return true;
  }

  int get selectedColor => _prefs.getInt(_keySelectedColor) ?? 0;
  Future<void> setSelectedColor(int v) => _prefs.setInt(_keySelectedColor, v);

  int get selectedTrail => _prefs.getInt(_keySelectedTrail) ?? 0;
  Future<void> setSelectedTrail(int v) => _prefs.setInt(_keySelectedTrail, v);

  List<int> get unlockedColors {
    final raw = _prefs.getStringList(_keyUnlockedColors);
    if (raw == null) return [0];
    return raw.map(int.parse).toList();
  }

  Future<void> setUnlockedColors(List<int> v) => _prefs.setStringList(
    _keyUnlockedColors,
    v.map((e) => e.toString()).toList(),
  );

  List<int> get unlockedTrails {
    final raw = _prefs.getStringList(_keyUnlockedTrails);
    if (raw == null) return [0];
    return raw.map(int.parse).toList();
  }

  Future<void> setUnlockedTrails(List<int> v) => _prefs.setStringList(
    _keyUnlockedTrails,
    v.map((e) => e.toString()).toList(),
  );

  double get totalDistance => _prefs.getDouble(_keyTotalDistance) ?? 0.0;
  Future<void> addDistance(double meters) =>
      _prefs.setDouble(_keyTotalDistance, totalDistance + meters);

  int get totalBoosts => _prefs.getInt(_keyTotalBoosts) ?? 0;
  Future<void> addBoosts(int count) =>
      _prefs.setInt(_keyTotalBoosts, totalBoosts + count);

  int get maxCombo => _prefs.getInt(_keyMaxCombo) ?? 0;
  Future<void> setMaxCombo(int v) => _prefs.setInt(_keyMaxCombo, v);

  int get runCount => _prefs.getInt(_keyRunCount) ?? 0;
  Future<void> incrementRunCount() => _prefs.setInt(_keyRunCount, runCount + 1);

  bool get sfxEnabled => _prefs.getBool(_keySfxEnabled) ?? true;
  Future<void> setSfxEnabled(bool v) => _prefs.setBool(_keySfxEnabled, v);

  bool get musicEnabled => _prefs.getBool(_keyMusicEnabled) ?? true;
  Future<void> setMusicEnabled(bool v) => _prefs.setBool(_keyMusicEnabled, v);

  bool get hapticsEnabled => _prefs.getBool(_keyHapticsEnabled) ?? true;
  Future<void> setHapticsEnabled(bool v) =>
      _prefs.setBool(_keyHapticsEnabled, v);
}
