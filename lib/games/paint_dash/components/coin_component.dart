import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../models/lane.dart';

class CoinComponent extends PositionComponent {
  final Lane lane;
  double _time = 0.0;
  bool _collected = false;

  static const double _radius = 14.0;

  CoinComponent({required this.lane, required double gameWidth}) {
    size = Vector2.all(_radius * 2);
    anchor = Anchor.center;
    position = Vector2(lane.getX(gameWidth), -_radius * 2);
    priority = 10;
  }

  bool tryCollect(double playerX, double playerY) {
    if (_collected) return false;
    final dx = (position.x - playerX).abs();
    final dy = (position.y - playerY).abs();
    if (dx < _radius + 10 && dy < _radius + 16) {
      _collected = true;
      return true;
    }
    return false;
  }

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final bounce = sin(_time * 5.0) * 2.0;
    final cx = size.x / 2;
    final cy = size.y / 2 + bounce;

    // Glow
    canvas.drawCircle(
      Offset(cx, cy),
      _radius + 5,
      Paint()
        ..color = const Color(0xFFFFD700).withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Body
    canvas.drawCircle(
      Offset(cx, cy),
      _radius,
      Paint()..color = const Color(0xFFFFD700),
    );

    // Shine
    canvas.drawCircle(
      Offset(cx - _radius * 0.3, cy - _radius * 0.3),
      _radius * 0.28,
      Paint()..color = const Color(0x99FFFFFF),
    );

    // Coin rim
    canvas.drawCircle(
      Offset(cx, cy),
      _radius,
      Paint()
        ..color = const Color(0xFFFFA000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }
}
