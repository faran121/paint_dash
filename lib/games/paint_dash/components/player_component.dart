import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import '../paint_dash_game.dart';
import '../models/paint_color.dart';
import '../models/lane.dart';
import '../../../core/constants/game_constants.dart';

class PlayerComponent extends PositionComponent
    with HasGameReference<PaintDashGame>, CollisionCallbacks {
  PaintColor currentColor;
  Lane currentLane;

  /// Live ARGB paint the drop is carrying. Colour boosts mix into it; until the
  /// player mixes anything it falls back to the selected [currentColor].
  Color? _mixedPaint;
  Color get paintColor => _mixedPaint ?? currentColor.color;
  void mixWith(Color c) => _mixedPaint = Color.lerp(paintColor, c, 0.55)!;
  void resetPaint() => _mixedPaint = null;

  double _wobbleTime = 0.0;
  double _squishX = 1.0;
  double _squishY = 1.0;
  double _shakeTimer = 0.0;
  double _flashTimer = 0.0;
  Color _flashColor = const Color(0xFFFFFFFF);
  double _collectPulse = 0.0;

  // Lane switching
  double _targetX = 0.0;
  bool _switching = false;

  late RectangleHitbox _hitbox;

  PlayerComponent({required this.currentColor, required this.currentLane});

  double get currentLaneWidth => Lane.laneWidth(game.size.x);

  @override
  Future<void> onLoad() async {
    size = Vector2(GameConstants.playerWidth, GameConstants.playerHeight);
    anchor = Anchor.center;

    position = Vector2(
      currentLane.getX(game.size.x),
      game.size.y * GameConstants.playerYRatio,
    );
    _targetX = position.x;

    _hitbox = RectangleHitbox(
      size: Vector2(size.x * 0.6, size.y * 0.5),
      anchor: Anchor.center,
      position: Vector2(size.x / 2, size.y * 0.55),
    );
    add(_hitbox);
    priority = 20;
  }

  void switchLane(Lane newLane) {
    if (newLane == currentLane) return;
    currentLane = newLane;
    _targetX = newLane.getX(game.size.x);
    _switching = true;
    game.hapticService.selection();
  }

  void triggerCollectEffect(Color flashColor) {
    _flashColor = flashColor;
    _flashTimer = 0.3;
    _collectPulse = 0.35;
    _squishX = 1.25;
    _squishY = 0.8;
  }

  void triggerHitEffect() {
    _flashColor = const Color(0xFF2196F3);
    _flashTimer = 0.4;
    _shakeTimer = GameConstants.shakeDuration;
    _squishX = 0.8;
    _squishY = 1.3;
  }

  void triggerEraseEffect() {
    _flashColor = const Color(0xFFFFFFFF);
    _flashTimer = 0.25;
  }

  @override
  void update(double dt) {
    _wobbleTime += dt;

    // Smooth lane switch
    if (_switching) {
      position.x +=
          (_targetX - position.x) * GameConstants.laneSwitchSpeed * dt;
      if ((position.x - _targetX).abs() < 1.0) {
        position.x = _targetX;
        _switching = false;
      }
    }

    // Shake offset
    if (_shakeTimer > 0) {
      _shakeTimer -= dt;
      final t = (_shakeTimer / GameConstants.shakeDuration).clamp(0.0, 1.0);
      position.x =
          _targetX + sin(_shakeTimer * 30) * GameConstants.shakeAmplitude * t;
      if (_shakeTimer <= 0) position.x = _targetX;
    }

    // Squish recovery
    _squishX += (1.0 - _squishX) * 14.0 * dt;
    _squishY += (1.0 - _squishY) * 14.0 * dt;

    // Flash timer
    if (_flashTimer > 0) _flashTimer = max(0, _flashTimer - dt);

    // Collect pulse
    if (_collectPulse > 0) _collectPulse = max(0, _collectPulse - dt * 2.5);
  }

  @override
  void render(Canvas canvas) {
    final w = size.x;
    final h = size.y;
    final cx = w / 2;

    canvas.save();
    canvas.translate(cx, h * 0.5);
    canvas.scale(_squishX, _squishY);
    canvas.translate(-cx, -h * 0.5);

    // Idle wobble via slight lean
    final wobble = sin(_wobbleTime * 4.2) * 0.04;
    canvas.translate(cx, h * 0.5);
    canvas.scale(1.0 + wobble, 1.0 - wobble * 0.5);
    canvas.translate(-cx, -h * 0.5);

    _drawShadow(canvas, w, h);
    _drawDrop(canvas, w, h);
    _drawShine(canvas, w, h);
    _drawFace(canvas, w, h);

    // Collect pulse ring
    if (_collectPulse > 0) {
      final ringRadius = (w * 0.7) + _collectPulse * w;
      canvas.drawCircle(
        Offset(cx, h * 0.42),
        ringRadius,
        Paint()
          ..color = _flashColor.withValues(alpha: _collectPulse * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }

    // Flash overlay
    if (_flashTimer > 0) {
      final t = (_flashTimer / 0.4).clamp(0.0, 1.0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, h),
          Radius.circular(w / 2),
        ),
        Paint()..color = _flashColor.withValues(alpha: t * 0.38),
      );
    }

    canvas.restore();
  }

  void _drawShadow(Canvas canvas, double w, double h) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.93),
        width: w * 0.75,
        height: h * 0.12,
      ),
      Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  void _drawDrop(Canvas canvas, double w, double h) {
    final dropColor = game.isRainbow
        ? _rainbowColorAt(_wobbleTime)
        : paintColor;

    final path = Path();
    final tipX = w / 2;
    final tipY = h * 0.88;
    final bodyTop = h * 0.0;
    final bodyRadius = w * 0.5;
    final bodyCenter = Offset(tipX, bodyTop + bodyRadius);

    // Circle body
    path.addOval(Rect.fromCircle(center: bodyCenter, radius: bodyRadius));

    // Teardrop point
    path.moveTo(tipX - w * 0.28, bodyTop + bodyRadius * 1.15);
    path.quadraticBezierTo(tipX - w * 0.08, tipY, tipX, tipY);
    path.quadraticBezierTo(
      tipX + w * 0.08,
      tipY,
      tipX + w * 0.28,
      bodyTop + bodyRadius * 1.15,
    );

    canvas.drawPath(path, Paint()..color = dropColor);

    // Outer glow
    canvas.drawPath(
      path,
      Paint()
        ..color = dropColor.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  void _drawShine(Canvas canvas, double w, double h) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.35, h * 0.18),
        width: w * 0.28,
        height: h * 0.15,
      ),
      Paint()..color = const Color(0x88FFFFFF),
    );
  }

  void _drawFace(Canvas canvas, double w, double h) {
    final eyePaint = Paint()..color = const Color(0xFF1A1A1A);
    canvas.drawCircle(Offset(w * 0.36, h * 0.3), 3.0, eyePaint);
    canvas.drawCircle(Offset(w * 0.64, h * 0.3), 3.0, eyePaint);

    final smilePath = Path();
    smilePath.moveTo(w * 0.32, h * 0.42);
    smilePath.quadraticBezierTo(w * 0.5, h * 0.52, w * 0.68, h * 0.42);
    canvas.drawPath(
      smilePath,
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  Color _rainbowColorAt(double t) {
    final colors = PaintColor.rainbowColors;
    final phase = (t * 3.0) % colors.length;
    final i = phase.floor() % colors.length;
    final j = (i + 1) % colors.length;
    return Color.lerp(colors[i], colors[j], phase - phase.floor())!;
  }
}
