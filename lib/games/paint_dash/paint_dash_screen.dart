import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'paint_dash_game.dart';
import 'state/paint_dash_providers.dart';
import 'state/paint_dash_state.dart';

/// Hosts the [PaintDashGame] and its Flutter overlays (HUD, pause, game over).
class PaintDashScreen extends ConsumerStatefulWidget {
  const PaintDashScreen({super.key});

  @override
  ConsumerState<PaintDashScreen> createState() => _PaintDashScreenState();
}

class _PaintDashScreenState extends ConsumerState<PaintDashScreen> {
  late final PaintDashGame _game;

  // Swipe tracking — distance-based so even a slow drag switches lanes, and a
  // long drag can step across multiple lanes.
  double _dragDx = 0;
  static const _swipeThreshold = 40.0;

  @override
  void initState() {
    super.initState();
    final state = ref.read(paintDashProvider);
    _game = PaintDashGame(
      controller: ref.read(paintDashProvider.notifier),
      audio: ref.read(audioServiceProvider),
      hapticService: ref.read(hapticServiceProvider),
      initialColor: state.selectedColor,
      trailStyle: state.selectedTrail,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => _game.handleTap(d.localPosition.dx),
        onHorizontalDragStart: (_) => _dragDx = 0,
        onHorizontalDragUpdate: (d) {
          _dragDx += d.delta.dx;
          if (_dragDx <= -_swipeThreshold) {
            _game.moveLeft();
            _dragDx = 0;
          } else if (_dragDx >= _swipeThreshold) {
            _game.moveRight();
            _dragDx = 0;
          }
        },
        child: GameWidget<PaintDashGame>(
          game: _game,
          overlayBuilderMap: {
            PaintDashGame.hudOverlay: (_, game) => _HudOverlay(game: game),
            PaintDashGame.tapStartOverlay: (_, _) => const _TapStartOverlay(),
            PaintDashGame.pauseOverlay: (_, game) => _PauseOverlay(game: game),
            PaintDashGame.gameOverOverlay: (_, game) =>
                _GameOverOverlay(game: game),
          },
          initialActiveOverlays: const [
            PaintDashGame.hudOverlay,
            PaintDashGame.tapStartOverlay,
          ],
        ),
      ),
    );
  }
}

// ── HUD ──────────────────────────────────────────────────────────────────────

class _HudOverlay extends ConsumerWidget {
  const _HudOverlay({required this.game});

  final PaintDashGame game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paintDashProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Pill(
                  icon: Icons.star_rounded,
                  color: const Color(0xFF7E57C2),
                  label: '${state.score}',
                ),
                const SizedBox(height: 6),
                _Pill(
                  icon: Icons.monetization_on_rounded,
                  color: const Color(0xFFFFA000),
                  label: '${state.coins}',
                ),
                if (state.combo > 1) ...[
                  const SizedBox(height: 6),
                  _Pill(
                    icon: Icons.local_fire_department_rounded,
                    color: const Color(0xFFE53935),
                    label: 'x${state.combo}',
                  ),
                ],
              ],
            ),
            Expanded(
              child: Center(
                child: state.status == GameStatus.running
                    ? _MatchBar(game: game)
                    : const SizedBox.shrink(),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Pill(
                  icon: Icons.straighten_rounded,
                  color: const Color(0xFF455A64),
                  label: '${state.distanceMeters.floor()} m',
                ),
                const SizedBox(height: 6),
                if (state.status == GameStatus.running)
                  _IconButtonChip(icon: Icons.pause_rounded, onTap: game.pause),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows the gate's required colour next to the player's carried (mixed)
/// colour — the heart of the mix-to-match loop. Rebuilds with the HUD (~10/s).
class _MatchBar extends StatelessWidget {
  const _MatchBar({required this.game});

  final PaintDashGame game;

  @override
  Widget build(BuildContext context) {
    final target = game.targetColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'MIX TO MATCH',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              color: Color(0xFF90A4AE),
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Swatch(color: target ?? const Color(0xFFE0E0E0)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: Color(0xFF90A4AE),
                ),
              ),
              _Swatch(color: game.carriedColor),
            ],
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.color, required this.label});

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconButtonChip extends StatelessWidget {
  const _IconButtonChip({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: const Color(0xFF455A64), size: 24),
        ),
      ),
    );
  }
}

// ── Tap to start ─────────────────────────────────────────────────────────────

class _TapStartOverlay extends StatelessWidget {
  const _TapStartOverlay();

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.touch_app_rounded, size: 64, color: Color(0xFF7E57C2)),
            SizedBox(height: 12),
            Text(
              'Tap to start',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF455A64),
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Tap left / right to switch lanes',
              style: TextStyle(fontSize: 15, color: Color(0xFF78909C)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pause ────────────────────────────────────────────────────────────────────

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({required this.game});

  final PaintDashGame game;

  @override
  Widget build(BuildContext context) {
    return _ModalScrim(
      title: 'Paused',
      children: [
        _MenuButton(
          label: 'Resume',
          icon: Icons.play_arrow_rounded,
          color: const Color(0xFF66BB6A),
          onTap: game.resume,
        ),
        const SizedBox(height: 12),
        _MenuButton(
          label: 'Quit',
          icon: Icons.home_rounded,
          color: const Color(0xFFEF5350),
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

// ── Game over ────────────────────────────────────────────────────────────────

class _GameOverOverlay extends ConsumerWidget {
  const _GameOverOverlay({required this.game});

  final PaintDashGame game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(paintDashProvider);
    final isHighScore = state.score >= state.highScore && state.score > 0;
    return _ModalScrim(
      title: 'Game Over',
      children: [
        if (isHighScore)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text(
              '★ New best! ★',
              style: TextStyle(
                color: Color(0xFFFFA000),
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        _StatRow(label: 'Score', value: '${state.score}'),
        _StatRow(label: 'Best', value: '${state.highScore}'),
        _StatRow(label: 'Coins', value: '+${state.coins}'),
        _StatRow(label: 'Distance', value: '${state.distanceMeters.floor()} m'),
        const SizedBox(height: 16),
        _MenuButton(
          label: 'Play again',
          icon: Icons.refresh_rounded,
          color: const Color(0xFF66BB6A),
          onTap: game.restart,
        ),
        const SizedBox(height: 12),
        _MenuButton(
          label: 'Home',
          icon: Icons.home_rounded,
          color: const Color(0xFF42A5F5),
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF78909C), fontSize: 16),
            ),
          ),
          SizedBox(
            width: 90,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Color(0xFF37474F),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared modal pieces ──────────────────────────────────────────────────────

class _ModalScrim extends StatelessWidget {
  const _ModalScrim({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0x99000000),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF37474F),
                ),
              ),
              const SizedBox(height: 20),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
