import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Presentation-only visual metadata for [GameMode].
extension GameModeVisuals on GameMode {
  String svgAsset(GameArt art) {
    switch (this) {
      case GameMode.orchardRush:
        return art.gemRed;
      case GameMode.spellForge:
        return art.gemOrange;
      case GameMode.runeBridge:
        return art.gemBlue;
      case GameMode.bossBattle:
        return art.gemOrange;
      case GameMode.prismPutt:
        return art.gemGreen;
      case GameMode.treasureQuest:
        return art.crateMystery;
    }
  }

  IconData get icon {
    switch (this) {
      case GameMode.orchardRush:
        return Icons.local_florist_rounded;
      case GameMode.spellForge:
        return Icons.diamond_rounded;
      case GameMode.runeBridge:
        return Icons.view_week_rounded;
      case GameMode.bossBattle:
        return Icons.bolt_rounded;
      case GameMode.prismPutt:
        return Icons.golf_course_rounded;
      case GameMode.treasureQuest:
        return Icons.inventory_2_rounded;
    }
  }

  Color get accentColor {
    switch (this) {
      case GameMode.orchardRush:
        return const Color(0xFF10B981);
      case GameMode.spellForge:
        return const Color(0xFFA855F7);
      case GameMode.runeBridge:
        return AppColors.accent;
      case GameMode.bossBattle:
        return AppColors.danger;
      case GameMode.prismPutt:
        return const Color(0xFF48DCCE);
      case GameMode.treasureQuest:
        return const Color(0xFFF97316);
    }
  }
}
