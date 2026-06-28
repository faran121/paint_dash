import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../games/paint_dash/models/paint_color.dart';
import '../games/paint_dash/paint_dash_screen.dart';
import '../games/paint_dash/state/paint_dash_providers.dart';

/// Main menu: branding, best score / coins, play, and audio settings.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paintDashProvider);
    final controller = ref.read(paintDashProvider.notifier);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF3E5F5), Color(0xFFE1F5FE)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _Logo(),
                const SizedBox(height: 8),
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF6A1B9A),
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 40),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _StatCard(
                      icon: Icons.emoji_events_rounded,
                      color: const Color(0xFFFFA000),
                      label: 'Best',
                      value: '${state.highScore}',
                    ),
                    const SizedBox(width: 16),
                    _StatCard(
                      icon: Icons.monetization_on_rounded,
                      color: const Color(0xFFFFB300),
                      label: 'Coins',
                      value: '${state.totalCoins}',
                    ),
                  ],
                ),
                const SizedBox(height: 40),
                _PlayButton(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PaintDashScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Toggle(
                      icon: state.musicEnabled
                          ? Icons.music_note_rounded
                          : Icons.music_off_rounded,
                      active: state.musicEnabled,
                      onTap: () =>
                          controller.setMusicEnabled(!state.musicEnabled),
                    ),
                    const SizedBox(width: 16),
                    _Toggle(
                      icon: state.sfxEnabled
                          ? Icons.volume_up_rounded
                          : Icons.volume_off_rounded,
                      active: state.sfxEnabled,
                      onTap: () => controller.setSfxEnabled(!state.sfxEnabled),
                    ),
                    const SizedBox(width: 16),
                    _Toggle(
                      icon: Icons.vibration_rounded,
                      active: state.hapticsEnabled,
                      onTap: () =>
                          controller.setHapticsEnabled(!state.hapticsEnabled),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final colors = PaintColor.rainbowColors;
    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 5; i++)
            Container(
              width: 18,
              height: 18 + (i.isEven ? 10 : 0),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: colors[i % colors.length],
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF37474F),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF90A4AE)),
          ),
        ],
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF7E57C2),
      borderRadius: BorderRadius.circular(24),
      elevation: 6,
      shadowColor: const Color(0x667E57C2),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 56, vertical: 18),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
              SizedBox(width: 8),
              Text(
                'PLAY',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFF7E57C2) : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(
            icon,
            color: active ? Colors.white : const Color(0xFFB0BEC5),
            size: 24,
          ),
        ),
      ),
    );
  }
}
