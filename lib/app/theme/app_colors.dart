import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  // Surfaces
  static const Color bgDeep = Color(0xFF0B1026);
  static const Color bgSurface = Color(0xFF141B38);
  static const Color bgElevated = Color(0xFF1D2750);
  static const Color cardGlass = Color(0xB31E2852);

  // Brand
  static const Color primary = Color(0xFF7C5CFF);
  static const Color primaryDark = Color(0xFF5335D6);
  static const Color accent = Color(0xFF22D3EE);
  static const Color accentDark = Color(0xFF0891B2);
  static const Color gold = Color(0xFFFBBF24);
  static const Color goldDark = Color(0xFFD97706);
  static const Color pink = Color(0xFFF472B6);
  static const Color pinkDark = Color(0xFFDB2777);

  // Semantic
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF059669);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerDark = Color(0xFFB91C1C);

  // Text
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);

  // Borders
  static const Color borderSubtle = Color(0x26FFFFFF);
  static const Color borderBright = Color(0x40FFFFFF);

  static const LinearGradient cosmicGradient = LinearGradient(
    colors: [Color(0xFF0B1026), Color(0xFF17133B), Color(0xFF101F3C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFDE68A), Color(0xFFF59E0B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
