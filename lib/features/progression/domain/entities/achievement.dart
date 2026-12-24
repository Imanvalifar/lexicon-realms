import 'package:equatable/equatable.dart';

class Achievement extends Equatable {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.rewardCoins,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final int rewardCoins;
  final int target;

  @override
  List<Object?> get props => [id, title, description, emoji, rewardCoins, target];
}

class AchievementProgress extends Equatable {
  const AchievementProgress({
    required this.achievement,
    required this.current,
    required this.isUnlocked,
  });

  final Achievement achievement;
  final int current;
  final bool isUnlocked;

  double get ratio => achievement.target <= 0 ? 0 : (current / achievement.target).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [achievement, current, isUnlocked];
}

abstract final class AchievementCatalog {
  static const List<Achievement> all = [
    Achievement(
      id: 'first_words',
      title: 'First Steps',
      description: 'Answer 10 challenges correctly',
      emoji: '👣',
      rewardCoins: 50,
      target: 10,
    ),
    Achievement(
      id: 'combo_5',
      title: 'On Fire',
      description: 'Reach a 5x combo streak',
      emoji: '🔥',
      rewardCoins: 75,
      target: 5,
    ),
    Achievement(
      id: 'stage_clear',
      title: 'Pathfinder',
      description: 'Complete your first stage',
      emoji: '🗺️',
      rewardCoins: 60,
      target: 1,
    ),
    Achievement(
      id: 'perfect_stage',
      title: 'Flawless Victory',
      description: 'Finish a stage with full hearts and 0 mistakes',
      emoji: '💎',
      rewardCoins: 150,
      target: 1,
    ),
    Achievement(
      id: 'boss_slayer',
      title: 'Boss Slayer',
      description: 'Defeat your first realm boss',
      emoji: '⚔️',
      rewardCoins: 200,
      target: 1,
    ),
    Achievement(
      id: 'word_hunter_50',
      title: 'Word Hunter',
      description: 'Encounter 50 unique vocabulary words',
      emoji: '🔍',
      rewardCoins: 120,
      target: 50,
    ),
    Achievement(
      id: 'word_hunter_150',
      title: 'Lexicon Collector',
      description: 'Encounter 150 unique vocabulary words',
      emoji: '📚',
      rewardCoins: 300,
      target: 150,
    ),
    Achievement(
      id: 'level_5',
      title: 'Rising Scholar',
      description: 'Reach player level 5',
      emoji: '🎓',
      rewardCoins: 150,
      target: 5,
    ),
    Achievement(
      id: 'level_10',
      title: 'Word Knight',
      description: 'Reach player level 10',
      emoji: '🛡️',
      rewardCoins: 300,
      target: 10,
    ),
    Achievement(
      id: 'star_collector',
      title: 'Star Collector',
      description: 'Earn 20 stars across the realms',
      emoji: '⭐',
      rewardCoins: 250,
      target: 20,
    ),
    Achievement(
      id: 'combo_10',
      title: 'Unstoppable',
      description: 'Reach a 10x combo streak',
      emoji: '⚡',
      rewardCoins: 180,
      target: 10,
    ),
    Achievement(
      id: 'streak_3',
      title: 'Daily Devotion',
      description: 'Keep a 3-day learning streak',
      emoji: '📅',
      rewardCoins: 200,
      target: 3,
    ),
  ];

  static int metricValue(String achievementId, PlayerStatsSnapshot stats) {
    switch (achievementId) {
      case 'first_words':
        return stats.totalCorrectAnswers;
      case 'combo_5':
        return stats.bestCombo;
      case 'stage_clear':
        return stats.totalStagesCompleted;
      case 'perfect_stage':
        return stats.perfectStages;
      case 'boss_slayer':
        return stats.bossesDefeated;
      case 'word_hunter_50':
      case 'word_hunter_150':
        return stats.encounteredWordCount;
      case 'level_5':
      case 'level_10':
        return stats.level;
      case 'star_collector':
        return stats.totalStars;
      case 'combo_10':
        return stats.bestCombo;
      case 'streak_3':
        return stats.longestStreak;
      default:
        return 0;
    }
  }
}

/// Read-only snapshot used by the achievement evaluator.
class PlayerStatsSnapshot extends Equatable {
  const PlayerStatsSnapshot({
    required this.level,
    required this.totalCorrectAnswers,
    required this.totalStagesCompleted,
    required this.bossesDefeated,
    required this.perfectStages,
    required this.bestCombo,
    required this.encounteredWordCount,
    required this.totalStars,
    required this.longestStreak,
  });

  final int level;
  final int totalCorrectAnswers;
  final int totalStagesCompleted;
  final int bossesDefeated;
  final int perfectStages;
  final int bestCombo;
  final int encounteredWordCount;
  final int totalStars;
  final int longestStreak;

  @override
  List<Object?> get props => [
        level,
        totalCorrectAnswers,
        totalStagesCompleted,
        bossesDefeated,
        perfectStages,
        bestCombo,
        encounteredWordCount,
        totalStars,
        longestStreak,
      ];
}
