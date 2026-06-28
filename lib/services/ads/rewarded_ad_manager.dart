import 'ads_service.dart';

class RewardedAdManager {
  RewardedAdManager({required AdsService adsService})
    : _adsService = adsService;

  final AdsService _adsService;

  Future<bool> showReviveAd() => _adsService.showRewardedAd();
  Future<bool> showDoubleCoinAd() => _adsService.showRewardedAd();
}
