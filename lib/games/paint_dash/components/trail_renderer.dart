import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../paint_dash_game.dart';
import '../models/paint_color.dart';
import '../models/trail_style.dart';
import '../../../core/constants/game_constants.dart';

class TrailPoint {
  TrailPoint({required this.x, required this.color, required this.laneWidth});

  final double x;
  final Color color;
  final double laneWidth;
  double age = 0.0;
  bool washed = false;
  double washOpacity = 1.0;
}

class TrailRenderer extends PositionComponent
    with HasGameReference<PaintDashGame> {
  final List<TrailPoint> _points = [];
  double _accumulator = 0.0;
  TrailStyle trailStyle;
  double _rainbowTime = 0.0;

  TrailRenderer({required this.trailStyle});

  @override
  int get priority => 1;

  @override
  Future<void> onLoad() async {
    size = game.size;
    position = Vector2.zero();
  }

  void addPoint(double x, Color color, double laneWidth) {
    _points.add(TrailPoint(x: x, color: color, laneWidth: laneWidth));
  }

  void applyWash() {
    // Wash the most recent segments (within washRadius above player)
    final washAgeCut = GameConstants.washRadius / game.scrollSpeed;
    for (final p in _points) {
      if (p.age < washAgeCut) {
        p.washed = true;
      }
    }
  }

  void clearAll() => _points.clear();

  int get paintedSegmentCount => _points.where((p) => !p.washed).length;

  @override
  void update(double dt) {
    _rainbowTime += dt;
    _accumulator += dt;

    // Age all points and fade washed ones
    for (final p in _points) {
      p.age += dt;
      if (p.washed) {
        p.washOpacity = max(0.0, p.washOpacity - dt * 3.0);
      }
    }

    // Remove fully-aged or fully-faded points
    _points.removeWhere(
      (p) =>
          p.age > GameConstants.trailMaxAge || (p.washed && p.washOpacity <= 0),
    );

    // Add new point every interval
    if (_accumulator >= GameConstants.trailPointIntervalSec) {
      _accumulator -= GameConstants.trailPointIntervalSec;
      final player = game.player;
      final color = game.isRainbow
          ? _rainbowColorAt(_rainbowTime)
          : player.paintColor.withValues(alpha: 0.88);
      addPoint(player.position.x, color, player.currentLaneWidth);
    }
  }

  Color _rainbowColorAt(double t) {
    final colors = PaintColor.rainbowColors;
    final phase = (t * 2.0) % colors.length;
    final i = phase.floor() % colors.length;
    final j = (i + 1) % colors.length;
    return Color.lerp(colors[i], colors[j], phase - phase.floor())!;
  }

  @override
  void render(Canvas canvas) {
    if (_points.isEmpty) return;

    final playerY = game.player.position.y;

    switch (trailStyle) {
      case TrailStyle.classic:
        _renderClassic(canvas, playerY);
      case TrailStyle.splatter:
        _renderSplatter(canvas, playerY);
      case TrailStyle.drips:
        _renderDrips(canvas, playerY);
      case TrailStyle.waves:
        _renderWaves(canvas, playerY);
      case TrailStyle.neon:
        _renderNeon(canvas, playerY);
    }
  }

  void _renderClassic(Canvas canvas, double playerY) {
    for (int i = 0; i < _points.length; i++) {
      final p = _points[i];
      final segY = playerY - p.age * game.scrollSpeed;
      if (segY < -40 || segY > playerY + 4) continue;

      final nextAge = i + 1 < _points.length
          ? _points[i + 1].age
          : p.age + GameConstants.trailPointIntervalSec;
      final bottomY = playerY - nextAge * game.scrollSpeed;

      final halfW = (p.laneWidth * GameConstants.trailLaneWidthFraction) / 2;
      final opacity = p.washed ? p.washOpacity * 0.3 : 0.88;
      final paint = Paint()..color = p.color.withValues(alpha: opacity);

      canvas.drawRect(
        Rect.fromLTRB(p.x - halfW, segY, p.x + halfW, bottomY + 1),
        paint,
      );
    }
  }

  void _renderSplatter(Canvas canvas, double playerY) {
    final rng = Random(42);
    for (int i = 0; i < _points.length; i++) {
      final p = _points[i];
      final segY = playerY - p.age * game.scrollSpeed;
      if (segY < -40 || segY > playerY + 4) continue;

      final halfW = (p.laneWidth * GameConstants.trailLaneWidthFraction) / 2;
      final opacity = p.washed ? p.washOpacity * 0.25 : 0.82;
      final paint = Paint()..color = p.color.withValues(alpha: opacity);

      // Central strip
      canvas.drawRect(
        Rect.fromLTRB(p.x - halfW * 0.7, segY, p.x + halfW * 0.7, segY + 2),
        paint,
      );

      // Random splatter dots
      if (i % 3 == 0) {
        for (int d = 0; d < 3; d++) {
          final dx = (rng.nextDouble() - 0.5) * halfW * 2.4;
          final dy = rng.nextDouble() * 8;
          final radius = 1.5 + rng.nextDouble() * 3;
          canvas.drawCircle(
            Offset(p.x + dx, segY + dy),
            radius,
            Paint()..color = p.color.withValues(alpha: opacity * 0.7),
          );
        }
      }
    }
  }

  void _renderDrips(Canvas canvas, double playerY) {
    for (int i = 0; i < _points.length; i++) {
      final p = _points[i];
      final segY = playerY - p.age * game.scrollSpeed;
      if (segY < -40 || segY > playerY + 4) continue;

      final nextAge = i + 1 < _points.length
          ? _points[i + 1].age
          : p.age + GameConstants.trailPointIntervalSec;
      final bottomY = playerY - nextAge * game.scrollSpeed;

      final halfW = (p.laneWidth * GameConstants.trailLaneWidthFraction) / 2;
      final opacity = p.washed ? p.washOpacity * 0.3 : 0.88;
      final paint = Paint()..color = p.color.withValues(alpha: opacity);

      canvas.drawRect(
        Rect.fromLTRB(p.x - halfW, segY, p.x + halfW, bottomY + 1),
        paint,
      );

      // Drip tendrils on edges every few segments
      if (i % 8 == 0 && !p.washed) {
        final dripLen = 8.0 + (i % 3) * 4.0;
        canvas.drawRect(
          Rect.fromLTRB(p.x - halfW - 2, segY, p.x - halfW + 2, segY + dripLen),
          Paint()..color = p.color.withValues(alpha: 0.6),
        );
        canvas.drawRect(
          Rect.fromLTRB(p.x + halfW - 2, segY, p.x + halfW + 2, segY + dripLen),
          Paint()..color = p.color.withValues(alpha: 0.6),
        );
      }
    }
  }

  void _renderWaves(Canvas canvas, double playerY) {
    for (int i = 0; i < _points.length; i++) {
      final p = _points[i];
      final segY = playerY - p.age * game.scrollSpeed;
      if (segY < -40 || segY > playerY + 4) continue;

      // Width oscillates like a wave
      final waveFactor = 0.75 + 0.25 * sin(p.age * 12.0);
      final halfW =
          (p.laneWidth * GameConstants.trailLaneWidthFraction * waveFactor) / 2;
      final opacity = p.washed ? p.washOpacity * 0.3 : 0.88;

      canvas.drawRect(
        Rect.fromLTRB(p.x - halfW, segY, p.x + halfW, segY + 2),
        Paint()..color = p.color.withValues(alpha: opacity),
      );
    }
  }

  void _renderNeon(Canvas canvas, double playerY) {
    for (int i = 0; i < _points.length; i++) {
      final p = _points[i];
      final segY = playerY - p.age * game.scrollSpeed;
      if (segY < -40 || segY > playerY + 4) continue;

      final nextAge = i + 1 < _points.length
          ? _points[i + 1].age
          : p.age + GameConstants.trailPointIntervalSec;
      final bottomY = playerY - nextAge * game.scrollSpeed;

      final halfW = (p.laneWidth * GameConstants.trailLaneWidthFraction) / 2;
      final opacity = p.washed ? p.washOpacity * 0.3 : 0.88;

      // Glow blur layer
      canvas.drawRect(
        Rect.fromLTRB(p.x - halfW - 6, segY - 1, p.x + halfW + 6, bottomY + 1),
        Paint()
          ..color = p.color.withValues(alpha: opacity * 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      // Core strip
      canvas.drawRect(
        Rect.fromLTRB(p.x - halfW, segY, p.x + halfW, bottomY + 1),
        Paint()..color = p.color.withValues(alpha: opacity),
      );
      // Bright center line
      canvas.drawRect(
        Rect.fromLTRB(p.x - 2, segY, p.x + 2, bottomY + 1),
        Paint()
          ..color = const Color(0xFFFFFFFF).withValues(alpha: opacity * 0.5),
      );
    }
  }
}
