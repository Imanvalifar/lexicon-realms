import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

class TrophiesTab extends StatelessWidget {
  const TrophiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProgressionBloc>().state.profile;
    const domainService = ProgressionDomainService();
    final achievements = domainService.achievementsFor(profile);
    final quests = domainService.dailyQuestsFor(profile);

    final l10n = context.l10n;
    final stats = [
      (l10n.stagesWon, '${profile.totalStagesCompleted}', Icons.map_rounded, AppColors.primary),
      (l10n.perfectRuns, '${profile.perfectStages}', Icons.diamond_rounded, AppColors.accent),
      (l10n.bossesSlain, '${profile.bossesDefeated}', Icons.workspace_premium_rounded, AppColors.gold),
      (l10n.totalStars, '${profile.totalStars}', Icons.star_rounded, AppColors.gold),
      (l10n.bestCombo, '${profile.bestCombo}x', Icons.bolt_rounded, AppColors.primary),
      (l10n.accuracy, '${(profile.accuracy * 100).round()}%', Icons.track_changes_rounded, AppColors.success),
      (l10n.wordsSeen, '${profile.encounteredWordIds.length}', Icons.menu_book_rounded, AppColors.accent),
      (l10n.longestStreak, '${profile.longestStreak}d', Icons.local_fire_department_rounded, AppColors.danger),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 960
                ? 4
                : constraints.maxWidth >= 600
                    ? 2
                    : 2;
            const gap = 12.0;
            final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final s in stats)
                  SizedBox(
                    width: w,
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(s.$3, color: s.$4, size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(s.$2, style: TextStyle(fontFamily: 'Fredoka', fontSize: 23, fontWeight: FontWeight.w700, color: s.$4)),
                                Text(s.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: AppColors.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        Text(context.l10n.achievements, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 900 ? 2 : 1;
            const gap = 14.0;
            final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final a in achievements)
                  SizedBox(
                    width: w,
                    child: GlassCard(
                      borderColor: a.isUnlocked ? AppColors.gold.withValues(alpha: 0.5) : AppColors.borderSubtle,
                      child: Row(
                        children: [
                          Opacity(
                            opacity: a.isUnlocked ? 1.0 : 0.45,
                            child: Text(a.achievement.emoji, style: const TextStyle(fontSize: 38)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        context.l10n.achievementTitle(a.achievement.id),
                                        style: TextStyle(
                                          fontFamily: 'Fredoka',
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: a.isUnlocked ? AppColors.gold : Colors.white,
                                        ),
                                      ),
                                    ),
                                    Text('+${a.achievement.rewardCoins}🪙', style: const TextStyle(fontFamily: 'Fredoka', fontSize: 13, color: AppColors.gold)),
                                  ],
                                ),
                                Text(context.l10n.achievementDescription(a.achievement.id), style: const TextStyle(fontFamily: 'Nunito', fontSize: 13, color: AppColors.textSecondary)),
                                const SizedBox(height: 8),
                                XpProgressBar(
                                  progress: a.ratio,
                                  height: 7,
                                  color: a.isUnlocked ? AppColors.gold : AppColors.primary,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Text(context.l10n.todaysQuests, style: const TextStyle(fontFamily: 'Fredoka', fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        for (final q in quests)
          GlassCard(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Text(q.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(context.l10n.questTitle(q.id), style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, fontWeight: FontWeight.w700)),
                ),
                Text('${q.progress}/${q.target}', style: const TextStyle(fontFamily: 'Fredoka', color: AppColors.accent)),
              ],
            ),
          ),
      ],
    );
  }
}
