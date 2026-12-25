import 'dart:math' as math;

import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/usecases/load_curriculum.dart';

import '../entities/challenge.dart';
import '../entities/session_config.dart';
import 'challenge_strategy.dart';
import 'strategies/boss_battle_strategy.dart';
import 'strategies/rune_bridge_strategy.dart';
import 'strategies/spell_forge_strategy.dart';
import 'strategies/word_catcher_strategy.dart';

/// Factory Pattern delegating to per-mode Strategy implementations.
/// Keeps game session creation decoupled from how each mode builds challenges.
class ChallengeFactory {
  ChallengeFactory({Map<GameMode, ChallengeStrategy>? strategies})
      : _strategies = strategies ??
            const {
              GameMode.wordCatcher: WordCatcherStrategy(),
              GameMode.spellForge: SpellForgeStrategy(),
              GameMode.runeBridge: RuneBridgeStrategy(),
              GameMode.bossBattle: BossBattleStrategy(),
              GameMode.starMatch: WordCatcherStrategy(),
              GameMode.skyHop: WordCatcherStrategy(),
              GameMode.treasureQuest: WordCatcherStrategy(),
            };

  final Map<GameMode, ChallengeStrategy> _strategies;

  List<Challenge> create({
    required SessionConfig config,
    required CurriculumBundle bundle,
    List<String> priorityWordIds = const [],
  }) {
    final strategy = _strategies[config.mode] ?? const WordCatcherStrategy();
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
