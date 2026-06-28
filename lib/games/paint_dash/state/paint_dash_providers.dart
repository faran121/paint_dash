import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/storage/storage_service.dart';
import '../../../services/analytics/analytics_service.dart';
import '../../../services/audio/audio_service.dart';
import '../../../services/haptics/haptic_service.dart';
import '../../../services/ads/ads_service.dart';
import '../../../services/remote_config/remote_config_service.dart';
import 'paint_dash_controller.dart';
import 'paint_dash_state.dart';

// Service providers — overridden in main()
final storageServiceProvider = Provider<StorageService>(
  (_) => throw UnimplementedError(),
);
final analyticsServiceProvider = Provider<AnalyticsService>(
  (_) => throw UnimplementedError(),
);
final audioServiceProvider = Provider<AudioService>(
  (_) => throw UnimplementedError(),
);
final hapticServiceProvider = Provider<HapticService>(
  (_) => throw UnimplementedError(),
);
final adsServiceProvider = Provider<AdsService>(
  (_) => throw UnimplementedError(),
);
final remoteConfigServiceProvider = Provider<RemoteConfigService>(
  (_) => throw UnimplementedError(),
);

// Game state provider
final paintDashProvider = NotifierProvider<PaintDashController, PaintDashState>(
  PaintDashController.new,
);
