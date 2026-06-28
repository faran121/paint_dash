import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../paint_dash_game.dart';
import '../../../core/constants/game_constants.dart';

class RoadComponent extends PositionComponent
    with HasGameReference<PaintDashGame> {
  double _scrollOffset = 0.0;

  static const double _dashHeight = 22.0;
  static const double _dashGap = 18.0;
  static const double _dashPeriod = _dashHeight + _dashGap;
  static const double _curbWidth = 8.0;

  @override
  int get priority => 0;

  @override
  Future<void> onLoad() async {
    size = game.size;
    position = Vector2.zero();
  }

  @override
  void update(double dt) {
    _scrollOffset = (_scrollOffset + game.scrollSpeed * dt) % _dashPeriod;
  }

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final h = game.size.y;
    final roadLeft = w * (1 - GameConstants.roadWidthRatio) / 2;
    final roadRight = w - roadLeft;
    final roadW = roadRight - roadLeft;
    final laneW = roadW / GameConstants.laneCount;

    // Off-road side panels
    canvas.drawRect(
      Rect.fromLTWH(0, 0, roadLeft, h),
      Paint()..color = const Color(0xFFD0D0D0),
    );
    canvas.drawRect(
      Rect.fromLTWH(roadRight, 0, w - roadRight, h),
      Paint()..color = const Color(0xFFD0D0D0),
    );

    // Road surface
    canvas.drawRect(
      Rect.fromLTWH(roadLeft, 0, roadW, h),
      Paint()..color = const Color(0xFFF8F8F8),
    );

    // Curbs
    canvas.drawRect(
      Rect.fromLTWH(roadLeft, 0, _curbWidth, h),
      Paint()..color = const Color(0xFF888888),
    );
    canvas.drawRect(
      Rect.fromLTWH(roadRight - _curbWidth, 0, _curbWidth, h),
      Paint()..color = const Color(0xFF888888),
    );

    // Lane dashes
    _drawDashedLine(canvas, roadLeft + laneW, h);
    _drawDashedLine(canvas, roadLeft + laneW * 2, h);

    // Subtle road texture gradient at bottom for depth
    final depthShader = Gradient.linear(
      Offset(0, h * 0.6),
      Offset(0, h),
      const [Color(0x00000000), Color(0x12000000)],
    );
    canvas.drawRect(
      Rect.fromLTWH(roadLeft, h * 0.6, roadW, h * 0.4),
      Paint()..shader = depthShader,
    );
  }

  void _drawDashedLine(Canvas canvas, double x, double h) {
    final paint = Paint()
      ..color = const Color(0xFFBBBBBB)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    double y = -_dashPeriod + _scrollOffset;
    while (y < h + _dashPeriod) {
      canvas.drawLine(
        Offset(x, max(0, y)),
        Offset(x, min(h, y + _dashHeight)),
        paint,
      );
      y += _dashPeriod;
    }
  }
}
