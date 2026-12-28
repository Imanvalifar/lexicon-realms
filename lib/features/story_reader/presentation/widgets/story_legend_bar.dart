import 'package:lexicon_realms/app/theme/app_colors.dart';
import 'package:lexicon_realms/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/story_reader_theme.dart';

class StoryLegendBar extends StatelessWidget {
  const StoryLegendBar({super.key, required this.theme});
  final StoryReaderTheme theme;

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
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          item(theme.unknownColor, l10n.storyLegendUnknown),
          item(theme.learningColor, l10n.storyLegendLearning),
          item(theme.knownColor, l10n.storyLegendKnown),
        ],
      ),
    );
  }
}
