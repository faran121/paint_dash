import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../models/paint_color.dart';

class RainbowGateComponent extends PositionComponent {
  double _time = 0.0;
  bool _triggered = false;

  RainbowGateComponent({required double gameWidth}) {
    size = Vector2(gameWidth * 0.88, 42);
    anchor = Anchor.center;
    position = Vector2(gameWidth / 2, -50);
    priority = 10;
  }

  bool tryTrigger(double playerY) {
    if (_triggered) return false;
    if ((position.y - playerY).abs() < size.y / 2 + 20) {
      _triggered = true;
      return true;
    }
    return false;
  }

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final colors = PaintColor.rainbowColors;
    final segW = w / colors.length;

    // Render rainbow band with animated shimmer
    for (int i = 0; i < colors.length; i++) {
      final shift = sin(_time * 3.0 + i * 0.8) * 4.0;
      canvas.drawRect(
        Rect.fromLTWH(segW * i, shift, segW + 1, h - shift),
        Paint()..color = colors[i].withValues(alpha: 0.9),
      );
    }

    // Glow
    canvas.drawRect(
      Rect.fromLTWH(-8, -4, w + 16, h + 8),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Border
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Sparkle dots
    final rng = Random(_time.floor());
    for (int d = 0; d < 6; d++) {
      final sx = rng.nextDouble() * w;
      final sy = rng.nextDouble() * h;
      final sparklePhase = sin(_time * 8.0 + d * 1.2) * 0.5 + 0.5;
      canvas.drawCircle(
        Offset(sx, sy),
        2.5 * sparklePhase,
        Paint()
          ..color = const Color(
            0xFFFFFFFF,
          ).withValues(alpha: sparklePhase * 0.9),
      );
    }
  }
}
