import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';

/// Opens a rich Stage Preview sheet where the player can study the stage's
/// key vocabulary BEFORE launching the game!
Future<void> showStagePreviewSheet(BuildContext context, Stage stage) {
  final curriculum = context.read<CurriculumCubit>();
  final settings = context.read<SettingsCubit>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<CurriculumCubit>.value(value: curriculum),
        BlocProvider<SettingsCubit>.value(value: settings),
      ],
      child: _StagePreviewSheet(stage: stage),
    ),
  );
}

class _StagePreviewSheet extends StatelessWidget {
  const _StagePreviewSheet({required this.stage});

  final Stage stage;

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final bundle = context.watch<CurriculumCubit>().state.bundle;
    final persian = context.watch<SettingsCubit>().state.persianHintsEnabled;

    final previewWords = <WordItem>[
      if (bundle != null)
        ...bundle.words
            .where((w) => stage.cefrLevels.contains(w.level))
            .take(5),
    ];

    return Container(
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: palette.borderBright),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: palette.textMuted.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: stage.mode.accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(stage.mode.icon, color: stage.mode.accentColor, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.stageTitle(stage.id, fallback: stage.title),
                        style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        '${context.l10n.modeLabel(stage.mode)} • ${stage.cefrLevels.join(' / ')}',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (previewWords.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Study Key Words Before Playing',
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: previewWords.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final w = previewWords[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: palette.bgElevated,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.word,
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: palette.textPrimary,
                                  ),
                                ),
                                Text(
                                  persian && w.translationFa.isNotEmpty
                                      ? '${w.definitionEn} • ${w.translationFa}'
                                      : w.definitionEn,
                                  maxLines: 2,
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
                          IconButton(
                            onPressed: () => sl<SpeechService>().speak(w.word),
                            icon: Icon(Icons.volume_up_rounded, color: palette.accent),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 18),
            JuicyButton(
              label: 'Start Stage',
              icon: Icons.play_arrow_rounded,
              width: double.infinity,
              height: 54,
              color: palette.success,
              shadowColor: const Color(0xFF047857),
              onPressed: () {
                Navigator.of(context).pop();
                launchStage(context, stage);
              },
            ),
          ],
        ),
      ),
    );
  }
}
