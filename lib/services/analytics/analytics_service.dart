class AnalyticsService {
  bool _initialized = false;

  Future<void> initialize() async {
    _initialized = true;
  }

  void logEvent(String name, {Map<String, Object>? params}) {
    if (!_initialized) return;
    // TODO: wire up firebase_analytics
  }

  void logGameStart() => logEvent('game_start');
  void logGameOver({required int score, required double distanceMeters}) =>
      logEvent(
        'game_over',
        params: {'score': score, 'distance_meters': distanceMeters.round()},
      );
  void logColorBoostCollected(String colorName) =>
      logEvent('color_boost_collected', params: {'color': colorName});
  void logCoinCollected() => logEvent('coin_collected');
  void logRainbowGate() => logEvent('rainbow_gate');
  void logShopPurchase(String item, int coinCost) =>
      logEvent('shop_purchase', params: {'item': item, 'cost': coinCost});
  void logScreenView(String screenName) =>
      logEvent('screen_view', params: {'screen_name': screenName});
}
