import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/glass_card.dart';
import 'package:lexicon_realms/core/widgets/juicy_button.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/placement/domain/services/placement_exam_builder.dart';
import 'package:lexicon_realms/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:lexicon_realms/features/srs/presentation/cubit/srs_cubit.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class PlacementResultView extends StatefulWidget {
  const PlacementResultView({
    super.key,
    required this.placedLevel,
    required this.correctCount,
    required this.totalCount,
  });

  final String placedLevel;
  final int correctCount;
  final int totalCount;

  @override
  State<PlacementResultView> createState() => _PlacementResultViewState();
}

class _PlacementResultViewState extends State<PlacementResultView> {
  bool _markedPrevious = false;

  Future<void> _finish({required bool markPreviousKnown}) async {
    final prevLevels = PlacementExamBuilder.previousLevelsFor(
      widget.placedLevel,
    );
    if (markPreviousKnown && prevLevels.isNotEmpty) {
      final words =
          context.read<CurriculumCubit>().state.bundle?.words ?? const [];
      final prevIds = words
          .where((w) => prevLevels.contains(w.level))
          .map((w) => w.id)
          .toList();
      await context.read<SrsCubit>().markWordsMastered(prevIds);
      setState(() => _markedPrevious = true);
    }
    if (!mounted) return;
    await context.read<SettingsCubit>().completePlacement(widget.placedLevel);
    if (mounted && Navigator.of(context).canPop()) {
      // `true` tells the onboarding flow that placement finished so it can
      // move on to the optional account step.
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final l10n = context.l10n;
    final prevLevels = PlacementExamBuilder.previousLevelsFor(
      widget.placedLevel,
    );
    final words =
        context.watch<CurriculumCubit>().state.bundle?.words ?? const [];
    final prevWordCount = words
        .where((w) => prevLevels.contains(w.level))
        .length;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: GlassCard(
            borderColor: palette.gold.withValues(alpha: 0.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: palette.heroCardGradient,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.placedLevel,
                    style: const TextStyle(
                      fontFamily: 'Fredoka',
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.placementResultTitle(widget.placedLevel),
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.placementResultScore(
                    widget.correctCount,
                    widget.totalCount,
                  ),
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                if (prevLevels.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.bgElevated,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.placementPreviousTitle(prevLevels.join(', ')),
                          style: TextStyle(
                            fontFamily: 'Fredoka',
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: palette.accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.placementPreviousBody(
                            prevWordCount,
                            prevLevels.join(' & '),
                            widget.placedLevel,
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 13,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  JuicyButton(
                    label: _markedPrevious
                        ? l10n.placementMarkedKnown
                        : l10n.placementMarkKnown(prevLevels.join('/')),
                    icon: Icons.done_all_rounded,
                    width: double.infinity,
                    height: 54,
                    color: palette.success,
                    shadowColor: const Color(0xFF047857),
                    onPressed: () => _finish(markPreviousKnown: true),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => _finish(markPreviousKnown: false),
                    child: Text(
                      l10n.placementKeepPrevious(prevLevels.join('/')),
                      style: TextStyle(
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w800,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ] else ...[
                  JuicyButton(
                    label: l10n.placementStartA1,
                    icon: Icons.play_arrow_rounded,
                    width: double.infinity,
                    height: 54,
                    color: palette.primary,
                    shadowColor: palette.primaryDark,
                    onPressed: () => _finish(markPreviousKnown: false),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
