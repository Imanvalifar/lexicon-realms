import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';

/// Resolves the mini-game played on a stage.
///
/// The game is authored explicitly on every [Stage] in the campaign, so a
/// stage always launches the exact game shown on the treasure map. Nothing is
/// ever picked at random.
class GameModeSelector {
  const GameModeSelector._();

  static GameMode modeForStage(Stage stage) => stage.mode;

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
