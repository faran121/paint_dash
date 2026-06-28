import 'paint_color.dart';
import 'trail_style.dart';

class GameConfig {
  const GameConfig({required this.selectedColor, required this.selectedTrail});

  final PaintColor selectedColor;
  final TrailStyle selectedTrail;

  static const GameConfig defaults = GameConfig(
    selectedColor: PaintColor.red,
    selectedTrail: TrailStyle.classic,
  );
}
