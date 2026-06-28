import 'dart:ui';
import 'package:flame/components.dart';

/// Visual decoration that appears briefly — shows the road forking into two
/// paths. No game-logic effect beyond aesthetics; the player just picks a lane.
class SplitLaneComponent extends PositionComponent {
  double _time = 0.0;
  static const double _lifetime = 2.5;

  SplitLaneComponent({required double gameWidth}) {
    size = Vector2(gameWidth * 0.88, 60);
    anchor = Anchor.center;
    position = Vector2(gameWidth / 2, -70);
    priority = 5;
  }

  @override
  void update(double dt) {
    _time += dt;
    if (_time > _lifetime) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final alpha = ((_lifetime - _time) / _lifetime).clamp(0.0, 1.0);
    final w = size.x;
    final h = size.y;

    final forkPaint = Paint()
      ..color = const Color(0xFFBBBBBB).withValues(alpha: alpha * 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    // Left fork arrow
    final leftPath = Path()
      ..moveTo(w / 2, h * 0.1)
      ..quadraticBezierTo(w * 0.2, h * 0.5, w * 0.15, h * 0.9);
    canvas.drawPath(leftPath, forkPaint);

    // Right fork arrow
    final rightPath = Path()
      ..moveTo(w / 2, h * 0.1)
      ..quadraticBezierTo(w * 0.8, h * 0.5, w * 0.85, h * 0.9);
    canvas.drawPath(rightPath, forkPaint);

    // Arrow heads
    _drawArrow(canvas, w * 0.15, h * 0.9, alpha);
    _drawArrow(canvas, w * 0.85, h * 0.9, alpha);
  }

  void _drawArrow(Canvas canvas, double x, double y, double alpha) {
    final paint = Paint()
      ..color = const Color(0xFF888888).withValues(alpha: alpha * 0.7);
    final path = Path()
      ..moveTo(x, y)
      ..lineTo(x - 8, y - 12)
      ..lineTo(x + 8, y - 12)
      ..close();
    canvas.drawPath(path, paint);
  }
}
