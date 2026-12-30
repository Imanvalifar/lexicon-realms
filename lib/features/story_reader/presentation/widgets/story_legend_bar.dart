import 'package:lexicon_realms/features/library/presentation/widgets/reader_tools.dart';
import 'package:lexicon_realms/features/library/presentation/widgets/reading_theme.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/reader_word_status.dart';

class StoryLegendBar extends StatelessWidget {
  const StoryLegendBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: context.bodyCopy(13)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          item(
            wordStyle(context, ReaderWordStatus.unknown).color ?? context.ink,
            l10n.storyLegendUnknown,
          ),
          item(
            wordStyle(context, ReaderWordStatus.learning).color ?? context.ink,
            l10n.storyLegendLearning,
          ),
          item(context.ink, l10n.storyLegendKnown),
        ],
      ),
    );
  }
}
