import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../models/lane.dart';

class WaterPuddleComponent extends PositionComponent {
  final Lane lane;
  double _time = 0.0;
  bool _triggered = false;

  WaterPuddleComponent({required this.lane, required double gameWidth}) {
    const w = 70.0;
    const h = 30.0;
    size = Vector2(w, h);
    anchor = Anchor.center;
    position = Vector2(lane.getX(gameWidth), -h);
    priority = 10;
  }

  bool tryTrigger(double playerX, double playerY) {
    if (_triggered) return false;
    final dx = (position.x - playerX).abs();
    final dy = (position.y - playerY).abs();
    if (dx < size.x / 2 + 8 && dy < size.y / 2 + 12) {
      _triggered = true;
      return true;
    }
    return false;
  }

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final ripple = sin(_time * 3.0) * 0.08;
    final w = size.x + ripple * 10;
    final h = size.y + ripple * 4;
    final cx = size.x / 2;
    final cy = size.y / 2;

    // Puddle base
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: w, height: h),
      Paint()..color = const Color(0xFF90CAF9).withValues(alpha: 0.75),
    );

    // Surface sheen
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.1, cy - h * 0.15),
        width: w * 0.4,
        height: h * 0.3,
      ),
      Paint()..color = const Color(0xAAFFFFFF),
    );

    // Ripple rings
    for (int i = 0; i < 2; i++) {
      final phase = (_time * 2.0 + i * 0.7) % 1.0;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, cy),
          width: w * (0.4 + phase * 0.6),
          height: h * (0.4 + phase * 0.6),
        ),
        Paint()
          ..color = const Color(0xFF42A5F5).withValues(alpha: (1 - phase) * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }
}
