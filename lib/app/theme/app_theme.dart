import 'package:lexicon_realms/features/story_reader/presentation/theme/story_reader_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'world_mode.dart';
import 'world_palette.dart';

abstract final class AppTheme {
  static const String displayFont = 'Fredoka';
  static const String bodyFont = 'Nunito';

  static ThemeData get darkTheme => themeFor(WorldMode.adult, isDark: true);

  static ThemeData get lightTheme => themeFor(WorldMode.adult, isDark: false);

  static ThemeData themeFor(WorldMode mode, {bool isDark = true}) {
    final palette = WorldPalette.of(mode, isDark: isDark);
    final base = isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);

    final textTheme = base.textTheme
        .apply(
          fontFamily: bodyFont,
          fontFamilyFallback: const ['Vazirmatn'],
          bodyColor: palette.textPrimary,
          displayColor: palette.textPrimary,
        )
        .copyWith(
          displayLarge: _fredoka(52, FontWeight.w700, palette.textPrimary),
          displayMedium: _fredoka(42, FontWeight.w700, palette.textPrimary),
          displaySmall: _fredoka(34, FontWeight.w600, palette.textPrimary),
          headlineLarge: _fredoka(28, FontWeight.w600, palette.textPrimary),
          headlineMedium: _fredoka(24, FontWeight.w600, palette.textPrimary),
          headlineSmall: _fredoka(20, FontWeight.w600, palette.textPrimary),
          titleLarge: _fredoka(19, FontWeight.w600, palette.textPrimary),
          titleMedium: TextStyle(
            fontFamily: bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: palette.textPrimary,
          ),
          bodyLarge: TextStyle(
            fontFamily: bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: palette.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
          labelLarge: TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: palette.textPrimary,
          ),
        )
        // CanvasKit otherwise downloads Arabic glyphs on the first offline
        // visit. Keep the existing Latin faces first in both worlds.
        .apply(fontFamilyFallback: const ['NotoSansArabic']);

    return base.copyWith(
      scaffoldBackgroundColor: palette.bgDeep,
      primaryColor: palette.primary,
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: palette.primary,
              secondary: palette.accent,
              surface: palette.bgSurface,
              error: palette.danger,
              onPrimary: Colors.white,
              onSecondary: palette.bgDeep,
              onSurface: palette.textPrimary,
            )
          : ColorScheme.light(
              primary: palette.primary,
              secondary: palette.accent,
              surface: palette.bgSurface,
              error: palette.danger,
              onPrimary: Colors.white,
              onSecondary: Colors.white,
              onSurface: palette.textPrimary,
            ),
      textTheme: textTheme,
      cardColor: palette.bgElevated,
      cardTheme: CardThemeData(
        color: palette.bgElevated,
        elevation: isDark ? 0 : 2,
        shadowColor: isDark ? Colors.transparent : const Color(0x140F172A),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: palette.borderSubtle),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.bgSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.bgElevated : const Color(0xFF1E293B),
        contentTextStyle: textTheme.bodyLarge?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      splashColor: palette.primary.withValues(alpha: 0.18),
      highlightColor: Colors.transparent,
      extensions: [
        palette,
        const StoryReaderTheme.defaults(),
      ],
    );
  }

  static TextStyle _fredoka(double size, FontWeight weight, Color color) {
    return TextStyle(
      fontFamily: displayFont,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: 0.3,
      color: color,
    );
  }
}
