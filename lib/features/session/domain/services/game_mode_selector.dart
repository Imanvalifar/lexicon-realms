import 'dart:math' as math;

import 'package:lexicon_realms/app/theme/world_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';

/// Selects a dynamic, non-repeating [GameMode] adapted to the player's
/// [WorldMode], stage type, and word/grammar focus.
class GameModeSelector {
  static GameMode? _lastPlayedMode;
  static final math.Random _rng = math.Random();

  static GameMode pickModeForStage({
    required Stage stage,
    required WorldMode worldMode,
    math.Random? random,
  }) {
    if (stage.isBossStage) {
      _lastPlayedMode = GameMode.bossBattle;
      return GameMode.bossBattle;
    }

    final rng = random ?? _rng;
    final List<GameMode> pool;
    if (stage.mode == GameMode.runeBridge) {
      pool = worldMode.isChildren
          ? const [
              GameMode.runeBridge,
              GameMode.starMatch,
              GameMode.skyHop,
              GameMode.treasureQuest,
            ]
          : const [
              GameMode.runeBridge,
              GameMode.treasureQuest,
              GameMode.wordCatcher,
              GameMode.spellForge,
            ];
    } else if (worldMode.isChildren) {
      pool = const [
        GameMode.treasureQuest,
        GameMode.starMatch,
        GameMode.skyHop,
        GameMode.wordCatcher,
        GameMode.spellForge,
      ];
    } else {
      pool = const [
        GameMode.treasureQuest,
        GameMode.wordCatcher,
        GameMode.spellForge,
        GameMode.starMatch,
        GameMode.skyHop,
        GameMode.runeBridge,
      ];
    }

    final candidates = pool.where((m) => m != _lastPlayedMode).toList();
    final chosen = (candidates.isNotEmpty ? candidates : pool)[
        rng.nextInt(candidates.isNotEmpty ? candidates.length : pool.length)];
    _lastPlayedMode = chosen;
    return chosen;
  }

  /// Ensures a stage or practice session includes the user's placed CEFR level
  /// so B1/B2/C1 learners aren't stuck only seeing A1 words.
  static List<String> effectiveCefrLevels(
    List<String> stageLevels,
    String userCefrLevel,
  ) {
    if (userCefrLevel == 'A1') return stageLevels;
    if (stageLevels.contains(userCefrLevel)) return stageLevels;
    return [...stageLevels, userCefrLevel];
  }
}
