import 'dart:async';
import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';

import '../../core/constants/game_constants.dart';
import '../../services/audio/audio_service.dart';
import '../../services/haptics/haptic_service.dart';
import 'components/coin_component.dart';
import 'components/color_boost_component.dart';
import 'components/color_gate_component.dart';
import 'components/eraser_component.dart';
import 'components/particle_burst_component.dart';
import 'components/player_component.dart';
import 'components/rainbow_gate_component.dart';
import 'components/road_component.dart';
import 'components/split_lane_component.dart';
import 'components/trail_renderer.dart';
import 'components/water_puddle_component.dart';
import 'models/lane.dart';
import 'models/paint_color.dart';
import 'models/trail_style.dart';
import 'state/paint_dash_controller.dart';
import 'state/paint_dash_state.dart';

/// Root [FlameGame] for Paint Dash — an endless paint-runner.
///
/// The player rides a paint drop down a 3-lane road, laying a coloured trail.
/// Collect coins and colour boosts, ride rainbow gates, and avoid hazards:
///   * Water puddles wash away your recent trail and break your combo.
///   * Erasers end the run — unless a rainbow gate is currently shielding you.
class PaintDashGame extends FlameGame {
  PaintDashGame({
    required this.controller,
    required this.audio,
    required this.hapticService,
    required this.initialColor,
    required this.trailStyle,
  });

  // Overlay keys (matched in PaintDashScreen.overlayBuilderMap).
  static const hudOverlay = 'hud';
  static const tapStartOverlay = 'tapStart';
  static const pauseOverlay = 'pauseMenu';
  static const gameOverOverlay = 'gameOver';

  final PaintDashController controller;
  final AudioService audio;
  final HapticService hapticService;
  final PaintColor initialColor;
  final TrailStyle trailStyle;

  late PlayerComponent player;
  late TrailRenderer _trail;

  /// Current downward scroll speed in pixels/second (read by road & trail).
  double scrollSpeed = GameConstants.baseScrollSpeed;

  /// True while a rainbow gate's effect is active (shields against erasers).
  bool get isRainbow => _rainbowTimer > 0;

  /// The paint the drop is currently carrying (driven into the HUD swatch).
  Color get carriedColor => player.paintColor;

  /// The colour the next approaching gate demands, or null when none is pending.
  Color? get targetColor => _pendingGate?.color;

  // Mix-to-match tuning.
  static const _gateInterval = 4.5; // seconds between colour gates
  static const _matchTolerance = 0.5; // RGB distance (0..√3) counted as a match
  static const _gateMatchScore = 60;

  final _rng = Random();
  final List<PositionComponent> _obstacles = [];

  PaintColor? _pendingGate;
  double _gateTimer = 0;

  GameStatus _status = GameStatus.idle;
  double _meters = 0;
  double _scoreAccum = 0;
  int _combo = 0;
  double _comboTimer = 0;
  double _rainbowTimer = 0;
  double _distanceSinceSpawn = 0;
  double _nextSpawnGap = GameConstants.minSpawnGap;
  double _pushTimer = 0;

  bool get isRunning => _status == GameStatus.running;

  @override
  Color backgroundColor() => const Color(0xFFE8E8E8);

  @override
  Future<void> onLoad() async {
    player = PlayerComponent(
      currentColor: initialColor,
      currentLane: Lane.center,
    );
    _trail = TrailRenderer(trailStyle: trailStyle);

    await addAll([RoadComponent(), _trail, player]);

    overlays.add(hudOverlay);
    overlays.add(tapStartOverlay);
  }

  // ── Run lifecycle ────────────────────────────────────────────────────────

  void start() {
    if (_status == GameStatus.running) return;
    _resetForRun();
    _status = GameStatus.running;
    controller.startGame();
    overlays.remove(tapStartOverlay);
    overlays.remove(gameOverOverlay);
    audio.startMusic();
  }

  /// Restart after a game over (used by the "Play again" button).
  void restart() => start();

  void _resetForRun() {
    for (final o in _obstacles) {
      o.removeFromParent();
    }
    _obstacles.clear();
    _trail.clearAll();

    _meters = 0;
    _scoreAccum = 0;
    _combo = 0;
    _comboTimer = 0;
    _rainbowTimer = 0;
    _distanceSinceSpawn = 0;
    _nextSpawnGap = _randomSpawnGap();
    _pushTimer = 0;
    _pendingGate = null;
    _gateTimer = 0;
    scrollSpeed = GameConstants.baseScrollSpeed;

    player
      ..currentColor = initialColor
      ..currentLane = Lane.center
      ..resetPaint()
      ..position = Vector2(
        Lane.center.getX(size.x),
        size.y * GameConstants.playerYRatio,
      );
  }

  void pause() {
    if (_status != GameStatus.running) return;
    _status = GameStatus.paused;
    controller.pauseGame();
    overlays.add(pauseOverlay);
    pauseEngine();
  }

