import 'package:lexicon_realms/app/theme/world_palette.dart';
import 'package:lexicon_realms/core/constants/game_svg_assets.dart';
import 'package:lexicon_realms/core/widgets/svg_asset.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'guide_content.dart';
import 'guide_cubit.dart';
import 'guide_exercise.dart';

/// The lesson scrolls independently of navigation, even at large text sizes.
class GuideCard extends StatelessWidget {
  const GuideCard({
    super.key,
    required this.run,
    required this.lesson,
    required this.exitText,
    required this.writeError,
    required this.onSkip,
    required this.onBack,
    required this.onNext,
  });
  final GuideRun run;
  final Lesson lesson;
  final String exitText;
  final bool writeError;
  final VoidCallback onSkip, onBack, onNext;

  @override
  Widget build(BuildContext context) {
    final p = context.worldPalette;
    final kids = p.mode.isChildren;
    final l = context.l10n;
    final step = lesson.steps[run.step];
    final game = run.id.mode != null;
    final last = run.step + 1 == run.length;
    final action = last
        ? l.guideDone
        : game
        ? (kids ? l.guideKidTry : l.guideTry)
        : l.guideNext;
    final scale = MediaQuery.textScalerOf(context).scale(16);
    return Material(
      elevation: 10,
      color: p.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kids ? 28 : 20),
        side: BorderSide(color: p.gold, width: 1.6),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, box) {
          final compact = scale > 21 || box.maxWidth < 285;
          final iconOnly =
              scale > 29 && box.maxWidth < 360 || box.maxHeight < 150;
          final count = Text(
            '${run.step + 1} / ${run.length}',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: p.textSecondary,
              fontWeight: FontWeight.bold,
            ),
          );
          final title = Semantics(
            header: true,
            child: Text(
              lesson.title,
              style: TextStyle(
                fontSize: kids ? 21 : 19,
                fontWeight: FontWeight.w900,
                color: p.textPrimary,
              ),
            ),
          );
          final bar = LinearProgressIndicator(
            borderRadius: BorderRadius.circular(8),
            value: (run.step + 1) / run.length,
            color: p.primary,
            backgroundColor: p.borderSubtle,
          );
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (compact) ...[
                        title,
                        Row(
                          children: [
                            Expanded(child: bar),
                            const SizedBox(width: 12),
                            count,
                          ],
                        ),
                      ] else ...[
                        Row(
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: p.heroCardGradient,
                                shape: BoxShape.circle,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: SvgAsset(
                                  GameArt.of(context).icon(lesson.icon),
                                  width: kids ? 36 : 30,
                                  height: kids ? 36 : 30,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: title),
                            const SizedBox(width: 6),
                            count,
                          ],
                        ),
                        const SizedBox(height: 12),
                        bar,
                      ],
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            step.text,
                            style: TextStyle(
                              fontSize: kids ? 18 : 16,
                              height: 1.4,
                              color: p.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (game)
                        Text(
                          l.guideSafe,
                          style: TextStyle(color: p.textSecondary),
                        ),
                      if (step.exercise != null) GuideExercise(step.exercise!),
                      if (writeError) Text(l.guideError),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (!last || game || !run.replay)
                      if (compact)
                        IconButton(
                          key: const Key('guide-skip'),
                          tooltip: exitText,
                          onPressed: onSkip,
                          icon: const Icon(Icons.skip_next_rounded),
                        )
                      else
                        Flexible(
                          child: TextButton(
                            key: const Key('guide-skip'),
                            style: TextButton.styleFrom(
                              foregroundColor: p.textSecondary,
                              minimumSize: const Size(48, 48),
                            ),
                            onPressed: onSkip,
                            child: Text(exitText),
                          ),
                        ),
                    if (run.step > 0)
                      IconButton(
                        tooltip: l.guideBack,
                        onPressed: onBack,
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    if (iconOnly)
                      IconButton.filled(
                        key: const Key('guide-next'),
                        autofocus: true,
                        tooltip: action,
                        onPressed: onNext,
                        icon: Icon(
                          last
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                      )
                    else
                      Flexible(
                        child: FilledButton(
                          key: const Key('guide-next'),
                          autofocus: true,
                          style: FilledButton.styleFrom(
                            minimumSize: Size(88, kids ? 54 : 48),
                            backgroundColor: p.primaryDark,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: onNext,
                          child: Text(action, textAlign: TextAlign.center),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
