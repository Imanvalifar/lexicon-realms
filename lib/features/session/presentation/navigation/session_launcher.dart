import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/game_mode.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/session/domain/entities/session_config.dart';
import 'package:lexicon_realms/features/session/domain/services/game_mode_selector.dart';
import 'package:lexicon_realms/features/session/presentation/pages/game_session_page.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Launches the exact mini-game authored for [stage] — deterministic, never
/// random — with the player's placed CEFR level included.
void launchStage(BuildContext context, Stage stage) {
  final settings = context.read<SettingsCubit>().state;
  final selectedMode = GameModeSelector.modeForStage(stage);
  final effectiveLevels = GameModeSelector.effectiveCefrLevels(
    stage.cefrLevels,
    settings.userCefrLevel,
  );
  final base = SessionConfig.fromStage(
    stage,
    usePersianPrompts: settings.persianHintsEnabled,
  );
  final config = SessionConfig(
    stageId: base.stageId,
    mode: selectedMode,
    title: base.title,
    goalCount: base.goalCount,
    maxHearts: base.maxHearts,
    cefrLevels: effectiveLevels,
    categories: base.categories,
    rewardXp: base.rewardXp,
    rewardCoins: base.rewardCoins,
    bossName: base.bossName,
    bossTitle: base.bossTitle,
    usePersianPrompts: base.usePersianPrompts,
  );
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GameSessionPage(config: config),
    ),
  );
}

/// Launches an SRS Smart Review session prioritizing due vocabulary words.
void launchSrsReview(BuildContext context, GameMode mode) {
  final persian = context.read<SettingsCubit>().state.persianHintsEnabled;
  final dueIds = context.read<SrsCubit>().state.dueWordIds;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => GameSessionPage(
        config: SessionConfig.srsReview(
          mode: mode,
          goalCount: 10,
          usePersianPrompts: persian,
        ),
        priorityWordIds: dueIds,
      ),
    ),
  );
}

Future<void> showSrsModePicker(BuildContext context) async {
  final dueCount = context.read<SrsCubit>().state.dueCount;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.bgSurface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const GuideButton(GuideId.review),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GuideTarget(
                      GuideId.review,
                      0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sheetContext.l10n.smartReviewDojo,
                            style: const TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            dueCount > 0
                                ? sheetContext.l10n.dueWordsToday(dueCount)
                                : sheetContext.l10n.noDueCardsWarmup,
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              for (final mode in const [GameMode.orchardRush, GameMode.spellForge, GameMode.bossBattle])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GuideTarget.when(
                    mode == GameMode.spellForge,
                    GuideId.review,
                    1,
                    child: JuicyButton(
                      label: sheetContext.l10n.modeTaglineLine(
                        sheetContext.l10n.modeLabel(mode),
                        sheetContext.l10n.modeTagline(mode),
                      ),
                      icon: mode.icon,
                      width: double.infinity,
                      height: 60,
                      fontSize: 16,
                      color: Color.lerp(
                        AppColors.bgElevated,
                        mode.accentColor,
                        0.35,
                      )!,
                      shadowColor: AppColors.bgDeep,
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        launchSrsReview(context, mode);
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
