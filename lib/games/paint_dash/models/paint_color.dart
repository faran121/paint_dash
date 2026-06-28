import 'dart:ui';

enum PaintColor {
  red(Color(0xFFE53935), 'Ruby Red', 0),
  orange(Color(0xFFFF9800), 'Orange Blaze', 200),
  yellow(Color(0xFFFFEB3B), 'Lemon Pop', 200),
  green(Color(0xFF4CAF50), 'Slime Green', 200),
  blue(Color(0xFF2196F3), 'Ocean Blue', 300),
  purple(Color(0xFF9C27B0), 'Royal Purple', 300),
  pink(Color(0xFFE91E63), 'Hot Pink', 400),
  teal(Color(0xFF009688), 'Teal Tide', 400);

  const PaintColor(this.color, this.displayName, this.unlockCost);

  final Color color;
  final String displayName;
  final int unlockCost;

  bool get isFree => unlockCost == 0;

  Color get trailColor => color.withValues(alpha: 0.88);

  Color get boostColor => color.withValues(alpha: 0.95);

  Color get lightVariant => Color.lerp(color, const Color(0xFFFFFFFF), 0.4)!;

  static List<Color> get rainbowColors => [
    PaintColor.red.color,
    PaintColor.orange.color,
    PaintColor.yellow.color,
    PaintColor.green.color,
    PaintColor.blue.color,
    PaintColor.purple.color,
    PaintColor.pink.color,
    PaintColor.teal.color,
  ];
}
