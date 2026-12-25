import 'package:flutter/material.dart';

import 'package:lexicon_realms/features/story_reader/presentation/theme/story_reader_theme.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static const String displayFont = 'Fredoka';
  static const String bodyFont = 'Nunito';

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = base.textTheme
        .apply(
          fontFamily: bodyFont,
          bodyColor: AppColors.textPrimary,
          displayColor: AppColors.textPrimary,
        )
        .copyWith(
          displayLarge: _fredoka(56, FontWeight.w700),
          displayMedium: _fredoka(44, FontWeight.w700),
          displaySmall: _fredoka(36, FontWeight.w600),
          headlineLarge: _fredoka(30, FontWeight.w600),
          headlineMedium: _fredoka(26, FontWeight.w600),
          headlineSmall: _fredoka(22, FontWeight.w600),
          titleLarge: _fredoka(20, FontWeight.w600),
          titleMedium: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
          bodyLarge: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          bodyMedium: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
          labelLarge: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bgDeep,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.bgSurface,
        error: AppColors.danger,
        onPrimary: Colors.white,
        onSecondary: AppColors.bgDeep,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: textTheme,
      cardColor: AppColors.bgElevated,
      cardTheme: CardThemeData(
        color: AppColors.bgElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgElevated,
        contentTextStyle: textTheme.bodyLarge,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      splashColor: AppColors.primary.withValues(alpha: 0.2),
      highlightColor: Colors.transparent,
      extensions: const [StoryReaderTheme.defaults()],
    );
  }

  static TextStyle _fredoka(double size, FontWeight weight) {
    return TextStyle(
      fontFamily: displayFont,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: 0.4,
      color: AppColors.textPrimary,
      height: 1.12,
    );
  }
}
