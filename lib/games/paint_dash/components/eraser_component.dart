import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../models/lane.dart';

class EraserComponent extends PositionComponent {
  final Lane lane;
  double _time = 0.0;
  bool _triggered = false;

  EraserComponent({required this.lane, required double gameWidth}) {
    size = Vector2(48, 28);
    anchor = Anchor.center;
    position = Vector2(lane.getX(gameWidth), -30);
    priority = 10;
  }

  bool tryTrigger(double playerX, double playerY) {
    if (_triggered) return false;
    final dx = (position.x - playerX).abs();
    final dy = (position.y - playerY).abs();
    if (dx < size.x / 2 + 8 && dy < size.y / 2 + 14) {
      _triggered = true;
      return true;
    }
    return false;
  }

  @override
  void update(double dt) => _time += dt;

  @override
  void render(Canvas canvas) {
    final wobble = sin(_time * 6.0) * 2.0;
    final w = size.x;
    final h = size.y;

    canvas.save();
    canvas.translate(w / 2, h / 2 + wobble);
    canvas.rotate(sin(_time * 3.0) * 0.08);
    canvas.translate(-w / 2, -h / 2);

    // Eraser body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFF8BBD9),
    );

    // Label stripe
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, h * 0.6, w, h * 0.4),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFF48FB1),
    );

    // Border
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(5),
      ),
      Paint()
        ..color = const Color(0xFFE91E63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // X mark
    final crossPaint = Paint()
      ..color = const Color(0xFFE91E63)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.35, h * 0.25),
      Offset(w * 0.65, h * 0.55),
      crossPaint,
    );
    canvas.drawLine(
      Offset(w * 0.65, h * 0.25),
      Offset(w * 0.35, h * 0.55),
      crossPaint,
    );

    canvas.restore();
  }
}
