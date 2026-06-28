import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../models/paint_color.dart';
import '../models/lane.dart';

class ColorBoostComponent extends PositionComponent {
  final PaintColor color;
  final Lane lane;
  double _time = 0.0;
  bool _collected = false;

  static const double _radius = 20.0;

  ColorBoostComponent({
    required this.color,
    required this.lane,
    required double gameWidth,
  }) {
    size = Vector2.all(_radius * 2);
    anchor = Anchor.center;
    position = Vector2(lane.getX(gameWidth), -_radius * 2);
    priority = 10;
  }

  @override
  void update(double dt) {
    _time += dt;
  }

  bool tryCollect(double playerX, double playerY) {
    if (_collected) return false;
    final dx = (position.x - playerX).abs();
    final dy = (position.y - playerY).abs();
    if (dx < _radius + 10 && dy < _radius + 18) {
      _collected = true;
      return true;
    }
    return false;
  }

  @override
  void render(Canvas canvas) {
    final pulse = 0.88 + 0.12 * sin(_time * 4.0);
    final r = _radius * pulse;

    // Outer glow
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      r + 8,
      Paint()
        ..color = color.color.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Main circle
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      r,
      Paint()..color = color.color,
    );

    // Shine
    canvas.drawCircle(
      Offset(size.x / 2 - r * 0.3, size.y / 2 - r * 0.3),
      r * 0.28,
      Paint()..color = const Color(0x88FFFFFF),
    );

    // Paint stroke ring
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      r,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }
}
