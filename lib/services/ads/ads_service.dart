abstract interface class AdsService {
  Future<void> initialize();
  Future<void> loadInterstitial();
  Future<void> showInterstitial();
  Future<void> loadRewardedAd();
  Future<bool> showRewardedAd();
  void dispose();
}

class PlaceholderAdsService implements AdsService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> loadInterstitial() async {}

  @override
  Future<void> showInterstitial() async {}

  @override
  Future<void> loadRewardedAd() async {}

  @override
  Future<bool> showRewardedAd() async => true;

  @override
  void dispose() {}
}
