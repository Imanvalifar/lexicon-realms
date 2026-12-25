import 'package:flutter/material.dart';

import 'world_mode.dart';

/// Semantic color & surface tokens that adapt between the Adult Knight Citadel
/// and the Children Animal Kingdom worlds.
@immutable
class WorldPalette extends ThemeExtension<WorldPalette> {
  const WorldPalette({
    required this.mode,
    required this.bgDeep,
    required this.bgSurface,
    required this.bgElevated,
    required this.cardSurface,
    required this.primary,
    required this.primaryDark,
    required this.accent,
    required this.gold,
    required this.success,
    required this.danger,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.borderSubtle,
    required this.borderBright,
    required this.backgroundGradient,
    required this.heroCardGradient,
  });

  final WorldMode mode;
  final Color bgDeep;
  final Color bgSurface;
  final Color bgElevated;
  final Color cardSurface;
  final Color primary;
  final Color primaryDark;
  final Color accent;
  final Color gold;
  final Color success;
  final Color danger;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color borderSubtle;
  final Color borderBright;
  final LinearGradient backgroundGradient;
  final LinearGradient heroCardGradient;

  bool get isDark => mode.isAdult;

  static const adult = WorldPalette(
    mode: WorldMode.adult,
    bgDeep: Color(0xFF0A0F1F),
    bgSurface: Color(0xFF131B33),
    bgElevated: Color(0xFF1B2647),
    cardSurface: Color(0xCC182240),
    primary: Color(0xFF8B5CF6),
    primaryDark: Color(0xFF6D28D9),
    accent: Color(0xFF38BDF8),
    gold: Color(0xFFF59E0B),
    success: Color(0xFF10B981),
    danger: Color(0xFFEF4444),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    borderSubtle: Color(0x26FFFFFF),
    borderBright: Color(0x4DFFFFFF),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFF090D1C), Color(0xFF141336), Color(0xFF0E1B38)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    heroCardGradient: LinearGradient(
      colors: [Color(0xFF281F63), Color(0xFF182856)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const children = WorldPalette(
    mode: WorldMode.children,
    bgDeep: Color(0xFFEAF7FF),
    bgSurface: Color(0xFFFFFFFF),
    bgElevated: Color(0xFFF2FAFF),
    cardSurface: Color(0xF5FFFFFF),
    primary: Color(0xFF10B981),
    primaryDark: Color(0xFF059669),
    accent: Color(0xFF0EA5E9),
    gold: Color(0xFFF59E0B),
    success: Color(0xFF16A34A),
    danger: Color(0xFFEF4444),
    textPrimary: Color(0xFF1E293B),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    borderSubtle: Color(0x1F0F172A),
    borderBright: Color(0x380EA5E9),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFFDDF3FF), Color(0xFFECFDF5), Color(0xFFFEF9C3)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    heroCardGradient: LinearGradient(
      colors: [Color(0xFF0EA5E9), Color(0xFF10B981)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static WorldPalette ofMode(WorldMode mode) =>
      mode == WorldMode.children ? children : adult;

  @override
  WorldPalette copyWith({WorldMode? mode}) {
    return mode != null ? ofMode(mode) : this;
  }

  @override
  WorldPalette lerp(covariant ThemeExtension<WorldPalette>? other, double t) {
    if (other is! WorldPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension WorldPaletteX on BuildContext {
  WorldPalette get worldPalette =>
      Theme.of(this).extension<WorldPalette>() ?? WorldPalette.adult;
}
