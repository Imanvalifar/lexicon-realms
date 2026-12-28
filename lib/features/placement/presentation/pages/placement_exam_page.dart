import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/widgets/ambient_background.dart';
import 'package:lexicon_realms/core/widgets/xp_progress_bar.dart';
import 'package:lexicon_realms/features/curriculum/presentation/cubit/curriculum_cubit.dart';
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
  late final List<PlacementQuestion> _questions;
  final List<bool> _results = [];
  int _index = 0;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final words =
          context.read<CurriculumCubit>().state.bundle?.words ?? const [];
      _questions = const PlacementExamBuilder().buildExam(words);
      _initialized = true;
    }
  }

  void _answer(int selectedIndex) {
    final q = _questions[_index];
    setState(() {
      _results.add(selectedIndex == q.correctIndex);
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.worldPalette;
    final done = _index >= _questions.length;

    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            context.l10n.placementExamTitle,
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w700,
              color: palette.textPrimary,
            ),
          ),
        ),
        body: SafeArea(
          child: done
              ? PlacementResultView(
                  placedLevel: const PlacementExamBuilder().evaluateLevel(
                    _questions,
                    _results,
                  ),
                  correctCount: _results.where((r) => r).length,
                  totalCount: _questions.length,
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                context.l10n.placementQuestionOf(
                                  _index + 1,
                                  _questions.length,
                                ),
                                style: TextStyle(
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.w800,
                                  color: palette.textSecondary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.primary.withValues(
                                    alpha: 0.16,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _questions[_index].cefrLevel,
                                  style: TextStyle(
                                    fontFamily: 'Fredoka',
                                    fontWeight: FontWeight.w700,
                                    color: palette.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          XpProgressBar(
                            progress: (_index + 1) / _questions.length,
                            height: 10,
                            color: palette.accent,
                          ),
                          const SizedBox(height: 28),
                          Text(
                            context.l10n.placementQuestionPrompt,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 15,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _questions[_index].prompt,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Fredoka',
                              fontSize: 36,
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 28),
                          for (
                            var i = 0;
                            i < _questions[_index].options.length;
                            i++
                          )
                            PlacementOptionTile(
                              label: _questions[_index].options[i],
                              index: i,
                              onTap: () => _answer(i),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
