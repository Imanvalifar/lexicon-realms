import 'dart:math' as math;

import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';

import '../entities/challenge.dart';
import '../entities/session_config.dart';
import 'challenge_strategy.dart';
import 'strategies/boss_battle_strategy.dart';
import 'strategies/rune_bridge_strategy.dart';
import 'strategies/spell_forge_strategy.dart';
import 'strategies/word_choice_strategy.dart';

/// Factory Pattern delegating to per-mode Strategy implementations.
/// Keeps game session creation decoupled from how each mode builds challenges.
class ChallengeFactory {
  ChallengeFactory({Map<GameMode, ChallengeStrategy>? strategies})
      : _strategies = strategies ??
            const {
              GameMode.orchardRush: WordChoiceStrategy(),
              GameMode.spellForge: SpellForgeStrategy(),
              GameMode.runeBridge: RuneBridgeStrategy(),
              GameMode.bossBattle: BossBattleStrategy(),
              GameMode.prismPutt: WordChoiceStrategy(),
              GameMode.treasureQuest: WordChoiceStrategy(),
            };

  final Map<GameMode, ChallengeStrategy> _strategies;

  List<Challenge> create({
    required SessionConfig config,
    required CurriculumBundle bundle,
    List<String> priorityWordIds = const [],
  }) {
    final strategy = _strategies[config.mode] ?? const WordChoiceStrategy();
    final count = config.goalCount + 14; // Extra waves to cover mistakes or refills
    return strategy.generate(
      ChallengeRequest(
        config: config,
        count: count,
        words: bundle.words,
        sentences: bundle.sentences,
        clozeItems: bundle.clozeItems,
        random: math.Random(config.seed ?? math.Random().nextInt(1000000)),
        priorityWordIds: priorityWordIds,
      ),
    );
  }
}
