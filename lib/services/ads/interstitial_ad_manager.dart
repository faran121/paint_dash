import '../../core/constants/app_constants.dart';
import 'ads_service.dart';

class InterstitialAdManager {
  InterstitialAdManager({required AdsService adsService})
    : _adsService = adsService;

  final AdsService _adsService;
  int _runsSinceLastAd = 0;

  Future<void> onRunCompleted() async {
    _runsSinceLastAd++;
    if (_runsSinceLastAd >= AppConstants.interstitialRunInterval) {
      _runsSinceLastAd = 0;
      await _adsService.showInterstitial();
      await _adsService.loadInterstitial();
    }
  }
}
