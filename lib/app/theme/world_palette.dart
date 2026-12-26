import 'package:material_ui/material_ui.dart';

import 'world_mode.dart';

/// Semantic color & surface tokens for both worlds (Adult Knight Citadel and
/// Children Animal Kingdom), each available in a dark and a light variant.
/// Brightness is independent of the selected world so both worlds support
/// dark and light mode.
@immutable
class WorldPalette extends ThemeExtension<WorldPalette> {
  const WorldPalette({
    required this.mode,
    required this.isDark,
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
  final bool isDark;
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

  /// Adult Knight's Citadel — dark obsidian & arcane violet.
  static const adultDark = WorldPalette(
    mode: WorldMode.adult,
    isDark: true,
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

  /// Adult Knight's Citadel — bright daylight marble & royal violet.
  static const adultLight = WorldPalette(
    mode: WorldMode.adult,
    isDark: false,
    bgDeep: Color(0xFFF2F0FF),
    bgSurface: Color(0xFFFFFFFF),
    bgElevated: Color(0xFFF7F5FF),
    cardSurface: Color(0xF5FFFFFF),
    primary: Color(0xFF7C3AED),
    primaryDark: Color(0xFF5B21B6),
    accent: Color(0xFF0284C7),
    gold: Color(0xFFD97706),
    success: Color(0xFF059669),
    danger: Color(0xFFDC2626),
    textPrimary: Color(0xFF1E1B4B),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    borderSubtle: Color(0x1F312E81),
    borderBright: Color(0x38312E81),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFFEDE9FE), Color(0xFFF8FAFC), Color(0xFFE0E7FF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    heroCardGradient: LinearGradient(
      colors: [Color(0xFFA78BFA), Color(0xFF60A5FA)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  /// Children Animal Kingdom — dark starlit forest night.
  static const childrenDark = WorldPalette(
    mode: WorldMode.children,
    isDark: true,
    bgDeep: Color(0xFF081526),
    bgSurface: Color(0xFF0E2135),
    bgElevated: Color(0xFF14304A),
    cardSurface: Color(0xCC122A44),
    primary: Color(0xFF34D399),
    primaryDark: Color(0xFF059669),
    accent: Color(0xFF38BDF8),
    gold: Color(0xFFFBBF24),
    success: Color(0xFF34D399),
    danger: Color(0xFFF87171),
    textPrimary: Color(0xFFF0F9FF),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    borderSubtle: Color(0x26FFFFFF),
    borderBright: Color(0x4DFFFFFF),
    backgroundGradient: LinearGradient(
      colors: [Color(0xFF06121F), Color(0xFF0C2233), Color(0xFF0F2E3A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    heroCardGradient: LinearGradient(
      colors: [Color(0xFF0E7490), Color(0xFF047857)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  /// Children Animal Kingdom — bright sunlit storybook day.
  static const childrenLight = WorldPalette(
    mode: WorldMode.children,
    isDark: false,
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

  /// Backward-compatible aliases.
  static const adult = adultDark;
  static const children = childrenLight;

  /// Resolves the palette for any combination of world and brightness.
  static WorldPalette of(WorldMode mode, {required bool isDark}) {
    if (mode == WorldMode.children) {
      return isDark ? childrenDark : childrenLight;
    }
    return isDark ? adultDark : adultLight;
  }

  /// Legacy helper: previously dark was tied to the adult world.
  static WorldPalette ofMode(WorldMode mode) =>
      of(mode, isDark: mode.isAdult);

  @override
  WorldPalette copyWith({WorldMode? mode, bool? isDark}) {
    return WorldPalette.of(
      mode ?? this.mode,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  WorldPalette lerp(covariant ThemeExtension<WorldPalette>? other, double t) {
    if (other is! WorldPalette) return this;
    return t < 0.5 ? this : other;
  }
}

extension WorldPaletteX on BuildContext {
  WorldPalette get worldPalette =>
      Theme.of(this).extension<WorldPalette>() ?? WorldPalette.adultDark;
}