  void resume() {
    if (_status != GameStatus.paused) return;
    _status = GameStatus.running;
    controller.resumeGame();
    overlays.remove(pauseOverlay);
    resumeEngine();
  }

  Future<void> _gameOver() async {
    if (_status != GameStatus.running) return;
    _status = GameStatus.gameOver;

    _flushScore();
    final paintedBonus =
        (_trail.paintedSegmentCount * GameConstants.scorePerPaintedSegment)
            .round();
    if (paintedBonus > 0) controller.addScore(paintedBonus);

    player.triggerHitEffect();
    unawaited(audio.playGameOver());
    unawaited(hapticService.error());

    await controller.endGame(_meters, _trail.paintedSegmentCount);
    overlays.add(gameOverOverlay);
  }

  // ── Input ────────────────────────────────────────────────────────────────

  /// Routes a tap at screen-x [x]: starts the run when idle, otherwise steers.
  void handleTap(double x) {
    switch (_status) {
      case GameStatus.idle:
      case GameStatus.gameOver:
        start();
      case GameStatus.running:
        x < size.x / 2 ? moveLeft() : moveRight();
      case GameStatus.paused:
        break;
    }
  }

  void moveLeft() {
    if (isRunning) player.switchLane(player.currentLane.nextLeft);
  }

  void moveRight() {
    if (isRunning) player.switchLane(player.currentLane.nextRight);
  }

  // ── Update loop ──────────────────────────────────────────────────────────

  @override
  void update(double dt) {
    if (_status == GameStatus.running) {
      scrollSpeed =
          (GameConstants.baseScrollSpeed +
                  _meters * GameConstants.speedRampPerMeter)
              .clamp(
                GameConstants.baseScrollSpeed,
                GameConstants.maxScrollSpeed,
              );
    }

    super.update(dt);

    if (_status != GameStatus.running) return;

    // Distance & score from forward travel.
    final dMeters = scrollSpeed * dt / GameConstants.pixelsPerMeter;
    _meters += dMeters;
    _scoreAccum += dMeters * GameConstants.scorePerMeter;

    // Timers.
    if (_rainbowTimer > 0) _rainbowTimer = max(0, _rainbowTimer - dt);
    if (_comboTimer > 0) {
      _comboTimer -= dt;
      if (_comboTimer <= 0 && _combo > 0) {
        _combo = 0;
        controller.updateCombo(0);
      }
    }

    _moveAndResolve(dt);

    // Colour gates arrive on a steady cadence so the player can read & plan.
    _gateTimer += dt;
    if (_gateTimer >= _gateInterval) {
      _gateTimer = 0;
      _spawnGate();
    }

    // Spawning by distance travelled.
    _distanceSinceSpawn += scrollSpeed * dt;
    if (_distanceSinceSpawn >= _nextSpawnGap) {
      _distanceSinceSpawn = 0;
      _nextSpawnGap = _randomSpawnGap();
      _spawnOne();
    }

    // Push score/distance to the controller a few times per second.
    _pushTimer += dt;
    if (_pushTimer >= 0.1) {
      _pushTimer = 0;
      _flushScore();
      controller.updateDistance(_meters);
    }
  }

  void _flushScore() {
    final whole = _scoreAccum.floor();
    if (whole > 0) {
      _scoreAccum -= whole;
      controller.addScore(whole);
    }
  }

  // ── Obstacle movement & collision ────────────────────────────────────────

  void _moveAndResolve(double dt) {
    final px = player.position.x;
    final py = player.position.y;
    final cull = size.y + 120;

    for (final obstacle in List<PositionComponent>.from(_obstacles)) {
      obstacle.position.y += scrollSpeed * dt;

      var consumed = false;
      if (obstacle is CoinComponent) {
        if (obstacle.tryCollect(px, py)) {
          _onCoin();
          consumed = true;
        }
      } else if (obstacle is ColorBoostComponent) {
        if (obstacle.tryCollect(px, py)) {
          _onColorBoost(obstacle);
          consumed = true;
        }
      } else if (obstacle is RainbowGateComponent) {
        if (obstacle.tryTrigger(py)) {
          _onRainbowGate();
          consumed = true;
        }
      } else if (obstacle is ColorGateComponent) {
        if (obstacle.tryResolve(py)) {
          _onColorGate(obstacle);
          consumed = true;
        }
      } else if (obstacle is WaterPuddleComponent) {
        if (obstacle.tryTrigger(px, py)) {
          _onWaterPuddle();
          consumed = true;
        }
      } else if (obstacle is EraserComponent) {
        if (obstacle.tryTrigger(px, py)) {
          _onEraser(obstacle);
          consumed = true;
        }
      }

      if (consumed || obstacle.position.y > cull) {
        obstacle.removeFromParent();
        _obstacles.remove(obstacle);
      }
    }
  }

