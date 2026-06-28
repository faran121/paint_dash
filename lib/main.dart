import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'games/paint_dash/state/paint_dash_providers.dart';
import 'services/ads/ads_service.dart';
import 'services/analytics/analytics_service.dart';
import 'services/audio/audio_service.dart';
import 'services/haptics/haptic_service.dart';
import 'services/remote_config/remote_config_service.dart';
import 'services/storage/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Construct services.
  final storage = await StorageService.create();
  final audio = AudioService();
  final haptics = HapticService();
  final analytics = AnalyticsService();
  final ads = PlaceholderAdsService();
  final remoteConfig = RemoteConfigService();

  await Future.wait([
    audio.initialize(),
    analytics.initialize(),
    ads.initialize(),
    remoteConfig.initialize(),
  ]);

  // Apply saved preferences before anything plays.
  audio.setSfxEnabled(storage.sfxEnabled);
  audio.setMusicEnabled(storage.musicEnabled);
  haptics.setEnabled(storage.hapticsEnabled);

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
        audioServiceProvider.overrideWithValue(audio),
        hapticServiceProvider.overrideWithValue(haptics),
        analyticsServiceProvider.overrideWithValue(analytics),
        adsServiceProvider.overrideWithValue(ads),
        remoteConfigServiceProvider.overrideWithValue(remoteConfig),
      ],
      child: const PaintDashApp(),
    ),
  );
}
