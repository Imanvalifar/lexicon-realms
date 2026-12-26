
import 'package:flame/text.dart';
import 'package:material_ui/material_ui.dart';

abstract final class GamePalette {
  static const Color nightTop = Color(0xFF0B1026);
  static const Color nightBottom = Color(0xFF1E1B4B);
  static const Color gold = Color(0xFFFBBF24);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color emerald = Color(0xFF10B981);
  static const Color coral = Color(0xFFEF4444);
  static const Color pink = Color(0xFFEC4899);
  static const Color white = Color(0xFFFFFFFF);
  static const Color softBlue = Color(0xFFBFDBFE);

  static TextPaint text(
    double fontSize, {
    Color color = white,
    FontWeight fontWeight = FontWeight.w700,
    String fontFamily = 'Fredoka',
  }) {
    return TextPaint(
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        fontFamily: fontFamily,
      ),
    );
  }
}
