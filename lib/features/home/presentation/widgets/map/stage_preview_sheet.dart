import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/di/service_locator.dart';
import 'package:lexicon_realms/app/theme/mode_visuals.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/services/speech_service.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/companions/domain/services/enemy_scaling.dart';
import 'package:lexicon_realms/features/companions/presentation/widgets/hero_part_views.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/stage.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/treasure_map.dart';
import 'package:lexicon_realms/features/curriculum/domain/entities/word_item.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/progression/presentation/bloc/progression_bloc.dart';
import 'package:lexicon_realms/features/session/presentation/navigation/session_launcher.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'map_theme.dart';

/// Opens the parchment stage preview sheet. It names the exact mini-game that
/// will launch, previews the category's key words and starts the stage with
/// the same deterministic game shown on the map.
Future<void> showStagePreviewSheet(
  BuildContext context,
  Stage stage, {
  TreasureMap? map,
  TreasureMapTheme? theme,
}) {
  final curriculum = context.read<CurriculumCubit>();
  final settings = context.read<SettingsCubit>();
  final progression = context.read<ProgressionBloc>();
  final matches =
      curriculum.state.bundle?.maps
          .where((m) => m.id == stage.mapId)
          .toList() ??
      const <TreasureMap>[];
  final resolvedMap = map ?? (matches.isEmpty ? null : matches.first);
  final resolvedTheme =
      theme ?? TreasureMapThemes.resolve(resolvedMap?.theme ?? 'jungle');

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<CurriculumCubit>.value(value: curriculum),
        BlocProvider<SettingsCubit>.value(value: settings),
        BlocProvider<ProgressionBloc>.value(value: progression),
      ],
      child: _StagePreviewSheet(
        stage: stage,
        map: resolvedMap,
        theme: resolvedTheme,
      ),
    ),
  );
}

class _StagePreviewSheet extends StatelessWidget {
  const _StagePreviewSheet({
    required this.stage,
    required this.map,
    required this.theme,
  });

  final Stage stage;
  final TreasureMap? map;
  final TreasureMapTheme theme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bundle = context.watch<CurriculumCubit>().state.bundle;
    final persian = context.watch<SettingsCubit>().state.persianHintsEnabled;
    final stars = context.select<ProgressionBloc, int>(
      (b) => b.state.profile.stageRecords[stage.id]?.stars ?? 0,
    );

    final previewWords = <WordItem>[];
    if (bundle != null) {
      final inCategory = bundle.words.where(
        (w) =>
            (stage.categories.isEmpty ||
                stage.categories.contains(w.category)) &&
            stage.cefrLevels.contains(w.level),
      );
      previewWords.addAll(inCategory.take(5));
      if (previewWords.length < 5) {
        for (final w in bundle.words) {
          if (previewWords.length >= 5) break;
          if (stage.cefrLevels.contains(w.level) &&
              !previewWords.any((p) => p.id == w.id)) {
            previewWords.add(w);
          }
        }
      }
    }

    final accent = theme.accent;
    final onAccent = accent.computeLuminance() > 0.55
        ? theme.ink
        : Colors.white;
    final ink = theme.ink;
    final inkSoft = theme.inkSoft;

