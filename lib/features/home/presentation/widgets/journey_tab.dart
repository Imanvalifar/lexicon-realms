import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/core/constants/app_constants.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/books/presentation/pages/book_library_page.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/realm.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/progression/domain/entities/player_profile.dart';
import 'package:lexicon_realms/features/progression/domain/services/progression_domain_service.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/features/story_reader/presentation/pages/story_library_page.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

class JourneyTab extends StatelessWidget {
  const JourneyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProgressionBloc>().state.profile;
    final srs = context.watch<SrsCubit>().state;
    final curriculum = context.watch<CurriculumCubit>().state;
    final bundle = curriculum.bundle;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final heroCard = _HeroRankCard(profile: profile);
          final continueCard = _ContinueAdventureCard(
            stages: bundle?.stages ?? const [],
            realms: bundle?.realms ?? const [],
            profile: profile,
          );
          final reviewCard = _SmartReviewCard(
            dueCount: srs.dueCount,
            mastered: srs.masteredCount,
            totalTracked: srs.cards.length,
          );
          final questsCard = _DailyQuestsCard(profile: profile);
          const storiesCard = _StoriesEntryCard();
          const booksCard = _BooksEntryCard();

          final leftColumn = Column(
            children: [
              heroCard,
              const SizedBox(height: 16),
              continueCard,
              const SizedBox(height: 16),
              storiesCard,
              const SizedBox(height: 16),
              booksCard,
              const SizedBox(height: 16),
              const _QuickPracticeRow(),
            ],
          );
          final rightColumn = Column(
            children: [reviewCard, const SizedBox(height: 16), questsCard],
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            physics: const BouncingScrollPhysics(),
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: leftColumn),
                    const SizedBox(width: 18),
                    Expanded(flex: 4, child: rightColumn),
                  ],
                )
              else ...[
                heroCard,
                const SizedBox(height: 16),
                continueCard,
                const SizedBox(height: 16),
                const _StoriesEntryCard(),
                const SizedBox(height: 16),
                const _BooksEntryCard(),
                const SizedBox(height: 16),
                reviewCard,
                const SizedBox(height: 16),
                questsCard,
                const SizedBox(height: 16),
                const _QuickPracticeRow(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _HeroRankCard extends StatelessWidget {
  const _HeroRankCard({required this.profile});

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    final req = AppConstants.xpRequiredForLevel(profile.level);
    return GlassCard(
      gradient: const LinearGradient(
        colors: [Color(0xFF2B2270), Color(0xFF1B2C5E)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: AppColors.primary.withValues(alpha: 0.45),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;
          final chips = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MiniCurrencyChip(
                icon: Icons.monetization_on_rounded,
                value: '${profile.coins}',
                color: AppColors.gold,
              ),
              const SizedBox(width: 8),
              _MiniCurrencyChip(
                icon: Icons.local_fire_department_rounded,
                value: '${profile.streakDays}d',
                color: AppColors.danger,
              ),
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 56 : 66,
                    height: compact ? 56 : 66,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.45),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${profile.level}',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: compact ? 28 : 32,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: compact ? 12 : 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: compact ? 22 : 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          context.l10n.rankTitle(profile.level),
                          style: const TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ...[chips, const SizedBox(width: 0)],
                ],
              ),
              if (compact) ...[const SizedBox(height: 12), chips],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.l10n.heroLevelProgress(profile.level),
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    context.l10n.xpOf(profile.xp, req),
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              XpProgressBar(
                progress: profile.xp / req,
                height: 13,
                color: AppColors.gold,
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, statConstraints) {
                  final stats = [
                    _QuickStat(
                      icon: Icons.star_rounded,
                      label: '${profile.totalStars}',
                      sub: context.l10n.stars,
                      color: AppColors.gold,
                    ),
                    _QuickStat(
                      icon: Icons.task_alt_rounded,
                      label: '${profile.totalStagesCompleted}',
                      sub: context.l10n.stages,
                      color: AppColors.success,
                    ),
                    _QuickStat(
                      icon: Icons.bolt_rounded,
                      label: '${profile.bestCombo}x',
                      sub: context.l10n.bestCombo,
                      color: AppColors.primary,
                    ),
                    _QuickStat(
                      icon: Icons.track_changes_rounded,
                      label: '${(profile.accuracy * 100).round()}%',
                      sub: context.l10n.accuracy,
                      color: AppColors.accent,
                    ),
                  ];
                  if (statConstraints.maxWidth < 360) {
                    return Column(
                      children: [
                        Row(children: [stats[0], stats[1]]),
                        const SizedBox(height: 12),
                        Row(children: [stats[2], stats[3]]),
                      ],
                    );
                  }
                  return Row(children: stats);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String sub;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                Text(
                  sub,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCurrencyChip extends StatelessWidget {
  const _MiniCurrencyChip({
    required this.icon,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
              color: color,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContinueAdventureCard extends StatelessWidget {
  const _ContinueAdventureCard({
    required this.stages,
    required this.realms,
    required this.profile,
  });

  final List<Stage> stages;
  final List<Realm> realms;
  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    const policy = StageUnlockPolicy();
    final recommended = stages.isEmpty
        ? null
        : policy.recommendedNextStage(realms, stages, profile);
    if (recommended == null) {
      return GlassCard(
        child: Text(
          context.l10n.loadingAdventure,
          style: const TextStyle(fontFamily: 'Nunito'),
        ),
      );
    }
    final realmMatches = realms
        .where((r) => r.id == recommended.realmId)
        .toList();
    final realmEmoji = realmMatches.isNotEmpty
        ? realmMatches.first.emoji
        : '🗺️';
    final realmName = realmMatches.isNotEmpty
        ? context.l10n.realmName(
            realmMatches.first.id,
            fallback: realmMatches.first.name,
          )
        : recommended.realmId;

    return GlassCard(
      gradient: LinearGradient(
        colors: [
          const Color(0xFF1E3A8A).withValues(alpha: 0.55),
          AppColors.bgSurface,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: AppColors.accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(realmEmoji, style: const TextStyle(fontSize: 34)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      realmName.toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                        color: AppColors.accent,
                      ),
                    ),
                    Text(
                      context.l10n.stageTitle(
                        recommended.id,
                        fallback: recommended.title,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                recommended.mode.icon,
                color: recommended.mode.accentColor,
                size: 30,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.stageSummary(
              context.l10n.modeLabel(recommended.mode),
              recommended.index,
              recommended.cefrLevels.join(' / '),
            ),
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          JuicyButton(
            label: context.l10n.continueAdventure,
            icon: Icons.play_arrow_rounded,
            width: double.infinity,
            height: 62,
            fontSize: 20,
            color: AppColors.success,
            shadowColor: AppColors.successDark,
            onPressed: () => launchStage(context, recommended),
          ),
        ],
      ),
    );
  }
}

class _SmartReviewCard extends StatelessWidget {
  const _SmartReviewCard({
    required this.dueCount,
    required this.mastered,
    required this.totalTracked,
  });

  final int dueCount;
  final int mastered;
  final int totalTracked;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: LinearGradient(
        colors: [
          const Color(0xFF3B0764).withValues(alpha: 0.6),
          AppColors.bgSurface,
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderColor: AppColors.primary.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🧠', style: TextStyle(fontSize: 34)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.smartReviewDojo,
                  style: const TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: dueCount > 0
                      ? AppColors.danger.withValues(alpha: 0.2)
                      : AppColors.success.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  dueCount > 0
                      ? context.l10n.dueCount(dueCount)
                      : context.l10n.allCaughtUp,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: dueCount > 0 ? AppColors.danger : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            dueCount > 0
                ? context.l10n.reviewPromptDue(dueCount)
                : context.l10n.reviewPromptNone,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                context.l10n.masteredCount(mastered),
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  color: AppColors.gold,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                context.l10n.trackedCount(totalTracked),
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          JuicyButton(
            label: dueCount > 0
                ? context.l10n.startSmartReview
                : context.l10n.openReviewDojo,
            icon: Icons.psychology_rounded,
            width: double.infinity,
            color: AppColors.primary,
            shadowColor: AppColors.primaryDark,
            onPressed: () => showSrsModePicker(context),
          ),
        ],
      ),
    );
  }
}

class _DailyQuestsCard extends StatelessWidget {
  const _DailyQuestsCard({required this.profile});

  final PlayerProfile profile;

  @override
  Widget build(BuildContext context) {
    const domainService = ProgressionDomainService();
    final quests = domainService.dailyQuestsFor(profile);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: AppColors.gold),
              const SizedBox(width: 8),
              Text(
                context.l10n.dailyQuests,
                style: const TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final q in quests)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(q.emoji, style: const TextStyle(fontSize: 20)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.l10n.questTitle(q.id),
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: q.isCompleted
                                ? AppColors.success
                                : Colors.white,
                            decoration: q.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      Text(
                        '${q.progress}/${q.target}',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: XpProgressBar(
                          progress: q.ratio,
                          height: 8,
                          color: q.isCompleted
                              ? AppColors.success
                              : AppColors.gold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '+${q.rewardCoins}🪙',
                        style: const TextStyle(
                          fontFamily: 'Fredoka',
                          color: AppColors.gold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickPracticeRow extends StatelessWidget {
  const _QuickPracticeRow();

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProgressionBloc>().state.profile;
    final levels = profile.level >= 8
        ? const ['A2', 'B1', 'B2']
        : profile.level >= 4
        ? const ['A1', 'A2', 'B1']
        : const ['A1', 'A2'];

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.quickPractice,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            context.l10n.quickPracticeSubtitle,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final mode in GameMode.values)
                ActionChip(
                  avatar: Icon(mode.icon, size: 18, color: mode.accentColor),
                  label: Text(
                    context.l10n.modeLabel(mode),
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  backgroundColor: mode.accentColor.withValues(alpha: 0.12),
                  side: BorderSide(
                    color: mode.accentColor.withValues(alpha: 0.3),
                  ),
                  onPressed: () {
                    final persian = context
                        .read<SettingsCubit>()
                        .state
                        .persianHintsEnabled;
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => GameSessionPage(
                          config: SessionConfig(
                            title: context.l10n.practiceMode(
                              context.l10n.modeLabel(mode),
                            ),
                            mode: mode,
                            goalCount: 10,
                            maxHearts: 5,
                            cefrLevels: levels,
                            categories: const [],
                            rewardXp: 180,
                            rewardCoins: 90,
                            usePersianPrompts: persian,
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StoriesEntryCard extends StatelessWidget {
  const _StoriesEntryCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const StoryLibraryPage()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.pink.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  color: AppColors.pink,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.storiesTitle,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.storiesSubtitle,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BooksEntryCard extends StatelessWidget {
  const _BooksEntryCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const BookLibraryPage()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.library_books_rounded,
                  color: AppColors.accent,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.booksTitle,
                      style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.booksSubtitle,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
