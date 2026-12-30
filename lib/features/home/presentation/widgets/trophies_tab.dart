import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class TrophiesTab extends StatelessWidget {
  const TrophiesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final profile = context.watch<ProgressionBloc>().state.profile;
    const domainService = ProgressionDomainService();
    final achievements = domainService.achievementsFor(profile);
    final unlockedCount = achievements.where((a) => a.isUnlocked).length;

    final l10n = context.l10n;
    final stats = [
      (
        l10n.stagesWon,
        '${profile.totalStagesCompleted}',
        Icons.map_rounded,
        palette.primary,
      ),
      (
        l10n.perfectRuns,
        '${profile.perfectStages}',
        Icons.diamond_rounded,
        palette.accent,
      ),
      (
        l10n.bossesSlain,
        '${profile.bossesDefeated}',
        Icons.workspace_premium_rounded,
        palette.gold,
      ),
      (
        l10n.totalStars,
        '${profile.totalStars}',
        Icons.star_rounded,
        palette.gold,
      ),
      (
        l10n.bestCombo,
        '${profile.bestCombo}x',
        Icons.bolt_rounded,
        palette.primary,
      ),
      (
        l10n.accuracy,
        '${(profile.accuracy * 100).round()}%',
        Icons.track_changes_rounded,
        palette.success,
      ),
      (
        l10n.wordsSeen,
        '${profile.encounteredWordIds.length}',
        Icons.menu_book_rounded,
        palette.accent,
      ),
      (
        l10n.longestStreak,
        '${profile.longestStreak}d',
        Icons.local_fire_department_rounded,
        palette.danger,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      physics: const BouncingScrollPhysics(),
      children: [
        GlassCard(
          gradient: palette.heroCardGradient,
          child: Row(
            children: [
              const GuideButton(GuideId.trophies),
              SvgAsset(GameArt.of(context).trophyGold, width: 56, height: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hall of Honor',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$unlockedCount of ${achievements.length} Trophies Unlocked',
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 900 ? 4 : 2;
            const gap = 12.0;
            final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final s in stats)
                  GuideTarget.when(
                    s.$3 == Icons.star_rounded,
                    GuideId.trophies,
                    0,
                    child: SizedBox(
                      width: w,
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(s.$3, color: s.$4, size: 26),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.$2,
                                    style: TextStyle(
                                      fontFamily: 'Fredoka',
                                      fontSize: 21,
                                      fontWeight: FontWeight.w700,
                                      color: s.$4,
                                    ),
                                  ),
                                  Text(
                                    s.$1,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Nunito',
                                      fontSize: 12,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GuideTarget(
            GuideId.trophies,
            1,
            child: Text(
              context.l10n.achievements,
              style: TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
          ),
        ),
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
                for (var i = 0; i < achievements.length; i++)
                  SizedBox(
                    width: w,
                    child: _TrophyPedestalCard(
                      title: context.l10n.achievementTitle(
                        achievements[i].achievement.id,
                      ),
                      description: context.l10n.achievementDescription(
                        achievements[i].achievement.id,
                      ),
                      rewardCoins: achievements[i].achievement.rewardCoins,
                      progress: achievements[i].current,
                      target: achievements[i].achievement.target,
                      isUnlocked: achievements[i].isUnlocked,
                      tierIndex: i,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TrophyPedestalCard extends StatelessWidget {
  const _TrophyPedestalCard({
    required this.title,
    required this.description,
    required this.rewardCoins,
    required this.progress,
    required this.target,
    required this.isUnlocked,
    required this.tierIndex,
  });

  final String title;
  final String description;
  final int rewardCoins;
  final int progress;
  final int target;
  final bool isUnlocked;
  final int tierIndex;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final ratio = target <= 0 ? 0.0 : (progress / target).clamp(0.0, 1.0);

    return GlassCard(
      borderColor: isUnlocked
          ? palette.gold.withValues(alpha: 0.55)
          : palette.borderSubtle,
      child: Row(
        children: [
          RepaintBoundary(
            child: SizedBox(
              width: 54,
              height: 60,
              child: Opacity(
                opacity: isUnlocked ? 1.0 : 0.35,
                child: SvgAsset(
                  switch (tierIndex % 3) {
                    0 => GameArt.of(context).trophyGold,
                    1 => GameArt.of(context).trophySilver,
                    _ => GameArt.of(context).trophyBronze,
                  },
                  width: 54,
                  height: 60,
                ),
              ),
            ),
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
                        title,
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? palette.gold
                              : palette.textPrimary,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '+$rewardCoins ',
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 13,
                            color: palette.gold,
                          ),
                        ),
                        SvgAsset(
                          GameArt.of(context).coin,
                          width: 16,
                          height: 16,
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                XpProgressBar(
                  progress: ratio,
                  height: 7,
                  color: isUnlocked ? palette.gold : palette.primary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
