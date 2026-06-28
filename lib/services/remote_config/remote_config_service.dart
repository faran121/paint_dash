class RemoteConfigService {
  bool _initialized = false;

  Future<void> initialize() async {
    _initialized = true;
  }

  double get baseScrollSpeed => _getDouble('base_scroll_speed', 280.0);
  double get maxScrollSpeed => _getDouble('max_scroll_speed', 680.0);
  int get coinShopColorCost => _getInt('coin_shop_color_cost', 200);
  int get coinShopTrailCost => _getInt('coin_shop_trail_cost', 300);

  double _getDouble(String key, double defaultValue) {
    if (!_initialized) return defaultValue;
    // TODO: wire up firebase_remote_config
    return defaultValue;
  }

  int _getInt(String key, int defaultValue) {
    if (!_initialized) return defaultValue;
    // TODO: wire up firebase_remote_config
    return defaultValue;
  }
}
