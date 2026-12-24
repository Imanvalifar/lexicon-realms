import 'package:flutter/material.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';

import 'app_colors.dart';

/// Presentation-only visual metadata for [GameMode].
///
/// Localized labels, taglines and instructions live in the ARB catalogs and are
/// resolved through [LocalizedStrings] (`context.l10n.modeLabel` etc.), keeping
/// this extension purely about icons and colors.
extension GameModeVisuals on GameMode {
  IconData get icon {
    switch (this) {
      case GameMode.wordCatcher:
        return Icons.bubble_chart_rounded;
      case GameMode.spellForge:
        return Icons.diamond_rounded;
      case GameMode.runeBridge:
        return Icons.view_week_rounded;
      case GameMode.bossBattle:
        return Icons.bolt_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case GameMode.wordCatcher:
        return const Color(0xFF10B981);
      case GameMode.spellForge:
        return const Color(0xFFA855F7);
      case GameMode.runeBridge:
        return AppColors.accent;
      case GameMode.bossBattle:
        return AppColors.danger;
    }
  }
}
