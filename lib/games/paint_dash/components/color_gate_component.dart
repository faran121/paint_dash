import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

/// A full-width gate demanding a specific paint colour. The game checks the
/// player's carried (mixed) colour against [requiredColor] when they cross it:
/// a close match scores big and keeps the combo, a miss splashes the player.
class ColorGateComponent extends PositionComponent {
  ColorGateComponent({required this.requiredColor, required double gameWidth}) {
    size = Vector2(gameWidth * 0.88, 48);
    anchor = Anchor.center;
    position = Vector2(gameWidth / 2, -60);
    priority = 8;
  }

  final Color requiredColor;
  bool _resolved = false;
  double _time = 0;

  /// Returns true once, when the player's row reaches the gate.
  bool tryResolve(double playerY) {
    if (_resolved) return false;
    if ((position.y - playerY).abs() < size.y / 2 + 18) {
      _resolved = true;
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

    // Required-colour band.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(10),
      ),
      Paint()..color = requiredColor.withValues(alpha: 0.92),
    );

    // Diagonal hazard-style chevrons so it reads as a "gate".
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        const Radius.circular(10),
      ),
    );
    final stripe = Paint()..color = const Color(0x22FFFFFF);
    const step = 26.0;
    for (var x = -h; x < w + h; x += step) {
      final shift = sin(_time * 2.0) * 4;
      final path = Path()
        ..moveTo(x + shift, 0)
        ..lineTo(x + h + shift, h)
        ..lineTo(x + h + step * 0.5 + shift, h)
        ..lineTo(x + step * 0.5 + shift, 0)
        ..close();
      canvas.drawPath(path, stripe);
    }
    canvas.restore();

    // Bright animated frame.
    final pulse = 0.6 + 0.4 * sin(_time * 5.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(1.5, 1.5, w - 3, h - 3),
        const Radius.circular(9),
      ),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: pulse)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Centre target swatch so the required colour is unmistakable.
    final cx = w / 2;
    final cy = h / 2;
    canvas.drawCircle(
      Offset(cx, cy),
      h * 0.32,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawCircle(Offset(cx, cy), h * 0.26, Paint()..color = requiredColor);
  }
}
