import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
import 'package:lexicon_realms/features/guides/presentation/guide_button.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_backdrop.dart';
import 'package:lexicon_realms/features/onboarding/presentation/widgets/onboarding_ui.dart';
import 'package:lexicon_realms/features/placement/domain/services/placement_exam_builder.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/placement_option_tile.dart';
import '../widgets/placement_result_view.dart';

class PlacementExamPage extends StatefulWidget {
  const PlacementExamPage({super.key});

  @override
  State<PlacementExamPage> createState() => _PlacementExamPageState();
}

class _PlacementExamPageState extends State<PlacementExamPage> {
  List<PlacementQuestion>? _questions;
  final List<bool> _results = [];

  void _answer(int index, int selectedIndex) {
    if (index != _results.length) return;
    final q = _questions![index];
    setState(() => _results.add(selectedIndex == q.correctIndex));
  }

  @override
  Widget build(BuildContext context) {
    final curriculum = context.watch<CurriculumCubit>().state;
    // Do not score a cold start while the local question pool is loading.
    if (curriculum.bundle != null) {
      _questions ??= const PlacementExamBuilder().buildExam(
        curriculum.bundle!.words,
      );
    }
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.worldPalette.bgDeep,
        centerTitle: true,
        actions: [
          if (_results.length < (_questions?.length ?? 0))
            const GuideButton(GuideId.placement),
        ],
        title: Text(l.placementExamTitle, style: context.type.titleLarge),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: OnboardingBackdrop()),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: _body(curriculum),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(CurriculumState curriculum) {
    final l = context.l10n;
    final questions = _questions;
    if (questions == null || questions.isEmpty) {
      if (curriculum.status == CurriculumStatus.loading ||
          curriculum.status == CurriculumStatus.initial) {
        return CircularProgressIndicator(semanticsLabel: l.loadingAdventure);
      }
      return JourneyLink(
        label: curriculum.status == CurriculumStatus.failure
            ? l.retry
            : l.onboardingBack,
        onPressed: () {
          if (curriculum.status == CurriculumStatus.failure) {
            context.read<CurriculumCubit>().load();
          } else {
            Navigator.of(context).pop();
          }
        },
      );
    }
    final index = _results.length;
    if (index == questions.length) {
      return PlacementResultView(
        placedLevel: const PlacementExamBuilder().evaluateLevel(
          questions,
          _results,
        ),
        correctCount: _results.where((r) => r).length,
        totalCount: questions.length,
      );
    }
    final question = questions[index];
    return SingleChildScrollView(
      key: ValueKey(index),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.placementQuestionOf(index + 1, questions.length),
                  style: context.type.titleMedium,
                ),
              ),
              Text(
                question.cefrLevel,
                textDirection: TextDirection.ltr,
                style: context.type.titleMedium?.copyWith(
                  color: context.emphasis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: (index + 1) / questions.length,
            color: context.emphasis,
            backgroundColor: context.worldPalette.borderBright,
            borderRadius: BorderRadius.circular(5),
            minHeight: 6,
          ),
          const SizedBox(height: 32),
          Text(
            l.placementQuestionPrompt,
            textAlign: TextAlign.center,
            style: context.type.bodyLarge,
          ),
          const SizedBox(height: 8),
          GuideTarget(
            GuideId.placement,
            0,
            child: Semantics(
              liveRegion: true,
              header: true,
              child: Text(
                question.prompt,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                style: context.type.displaySmall?.copyWith(
                  color: context.emphasis,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < question.options.length; i++)
            PlacementOptionTile(
              label: question.options[i],
              index: i,
              onTap: () => _answer(index, i),
            ),
        ],
      ),
    );
  }
}