  void _onCoin() {
    controller.addCoins(1);
    controller.addScore(GameConstants.coinValue);
    _bumpCombo();
    audio.playCoinCollect();
    hapticService.light();
    _burst(player.position, const Color(0xFFFFD700), count: 10);
  }

  void _onColorBoost(ColorBoostComponent boost) {
    // Boosts MIX into the carried paint rather than replacing it — managing
    // your colour toward the next gate is the core skill of the game.
    player.mixWith(boost.color.color);
    player.triggerCollectEffect(boost.color.color);
    controller.addScore(GameConstants.colorBoostScore);
    _bumpCombo();
    audio.playColorBoost();
    hapticService.medium();
    _burst(player.position, player.paintColor, count: 16);
  }

  void _onRainbowGate() {
    _rainbowTimer = GameConstants.rainbowDurationSec;
    controller.addScore(GameConstants.rainbowScoreBonus);
    audio.playRainbowGate();
    hapticService.heavy();
    _burst(player.position, const Color(0xFFFFFFFF), count: 22, spread: 120);
  }

  void _onColorGate(ColorGateComponent gate) {
    final matched =
        _colorDistance(player.paintColor, gate.requiredColor) <=
        _matchTolerance;
    _pendingGate = null;
    if (matched) {
      controller.addScore(_gateMatchScore);
      _bumpCombo();
      player.triggerCollectEffect(gate.requiredColor);
      audio.playRainbowGate();
      hapticService.success();
      _burst(player.position, gate.requiredColor, count: 22, spread: 120);
    } else {
      _breakCombo();
      player.triggerHitEffect();
      audio.playWaterPuddle();
      hapticService.error();
    }
  }

  /// Normalised RGB distance in 0..√3 (ignores alpha).
  double _colorDistance(Color a, Color b) {
    final dr = a.r - b.r;
    final dg = a.g - b.g;
    final db = a.b - b.b;
    return sqrt(dr * dr + dg * dg + db * db);
  }

  void _onWaterPuddle() {
    if (isRainbow) return; // Rainbow keeps the paint flowing.
    _trail.applyWash();
    player.triggerHitEffect();
    _breakCombo();
    audio.playWaterPuddle();
    hapticService.medium();
  }

  void _onEraser(EraserComponent eraser) {
    if (isRainbow) {
      player.triggerEraseEffect();
      return; // Shielded — pass straight through.
    }
    _gameOver();
  }

  void _bumpCombo() {
    _combo = (_combo + 1).clamp(0, GameConstants.maxCombo);
    _comboTimer = GameConstants.comboWindowSec;
    controller.updateCombo(_combo);
  }

  void _breakCombo() {
    if (_combo == 0) return;
    _combo = 0;
    _comboTimer = 0;
    controller.updateCombo(0);
  }

  void _burst(Vector2 at, Color color, {int count = 14, double spread = 80}) {
    add(
      ParticleBurstComponent(
        worldPosition: at.clone(),
        color: color,
        count: count,
        spread: spread,
      ),
    );
  }

  // ── Spawning ─────────────────────────────────────────────────────────────

  double _randomSpawnGap() =>
      GameConstants.minSpawnGap +
      _rng.nextDouble() *
          (GameConstants.maxSpawnGap - GameConstants.minSpawnGap);

  void _spawnGate() {
    final required = _randomUnlockableColor();
    _pendingGate = required;
    final gate = ColorGateComponent(
      requiredColor: required.color,
      gameWidth: size.x,
    );
    _obstacles.add(gate);
    add(gate);
  }

  void _spawnOne() {
    final lane = Lane.values[_rng.nextInt(Lane.values.length)];
    final roll = _rng.nextDouble();

    PositionComponent entity;
    if (roll < 0.46) {
      entity = CoinComponent(lane: lane, gameWidth: size.x);
    } else if (roll < 0.66) {
      entity = EraserComponent(lane: lane, gameWidth: size.x);
    } else if (roll < 0.80) {
      entity = WaterPuddleComponent(lane: lane, gameWidth: size.x);
    } else if (roll < 0.92) {
      // Bias boosts toward the pending gate colour so a match is reachable.
      final boostColor = (_pendingGate != null && _rng.nextDouble() < 0.6)
          ? _pendingGate!
          : _randomUnlockableColor();
      entity = ColorBoostComponent(
        color: boostColor,
        lane: lane,
        gameWidth: size.x,
      );
    } else if (roll < 0.97) {
      add(SplitLaneComponent(gameWidth: size.x));
      entity = RainbowGateComponent(gameWidth: size.x);
    } else {
      entity = RainbowGateComponent(gameWidth: size.x);
    }

    _obstacles.add(entity);
    add(entity);
  }

  PaintColor _randomUnlockableColor() {
    const colors = PaintColor.values;
    return colors[_rng.nextInt(colors.length)];
  }
}
