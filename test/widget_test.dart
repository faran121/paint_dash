import 'package:flutter_test/flutter_test.dart';

import 'package:paint_dash/games/paint_dash/models/lane.dart';
import 'package:paint_dash/games/paint_dash/models/paint_color.dart';
import 'package:paint_dash/games/paint_dash/state/paint_dash_state.dart';

void main() {
  group('Lane', () {
    test('navigation clamps at the edges', () {
      expect(Lane.left.nextLeft, Lane.left);
      expect(Lane.left.nextRight, Lane.center);
      expect(Lane.center.nextLeft, Lane.left);
      expect(Lane.center.nextRight, Lane.right);
      expect(Lane.right.nextRight, Lane.right);
    });

    test('lane X positions are ordered left < center < right', () {
      const width = 400.0;
      expect(Lane.left.getX(width), lessThan(Lane.center.getX(width)));
      expect(Lane.center.getX(width), lessThan(Lane.right.getX(width)));
    });
  });

  group('PaintColor', () {
    test('red is free, others cost coins', () {
      expect(PaintColor.red.isFree, isTrue);
      expect(PaintColor.blue.isFree, isFalse);
    });

    test('rainbow palette covers all colors', () {
      expect(PaintColor.rainbowColors.length, PaintColor.values.length);
    });
  });

  group('PaintDashState', () {
    test('initial state is idle with zeroed run stats', () {
      final state = PaintDashState.initial();
      expect(state.status, GameStatus.idle);
      expect(state.score, 0);
      expect(state.coins, 0);
      expect(state.combo, 0);
      expect(state.unlockedColors, [0]);
    });

    test('copyWith updates only the provided fields', () {
      final state = PaintDashState.initial(highScore: 50);
      final updated = state.copyWith(score: 120, status: GameStatus.running);
      expect(updated.score, 120);
      expect(updated.status, GameStatus.running);
      expect(updated.highScore, 50);
      expect(updated.coins, state.coins);
    });
  });
}
