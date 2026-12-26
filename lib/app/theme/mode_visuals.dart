import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Presentation-only visual metadata for [GameMode].
extension GameModeVisuals on GameMode {
  String get svgAsset {
    switch (this) {
      case GameMode.wordCatcher:
        return GameSvgAssets.coinBag;
      case GameMode.spellForge:
        return GameSvgAssets.gemOrange;
      case GameMode.runeBridge:
        return GameSvgAssets.gemBlue;
      case GameMode.bossBattle:
        return GameSvgAssets.gemOrange;
      case GameMode.starMatch:
        return GameSvgAssets.star;
      case GameMode.skyHop:
        return GameSvgAssets.cloud1;
      case GameMode.treasureQuest:
        return GameSvgAssets.crateMystery;
    }
  }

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
      case GameMode.starMatch:
        return Icons.style_rounded;
      case GameMode.skyHop:
        return Icons.air_rounded;
      case GameMode.treasureQuest:
        return Icons.inventory_2_rounded;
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
      case GameMode.starMatch:
        return const Color(0xFFF59E0B);
      case GameMode.skyHop:
        return const Color(0xFFEC4899);
      case GameMode.treasureQuest:
        return const Color(0xFFF97316);
    }
  }
}
