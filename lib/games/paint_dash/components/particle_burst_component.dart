import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';

class _Particle {
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.color,
    required this.radius,
  });

  double x, y, vx, vy;
  final Color color;
  final double radius;
  double life = 1.0;
}

class ParticleBurstComponent extends PositionComponent {
  final Color color;
  final int count;
  final double spread;

  final List<_Particle> _particles = [];
  final Random _rng = Random();

  static const double _gravity = 180.0;
  static const double _lifetime = 0.7;

  ParticleBurstComponent({
    required Vector2 worldPosition,
    required this.color,
    this.count = 18,
    this.spread = 80.0,
  }) {
    position = worldPosition;
  }

  @override
  Future<void> onLoad() async {
    priority = 30;
    for (int i = 0; i < count; i++) {
      final angle = _rng.nextDouble() * pi * 2;
      final speed = spread * (0.4 + _rng.nextDouble() * 0.6);
      _particles.add(
        _Particle(
          x: 0,
          y: 0,
          vx: cos(angle) * speed,
          vy: sin(angle) * speed - 60,
          color: Color.lerp(
            color,
            const Color(0xFFFFFFFF),
            _rng.nextDouble() * 0.4,
          )!,
          radius: 3.0 + _rng.nextDouble() * 4.0,
        ),
      );
    }
  }

  @override
  void update(double dt) {
    bool anyAlive = false;
    for (final p in _particles) {
      p.life -= dt / _lifetime;
      if (p.life > 0) {
        p.x += p.vx * dt;
        p.y += p.vy * dt;
        p.vy += _gravity * dt;
        anyAlive = true;
      }
    }
    if (!anyAlive) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    for (final p in _particles) {
      if (p.life <= 0) continue;
      final t = p.life.clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(p.x, p.y),
        p.radius * t,
        Paint()..color = p.color.withValues(alpha: t),
      );
    }
  }
}
