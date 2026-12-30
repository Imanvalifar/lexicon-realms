import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/core/services/audio_service.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/progression/domain/services/stage_unlock_policy.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_event.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_state.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_result.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class SessionResultPage extends StatefulWidget {
  const SessionResultPage({
    super.key,
    required this.result,
    this.priorityWordIds = const [],
  });

  final SessionResult result;
  final List<String> priorityWordIds;

  @override
  State<SessionResultPage> createState() => _SessionResultPageState();
}

class _SessionResultPageState extends State<SessionResultPage> {
  late final ConfettiController _confetti;
  late final ProgressionBloc _progressionBloc;
  late final SrsCubit _srsCubit;
  bool _applied = false;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _progressionBloc = context.read<ProgressionBloc>();
    _srsCubit = context.read<SrsCubit>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _applied) return;
      _applied = true;
      _progressionBloc.add(
        ProgressionSessionCompleted(widget.result.toRewardInput()),
      );
      unawaited(_applySrs());
      sl<AudioService>().playSfx(
        widget.result.isVictory ? SoundEffect.victory : SoundEffect.defeat,
      );
      if (widget.result.isVictory) _confetti.play();
    });
  }

  Future<void> _applySrs() async {
    await _srsCubit.registerEncounteredWords(widget.result.wordIdsEncountered);
    await _srsCubit.applySessionQualities(widget.result.reviewedWordQualities);
  }

  @override
  void dispose() {
    _confetti.dispose();
    _progressionBloc.add(const ProgressionOutcomeConsumed());
    super.dispose();
  }

  void _playAgain() {
    final settings = context.read<SettingsCubit>().state;
    final base = widget.result.config;
    final config = SessionConfig(
      stageId: base.stageId,
      mode: base.mode,
      title: base.title,
      goalCount: base.goalCount,
      maxHearts: base.maxHearts,
      cefrLevels: base.cefrLevels,
      categories: base.categories,
      rewardXp: base.rewardXp,
      rewardCoins: base.rewardCoins,
      bossName: base.bossName,
      bossTitle: base.bossTitle,
      isSrsReview: base.isSrsReview,
      usePersianPrompts: settings.persianHintsEnabled,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameSessionPage(
          config: config,
          priorityWordIds: widget.priorityWordIds,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final persianEnabled = context
        .watch<SettingsCubit>()
        .state
        .persianHintsEnabled;
    // Phone landscape is short: tighten the hero card so it fits without
    // dominating the viewport.
    final compact = MediaQuery.sizeOf(context).shortestSide < 600;

    return AmbientBackground(
      accentColor: result.isVictory ? AppColors.primary : AppColors.danger,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 860,
                    maxHeight: 980,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: BlocBuilder<ProgressionBloc, ProgressionState>(
                      builder: (context, progressionState) {
                        final update = progressionState.lastUpdateResult;
                        final profile = progressionState.profile;
                        final bundle = context
                            .watch<CurriculumCubit>()
                            .state
                            .bundle;

                        Stage? nextStage;
                        if (result.stageId != null && bundle != null) {
                          final matches = bundle.stages
                              .where((s) => s.id == result.stageId)
                              .toList();
                          if (matches.isNotEmpty) {
                            const policy = StageUnlockPolicy();
                            nextStage = policy.nextStageAfter(
                              matches.first,
                              bundle.maps,
                              bundle.stages,
                              profile,
                            );
                          }
                        }

                        return Column(
                          children: [
                            Expanded(
                              child: ListView(
                                physics: const BouncingScrollPhysics(),
                                children: [
                                  const Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: GuideButton(GuideId.result),
                                  ),
                                  GlassCard(
                                    padding: compact
                                        ? const EdgeInsets.symmetric(
                                            horizontal: 18,
                                            vertical: 14,
                                          )
                                        : const EdgeInsets.symmetric(
                                            horizontal: 28,
                                            vertical: 26,
                                          ),
                                    borderColor:
                                        (result.isVictory
                                                ? AppColors.gold
                                                : AppColors.danger)
                                            .withValues(alpha: 0.5),
                                    child: Column(
                                      children: [
                                        Text(
                                          result.isVictory
                                              ? (result.config.isSrsReview
                                                    ? context
                                                          .l10n
                                                          .reviewComplete
                                                    : context
                                                          .l10n
                                                          .stageComplete)
                                              : context.l10n.tryAgainHero,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontFamily: 'Fredoka',
                                            fontWeight: FontWeight.w700,
                                            fontSize: compact ? 26 : 38,
                                          ),
                                        ),
                                        SizedBox(height: compact ? 2 : 6),
                                        Text(
                                          context.l10n.sessionTitle(
                                            result.config.stageId,
                                            result.config.title,
                                            isSrsReview:
                                                result.config.isSrsReview,
                                          ),
                                          style: TextStyle(
                                            fontFamily: 'Nunito',
                                            fontSize: compact ? 14 : 17,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: compact ? 8 : 16),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(3, (i) {
                                            final lit = i < result.stars;
                                            return Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: compact ? 4 : 6,
                                              ),
                                              child: Icon(
                                                lit
                                                    ? Icons.star_rounded
                                                    : Icons
                                                          .star_outline_rounded,
                                                color: lit
                                                    ? AppColors.gold
                                                    : Colors.white24,
                                                size: compact ? 38 : 58,
                                              ),
                                            );
                                          }),
                                        ),
                                        SizedBox(height: compact ? 10 : 20),
                                        GuideTarget(
                                          GuideId.result,
                                          0,
                                          child: Wrap(
                                            spacing: 12,
                                            runSpacing: 12,
                                            alignment: WrapAlignment.center,
                                            children: [
                                              _StatPill(
                                                label: context.l10n.score,
                                                value: '${result.score}',
                                                color: AppColors.gold,
                                              ),
                                              _StatPill(
                                                label: context.l10n.accuracy,
                                                value:
                                                    '${(result.accuracy * 100).round()}%',
                                                color: AppColors.accent,
                                              ),
                                              _StatPill(
                                                label: context.l10n.bestCombo,
                                                value: '${result.maxCombo}x',
                                                color: AppColors.primary,
                                              ),
                                              _StatPill(
                                                label: context.l10n.xpEarned,
                                                value:
                                                    '+${update?.xpGained ?? (result.isVictory ? result.config.rewardXp : result.config.rewardXp ~/ 3)}',
                                                color: AppColors.success,
                                              ),
                                              _StatPill(
                                                label: context.l10n.coins,
                                                value:
                                                    '+${update?.coinsGained ?? (result.isVictory ? result.config.rewardCoins : result.config.rewardCoins ~/ 2)}',
                                                color: AppColors.gold,
                                              ),
                                            ],
                                          ),
                                        ),
                                        if ((update?.levelsGained ?? 0) >
                                            0) ...[
                                          const SizedBox(height: 16),
                                          _BannerChip(
                                            color: AppColors.gold,
                                            icon: Icons.military_tech_rounded,
                                            text: context.l10n.levelUpBanner(
                                              profile.level,
                                              context.l10n.rankTitle(
                                                profile.level,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (update != null &&
                                            update
                                                .newAchievements
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 12),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            alignment: WrapAlignment.center,
                                            children: [
                                              for (final a
                                                  in update.newAchievements)
                                                _BannerChip(
                                                  color: AppColors.primary,
                                                  icon: Icons
                                                      .emoji_events_rounded,
                                                  text: context.l10n
                                                      .achievementBanner(
                                                        context.l10n
                                                            .achievementTitle(
                                                              a.id,
                                                            ),
                                                        a.rewardCoins,
                                                      ),
                                                ),
                                            ],
                                          ),
                                        ],
                                        if (update != null &&
                                            update
                                                .completedQuestTitles
                                                .isNotEmpty) ...[
                                          const SizedBox(height: 10),
                                          GuideTarget(
                                            GuideId.result,
                                            1,
                                            child: Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              alignment: WrapAlignment.center,
                                              children: [
                                                for (final q
                                                    in update
                                                        .completedQuestTitles)
                                                  _BannerChip(
                                                    color: AppColors.accent,
                                                    icon:
                                                        Icons.task_alt_rounded,
                                                    text: context.l10n
                                                        .questDoneBanner(
                                                          context.l10n
                                                              .questTitleByText(
                                                                q,
                                                              ),
                                                        ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (result.mistakes.isNotEmpty) ...[
                                    const SizedBox(height: 18),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.school_rounded,
                                            color: AppColors.gold,
                                            size: 22,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            context.l10n.learnFromMistakes(
                                              result.mistakes.length,
                                            ),
                                            style: const TextStyle(
                                              fontFamily: 'Fredoka',
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    for (final m in result.mistakes.take(6))
                                      GlassCard(
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                          vertical: 14,
                                        ),
                                        child: Row(
                                          children: [
                                            if (m.emoji != null) ...[
                                              Text(
                                                m.emoji!,
                                                style: const TextStyle(
                                                  fontSize: 28,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                            ],
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    m.promptSummary,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontFamily: 'Nunito',
                                                      fontSize: 14,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    m.correctAnswer,
                                                    style: const TextStyle(
                                                      fontFamily: 'Fredoka',
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 21,
                                                      color: AppColors.gold,
                                                    ),
                                                  ),
                                                  if (m.explanation !=
                                                      null) ...[
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      m.explanation!,
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        fontFamily: 'Nunito',
                                                        fontSize: 13,
                                                        color:
                                                            AppColors.textMuted,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: context.l10n.listen,
                                              onPressed: () => unawaited(
                                                sl<SpeechService>().speak(
                                                  m.correctAnswer,
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.volume_up_rounded,
                                                color: AppColors.accent,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                  if (!result.isVictory && persianEnabled) ...[
                                    const SizedBox(height: 4),
                                    Center(
                                      child: Text(
                                        context.l10n.reviewEncouragement,
                                        textDirection: TextDirection.rtl,
                                        style: const TextStyle(
                                          fontFamily: 'Nunito',
                                          color: AppColors.textMuted,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              alignment: WrapAlignment.center,
                              children: [
                                JuicyButton(
                                  label: context.l10n.home,
                                  icon: Icons.home_rounded,
                                  color: AppColors.bgElevated,
                                  shadowColor: AppColors.bgSurface,
                                  onPressed: () =>
                                      Navigator.of(context)
                                          .popUntil((route) => route.isFirst),
                                ),
                                GuideTarget(
                                  GuideId.result,
                                  2,
                                  child: JuicyButton(
                                    label: context.l10n.playAgain,
                                    icon: Icons.replay_rounded,
                                    color: AppColors.primary,
                                    shadowColor: AppColors.primaryDark,
                                    onPressed: _playAgain,
                                  ),
                                ),
                                if (result.isVictory && nextStage != null)
                                  JuicyButton(
                                    label: context.l10n.nextStage,
                                    icon: Icons.arrow_forward_rounded,
                                    color: AppColors.success,
                                    shadowColor: AppColors.successDark,
                                    onPressed: () {
                                      final persian = context
                                          .read<SettingsCubit>()
                                          .state
                                          .persianHintsEnabled;
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute<void>(
                                          builder: (_) => GameSessionPage(
                                            config: SessionConfig.fromStage(
                                              nextStage!,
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
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confetti,
                blastDirection: math.pi / 2,
                blastDirectionality: BlastDirectionality.explosive,
                emissionFrequency: 0.04,
                numberOfParticles: 24,
                gravity: 0.18,
                colors: const [
                  AppColors.gold,
                  AppColors.accent,
                  AppColors.primary,
                  AppColors.success,
                  AppColors.pink,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerChip extends StatelessWidget {
  const _BannerChip({
    required this.color,
    required this.icon,
    required this.text,
  });

  final Color color;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontWeight: FontWeight.w900,
                fontSize: 14,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
