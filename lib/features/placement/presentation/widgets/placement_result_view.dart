import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_ui.dart';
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
  bool _finishing = false;

  Future<void> _finish({required bool markPreviousKnown}) async {
    if (_finishing) return;
    setState(() => _finishing = true);
    try {
      await _save(markPreviousKnown);
    } catch (_) {
      if (!mounted) return;
      setState(() => _finishing = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.onboardingSaveError)));
    }
  }

  Future<void> _save(bool markPreviousKnown) async {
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

    return PopScope(
      canPop: !_finishing,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const JourneyScene(location: 'summit_of_trials', height: 150),
            const SizedBox(height: 22),
            StepTitle(
              l10n.placementResultTitle(widget.placedLevel),
              l10n.placementResultScore(widget.correctCount, widget.totalCount),
            ),
            if (prevLevels.isNotEmpty) ...[
              Text(
                l10n.placementPreviousTitle(prevLevels.join(', ')),
                style: context.type.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                l10n.placementPreviousBody(
                  prevWordCount,
                  prevLevels.join(' & '),
                  widget.placedLevel,
                ),
                style: context.type.bodyLarge?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (_finishing)
              LinearProgressIndicator(semanticsLabel: l10n.loadingAdventure)
            else if (prevLevels.isNotEmpty) ...[
              JourneyAction(
                label: l10n.placementMarkKnown(prevLevels.join('/')),
                icon: Icons.done_all_rounded,
                onPressed: () => _finish(markPreviousKnown: true),
              ),
              JourneyLink(
                label: l10n.placementKeepPrevious(prevLevels.join('/')),
                onPressed: () => _finish(markPreviousKnown: false),
              ),
            ] else
              JourneyAction(
                label: l10n.placementStartA1,
                onPressed: () => _finish(markPreviousKnown: false),
              ),
          ],
        ),
      ),
    );
  }
}