    return Container(
      decoration: BoxDecoration(
        color: theme.paperTop,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: theme.ink.withValues(alpha: 0.35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: ink.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _buildHeader(context, l10n, stars),
              if (stage.isBossStage) ...[
                const SizedBox(height: 12),
                _buildBossBanner(context, l10n, ink),
              ],
              const SizedBox(height: 14),
              _buildGameCard(context, l10n, ink, inkSoft, accent),
              const SizedBox(height: 14),
              GuideTarget(
                GuideId.stage,
                0,
                child: _buildMetaRow(l10n, ink, inkSoft),
              ),
              if (previewWords.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.studyKeyWords,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: theme.accentDark,
                  ),
                ),
                const SizedBox(height: 8),
                for (final w in previewWords)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: _buildWordRow(w, persian, ink, inkSoft),
                  ),
              ],
              const SizedBox(height: 16),
              GuideTarget(
                GuideId.stage,
                1,
                child: JuicyButton(
                  label: l10n.playGame(l10n.modeLabel(stage.mode)),
                  icon: Icons.play_arrow_rounded,
                  width: double.infinity,
                  height: 56,
                  color: accent,
                  shadowColor: theme.accentDark,
                  textColor: onAccent,
                  onPressed: () {
                    Navigator.of(context).pop();
                    launchStage(context, stage);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n, int stars) {
    final mapLabel = map == null
        ? ''
        : l10n.mapName(map!.id, fallback: map!.name);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GuideButton(GuideId.stage),
        Container(
          width: 46,
          height: 46,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.paperBottom.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.ink.withValues(alpha: 0.25)),
          ),
          child: Text(
            stage.isBossStage ? '💀' : '${stage.index}',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontSize: stage.isBossStage ? 24 : 22,
              fontWeight: FontWeight.w700,
              color: theme.ink,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.stageTitle(stage.id, fallback: stage.title),
                style: TextStyle(
                  fontFamily: 'Fredoka',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  color: theme.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                map == null
                    ? l10n.categoryLabel(
                        stage.categories.isEmpty ? '' : stage.categories.first,
                      )
                    : '$mapLabel  •  ${l10n.categoryLabel(map!.category)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: theme.inkSoft,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var s = 1; s <= 3; s++)
              Icon(
                s <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 20,
                color: s <= stars
                    ? const Color(0xFFE8A317)
                    : theme.ink.withValues(alpha: 0.35),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildBossBanner(BuildContext context, AppLocalizations l10n, Color ink) {
    final children = context.worldPalette.mode.isChildren;
    final rival = EnemyScaling.forEncounter(
      context.read<ProgressionBloc>().state.profile.level,
      stage.id,
      children: children,
    );
    final layers = rival.toLayerSpec();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: theme.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.accent.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          HeroSvgCrop(
            assetPaths: [layers.headPath, ?layers.eyesPath, ?layers.hatPath],
            cropRect: const Rect.fromLTWH(14, 0, 332, 248),
            width: 66,
            height: 50,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.bossName(children ? rival.name : stage.bossName),
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                Text(
                  children ? l10n.wordBuddy : l10n.bossTitle(stage.bossTitle),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: theme.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context,
    AppLocalizations l10n,
    Color ink,
    Color inkSoft,
    Color accent,
  ) {
    final mode = stage.mode;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.paperBottom.withValues(alpha: 0.42),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ink.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: accent.withValues(alpha: 0.55)),
            ),
            child: Icon(mode.icon, color: theme.accentDark, size: 27),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.stageGameHeading.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    color: inkSoft,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  l10n.modeLabel(mode),
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.modeTagline(mode),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaRow(AppLocalizations l10n, Color ink, Color inkSoft) {
    Widget chip(IconData icon, String label) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: theme.paperTop.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: ink.withValues(alpha: 0.22)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: theme.accentDark),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: ink,
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        chip(Icons.school_rounded, stage.cefrLevels.join(' / ')),
        chip(Icons.flag_rounded, '${stage.goalCount} ${l10n.stageGoalsShort}'),
        chip(Icons.favorite_rounded, '${stage.maxHearts} ${l10n.heartsShort}'),
        chip(Icons.bolt_rounded, '+${stage.rewardXp} XP'),
        chip(Icons.monetization_on_rounded, '+${stage.rewardCoins}'),
      ],
    );
  }

  Widget _buildWordRow(WordItem w, bool persian, Color ink, Color inkSoft) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.paperTop.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: ink.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Text(w.emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  w.word,
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                    color: ink,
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
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                    color: inkSoft,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () {
              if (sl.isRegistered<SpeechService>()) {
                sl<SpeechService>().speak(w.word);
              }
            },
            icon: Icon(
              Icons.volume_up_rounded,
              color: theme.accentDark,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
